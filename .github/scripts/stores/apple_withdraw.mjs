import { APP, link, listVersions, query, stateOf, untilApple } from './app_store.mjs'
import { StoreError } from './http.mjs'

const IN_REVIEW = ['WAITING_FOR_REVIEW', 'IN_REVIEW']

const isNewer = (one, other) => one.localeCompare(other, 'en', { numeric: true }) > 0

/** The review submission that carries this version, and nothing else. */
const submissionOf = async (apple, platform, { id, attributes: { versionString } }) => {
  const filter = { 'filter[app]': APP, 'filter[platform]': platform, 'filter[state]': [...IN_REVIEW, 'CANCELING'].join() }
  const { data: submissions } = await apple('GET', `/reviewSubmissions${query(filter)}`)
  for (const submission of submissions) {
    const { data: items } = await apple('GET', `/reviewSubmissions/${submission.id}/items${query({ include: 'appStoreVersion' })}`)
    const ours = items.filter((item) => item.relationships?.appStoreVersion?.data?.id === id)
    if (ours.length === 0) continue
    if (ours.length < items.length) {
      throw new StoreError(`App Store: the review of ${versionString} has other items too; cancel it in App Store Connect`)
    }
    return submission
  }
  throw new StoreError(`App Store: found no review of ${versionString} to cancel; look in App Store Connect`)
}

/** Cancels the review of `busy` and answers the platform's versions once Apple lets go of it, or null when that takes too long. */
const endReview = async (apple, platform, busy, editable, wait) => {
  const { id, attributes } = await submissionOf(apple, platform, busy)
  if (attributes?.state !== 'CANCELING') {
    await apple('PATCH', `/reviewSubmissions/${id}`, { data: { ...link('reviewSubmissions', id).data, attributes: { canceled: true } } })
  }
  return untilApple(async () => {
    const versions = await listVersions(apple, platform)
    return versions.some((one) => one.id === busy.id && editable.includes(stateOf(one))) && versions
  }, wait)
}

/**
 * Cancels the review of `busy` so that `version` can take its place, and
 * answers the platform's versions once Apple lets go of it. Apple takes a
 * while: a later run goes on where this one stopped waiting.
 */
export const withdraw = async (apple, platform, { busy, version, editable }, wait) => {
  const name = busy.attributes.versionString
  if (!IN_REVIEW.includes(stateOf(busy))) {
    throw new StoreError(`App Store: ${name} is ${stateOf(busy)}, no longer in review; finish it first`)
  }
  if (isNewer(name, version)) throw new StoreError(`App Store: ${name}, in review, is newer than ${version}`)
  const released = await endReview(apple, platform, busy, editable, wait)
  if (released) return released
  throw new StoreError(`App Store: still cancelling the review of ${name}; send ${version} again in a few minutes`)
}

/** Cancels the review of `version` and sends nothing in its place. It stays in App Store Connect and can be sent again. */
export const withdrawOnly = async (apple, platform, { version, editable }, wait) => {
  const found = (await listVersions(apple, platform)).find((one) => one.attributes.versionString === version)
  if (found && editable.includes(stateOf(found))) return
  if (!found || !IN_REVIEW.includes(stateOf(found))) {
    throw new StoreError(`App Store: ${version} is not in review${found ? ` (${stateOf(found)})` : ''}`)
  }
  if (await endReview(apple, platform, found, editable, wait)) return
  throw new StoreError(`App Store: still cancelling the review of ${version}; check again in a few minutes`)
}
