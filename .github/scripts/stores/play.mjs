import { accessToken, jsonClient, StoreError } from './http.mjs'
import { signJwt } from './jwt.mjs'
import { notesFor } from './notes.mjs'
import { waitingOutUploads } from './play_upload_wait.mjs'

const API = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications'
const PACKAGE = 'de.unboundtech.defyxvpn'
const TOKEN_URL = 'https://oauth2.googleapis.com/token'
/** android/app/build.gradle.kts adds this to the TV bundle's version code. */
export const TV_CODE_OFFSET = 1_000_000

/** `uploadWaitMs`: how long reads may wait for Google Play to settle after an upload. */
export const connectPlay = async (serviceAccountJson, { uploadWaitMs = 0 } = {}) => {
  const account = JSON.parse(serviceAccountJson)
  const now = Math.floor(Date.now() / 1000)
  const assertion = signJwt('RS256', {}, {
    iss: account.client_email,
    scope: 'https://www.googleapis.com/auth/androidpublisher',
    aud: TOKEN_URL,
    iat: now,
    exp: now + 1800
  }, account.private_key)
  const token = await accessToken('Google Play', TOKEN_URL, {
    grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
    assertion
  })
  // Google Play sometimes refuses a read (403) that it allows seconds later.
  const play = jsonClient('Google Play', `${API}/${PACKAGE}`, { Authorization: `Bearer ${token}` }, { alsoTemporary: [403] })
  return waitingOutUploads(play, uploadWaitMs)
}

const BETA_TRACK = 'beta'
export const isTv = (destination) => destination.startsWith('play_tv')
const isBeta = (destination) => destination.endsWith('_beta')
/** `track` is for the store destinations; a beta one always goes to open testing. */
export const trackOf = (destination, track) => {
  const name = isBeta(destination) ? BETA_TRACK : track
  return isTv(destination) ? `tv:${name}` : name
}
export const versionCode = (destination, build) => String(isTv(destination) ? TV_CODE_OFFSET + build : build)

export const trackPath = (track) => `/tracks/${encodeURIComponent(track)}`
const has = (release, code) => (release.versionCodes ?? []).includes(code)

/**
 * Runs `change` in one edit and commits it, unless a review is in progress.
 * `replaceReview` cancels that review instead: Google Play then reviews
 * everything that was in it again, together with this change.
 */
export const inEdit = async (play, change, replaceReview = false) => {
  const behavior = replaceReview ? 'CANCEL_IN_REVIEW_AND_SUBMIT' : 'ERROR_IF_IN_REVIEW'
  const { id } = await play('POST', '/edits', {})
  try {
    await change(`/edits/${id}`)
    // Always said: Google Play's default is to cancel.
    await play('POST', `/edits/${id}:commit?changesInReviewBehavior=${behavior}`)
  } catch (error) {
    await play('DELETE', `/edits/${id}`).catch(() => undefined)
    if (error.reason === 'CHANGES_ALREADY_IN_REVIEW') {
      throw new StoreError('Google Play is still reviewing another change; try again once that review is done')
    }
    throw error
  }
}

/** The track's releases once this build rolls out to `fraction` of its users. */
export const withRelease = (releases, release, fraction) => {
  const code = Number(release.versionCodes[0])
  const newer = releases.some(
    (other) => other.status !== 'draft' && (other.versionCodes ?? []).some((c) => Number(c) > code)
  )
  if (newer) throw new StoreError('Google Play: this track already has a newer build')
  if (fraction >= 1) return [{ ...release, status: 'completed' }]
  const full = releases.filter((other) => other.status === 'completed' && !has(other, release.versionCodes[0]))
  return [{ ...release, status: 'inProgress', userFraction: fraction }, ...full]
}

/**
 * Puts the build on the track of every destination given, in one submission: a
 * second one would have to wait for the first one's review. The share is the
 * phone's in production; TV and beta testers always all get it.
 */
export const promotePlay = async (play, destinations, { version, build, track, fraction, notes, replaceReview }) => {
  await inEdit(play, async (edit) => {
    const { bundles = [] } = (await play('GET', `${edit}/bundles`)) ?? {}
    const { listings = [] } = (await play('GET', `${edit}/listings`)) ?? {}
    for (const destination of destinations) {
      const code = versionCode(destination, build)
      if (!bundles.some((bundle) => String(bundle.versionCode) === code)) {
        throw new StoreError(`Google Play has no build ${code}`)
      }
      const name = trackOf(destination, track)
      const current = await play('GET', `${edit}${trackPath(name)}`)
      const releaseNotes = listings.map(({ language }) => ({ language, text: notesFor(notes, language) }))
      const release = { name: version, versionCodes: [code], releaseNotes }
      const share = isTv(destination) || isBeta(destination) ? 1 : fraction
      const releases = withRelease(current.releases ?? [], release, share)
      await play('PUT', `${edit}${trackPath(name)}`, { track: name, releases })
    }
  }, replaceReview)
}

/** Raises the share of a staged rollout, or stops it (`halt`). */
export const changeRollout = async (play, destinations, { build, track, fraction, halt }) => {
  await inEdit(play, async (edit) => {
    for (const destination of destinations) {
      const code = versionCode(destination, build)
      const name = trackOf(destination, track)
      const { releases = [] } = await play('GET', `${edit}${trackPath(name)}`)
      const release = releases.find((r) => has(r, code) && ['inProgress', 'halted'].includes(r.status))
      if (!release) throw new StoreError(`Google Play: build ${code} is not in a staged rollout`)
      const { userFraction, ...rest } = release
      const changed = halt
        ? { ...rest, userFraction, status: 'halted' }
        : fraction >= 1 ? { ...rest, status: 'completed' } : { ...rest, status: 'inProgress', userFraction: fraction }
      const others = !halt && fraction >= 1 ? [] : releases.filter((r) => r !== release)
      await play('PUT', `${edit}${trackPath(name)}`, { track: name, releases: [changed, ...others] })
    }
  })
}

const LIFECYCLE = {
  DRAFT: 'draft', NOT_SENT_FOR_REVIEW: 'draft', IN_REVIEW: 'in_review', QUEUED: 'in_review',
  APPROVED_NOT_PUBLISHED: 'approved', NOT_APPROVED: 'rejected', PUBLISHED: 'live'
}

/** The track's releases, each with its name, version codes and state. */
export const summaries = async (play, track) =>
  ((await play('GET', `${trackPath(track)}/releases`))?.releases ?? []).map((release) => ({
    name: release.releaseName,
    codes: (release.activeArtifacts ?? []).map((artifact) => String(artifact.versionCode)),
    state: LIFECYCLE[release.releaseLifecycleState?.replace('RELEASE_LIFECYCLE_STATE_', '')] ?? 'unknown'
  }))

/** Staged and halted releases both read as published; only an edit tells the share. */
const rollout = async (play, track, code) => {
  const { id } = await play('POST', '/edits', {})
  try {
    const { releases = [] } = await play('GET', `/edits/${id}${trackPath(track)}`)
    return releases.find((release) => has(release, code))
  } finally {
    await play('DELETE', `/edits/${id}`).catch(() => undefined)
  }
}

export const playStatus = async (play, destination, { build, track }) => {
  const name = trackOf(destination, track)
  const code = versionCode(destination, build)
  const summary = (await summaries(play, name)).find((release) => release.codes.includes(code))
  if (!summary) return { state: 'idle' }
  // Google allows one open edit per app, so none is opened while it can be avoided.
  if (summary.state !== 'live' || !name.endsWith('production')) return { state: summary.state }
  const release = await rollout(play, name, code)
  if (release?.status === 'halted') return { state: 'halted', fraction: release.userFraction }
  if (release?.status === 'inProgress') return { state: 'rolling_out', fraction: release.userFraction }
  return { state: 'live', fraction: 1 }
}

/**
 * Whether a promotion has nothing left to do, going by `playStatus`: the build is
 * in review, approved or out to everyone. Beta testers always all get it, so
 * their status has no share.
 */
export const isPlayPromoted = (destination, { state, fraction }) =>
  ['in_review', 'approved'].includes(state) || (state === 'live' && (isBeta(destination) || fraction === 1))

/** The tracks among `tracks` that have a release in review. */
export const tracksInReview = async (play, tracks) => {
  const found = []
  for (const track of tracks) {
    if ((await summaries(play, track)).some((release) => release.state === 'in_review')) found.push(track)
  }
  return found
}
