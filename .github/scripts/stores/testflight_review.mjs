import { APP, link, query, untilApple } from './app_store.mjs'
import { StoreError } from './http.mjs'

const ANOTHER_IN_REVIEW = 'ENTITY_UNPROCESSABLE.ANOTHER_BUILD_IN_REVIEW'

/** Answers false when Apple is still reviewing another build of the version. */
const submit = async (apple, buildId) => {
  try {
    await apple('POST', '/betaAppReviewSubmissions', {
      data: { type: 'betaAppReviewSubmissions', relationships: { build: link('builds', buildId) } }
    })
    return true
  } catch (error) {
    if (error.code !== ANOTHER_IN_REVIEW) throw error
    return false
  }
}

const inReview = async (apple, platform, version) =>
  (await apple('GET', `/builds${query({
    'filter[app]': APP,
    'filter[preReleaseVersion.version]': version,
    'filter[preReleaseVersion.platform]': platform,
    'filter[betaAppReviewSubmission.betaReviewState]': 'WAITING_FOR_REVIEW,IN_REVIEW',
    'filter[expired]': 'false'
  })}`)).data

/** Apple has no way to cancel a beta review; expiring its build, for good, ends it. */
const expireInReview = async (apple, platform, { version, build }) => {
  const builds = await inReview(apple, platform, version)
  const newer = builds.find(({ attributes }) => Number(attributes.version) > build)
  if (newer) throw new StoreError(`TestFlight: ${version} (${newer.attributes.version}), in review, is newer than this build`)
  for (const { id } of builds) {
    await apple('PATCH', `/builds/${id}`, { data: { ...link('builds', id).data, attributes: { expired: true } } })
  }
}

/**
 * Sends a build to the beta review. Apple reviews one build of each version and
 * platform at a time: `replaceReview` expires the older one that is in the way.
 * A later run goes on where this one stopped waiting.
 */
export const submitForReview = async (apple, platform, { buildId, version, build, replaceReview }, wait) => {
  if (await submit(apple, buildId)) return
  if (!replaceReview) {
    throw new StoreError(`TestFlight: not sent, Apple is still reviewing another ${version} build; send it again once that review is done`)
  }
  await expireInReview(apple, platform, { version, build })
  if (await untilApple(() => submit(apple, buildId), wait)) return
  throw new StoreError(`TestFlight: the review of another ${version} build has not ended yet; send this one again in a few minutes`)
}
