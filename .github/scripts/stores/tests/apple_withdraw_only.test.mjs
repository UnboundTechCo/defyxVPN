import assert from 'node:assert/strict'
import { test } from 'node:test'
import { withdrawApple } from '../apple.mjs'
import { fakeStore } from './fake_store.mjs'

const LIST = 'GET /apps/6746811872/appStoreVersions'
const version = (id, versionString, appVersionState) => ({ id, attributes: { versionString, appVersionState } })
const withdraw = (store, destination = 'ios') => withdrawApple(store.client, destination, { version: '6.9.2' }, async () => {})

/** Apple with 6.9.2 in `state`, let go of after `checks` looks. */
const apple = ({ state = 'WAITING_FOR_REVIEW', checks = 2, submission = 'WAITING_FOR_REVIEW' } = {}) => {
  let looks = 0
  return fakeStore({
    [LIST]: () => ({ data: [version('v1', '6.9.2', looks++ > checks ? 'DEVELOPER_REJECTED' : state), version('v0', '6.9.0', 'READY_FOR_DISTRIBUTION')] }),
    'GET /reviewSubmissions': { data: [{ id: 's1', attributes: { state: submission } }] },
    'GET /reviewSubmissions/s1/items': { data: [{ relationships: { appStoreVersion: { data: { id: 'v1' } } } }] }
  })
}
const changes = (store) => store.calls.filter((call) => call.method !== 'GET')

test('cancels the review and sends nothing in its place', async () => {
  const store = apple()
  await withdraw(store, 'macos')
  assert.deepEqual(changes(store), [
    { method: 'PATCH', path: '/reviewSubmissions/s1', body: { data: { type: 'reviewSubmissions', id: 's1', attributes: { canceled: true } } } }
  ])
  assert.ok(store.calls[0].path.includes('MAC_OS'))
})

test('has nothing to do for a version that is already withdrawn', async () => {
  const store = apple({ state: 'DEVELOPER_REJECTED' })
  await withdraw(store)
  assert.deepEqual(changes(store), [])
})

test('touches no version that is not in review, nor another one that is', async () => {
  const live = apple({ state: 'READY_FOR_DISTRIBUTION' })
  await assert.rejects(withdraw(live), /6\.9\.2 is not in review \(READY_FOR_DISTRIBUTION\)/)
  const other = fakeStore({ [LIST]: { data: [version('v3', '6.10.0', 'IN_REVIEW')] } })
  await assert.rejects(withdraw(other), /6\.9\.2 is not in review$/)
  for (const store of [live, other]) assert.deepEqual(changes(store), [])
})

test('says so when Apple takes too long, and does not cancel twice', async () => {
  const slow = apple({ checks: Infinity, submission: 'CANCELING' })
  await assert.rejects(withdraw(slow), /still cancelling the review of 6\.9\.2/)
  assert.deepEqual(changes(slow), [])
})
