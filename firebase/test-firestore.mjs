import assert from 'node:assert/strict';
import {randomBytes} from 'node:crypto';
import {before, test} from 'node:test';

const project = 'demo-defyx-crashes';
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST;
assert.match(authHost, /^127\.0\.0\.1:\d+$/);
assert.match(firestoreHost, /^127\.0\.0\.1:\d+$/);
const documents = `http://${firestoreHost}/v1/projects/${project}/databases/(default)/documents`;
const collection = `${documents}/desktopCrashReports`;
const frame = 'Core.<anonymous> main.go:1000000';

let anonymousToken;
let passwordToken;

async function signUp(credentials = {}) {
  const response = await fetch(
    `http://${authHost}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake`,
    {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({returnSecureToken: true, ...credentials}),
    },
  );
  assert.equal(response.status, 200);
  return (await response.json()).idToken;
}

before(async () => {
  [anonymousToken, passwordToken] = await Promise.all([
    signUp(),
    signUp({email: 'tester@example.test', password: 'emulator-only'}),
  ]);
});

const newId = () => randomBytes(16).toString('hex');

function report(id, overrides = {}) {
  return {fields: {
    id: {stringValue: id},
    platform: {stringValue: 'windows'},
    source: {stringValue: 'dxcore'},
    type: {stringValue: 'go_fatal'},
    fatal: {booleanValue: true},
    app_version: {stringValue: '5.17.2+345'},
    core_version: {stringValue: 'r1.2.3'},
    occurred_at: {timestampValue: new Date().toISOString()},
    frames: {stringValue: frame},
    ...overrides,
  }};
}

function request(url, method, token, body) {
  return fetch(url, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? {Authorization: `Bearer ${token}`} : {}),
    },
    body: body && JSON.stringify(body),
  });
}

function create(id, body = report(id), token = anonymousToken, path = collection) {
  return request(`${path}?documentId=${id}`, 'POST', token, body);
}

async function checkStatus(response, expected) {
  const result = await response;
  const body = await result.json();
  assert.equal(result.status, expected, JSON.stringify(body));
  return body;
}

test('creates only once for a stable report ID', async () => {
  const id = newId();
  const stored = await checkStatus(create(id), 200);
  assert.equal(stored.fields.frames.stringValue, frame);
  const duplicate = await checkStatus(create(id), 409);
  assert.equal(duplicate.error.status, 'ALREADY_EXISTS');
});

test('accepts a Linux report with empty frames and no core version', async () => {
  const id = newId();
  const body = report(id, {
    platform: {stringValue: 'linux'},
    frames: {stringValue: ''},
  });
  delete body.fields.core_version;
  await checkStatus(create(id, body), 200);
});

test('permits anonymous Firebase sessions to create only crash documents', async () => {
  const id = newId();
  const body = report(id);
  await checkStatus(create(id, body, null), 403);
  await checkStatus(create(id, body, passwordToken), 403);
  await checkStatus(create(id, body, anonymousToken, `${documents}/unrelated`), 403);
  await checkStatus(create(id, body), 200);
  await checkStatus(request(`${collection}/${id}`, 'GET', anonymousToken), 403);
  await checkStatus(request(collection, 'GET', anonymousToken), 403);
  await checkStatus(request(`${collection}/${id}`, 'PATCH', anonymousToken, body), 403);
  await checkStatus(request(`${collection}/${id}`, 'DELETE', anonymousToken), 403);
});

test('enforces schema and timestamps', async () => {
  const id = newId();
  const missing = report(id);
  delete missing.fields.frames;
  const now = Date.now();
  const invalid = [
    missing,
    report(id, {id: {stringValue: newId()}}),
    report(id, {unexpected: {stringValue: 'private value'}}),
    report(id, {platform: {stringValue: 'android'}}),
    report(id, {fatal: {stringValue: 'true'}}),
    report(id, {app_version: {stringValue: 'build-123'}}),
    report(id, {core_version: {nullValue: null}}),
    report(id, {occurred_at: {timestampValue: new Date(now - 8 * 86400000).toISOString()}}),
    report(id, {occurred_at: {timestampValue: new Date(now + 2 * 86400000).toISOString()}}),
  ];
  for (const body of invalid) {
    await checkStatus(create(id, body), 403);
  }
  await checkStatus(create('invalid-id'), 403);
});

test('permits up to 32 sanitized source locations', async () => {
  const id = newId();
  for (const invalid of [
    Array(33).fill(frame).join('\n'),
    'Core /home/tester/main.go:1',
    'Core https://example.test/main.go:1',
    'Core main.go:0',
    'Core main.go:1000001',
    'Core main.go:1\n',
    'a'.repeat(8193),
  ]) {
    await checkStatus(create(id, report(id, {frames: {stringValue: invalid}})), 403);
  }
  await checkStatus(create(id, report(id, {
    frames: {stringValue: Array(32).fill(frame).join('\n')},
  })), 200);
});
