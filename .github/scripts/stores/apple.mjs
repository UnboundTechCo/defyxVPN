import { APP, findBuild, link, listVersions, PLATFORM, query, stateOf } from './app_store.mjs'
import { withdraw, withdrawOnly } from './apple_withdraw.mjs'
import { StoreError } from './http.mjs'
import { notesFor } from './notes.mjs'

const EDITABLE = ['PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED', 'METADATA_REJECTED', 'INVALID_BINARY']
const FINISHED = ['READY_FOR_DISTRIBUTION', 'REPLACED_WITH_NEW_VERSION']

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

/**
 * Creates the App Store version from the TestFlight build and submits it for
 * review. `replaceReview` first withdraws another version that is in review.
 */
export const promoteApple = async (apple, destination, { version, build, notes, phased, replaceReview }, wait) => {
  const platform = PLATFORM[destination]
  const versions = await listVersions(apple, platform)
  const same = versions.find((v) => v.attributes.versionString === version)
  if (same && !EDITABLE.includes(stateOf(same))) return
  const busy = versions.find((v) => ![...EDITABLE, ...FINISHED].includes(stateOf(v)))
  if (busy && !replaceReview) {
    throw new StoreError(`App Store: ${busy.attributes.versionString} is ${stateOf(busy)}; finish it first`)
  }
  // Before the withdrawal, which costs a place in the queue.
  const { id: buildId } = await findBuild(apple, platform, { version, build })
  const current = busy ? await withdraw(apple, platform, { busy, version, editable: EDITABLE }, wait) : versions
  const versionId = await openVersion(apple, platform, version, current)
  await apple('PATCH', `/appStoreVersions/${versionId}/relationships/build`, link('builds', buildId))
  await writeNotes(apple, versionId, notes)
  await setPhased(apple, versionId, phased)
  await submit(apple, platform, versionId)
}

/** Takes this version out of review without sending another one. */
export const withdrawApple = (apple, destination, { version }, wait) =>
  withdrawOnly(apple, PLATFORM[destination], { version, editable: EDITABLE }, wait)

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
