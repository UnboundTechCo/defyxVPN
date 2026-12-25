import assert from 'node:assert/strict'
import { generateKeyPairSync, verify } from 'node:crypto'
import { test } from 'node:test'
import { promoteGitHub, readRelease, submitMicrosoft } from '../github.mjs'
import { jsonClient, StoreError } from '../http.mjs'
import { signJwt } from '../jwt.mjs'
import { microsoftStatus } from '../microsoft.mjs'
import { notesFor, parseNotes } from '../notes.mjs'
import { groupsOf, run } from '../run.mjs'
import { fakeStore, readyAssets } from './fake_store.mjs'

const pubspec = (version) => ({ content: Buffer.from(`name: defyx\nversion: ${version}\n`).toString('base64') })

test('reads version and build at a release or pre-release tag', async () => {
  const store = fakeStore({ 'GET /commits/v6.6.2': { sha: 'abc' }, 'GET /contents/pubspec.yaml': pubspec('6.6.2+367') })
  assert.deepEqual(await readRelease(store.client, 'v6.6.2'), { version: '6.6.2', build: 367, sha: 'abc' })
  await assert.rejects(readRelease(store.client, 'v6.6.2-beta'), /not a release or pre-release tag/)
  const pre = fakeStore({ 'GET /commits/v6.8.0-pre.1': { sha: 'def' }, 'GET /contents/pubspec.yaml': pubspec('6.8.0+377') })
  assert.deepEqual(await readRelease(pre.client, 'v6.8.0-pre.1'), { version: '6.8.0', build: 377, sha: 'def' })
})

test('makes the pre-release the latest release', async () => {
  const store = fakeStore({ 'GET /releases/tags/v6.6.2': { id: 5, draft: false, assets: readyAssets() } })
  await promoteGitHub(store.client, 'v6.6.2')
  assert.deepEqual(store.sent('PATCH', '/releases/5')[0].body, { prerelease: false, make_latest: 'true' })
})

test('sends Microsoft the package of the run that built the release', async () => {
  const store = fakeStore({
    'GET /actions/workflows/build.yml/runs': { workflow_runs: [{ id: 1 }, { id: 2 }] },
    'GET /actions/runs/1/artifacts': { artifacts: [{ expired: true }] },
    'GET /actions/runs/2/artifacts': { artifacts: [{ expired: false }] }
  })
  await submitMicrosoft(store.client, { sha: 'abc', tag: 'v6.6.2' })
  assert.deepEqual(store.sent('POST', '/actions')[0].body, {
    ref: 'release', inputs: { publish: 'true', 'from-run': '2', only: 'microsoft-store' }
  })
})

test('Microsoft status is read from the submission with this version', async () => {
  const status = (pending) => microsoftStatus(fakeStore({
    'GET ': { pendingApplicationSubmission: pending && { id: 'p' }, lastPublishedApplicationSubmission: { id: 'l' } },
    'GET /submissions/p': pending,
    'GET /submissions/l': { status: 'Published', applicationPackages: [{ version: '6.2.1.0' }] }
  }).client, { version: '6.6.2' })
  const applicationPackages = [{ version: '6.6.2.0', fileStatus: 'Uploaded' }]
  assert.deepEqual(await status(undefined), { state: 'idle' })
  assert.deepEqual(await status({ status: 'Certification', applicationPackages }), { state: 'in_review' })
  assert.match((await status({ status: 'Release', targetPublishMode: 'Manual', applicationPackages })).detail, /Publish now/)
})

test('notes fall back to English and must have it', () => {
  const notes = parseNotes('{"en":["A","B"],"fa":["الف"]}')
  assert.equal(notesFor(notes, 'fa-IR'), '• الف')
  assert.equal(notesFor(notes, 'de-DE'), '• A\n• B')
  assert.throws(() => parseNotes('{"fa":["الف"]}'), /English/)
})

test('tokens are signed for both stores', () => {
  const pem = { type: 'pkcs8', format: 'pem' }
  for (const [alg, pair] of [['ES256', generateKeyPairSync('ec', { namedCurve: 'P-256' })], ['RS256', generateKeyPairSync('rsa', { modulusLength: 2048 })]]) {
    const [header, claims, signature] = signJwt(alg, {}, { iss: 'x' }, pair.privateKey.export(pem)).split('.')
    const key = alg === 'ES256' ? { key: pair.publicKey, dsaEncoding: 'ieee-p1363' } : pair.publicKey
    assert.ok(verify('sha256', Buffer.from(`${header}.${claims}`), key, Buffer.from(signature, 'base64url')))
  }
})

test('store errors never repeat what the store says', async () => {
  const body = { error: { status: 'PERMISSION_DENIED', message: 'robot@example.com may not' } }
  const client = jsonClient('Google Play', 'https://x', {}, {
    fetcher: async () => new Response(JSON.stringify(body), { status: 403 })
  })
  await assert.rejects(client('GET', '/a'), (error) => error.message === 'Google Play 403 PERMISSION_DENIED (GET)')
})

test('both Play apps are one group', () => {
  assert.deepEqual(groupsOf('play_phone, ios,play_tv'), [
    { store: 'play', destinations: ['play_phone', 'play_tv'] }, { store: 'apple', destinations: ['ios'] }
  ])
  assert.throws(() => groupsOf('windows'), /Unknown destination/)
})

test('one failing store leaves the others alone and says little', async () => {
  const done = []
  const results = await run({
    groups: groupsOf('ios,github,microsoft'),
    connect: { apple: () => 'a', github: () => 'g', microsoft: () => { throw new Error('secret detail') } },
    act: { apple: () => { throw new StoreError('App Store: busy') }, github: () => done.push('github') },
    status: { apple: () => ({ state: 'idle' }), github: () => ({ state: 'live' }) }
  })
  assert.deepEqual(done, ['github'])
  assert.deepEqual(results, [
    { destination: 'ios', state: 'idle', error: 'App Store: busy' },
    { destination: 'github', state: 'live' },
    { destination: 'microsoft', state: 'unknown', error: 'Error while talking to the store' }
  ])
})
