import assert from 'node:assert/strict'
import { test } from 'node:test'
import { requirePromotable } from '../promotion_rules.mjs'
import { fakeStore } from './fake_store.mjs'

const check = (tag, destinations, statuses) => {
  const routes = Object.entries(statuses).map(([branch, status]) => [`GET /compare/${branch}...abc`, { status }])
  return requirePromotable(fakeStore(Object.fromEntries(routes)).client, { sha: 'abc', tag }, destinations)
}

test('a release goes to beta testers and to production', async () => {
  await check('v6.6.2', ['play_phone_beta', 'testflight_ios'], { release: 'behind' })
  await check('v6.6.2', ['play_phone', 'ios', 'github'], { release: 'identical' })
})

test('a pre-release goes to beta testers only', async () => {
  const branches = { 'pre-release': 'behind' }
  await check('v6.8.0-pre.1', ['play_phone_beta', 'play_tv_beta', 'testflight_ios', 'testflight_macos', 'github_beta'], branches)
  for (const name of ['play_phone', 'play_tv', 'ios', 'macos', 'microsoft', 'github']) {
    await assert.rejects(check('v6.8.0-pre.1', ['play_phone_beta', name], branches), /never goes to/)
  }
})

test('each comes from its own branch', async () => {
  await assert.rejects(check('v6.6.2', ['ios'], { release: 'diverged', 'pre-release': 'behind' }), /not on the release branch/)
  await assert.rejects(check('v6.8.0-pre.1', ['github_beta'], { release: 'behind', 'pre-release': 'ahead' }), /not on the pre-release branch/)
})

test('a release has no draft to publish as a pre-release', async () => {
  await assert.rejects(check('v6.6.2', ['github_beta'], { release: 'behind' }), /only pre-releases/)
})
