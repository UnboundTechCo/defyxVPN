import assert from 'node:assert/strict'
import { test } from 'node:test'
import { promoteApple } from '../apple.mjs'
import { fakeStore } from './fake_store.mjs'

const LIST = 'GET /apps/6746811872/appStoreVersions'
const versions = (state, versionString = '6.5.0') => ({ data: [{ id: 'old', attributes: { versionString, appVersionState: state } }] })
const item = (id) => ({ relationships: { appStoreVersion: { data: id && { id } } } })
const release = { version: '6.10.0', build: 367, notes: { en: ['Faster'] }, phased: false, replaceReview: true }
const noWait = async () => {}

/** Apple with 6.5.0 in review; it lets go of it after `checks` looks. */
const inReview = ({ checks = 2, state = 'IN_REVIEW', submission = 'IN_REVIEW', items = [item('old')], ...overrides } = {}) => {
  let looks = 0
  let open = false
  return fakeStore({
    [LIST]: () => versions(looks++ > checks ? 'DEVELOPER_REJECTED' : state),
    'GET /builds': { data: [{ id: 'b1' }] },
    'GET /appStoreVersions/old/appStoreVersionLocalizations': { data: [] },
    'GET /reviewSubmissions': () => ({ data: open ? [] : [{ id: 's1', attributes: { state: submission } }] }),
    'GET /reviewSubmissions/s1/items': () => {
      open = true
      return { data: items }
    },
    'POST /reviewSubmissions': { data: { id: 's2' } },
    'GET /reviewSubmissions/s2/items': { data: [] },
    ...overrides
  })
}
const cancelled = (store) => store.sent('PATCH', '/reviewSubmissions/s1').map((c) => c.body.data.attributes)
const promote = (store, options = {}) => promoteApple(store.client, 'ios', { ...release, ...options }, noWait)

test('withdraws the version in review, then submits this one in its place', async () => {
  const store = inReview()
  await promote(store)
  assert.deepEqual(cancelled(store), [{ canceled: true }])
  assert.equal(store.sent('PATCH', '/appStoreVersions/old')[0].body.data.attributes.versionString, '6.10.0')
  assert.equal(store.calls.at(-1).path, '/reviewSubmissions/s2')
  assert.deepEqual(store.calls.at(-1).body.data.attributes, { submitted: true })
})

test('cancels nothing unless asked, without a build, or for a newer version', async () => {
  const asked = inReview()
  await assert.rejects(promote(asked, { replaceReview: false }), /6\.5\.0 is IN_REVIEW; finish it first/)
  const noBuild = inReview({ 'GET /builds': { data: [] } })
  await assert.rejects(promote(noBuild), /no processed IOS build/)
  const newer = inReview({ [LIST]: versions('IN_REVIEW', '6.11.0') })
  await assert.rejects(promote(newer), /6\.11\.0, in review, is newer than 6\.10\.0/)
  for (const store of [asked, noBuild, newer]) assert.ok(store.calls.every((c) => c.method === 'GET'))
})

test('leaves an approved version and a review with other items alone', async () => {
  const approved = inReview({ state: 'PENDING_DEVELOPER_RELEASE' })
  await assert.rejects(promote(approved), /no longer in review/)
  const shared = inReview({ items: [item('old'), item(null)] })
  await assert.rejects(promote(shared), /has other items too/)
  for (const store of [approved, shared]) assert.deepEqual(cancelled(store), [])
})

test('goes on with a review that is already being cancelled', async () => {
  const store = inReview({ submission: 'CANCELING' })
  await promote(store)
  assert.deepEqual(cancelled(store), [])
  assert.deepEqual(store.calls.at(-1).body.data.attributes, { submitted: true })
})

test('says so when Apple takes too long, and submits nothing', async () => {
  const store = inReview({ checks: Infinity })
  await assert.rejects(promote(store), /still cancelling the review of 6\.5\.0; send 6\.10\.0 again/)
  assert.equal(store.sent('POST', '/reviewSubmissions').length, 0)
})
