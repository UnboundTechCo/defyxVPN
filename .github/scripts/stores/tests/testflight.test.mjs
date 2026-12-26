import assert from 'node:assert/strict'
import { test } from 'node:test'
import { promoteTestFlight, testFlightStatus } from '../testflight.mjs'
import { fakeStore } from './fake_store.mjs'

const release = { version: '6.6.2', build: 367, notes: { en: ['Faster'], ru: ['Быстрее'] } }
const group = (id, isInternalGroup) => ({ id, attributes: { isInternalGroup } })
const detail = (externalBuildState) => ({ data: { id: 'd1', attributes: { externalBuildState } } })
const locale = (id, name) => ({ id, attributes: { locale: name } })

const routes = (overrides) => ({
  'GET /apps/6746811872/betaGroups': { data: [group('team', true), group('public', false), group('press', false)] },
  'GET /builds': { data: [{ id: 'b1' }] },
  'GET /builds/b1/buildBetaDetail': detail('READY_FOR_BETA_SUBMISSION'),
  'GET /apps/6746811872/betaAppLocalizations': { data: [locale('p1', 'en-US'), locale('p2', 'ru')] },
  'GET /builds/b1/betaBuildLocalizations': { data: [locale('l1', 'en-US')] },
  ...overrides
})

test('submits the build and offers it to the external groups only', async () => {
  const store = fakeStore(routes())
  await promoteTestFlight(store.client, 'testflight_macos', release)
  assert.match(store.sent('GET', '/builds?')[0].path, /platform%5D=MAC_OS/)
  assert.equal(store.sent('POST', '/betaAppReviewSubmissions')[0].body.data.relationships.build.data.id, 'b1')
  assert.deepEqual(store.sent('PATCH', '/buildBetaDetails/d1')[0].body.data.attributes, { autoNotifyEnabled: true })
  assert.deepEqual(store.sent('POST', '/builds/b1/relationships/betaGroups')[0].body, {
    data: [{ type: 'betaGroups', id: 'public' }, { type: 'betaGroups', id: 'press' }]
  })
})

test('writes What to Test in each language, new or not', async () => {
  const store = fakeStore(routes())
  await promoteTestFlight(store.client, 'testflight_ios', release)
  assert.equal(store.sent('PATCH', '/betaBuildLocalizations/l1')[0].body.data.attributes.whatsNew, '• Faster')
  assert.deepEqual(store.sent('POST', '/betaBuildLocalizations').map((c) => c.body.data.attributes), [
    { locale: 'ru', whatsNew: '• Быстрее' }
  ])
})

test('does not submit a build twice', async () => {
  for (const state of ['IN_BETA_REVIEW', 'BETA_APPROVED', 'IN_BETA_TESTING']) {
    const store = fakeStore(routes({ 'GET /builds/b1/buildBetaDetail': detail(state) }))
    await promoteTestFlight(store.client, 'testflight_ios', release)
    assert.equal(store.sent('POST', '/betaAppReviewSubmissions').length, 0)
    assert.equal(store.sent('POST', '/builds/b1/relationships/betaGroups').length, 1)
  }
})

test('says so while Apple is reviewing another build of the version', async () => {
  const promoteWhen = async (code) => {
    const refusal = Object.assign(new Error('App Store 422'), { status: 422, code })
    const store = fakeStore(routes({ 'POST /betaAppReviewSubmissions': refusal }))
    await promoteTestFlight(store.client, 'testflight_ios', release)
  }
  await assert.rejects(promoteWhen('ENTITY_UNPROCESSABLE.ANOTHER_BUILD_IN_REVIEW'), /still reviewing another 6\.6\.2 build/)
  await assert.rejects(promoteWhen('ENTITY_UNPROCESSABLE.OTHER'), /App Store 422/)
})

test('changes nothing without an external group or a processed build', async () => {
  const internal = fakeStore(routes({ 'GET /apps/6746811872/betaGroups': { data: [group('team', true)] } }))
  await assert.rejects(promoteTestFlight(internal.client, 'testflight_ios', release), /no external group/)
  const missing = fakeStore(routes({ 'GET /builds': { data: [] } }))
  await assert.rejects(promoteTestFlight(missing.client, 'testflight_ios', release), /no processed IOS build/)
  assert.ok([...internal.calls, ...missing.calls].every((c) => c.method === 'GET'))
})

test('status follows the beta review', async () => {
  const status = (state) =>
    testFlightStatus(fakeStore(routes({ 'GET /builds/b1/buildBetaDetail': detail(state) })).client, 'testflight_ios', release)
  assert.deepEqual(await status('READY_FOR_BETA_SUBMISSION'), { state: 'draft' })
  assert.deepEqual(await status('WAITING_FOR_BETA_REVIEW'), { state: 'in_review' })
  assert.deepEqual(await status('BETA_APPROVED'), { state: 'approved' })
  assert.deepEqual(await status('IN_BETA_TESTING'), { state: 'live' })
  assert.deepEqual(await status('BETA_REJECTED'), { state: 'rejected' })
  assert.deepEqual(await status('EXPIRED'), { state: 'failed', detail: 'TestFlight: EXPIRED' })
})

test('status finds a build that expired, so it does not stay in review', async () => {
  const store = fakeStore(routes({ 'GET /builds': { data: [{ id: 'b1', attributes: { expired: true } }] } }))
  assert.deepEqual(await testFlightStatus(store.client, 'testflight_macos', release), { state: 'failed', detail: 'TestFlight: EXPIRED' })
  assert.doesNotMatch(store.sent('GET', '/builds?')[0].path, /expired/)
})
