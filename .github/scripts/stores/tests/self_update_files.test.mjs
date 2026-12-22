import assert from 'node:assert/strict'
import { test } from 'node:test'
import { promoteGitHub } from '../github.mjs'
import { missingSelfUpdateFiles, SELF_UPDATE_FILES } from '../self_update_files.mjs'
import { fakeStore, readyAssets } from './fake_store.mjs'

const without = (name) => readyAssets().filter((asset) => asset.name !== name)
const changed = (name, change) =>
  readyAssets().map((asset) => (asset.name === name ? { ...asset, ...change } : asset))

test('a release with every file uploaded and hashed lacks nothing', () => {
  assert.deepEqual(missingSelfUpdateFiles(readyAssets()), [])
})

test('a missing, unfinished, empty or unhashed file is named', () => {
  const name = 'DefyxVPN-Linux.AppImage'
  for (const assets of [
    without(name),
    changed(name, { state: 'open' }),
    changed(name, { size: 0 }),
    changed(name, { digest: null }),
    changed(name, { digest: 'sha1:abc' })
  ]) {
    assert.deepEqual(missingSelfUpdateFiles(assets), [name])
  }
  assert.deepEqual(missingSelfUpdateFiles([]), SELF_UPDATE_FILES)
})

test('files apps never self-update from are not needed', () => {
  const assets = [...readyAssets(), { name: 'DefyxVPN-Linux.deb' }]
  assert.deepEqual(missingSelfUpdateFiles(assets), [])
})

test('GitHub is not made latest while a self-update file is missing', async () => {
  const store = fakeStore({
    'GET /releases/tags/v6.6.2': { id: 5, draft: false, assets: without('DefyxVPN-Windows-Installer-x64.exe') }
  })
  await assert.rejects(promoteGitHub(store.client, 'v6.6.2'), /lacks DefyxVPN-Windows-Installer-x64\.exe/)
  assert.deepEqual(store.sent('PATCH', '/releases'), [])
})
