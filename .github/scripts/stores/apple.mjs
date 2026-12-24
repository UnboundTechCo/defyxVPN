import { jsonClient, StoreError } from './http.mjs'
import { signJwt } from './jwt.mjs'
import { notesFor } from './notes.mjs'

export const APP = '6746811872'
export const PLATFORM = { ios: 'IOS', macos: 'MAC_OS' }

const EDITABLE = ['PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED', 'METADATA_REJECTED', 'INVALID_BINARY']
const FINISHED = ['READY_FOR_DISTRIBUTION', 'REPLACED_WITH_NEW_VERSION']

export const connectApple = ({ keyId, issuerId, privateKey }) => {
  const now = Math.floor(Date.now() / 1000)
  const claims = { iss: issuerId, iat: now, exp: now + 1100, aud: 'appstoreconnect-v1' }
  const token = signJwt('ES256', { kid: keyId }, claims, privateKey)
  return jsonClient('App Store', 'https://api.appstoreconnect.apple.com/v1', { Authorization: `Bearer ${token}` })
}

export const query = (params) => `?${new URLSearchParams(params)}`
export const link = (type, id) => ({ data: { type, id } })

const listVersions = async (apple, platform) =>
  (await apple('GET', `/apps/${APP}/appStoreVersions${query({ 'filter[platform]': platform, limit: '20' })}`)).data

const stateOf = (version) => version.attributes.appVersionState

export const findBuild = async (apple, platform, { version, build }) => {
  const { data } = await apple('GET', `/builds${query({
    'filter[app]': APP,
    'filter[version]': String(build),
    'filter[preReleaseVersion.version]': version,
    'filter[preReleaseVersion.platform]': platform,
    'filter[processingState]': 'VALID',
    'filter[expired]': 'false'
  })}`)
  if (data.length === 0) throw new StoreError(`App Store: no processed ${platform} build ${version} (${build})`)
  return data[0]
}

/** The version to submit: the one with this number, the open one renamed, or a new one. */
const openVersion = async (apple, platform, version, versions) => {
  const attributes = { versionString: version, releaseType: 'AFTER_APPROVAL' }
  const open = versions.find((v) => EDITABLE.includes(stateOf(v)))
  if (open) {
    await apple('PATCH', `/appStoreVersions/${open.id}`, { data: { type: 'appStoreVersions', id: open.id, attributes } })
    return open.id
  }
  const { data } = await apple('POST', '/appStoreVersions', {
    data: { type: 'appStoreVersions', attributes: { platform, ...attributes }, relationships: { app: link('apps', APP) } }
  })
  return data.id
}

const writeNotes = async (apple, versionId, notes) => {
  const { data } = await apple('GET', `/appStoreVersions/${versionId}/appStoreVersionLocalizations`)
  for (const { id, attributes } of data) {
    const whatsNew = notesFor(notes, attributes.locale)
    await apple('PATCH', `/appStoreVersionLocalizations/${id}`, {
      data: { type: 'appStoreVersionLocalizations', id, attributes: { whatsNew } }
    })
  }
}

const phasedRelease = async (apple, versionId) =>
  (await apple('GET', `/appStoreVersions/${versionId}/appStoreVersionPhasedRelease`).catch((error) => {
    if (error.status === 404) return null
    throw error
  }))?.data ?? null

const setPhased = async (apple, versionId, phased) => {
  const current = await phasedRelease(apple, versionId)
  if (phased && !current) {
    await apple('POST', '/appStoreVersionPhasedReleases', {
      data: {
        type: 'appStoreVersionPhasedReleases',
        attributes: { phasedReleaseState: 'INACTIVE' },
        relationships: { appStoreVersion: link('appStoreVersions', versionId) }
      }
    })
  }
  if (!phased && current) await apple('DELETE', `/appStoreVersionPhasedReleases/${current.id}`)
}

const submit = async (apple, platform, versionId) => {
  const filter = { 'filter[app]': APP, 'filter[platform]': platform, 'filter[state]': 'READY_FOR_REVIEW' }
  let submission = (await apple('GET', `/reviewSubmissions${query(filter)}`)).data[0]
  submission ??= (await apple('POST', '/reviewSubmissions', {
    data: { type: 'reviewSubmissions', attributes: { platform }, relationships: { app: link('apps', APP) } }
  })).data
  const { data: items } = await apple('GET', `/reviewSubmissions/${submission.id}/items${query({ include: 'appStoreVersion' })}`)
  const ours = (item) => item.relationships?.appStoreVersion?.data?.id === versionId
  if (items.some((item) => !ours(item))) {
    throw new StoreError('App Store: a submission with other items is waiting; submit or empty it there first')
  }
  if (items.length === 0) {
    await apple('POST', '/reviewSubmissionItems', {
      data: {
        type: 'reviewSubmissionItems',
        relationships: {
          reviewSubmission: link('reviewSubmissions', submission.id),
          appStoreVersion: link('appStoreVersions', versionId)
        }
      }
    })
  }
  await apple('PATCH', `/reviewSubmissions/${submission.id}`, {
    data: { type: 'reviewSubmissions', id: submission.id, attributes: { submitted: true } }
  })
}

/** Creates the App Store version from the TestFlight build and submits it for review. */
export const promoteApple = async (apple, destination, { version, build, notes, phased }) => {
  const platform = PLATFORM[destination]
  const versions = await listVersions(apple, platform)
  const same = versions.find((v) => v.attributes.versionString === version)
  if (same && !EDITABLE.includes(stateOf(same))) return
  const busy = versions.find((v) => ![...EDITABLE, ...FINISHED].includes(stateOf(v)))
  if (busy) throw new StoreError(`App Store: ${busy.attributes.versionString} is ${stateOf(busy)}; finish it first`)
  const { id: buildId } = await findBuild(apple, platform, { version, build })
  const versionId = await openVersion(apple, platform, version, versions)
  await apple('PATCH', `/appStoreVersions/${versionId}/relationships/build`, link('builds', buildId))
  await writeNotes(apple, versionId, notes)
  await setPhased(apple, versionId, phased)
  await submit(apple, platform, versionId)
}

const STATE = {
  WAITING_FOR_REVIEW: 'in_review', IN_REVIEW: 'in_review', READY_FOR_REVIEW: 'draft',
  WAITING_FOR_EXPORT_COMPLIANCE: 'in_review', ACCEPTED: 'approved',
  PENDING_DEVELOPER_RELEASE: 'approved', PENDING_APPLE_RELEASE: 'approved', PROCESSING_FOR_DISTRIBUTION: 'approved',
  READY_FOR_DISTRIBUTION: 'live', REPLACED_WITH_NEW_VERSION: 'live',
  REJECTED: 'rejected', METADATA_REJECTED: 'rejected', INVALID_BINARY: 'rejected',
  DEVELOPER_REJECTED: 'draft', PREPARE_FOR_SUBMISSION: 'draft'
}

const findVersion = async (apple, destination, version) =>
  (await listVersions(apple, PLATFORM[destination])).find((v) => v.attributes.versionString === version)

export const appleStatus = async (apple, destination, { version }) => {
  const found = await findVersion(apple, destination, version)
  if (!found) return { state: 'idle' }
  const state = STATE[stateOf(found)] ?? 'unknown'
  if (state !== 'live') return { state }
  const phased = (await phasedRelease(apple, found.id))?.attributes
  if (phased?.phasedReleaseState === 'PAUSED') return { state: 'halted' }
  // Anyone can already install it from the App Store page during the phases.
  return { state: 'live', ...(phased?.phasedReleaseState === 'ACTIVE' && { detail: `phased, day ${phased.currentDayNumber}` }) }
}

/** Pauses the phased release, resumes it, or gives the version to everyone. */
export const changePhasedRelease = async (apple, destination, { version, fraction, halt }) => {
  const found = await findVersion(apple, destination, version)
  const phased = found && (await phasedRelease(apple, found.id))
  if (!phased) throw new StoreError('App Store: this version has no phased release')
  const phasedReleaseState = halt ? 'PAUSED' : fraction >= 1 ? 'COMPLETE' : 'ACTIVE'
  await apple('PATCH', `/appStoreVersionPhasedReleases/${phased.id}`, {
    data: { type: 'appStoreVersionPhasedReleases', id: phased.id, attributes: { phasedReleaseState } }
  })
}
