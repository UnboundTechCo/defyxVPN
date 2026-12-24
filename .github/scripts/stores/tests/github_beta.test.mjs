import assert from 'node:assert/strict'
import { test } from 'node:test'
import { preReleaseStatus, publishPreRelease } from '../github_beta.mjs'
import { groupsOf } from '../run.mjs'
import { fakeStore, readyAssets } from './fake_store.mjs'

const TAG = 'v6.8.0-pre.1'
const store = (...releases) => fakeStore({ 'GET /releases': releases })
const release = (values) => ({ id: 5, tag_name: TAG, draft: true, prerelease: true, assets: readyAssets(), ...values })

test('publishes the draft as a pre-release that is never the latest', async () => {
  const github = store(release({ id: 4, tag_name: 'v6.7.2-pre.2' }), release())
  await publishPreRelease(github.client, TAG)
  assert.deepEqual(github.sent('PATCH', '/releases').map((c) => [c.path, c.body]), [
    ['/releases/5', { draft: false, prerelease: true, make_latest: 'false' }]
  ])
})

test('publishes nothing without a draft or with files missing', async () => {
  await assert.rejects(publishPreRelease(store().client, TAG), /has no draft/)
  const partial = store(release({ assets: readyAssets().slice(1) }))
  await assert.rejects(publishPreRelease(partial.client, TAG), /lacks/)
  assert.equal(partial.sent('PATCH', '/releases').length, 0)
})

test('a draft is not live yet', async () => {
  assert.deepEqual(await preReleaseStatus(store(release()).client, TAG), { state: 'idle' })
  assert.deepEqual(await preReleaseStatus(store(release({ draft: false })).client, TAG), { state: 'live' })
  assert.deepEqual(await preReleaseStatus(store().client, TAG), { state: 'idle' })
})

test('GitHub comes after the stores', () => {
  const stores = groupsOf('github_beta,play_phone_beta,testflight_ios,play_tv_beta').map((group) => group.store)
  assert.deepEqual(stores, ['play', 'testflight', 'github_beta'])
})
