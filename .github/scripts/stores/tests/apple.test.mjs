import assert from 'node:assert/strict'
import { test } from 'node:test'
import { appleStatus, changePhasedRelease, promoteApple } from '../apple.mjs'
import { fakeStore } from './fake_store.mjs'

const versions = (...list) => ({
  data: list.map(([versionString, appVersionState]) => ({ id: `v${versionString}`, attributes: { versionString, appVersionState } }))
})
const LIST = 'GET /apps/6746811872/appStoreVersions'
const live = ['5.17.4', 'READY_FOR_DISTRIBUTION']
const release = { version: '6.6.2', build: 367, notes: { en: ['Faster'], zh: ['更快'] }, phased: true }

const routes = (overrides) => ({
  [LIST]: versions(live),
  'GET /builds': { data: [{ id: 'b1' }] },
  'POST /appStoreVersions': { data: { id: 'new' } },
  'GET /appStoreVersions/new/appStoreVersionLocalizations': {
    data: [{ id: 'l1', attributes: { locale: 'en-US' } }, { id: 'l2', attributes: { locale: 'zh-Hans' } }]
  },
  'GET /reviewSubmissions': { data: [] },
  'POST /reviewSubmissions': { data: { id: 's1' } },
  'GET /reviewSubmissions/s1/items': { data: [] },
  ...overrides
})

test('creates the version from the build and submits it', async () => {
  const store = fakeStore(routes())
  await promoteApple(store.client, 'macos', release)
  const [created] = store.sent('POST', '/appStoreVersions')
  assert.deepEqual(created.body.data.attributes, { platform: 'MAC_OS', versionString: '6.6.2', releaseType: 'AFTER_APPROVAL' })
  assert.deepEqual(store.sent('PATCH', '/appStoreVersions/new/relationships/build')[0].body, { data: { type: 'builds', id: 'b1' } })
  assert.deepEqual(
    store.sent('PATCH', '/appStoreVersionLocalizations').map((c) => c.body.data.attributes.whatsNew),
    ['• Faster', '• 更快']
  )
  assert.equal(store.sent('POST', '/appStoreVersionPhasedReleases').length, 1)
  assert.deepEqual(store.calls.at(-1).body.data.attributes, { submitted: true })
})

test('renames the version that is still open', async () => {
  const store = fakeStore(routes({
    [LIST]: versions(['6.5.0', 'PREPARE_FOR_SUBMISSION'], live),
    'GET /appStoreVersions/v6.5.0/appStoreVersionLocalizations': { data: [] }
  }))
  await promoteApple(store.client, 'ios', release)
  assert.equal(store.sent('POST', '/appStoreVersions').filter((c) => c.path === '/appStoreVersions').length, 0)
  assert.equal(store.sent('PATCH', '/appStoreVersions/v6.5.0')[0].body.data.attributes.versionString, '6.6.2')
})

test('does nothing when the version is already submitted', async () => {
  const store = fakeStore(routes({ [LIST]: versions(['6.6.2', 'IN_REVIEW'], live) }))
  await promoteApple(store.client, 'ios', release)
  assert.deepEqual(store.calls.map((c) => c.method), ['GET'])
})

test('stops while another version is in review, or no build is ready', async () => {
  const busy = fakeStore(routes({ [LIST]: versions(['6.5.0', 'WAITING_FOR_REVIEW'], live) }))
  await assert.rejects(promoteApple(busy.client, 'ios', release), /6\.5\.0 is WAITING_FOR_REVIEW/)
  const missing = fakeStore(routes({ 'GET /builds': { data: [] } }))
  await assert.rejects(promoteApple(missing.client, 'ios', release), /no processed IOS build/)
  assert.ok([...busy.calls, ...missing.calls].every((c) => c.method === 'GET'))
})

test("does not submit somebody else's items", async () => {
  const other = { data: [{ relationships: { appStoreVersion: { data: null } } }] }
  const store = fakeStore(routes({ 'GET /reviewSubmissions/s1/items': other }))
  await assert.rejects(promoteApple(store.client, 'ios', release), /other items/)
  assert.equal(store.sent('PATCH', '/reviewSubmissions').length, 0)
})

const phased = (phasedReleaseState) => ({ data: { id: 'p1', attributes: { phasedReleaseState, currentDayNumber: 2 } } })
const PHASED = 'GET /appStoreVersions/v6.6.2/appStoreVersionPhasedRelease'

test('status follows review and phased release', async () => {
  const status = (state, extra = {}) =>
    appleStatus(fakeStore({ [LIST]: versions(['6.6.2', state]), ...extra }).client, 'ios', release)
  assert.deepEqual(await status('WAITING_FOR_REVIEW'), { state: 'in_review' })
  assert.deepEqual(await status('REJECTED'), { state: 'rejected' })
  assert.deepEqual(await status('READY_FOR_DISTRIBUTION'), { state: 'live' })
  assert.deepEqual(await status('READY_FOR_DISTRIBUTION', { [PHASED]: phased('ACTIVE') }), { state: 'live', detail: 'phased, day 2' })
  assert.deepEqual(await status('READY_FOR_DISTRIBUTION', { [PHASED]: phased('PAUSED') }), { state: 'halted' })
  assert.deepEqual(await appleStatus(fakeStore({ [LIST]: versions(live) }).client, 'ios', release), { state: 'idle' })
})

test('a phased release can be paused and completed', async () => {
  const change = async (options) => {
    const store = fakeStore({ [LIST]: versions(['6.6.2', 'READY_FOR_DISTRIBUTION']), [PHASED]: phased('ACTIVE') })
    await changePhasedRelease(store.client, 'ios', { ...release, ...options })
    return store.calls.at(-1).body.data.attributes.phasedReleaseState
  }
  assert.equal(await change({ halt: true }), 'PAUSED')
  assert.equal(await change({ fraction: 1 }), 'COMPLETE')
})
