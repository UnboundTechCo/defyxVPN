const { createHash } = require('node:crypto')

const DAY_MS = 86_400_000
const MAX_BODY_BYTES = 12 * 1024
const PLATFORMS = new Set(['linux', 'windows'])
const SOURCES = new Set(['app', 'dxcore', 'tunnel'])
const TYPES = new Set(['exception', 'go_panic', 'go_fatal', 'tunnel_exit'])
const ID = /^[0-9a-f]{32}$/
const APP_VERSION = /^\d{1,5}\.\d{1,5}\.\d{1,5}(?:\+\d{1,10})?$/
const CORE_VERSION = /^r\d{1,5}\.\d{1,5}\.\d{1,5}$/
const SYMBOL = /^[A-Za-z_$<][A-Za-z0-9_.$<>*()\[\]-]{0,119}$/
const FILE = /^[A-Za-z0-9_-][A-Za-z0-9_.-]{0,100}\.(?:dart|go|cpp|cc|c|h)$/

function isObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value)
}

function matches(value, pattern) {
  return typeof value === 'string' && pattern.exec(value)?.[0] === value
}

function isFrame(value) {
  return (
    isObject(value) &&
    matches(value.symbol, SYMBOL) &&
    matches(value.file, FILE) &&
    Number.isInteger(value.line) &&
    value.line >= 1 &&
    value.line <= 1_000_000
  )
}

function parseReport(body, now) {
  if (!isObject(body)) return null
  const {
    id, platform, source, type, fatal, app_version, core_version, occurred_at, frames
  } = body
  const timestamp = typeof occurred_at === 'string' && occurred_at.length <= 35
    ? Date.parse(occurred_at)
    : NaN

  if (
    !matches(id, ID) ||
    !PLATFORMS.has(platform) ||
    !SOURCES.has(source) ||
    !TYPES.has(type) ||
    typeof fatal !== 'boolean' ||
    !matches(app_version, APP_VERSION) ||
    (core_version !== undefined && !matches(core_version, CORE_VERSION)) ||
    !Number.isFinite(timestamp) ||
    timestamp < now - 7 * DAY_MS ||
    timestamp > now + DAY_MS ||
    !Array.isArray(frames) ||
    frames.length > 32 ||
    !frames.every(isFrame)
  ) return null

  return {
    id,
    platform,
    source,
    type,
    fatal,
    app_version,
    ...(core_version === undefined ? {} : { core_version }),
    occurred_at: new Date(timestamp).toISOString(),
    frames: frames.map(({ symbol, file, line }) => ({ symbol, file, line }))
  }
}

function logEntry(report) {
  const locations = report.frames
    .slice(0, 3)
    .map(({ symbol, file }) => `${symbol}@${file}`)
  const fingerprint = createHash('sha256')
    .update(JSON.stringify([report.source, report.type, locations]))
    .digest('hex')

  return {
    insertId: report.id,
    timestamp: report.occurred_at,
    severity: report.fatal ? 'ERROR' : 'WARNING',
    jsonPayload: { ...report, fingerprint }
  }
}

function createDesktopCrashHandler(writeEntry, { clock = Date.now, reportsPerMinute = 60 } = {}) {
  const pending = new Map()
  const accepted = new Set()
  let minute
  let writes = 0

  return async (request, response) => {
    if (request.method !== 'POST') {
      response.set('Allow', 'POST').status(405).end()
      return
    }
    if (!request.is('application/json') || !Buffer.isBuffer(request.rawBody)) {
      response.status(400).end()
      return
    }
    if (request.rawBody.length > MAX_BODY_BYTES) {
      response.status(413).end()
      return
    }
    const now = clock()
    const report = parseReport(request.body, now)
    if (report === null) {
      response.status(400).end()
      return
    }

    const currentMinute = Math.floor(now / 60_000)
    if (minute !== currentMinute) {
      minute = currentMinute
      writes = 0
      accepted.clear()
    }
    if (accepted.has(report.id)) {
      response.status(204).end()
      return
    }

    let delivery = pending.get(report.id)
    if (delivery === undefined) {
      if (writes >= reportsPerMinute) {
        response.set('Retry-After', '60').status(429).end()
        return
      }
      writes++
      // The promise is stored before logging starts so concurrent retries
      // wait for the same write. Cloud Logging also gets a stable insert ID.
      delivery = Promise.resolve()
        .then(() => writeEntry(logEntry(report)))
        .then(() => accepted.add(report.id))
        .finally(() => pending.delete(report.id))
      pending.set(report.id, delivery)
    }

    try {
      await delivery
      response.status(204).end()
    } catch {
      response.status(503).end()
    }
  }
}

module.exports = { createDesktopCrashHandler }
