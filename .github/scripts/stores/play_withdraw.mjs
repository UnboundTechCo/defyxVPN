// Takes a release out of Google Play's review and sends nothing in its place.
// Google Play has no call for that. Its API cancels a review only when it
// commits a change, and then sends everything that was in it again. So the
// change is the release itself: it becomes a draft, which Google Play keeps but
// doesn't send, next to the release that users have.
import { StoreError } from './http.mjs'
import { inEdit, summaries, tracksInReview, trackPath } from './play.mjs'

/** Every track Google Play reviews; the internal ones have no review. */
export const REVIEWED_TRACKS = ['production', 'beta', 'tv:production', 'tv:beta']

/**
 * The track's releases with the one that has version code `code` as a draft.
 * `live` is what users have (`{ codes, name }`). An edit doesn't list it once a
 * full release is to replace it, and a track sent without it could lose it.
 */
export const asDraft = (releases, code, live) => {
  const has = (release, one) => (release.versionCodes ?? []).map(String).includes(one)
  const ours = releases.find((release) => has(release, code))
  if (!ours) throw new StoreError(`Google Play: build ${code} is no longer on its track`)
  const others = releases.filter((release) => release !== ours)
  const missing = live.filter(({ codes }) => !others.some((release) => has(release, codes[0])))
  // Two are a staged rollout, and nothing here tells its share.
  if (missing.length > 1) throw new StoreError('Google Play: a staged rollout is live on this track; remove the review in Play Console')
  const { userFraction, ...release } = ours
  return [
    { ...release, status: 'draft' },
    ...others,
    ...missing.map(({ codes, name }) => ({ name, versionCodes: codes, status: 'completed' }))
  ]
}

/**
 * Takes the releases given (`{ track, code }`) out of review, in one edit.
 * Refuses while Google Play reviews another track too: that review would start
 * over. A release that already is a draft needs nothing.
 */
export const withdrawPlay = async (play, releases) => {
  const busy = []
  for (const { track, code } of releases) {
    const all = await summaries(play, track)
    const state = all.find((release) => release.codes.includes(code))?.state ?? 'idle'
    if (state === 'in_review') busy.push({ track, code, live: all.filter((release) => release.state === 'live') })
    else if (state !== 'draft') throw new StoreError(`Google Play: build ${code} is not in review (${state})`)
  }
  if (busy.length === 0) return
  const ours = busy.map(({ track }) => track)
  const others = (await tracksInReview(play, REVIEWED_TRACKS)).filter((track) => !ours.includes(track))
  if (others.length > 0) {
    throw new StoreError(`Google Play is reviewing ${others.join(', ')} too, and that review would start over; remove this one in Play Console`)
  }
  await inEdit(play, async (edit) => {
    for (const { track, code, live } of busy) {
      const path = `${edit}${trackPath(track)}`
      const { releases: current = [] } = await play('GET', path)
      await play('PUT', path, { track, releases: asDraft(current, code, live) })
    }
  }, true)
}

/** Takes whatever is in review on `track` out of it; answers the version codes. */
export const withdrawTrack = async (play, track) => {
  const codes = (await summaries(play, track)).filter(({ state }) => state === 'in_review').flatMap((release) => release.codes)
  if (codes.length > 0) await withdrawPlay(play, [{ track, code: codes[0] }])
  return codes
}
