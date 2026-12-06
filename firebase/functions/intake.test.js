const assert = require('node:assert/strict')
const { test } = require('node:test')
const { createDesktopCrashHandler } = require('./intake')

const now = Date.parse('2026-12-06T19:00:00Z')
const report = {
  id: '9348da8fc55d4445bc55bb28cff44e18',
  platform: 'linux',
  source: 'dxcore',
  type: 'go_fatal',
  fatal: true,
  app_version: '5.17.3+346',
  core_version: 'r6.5.0',
  occurred_at: '2026-12-06T18:00:00Z',
  frames: [{ symbol: 'common.(*AppState).Stop', file: 'core.go', line: 42 }]
}

function request(body, fields = {}) {
  return {
    method: 'POST',
    is: type => type === 'application/json',
    rawBody: Buffer.from(JSON.stringify(body)),
    body,
    ...fields
  }
}

function response() {
  return {
    code: null,
    headers: {},
    set(name, value) {
      this.headers[name] = value
      return this
    },
    status(code) {
      this.code = code
      return this
    },
    end() {}
  }
}

test('writes allowlisted data and acknowledges acceptance', async () => {
  const entries = []
  const handler = createDesktopCrashHandler(entry => entries.push(entry), { clock: () => now })
  const reply = response()
  await handler(request({
    ...report,
    token: 'ignored',
    frames: [{ ...report.frames[0], arguments: 'ignored' }]
  }), reply)

  assert.equal(reply.code, 204)
  assert.equal(entries.length, 1)
  assert.equal(entries[0].insertId, report.id)
  assert.equal(entries[0].severity, 'ERROR')
  const { fingerprint, ...received } = entries[0].jsonPayload
  assert.match(fingerprint, /^[0-9a-f]{64}$/)
  assert.deepEqual(received, { ...report, occurred_at: '2026-12-06T18:00:00.000Z' })
})

test('accepts a Windows nonfatal report without a Go version', async () => {
  const entries = []
  const handler = createDesktopCrashHandler(entry => entries.push(entry), { clock: () => now })
  const { core_version, ...withoutVersion } = report
  const reply = response()
  await handler(request({
    ...withoutVersion, platform: 'windows', source: 'app', type: 'exception', fatal: false
  }), reply)

  assert.equal(reply.code, 204)
  assert.equal(entries[0].severity, 'WARNING')
  assert.equal(entries[0].jsonPayload.platform, 'windows')
})

test('rejects invalid requests and frames before writing', async () => {
  const handler = createDesktopCrashHandler(() => {
    assert.fail('Unexpected log write')
  }, { clock: () => now })
  const cases = [
    [request(report, { method: 'GET' }), 405],
    [request(report, { is: () => false }), 400],
    [request({ ...report, platform: 'android' }), 400],
    [request({ ...report, id: `${report.id}\n` }), 400],
    [request({ ...report, occurred_at: '2026-11-20T18:00:00Z' }), 400],
    [request({ ...report, frames: Array(33).fill(report.frames[0]) }), 400],
    [request({ ...report, frames: [{ ...report.frames[0], file: '/home/alice/private.go' }] }), 400],
    [request({ ...report, frames: [{ ...report.frames[0], file: 'https://192.0.2.1/a.go' }] }), 400],
    [request({ ...report, padding: 'x'.repeat(12 * 1024) }), 413],
  ]
  for (const [incoming, expected] of cases) {
    const reply = response()
    await handler(incoming, reply)
    assert.equal(reply.code, expected)
  }
})

test('concurrent retries share one write and wait for acceptance', async () => {
  let writes = 0
  let acknowledge
  const logWrite = new Promise(resolve => { acknowledge = resolve })
  const handler = createDesktopCrashHandler(() => {
    writes++
    return logWrite
  }, { clock: () => now })
  const first = response()
  const second = response()
  const attempts = [handler(request(report), first), handler(request(report), second)]
  await Promise.resolve()
  assert.equal(writes, 1)
  assert.equal(first.code, null)
  assert.equal(second.code, null)
  acknowledge()
  await Promise.all(attempts)
  assert.equal(first.code, 204)
  assert.equal(second.code, 204)

  await handler(request(report), response())
  assert.equal(writes, 1)
})

test('a failed log write returns 503 and can be retried', async () => {
  let writes = 0
  const handler = createDesktopCrashHandler(() => {
    if (++writes === 1) throw Error('Unavailable')
  }, { clock: () => now })
  const first = response()
  const second = response()
  await handler(request(report), first)
  await handler(request(report), second)
  assert.equal(first.code, 503)
  assert.equal(second.code, 204)
  assert.equal(writes, 2)
})

test('rate limit rejects additional writes until the next minute', async () => {
  let time = now
  const handler = createDesktopCrashHandler(() => {}, {
    clock: () => time, reportsPerMinute: 1
  })
  const secondReport = { ...report, id: 'b'.repeat(32) }
  const limited = response()
  await handler(request(report), response())
  await handler(request(secondReport), limited)
  assert.equal(limited.code, 429)
  assert.equal(limited.headers['Retry-After'], '60')

  time += 60_000
  const retry = response()
  await handler(request(secondReport), retry)
  assert.equal(retry.code, 204)
})
