import { APP, findBuild, link, PLATFORM, query } from './app_store.mjs'
import { StoreError } from './http.mjs'
import { notesFor } from './notes.mjs'
import { submitForReview } from './testflight_review.mjs'

const PLATFORM_OF = { testflight_ios: PLATFORM.ios, testflight_macos: PLATFORM.macos }

const STATE = {
  WAITING_FOR_BETA_REVIEW: 'in_review', IN_BETA_REVIEW: 'in_review', IN_EXPORT_COMPLIANCE_REVIEW: 'in_review',
  BETA_APPROVED: 'approved', READY_FOR_BETA_TESTING: 'approved', IN_BETA_TESTING: 'live',
  BETA_REJECTED: 'rejected', EXPIRED: 'failed', PROCESSING_EXCEPTION: 'failed', MISSING_EXPORT_COMPLIANCE: 'failed',
  READY_FOR_BETA_SUBMISSION: 'draft'
}
const SUBMITTABLE = ['READY_FOR_BETA_SUBMISSION', 'BETA_REJECTED']

const betaDetail = async (apple, buildId) => (await apple('GET', `/builds/${buildId}/buildBetaDetail`)).data

/** The groups of testers from outside the team; the team's own already have the build. */
const externalGroups = async (apple) => {
  const { data } = await apple('GET', `/apps/${APP}/betaGroups${query({ limit: '200' })}`)
  const groups = data.filter((group) => !group.attributes.isInternalGroup)
  if (groups.length === 0) throw new StoreError('TestFlight: no external group; create one in App Store Connect first')
  return groups
}

/** Writes "What to Test" in every language of the app's TestFlight page. */
const writeWhatToTest = async (apple, buildId, notes) => {
  const { data: pages } = await apple('GET', `/apps/${APP}/betaAppLocalizations`)
  const { data: existing } = await apple('GET', `/builds/${buildId}/betaBuildLocalizations`)
  const type = 'betaBuildLocalizations'
  for (const { id, attributes } of existing) {
    const whatsNew = notesFor(notes, attributes.locale)
    await apple('PATCH', `/${type}/${id}`, { data: { type, id, attributes: { whatsNew } } })
  }
  const written = existing.map(({ attributes }) => attributes.locale)
  for (const { attributes: { locale } } of pages) {
    if (written.includes(locale)) continue
    await apple('POST', `/${type}`, {
      data: { type, attributes: { locale, whatsNew: notesFor(notes, locale) }, relationships: { build: link('builds', buildId) } }
    })
  }
}

/** Offers the build to every external group, after Apple's beta review if it needs one. */
export const promoteTestFlight = async (apple, destination, { version, build, notes, replaceReview }, wait) => {
  const platform = PLATFORM_OF[destination]
  const groups = await externalGroups(apple)
  const { id: buildId } = await findBuild(apple, platform, { version, build })
  const { id: detailId, attributes } = await betaDetail(apple, buildId)
  await writeWhatToTest(apple, buildId, notes)
  // Without this an approved build waits for a click before testers get it.
  await apple('PATCH', `/buildBetaDetails/${detailId}`, {
    data: { type: 'buildBetaDetails', id: detailId, attributes: { autoNotifyEnabled: true } }
  })
  if (SUBMITTABLE.includes(attributes.externalBuildState)) {
    await submitForReview(apple, platform, { buildId, version, build, replaceReview }, wait)
  }
  await apple('POST', `/builds/${buildId}/relationships/betaGroups`, {
    data: groups.map(({ id }) => ({ type: 'betaGroups', id }))
  })
}

export const testFlightStatus = async (apple, destination, release) => {
  const { id, attributes } = await findBuild(apple, PLATFORM_OF[destination], release, { orExpired: true })
  if (attributes?.expired) return { state: 'failed', detail: 'TestFlight: EXPIRED' }
  const { externalBuildState } = (await betaDetail(apple, id)).attributes
  const state = STATE[externalBuildState] ?? 'unknown'
  return { state, ...(state === 'failed' && { detail: `TestFlight: ${externalBuildState}` }) }
}
