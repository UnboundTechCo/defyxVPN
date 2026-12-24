import assert from 'node:assert/strict'
import { test } from 'node:test'
import { requireReleaseBranch } from '../github.mjs'
import { fakeStore } from './fake_store.mjs'

const check = (status) =>
  requireReleaseBranch(fakeStore({ 'GET /compare/release...abc': { status } }).client, { sha: 'abc', tag: 'v6.6.2' })

test('promotes what is on the release branch', async () => {
  await check('identical')
  await check('behind')
})

test('refuses a commit of another branch, such as a pre-release', async () => {
  await assert.rejects(check('diverged'), /never promoted/)
  await assert.rejects(check('ahead'), /never promoted/)
})
