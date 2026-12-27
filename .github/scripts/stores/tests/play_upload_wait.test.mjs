import assert from 'node:assert/strict'
import { test } from 'node:test'
import { StoreError } from '../http.mjs'
import { UPLOAD_WAIT_MS, waitingOutUploads } from '../play_upload_wait.mjs'

/** A client that is refused with `status` until `settledAt`, on a clock that only waiting moves. */
const settling = ({ settledAt = Infinity, waitMs = UPLOAD_WAIT_MS, status = 403 }) => {
  const seen = { requests: 0, time: 0 }
  const play = async (_, path) => {
    seen.requests++
    if (path.includes(':commit')) return {}
    if (seen.time >= settledAt) return { ok: true }
    throw Object.assign(new StoreError(`Google Play ${status}`), { status })
  }
  const clock = { wait: async (ms) => { seen.time += ms }, now: () => seen.time }
  return { seen, client: waitingOutUploads(play, waitMs, clock) }
}

test('a read waits until Google Play has settled after an upload', async () => {
  const { client, seen } = settling({ settledAt: 6 * 60_000 })
  assert.deepEqual(await client('GET', '/a'), { ok: true })
  assert.equal(seen.time, 6 * 60_000)
})

test('all reads of a run share one wait, then say what to do', async () => {
  const { client, seen } = settling({})
  for (let read = 0; read < 3; read++) {
    await assert.rejects(client('GET', '/a'), (error) =>
      error instanceof StoreError && error.status === 403 && /after an upload or promotion \(403 PERMISSION_DENIED\); try again in 30 minutes/.test(error.message))
  }
  assert.equal(seen.time, UPLOAD_WAIT_MS)
})

test('once a change is committed, a refused read no longer waits', async () => {
  const { client, seen } = settling({})
  await client('POST', '/edits/e1:commit?changesInReviewBehavior=ERROR_IF_IN_REVIEW')
  await assert.rejects(client('GET', '/a'), { status: 403 })
  assert.equal(seen.time, 0)
})

test('without a wait a refused read fails at once, with the same advice', async () => {
  const { client, seen } = settling({ waitMs: 0 })
  await assert.rejects(client('GET', '/a'), /try again in 30 minutes/)
  assert.deepEqual(seen, { requests: 1, time: 0 })
})

test('a refused change and any other error are passed on untouched', async () => {
  for (const [method, status] of [['POST', 403], ['PUT', 403], ['DELETE', 403], ['GET', 404]]) {
    const { client, seen } = settling({ status })
    await assert.rejects(client(method, '/a'), { message: `Google Play ${status}` })
    assert.equal(seen.requests, 1, `${method} ${status}`)
  }
})
