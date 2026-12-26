import { APP, link, listVersions, query, stateOf } from './app_store.mjs'
import { StoreError } from './http.mjs'

const IN_REVIEW = ['WAITING_FOR_REVIEW', 'IN_REVIEW']
const CHECKS = 12
const CHECK_EVERY_MS = 10_000
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms))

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

/**
 * Cancels the review of `busy` so that `version` can take its place, and
 * answers the platform's versions once Apple lets go of it. Apple takes a
 * while: a later run goes on where this one stopped waiting.
 */
export const withdraw = async (apple, platform, { busy, version, editable }, wait = sleep) => {
  const name = busy.attributes.versionString
  if (!IN_REVIEW.includes(stateOf(busy))) {
    throw new StoreError(`App Store: ${name} is ${stateOf(busy)}, no longer in review; finish it first`)
  }
  if (isNewer(name, version)) throw new StoreError(`App Store: ${name}, in review, is newer than ${version}`)
  const { id, attributes } = await submissionOf(apple, platform, busy)
  if (attributes?.state !== 'CANCELING') {
    await apple('PATCH', `/reviewSubmissions/${id}`, { data: { ...link('reviewSubmissions', id).data, attributes: { canceled: true } } })
  }
  for (let check = 0; check < CHECKS; check++) {
    const versions = await listVersions(apple, platform)
    if (versions.some((one) => one.id === busy.id && editable.includes(stateOf(one)))) return versions
    await wait(CHECK_EVERY_MS)
  }
  throw new StoreError(`App Store: still cancelling the review of ${name}; send ${version} again in a few minutes`)
}
