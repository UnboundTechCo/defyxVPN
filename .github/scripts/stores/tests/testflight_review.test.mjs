import assert from 'node:assert/strict'
import { test } from 'node:test'
import { submitForReview } from '../testflight_review.mjs'
import { fakeStore } from './fake_store.mjs'

const target = { buildId: 'new', version: '6.9.1', build: 380, replaceReview: true }
const waiting = (id, version) => ({ id, attributes: { version } })
const refusal = (code) => Object.assign(new Error('App Store 422'), { status: 422, code })
const BUSY = 'ENTITY_UNPROCESSABLE.ANOTHER_BUILD_IN_REVIEW'
const noWait = async () => {}

/** Apple with `builds` in review; it refuses the first `refusals` submissions. */
const inReview = ({ refusals = 1, builds = [waiting('old', '379')], code = BUSY } = {}) => {
  let left = refusals
  return fakeStore({
    'GET /builds': { data: builds },
    'POST /betaAppReviewSubmissions': () => {
      if (left-- > 0) throw refusal(code)
      return {}
    }
  })
}
const submit = (store, options = {}) => submitForReview(store.client, 'MAC_OS', { ...target, ...options }, noWait)
const submissions = (store) => store.sent('POST', '/betaAppReviewSubmissions').length
const expired = (store) => store.calls.filter((c) => c.method === 'PATCH').map((c) => [c.path, c.body.data.attributes])

test('expires the older build in review, then submits this one once Apple lets go', async () => {
  const store = inReview({ refusals: 3 })
  await submit(store)
  assert.deepEqual(expired(store), [['/builds/old', { expired: true }]])
  assert.equal(submissions(store), 4)
  const { path } = store.sent('GET', '/builds?')[0]
  const asked = Object.fromEntries(new URLSearchParams(path.split('?')[1]))
  assert.equal(asked['filter[preReleaseVersion.version]'], '6.9.1')
  assert.equal(asked['filter[preReleaseVersion.platform]'], 'MAC_OS')
  assert.equal(asked['filter[betaAppReviewSubmission.betaReviewState]'], 'WAITING_FOR_REVIEW,IN_REVIEW')
})

test('expires nothing when no review is in the way', async () => {
  const store = inReview({ refusals: 0 })
  await submit(store)
  assert.deepEqual(store.calls.map((c) => c.method), ['POST'])
})

test('expires nothing unless asked, for a newer build, or after another refusal', async () => {
  const asked = inReview()
  await assert.rejects(submit(asked, { replaceReview: false }), /still reviewing another 6\.9\.1 build/)
  const newer = inReview({ builds: [waiting('old', '379'), waiting('next', '1000')] })
  await assert.rejects(submit(newer), /6\.9\.1 \(1000\), in review, is newer/)
  const other = inReview({ code: 'ENTITY_UNPROCESSABLE.OTHER' })
  await assert.rejects(submit(other), /App Store 422/)
  for (const store of [asked, newer, other]) assert.deepEqual(expired(store), [])
})

test('says to send it again when Apple takes too long, and a later run goes on', async () => {
  await assert.rejects(submit(inReview({ refusals: 99 })), /has not ended yet; send this one again in a few minutes/)
  const later = inReview({ refusals: 2, builds: [] })
  await submit(later)
  assert.deepEqual(expired(later), [])
})
