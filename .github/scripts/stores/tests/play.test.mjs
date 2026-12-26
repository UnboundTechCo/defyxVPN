import assert from 'node:assert/strict'
import { test } from 'node:test'
import { changeRollout, isPlayPromoted, playStatus, promotePlay, tracksInReview, withRelease } from '../play.mjs'
import { fakeStore } from './fake_store.mjs'

const edit = {
  'POST /edits': { id: 'e1' },
  'GET /edits/e1/bundles': { bundles: [{ versionCode: 367 }, { versionCode: 1000367 }] },
  'GET /edits/e1/listings': { listings: [{ language: 'en-US' }, { language: 'ru-RU' }] }
}
const release = { version: '6.6.2', build: 367, track: 'production', fraction: 0.2, notes: { en: ['Faster'], ru: ['Быстрее'] } }
const old = { status: 'completed', versionCodes: ['347'] }
const summary = (code, state) => ({
  releases: [{ activeArtifacts: [{ versionCode: code }], releaseLifecycleState: `RELEASE_LIFECYCLE_STATE_${state}` }]
})

test('phone and TV go in one submission that never cancels a review', async () => {
  const store = fakeStore({
    ...edit,
    'GET /edits/e1/tracks/production': { releases: [old] },
    'GET /edits/e1/tracks/tv%3Aproduction': {}
  })
  await promotePlay(store.client, ['play_phone', 'play_tv'], release)
  const [phone, tv] = store.sent('PUT', '/edits/e1/tracks').map((call) => call.body)
  assert.deepEqual(phone.releases, [
    {
      name: '6.6.2',
      versionCodes: ['367'],
      releaseNotes: [{ language: 'en-US', text: '• Faster' }, { language: 'ru-RU', text: '• Быстрее' }],
      status: 'inProgress',
      userFraction: 0.2
    },
    old
  ])
  assert.equal(tv.track, 'tv:production')
  assert.deepEqual(tv.releases[0].versionCodes, ['1000367'])
  assert.equal(tv.releases[0].status, 'completed')
  assert.deepEqual(store.sent('POST', '/edits/e1:commit').map((c) => c.path), [
    '/edits/e1:commit?changesInReviewBehavior=ERROR_IF_IN_REVIEW'
  ])
})

test('a build Google Play does not have changes nothing', async () => {
  const store = fakeStore({ ...edit, 'GET /edits/e1/bundles': { bundles: [] } })
  await assert.rejects(promotePlay(store.client, ['play_phone'], release), /has no build 367/)
  assert.equal(store.sent('POST', '/edits/e1:commit').length, 0)
  assert.equal(store.sent('DELETE', '/edits/e1').length, 1)
})

test('never replaces a newer build', () => {
  assert.throws(() => withRelease([{ status: 'completed', versionCodes: ['370'] }], { versionCodes: ['367'] }, 1), /newer build/)
})

test('a full release leaves no other release on the track', () => {
  assert.deepEqual(withRelease([old], { versionCodes: ['367'] }, 1), [{ versionCodes: ['367'], status: 'completed' }])
})

const staged = { status: 'inProgress', userFraction: 0.2, versionCodes: ['367'], name: '6.6.2' }

test('a rollout can be raised, completed and halted', async () => {
  const change = async (options) => {
    const store = fakeStore({ ...edit, 'GET /edits/e1/tracks/production': { releases: [staged, old] } })
    await changeRollout(store.client, ['play_phone'], { ...release, ...options })
    return store.sent('PUT', '/edits/e1/tracks')[0].body.releases
  }
  assert.deepEqual(await change({ fraction: 0.5 }), [{ ...staged, userFraction: 0.5 }, old])
  assert.deepEqual(await change({ fraction: 1 }), [{ status: 'completed', versionCodes: ['367'], name: '6.6.2' }])
  assert.deepEqual(await change({ halt: true }), [{ ...staged, status: 'halted' }, old])
})

test('status tells a staged rollout from a full one', async () => {
  const status = (state, current) =>
    playStatus(fakeStore({
      ...edit, 'GET /tracks/production/releases': summary(367, state), 'GET /edits/e1/tracks/production': { releases: [current] }
    }).client, 'play_phone', release)
  assert.deepEqual(await status('PUBLISHED', staged), { state: 'rolling_out', fraction: 0.2 })
  assert.deepEqual(await status('PUBLISHED', { ...old, versionCodes: ['367'] }), { state: 'live', fraction: 1 })
  assert.deepEqual(await status('IN_REVIEW'), { state: 'in_review' })
  assert.deepEqual(await status('NOT_APPROVED'), { state: 'rejected' })
})

test('status opens no edit for a testing track', async () => {
  const store = fakeStore({ 'GET /tracks/beta/releases': summary(367, 'PUBLISHED') })
  assert.deepEqual(await playStatus(store.client, 'play_phone', { ...release, track: 'beta' }), { state: 'live' })
  assert.equal(store.sent('POST', '/edits').length, 0)
})

test('beta testers all get it on open testing, TV only when asked', async () => {
  const tracks = { 'GET /edits/e1/tracks/beta': { releases: [old] }, 'GET /edits/e1/tracks/tv%3Abeta': {} }
  const sentTo = async (destinations) => {
    const store = fakeStore({ ...edit, ...tracks })
    await promotePlay(store.client, destinations, release)
    return store.sent('PUT', '/edits/e1/tracks').map(({ body }) => [body.track, body.releases.map((r) => r.status)])
  }
  assert.deepEqual(await sentTo(['play_phone_beta']), [['beta', ['completed']]])
  assert.deepEqual(await sentTo(['play_phone_beta', 'play_tv_beta']), [['beta', ['completed']], ['tv:beta', ['completed']]])
})

test('beta status reads the beta track and opens no edit', async () => {
  const store = fakeStore({ 'GET /tracks/tv%3Abeta/releases': summary(1000367, 'IN_REVIEW'), 'GET /tracks/beta/releases': summary(367, 'PUBLISHED') })
  assert.deepEqual(await playStatus(store.client, 'play_tv_beta', release), { state: 'in_review' })
  assert.deepEqual(await playStatus(store.client, 'play_phone_beta', release), { state: 'live' })
  assert.equal(store.sent('POST', '/edits').length, 0)
})

test('finds the tracks in review', async () => {
  const store = fakeStore({
    'GET /tracks/production/releases': summary(367, 'IN_REVIEW'), 'GET /tracks/beta/releases': summary(367, 'PUBLISHED')
  })
  assert.deepEqual(await tracksInReview(store.client, ['production', 'beta']), ['production'])
})

test('a build in review or out to everyone needs no promotion, a staged one does', () => {
  const promoted = (status) => isPlayPromoted('play_phone', status)
  assert.equal(promoted({ state: 'in_review' }), true)
  assert.equal(promoted({ state: 'approved' }), true)
  assert.equal(promoted({ state: 'live', fraction: 1 }), true)
  assert.equal(promoted({ state: 'rolling_out', fraction: 0.2 }), false)
  assert.equal(promoted({ state: 'rejected' }), false)
  assert.equal(promoted({ state: 'idle' }), false)
})

test('a build that is live for the beta testers needs no promotion', async () => {
  const store = fakeStore({ 'GET /tracks/beta/releases': summary(367, 'PUBLISHED') })
  assert.equal(isPlayPromoted('play_phone_beta', await playStatus(store.client, 'play_phone_beta', release)), true)
  // A share was asked for here, and the status of a testing track does not tell it.
  assert.equal(isPlayPromoted('play_phone', await playStatus(store.client, 'play_phone', { ...release, track: 'beta' })), false)
})

test('says so when Google Play is reviewing another change', async () => {
  const busy = Object.assign(new Error('Google Play 400'), { status: 400, reason: 'CHANGES_ALREADY_IN_REVIEW' })
  const store = fakeStore({ ...edit, 'GET /edits/e1/tracks/production': {}, 'POST /edits/e1:commit': busy })
  await assert.rejects(promotePlay(store.client, ['play_phone'], release), /still reviewing another change/)
  assert.equal(store.sent('DELETE', '/edits/e1').length, 1)
})

test('cancels a review in progress only when asked to replace it', async () => {
  const store = fakeStore({ ...edit, 'GET /edits/e1/tracks/production': { releases: [old] } })
  await promotePlay(store.client, ['play_phone'], { ...release, replaceReview: true })
  assert.deepEqual(store.sent('POST', '/edits/e1:commit').map((c) => c.path), [
    '/edits/e1:commit?changesInReviewBehavior=CANCEL_IN_REVIEW_AND_SUBMIT'
  ])
})
