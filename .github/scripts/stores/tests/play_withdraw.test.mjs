import assert from 'node:assert/strict'
import { test } from 'node:test'
import { withdrawPlay, withdrawTrack } from '../play_withdraw.mjs'
import { fakeStore } from './fake_store.mjs'

const TV = 'tv:production'
const ours = { track: TV, code: '1000385' }
const release = (code, state) => ({
  releaseName: `build ${code}`, activeArtifacts: [{ versionCode: code }], releaseLifecycleState: `RELEASE_LIFECYCLE_STATE_${state}`
})
const inReview = { name: '6.9.2', versionCodes: ['1000385'], status: 'completed', releaseNotes: [{ language: 'en-US', text: 'Faster' }] }

/** The app with these releases on its tracks; the edit lists only what is to be live, as Google Play's does. */
const playWith = (tracks, edited = [inReview]) => fakeStore({
  'GET /tracks/production/releases': {}, 'GET /tracks/beta/releases': {},
  'GET /tracks/tv%3Aproduction/releases': {}, 'GET /tracks/tv%3Abeta/releases': {},
  ...tracks,
  'POST /edits': { id: 'e1' },
  'GET /edits/e1/tracks/tv%3Aproduction': { releases: edited }
})
const tv = (...releases) => ({ 'GET /tracks/tv%3Aproduction/releases': { releases } })
const nothingSent = (store) => assert.equal(store.calls.filter(({ method }) => method !== 'GET').length, 0)

test('the release in review becomes a draft and the live one stays', async () => {
  const store = playWith(tv(release(1000385, 'IN_REVIEW'), release(1000354, 'PUBLISHED')))
  await withdrawPlay(store.client, [ours])
  assert.deepEqual(store.sent('PUT', '/edits/e1/tracks').map(({ body }) => body), [{
    track: TV,
    releases: [
      { ...inReview, status: 'draft' },
      { name: 'build 1000354', versionCodes: ['1000354'], status: 'completed' }
    ]
  }])
  assert.deepEqual(store.sent('POST', '/edits/e1:commit').map(({ path }) => path), [
    '/edits/e1:commit?changesInReviewBehavior=CANCEL_IN_REVIEW_AND_SUBMIT'
  ])
})

test('a live release the edit still lists is kept as it is, and a share goes with the review', async () => {
  const live = { name: '6.8.0', versionCodes: ['1000354'], status: 'completed', releaseNotes: [] }
  const store = playWith(
    tv(release(1000385, 'IN_REVIEW'), release(1000354, 'PUBLISHED')), [{ ...inReview, status: 'inProgress', userFraction: 0.2 }, live]
  )
  await withdrawPlay(store.client, [ours])
  assert.deepEqual(store.sent('PUT', '/edits/e1/tracks')[0].body.releases, [{ ...inReview, status: 'draft' }, live])
})

test('a first release leaves nothing but its draft', async () => {
  const store = playWith(tv(release(1000385, 'IN_REVIEW')))
  await withdrawPlay(store.client, [ours])
  assert.deepEqual(store.sent('PUT', '/edits/e1/tracks')[0].body.releases, [{ ...inReview, status: 'draft' }])
})

test('never touches a review that has another track in it', async () => {
  const store = playWith({
    ...tv(release(1000385, 'IN_REVIEW')), 'GET /tracks/production/releases': { releases: [release(385, 'IN_REVIEW')] }
  })
  await assert.rejects(withdrawPlay(store.client, [ours]), /reviewing production too/)
  nothingSent(store)
})

test('a staged rollout is left alone: its share is not known here', async () => {
  const store = playWith(tv(release(1000385, 'IN_REVIEW'), release(1000360, 'PUBLISHED'), release(1000354, 'PUBLISHED')))
  await assert.rejects(withdrawPlay(store.client, [ours]), /staged rollout is live/)
  assert.equal(store.sent('PUT', '/').length, 0)
  assert.equal(store.sent('POST', '/edits/e1:commit').length, 0)
  assert.equal(store.sent('DELETE', '/edits/e1').length, 1)
})

test('only a build in review can be withdrawn; a draft already is', async () => {
  const live = playWith(tv(release(1000385, 'PUBLISHED')))
  await assert.rejects(withdrawPlay(live.client, [ours]), /1000385 is not in review \(live\)/)
  nothingSent(live)
  const gone = playWith({})
  await assert.rejects(withdrawPlay(gone.client, [ours]), /not in review \(idle\)/)
  const draft = playWith(tv(release(1000385, 'DRAFT')))
  await withdrawPlay(draft.client, [ours])
  nothingSent(draft)
})

test('takes whatever is in review on a track out of it, if anything', async () => {
  const busy = playWith(tv(release(1000385, 'IN_REVIEW'), release(1000354, 'PUBLISHED')))
  assert.deepEqual(await withdrawTrack(busy.client, TV), ['1000385'])
  assert.equal(busy.sent('POST', '/edits/e1:commit').length, 1)
  assert.equal(busy.sent('GET', '/tracks').length, 4, 'every track is read once')
  const idle = playWith(tv(release(1000354, 'PUBLISHED')))
  assert.deepEqual(await withdrawTrack(idle.client, TV), [])
  nothingSent(idle)
})
