import assert from 'node:assert/strict'
import { test } from 'node:test'
import { jsonClient } from '../http.mjs'

/** A client whose store answers with `statuses` in turn, the last one for good. */
const clientFor = (...statuses) => clientWith({}, ...statuses)
const clientWith = (options, ...statuses) => {
  const seen = { requests: 0, waits: [] }
  const fetcher = async () => {
    const status = statuses[Math.min(seen.requests++, statuses.length - 1)]
    const body = status === 200 ? { ok: true } : { error: { status: 'FAILED', details: [{}, { reason: 'WHY' }] } }
    return new Response(JSON.stringify(body), { status })
  }
  return { seen, client: jsonClient('Store', 'https://x', {}, { fetcher, wait: async (ms) => seen.waits.push(ms), ...options }) }
}

test('a read survives temporary errors', async () => {
  const { client, seen } = clientFor(503, 429, 200)
  assert.deepEqual(await client('GET', '/a'), { ok: true })
  assert.deepEqual(seen.waits, [2_000, 5_000])
})

test('a read gives up in the end', async () => {
  const { client, seen } = clientFor(503)
  await assert.rejects(client('GET', '/a'), /Store 503 FAILED \(GET\)/)
  assert.equal(seen.requests, 4)
})

test('a change is never repeated, nor a read that was refused', async () => {
  for (const [method, status] of [['POST', 503], ['PUT', 503], ['PATCH', 503], ['DELETE', 503], ['GET', 403], ['GET', 404]]) {
    const { client, seen } = clientFor(status)
    await assert.rejects(client(method, '/a'), { status, code: 'FAILED', reason: 'WHY' })
    assert.equal(seen.requests, 1, `${method} ${status}`)
  }
})

test('a store can have its refused reads repeated, never its changes', async () => {
  const flaky = clientWith({ alsoTemporary: [403] }, 403, 200)
  assert.deepEqual(await flaky.client('GET', '/a'), { ok: true })
  const refused = clientWith({ alsoTemporary: [403] }, 403)
  await assert.rejects(refused.client('GET', '/a'), { status: 403 })
  assert.equal(refused.seen.requests, 4)
  const change = clientWith({ alsoTemporary: [403] }, 403)
  await assert.rejects(change.client('POST', '/a'), { status: 403 })
  assert.equal(change.seen.requests, 1)
})
