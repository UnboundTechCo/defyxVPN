import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import { promoteGitHub } from '../github.mjs'
import { publishPreRelease } from '../github_beta.mjs'
import { changesSection, withChanges } from '../release_body.mjs'
import { fakeStore, readyAssets } from './fake_store.mjs'

const template = readFileSync(new URL('../../../release_message.md', import.meta.url), 'utf8')
const notes = { en: ['Connects faster', 'Fixed a crash'], fa: ['سریع‌تر وصل می‌شی'], ru: ['Быстрее'] }

test('lists the English changes, then the Persian ones right to left', () => {
  assert.equal(
    changesSection(notes),
    '- Connects faster\n- Fixed a crash\n\n<div dir="rtl">\n\n- سریع‌تر وصل می‌شی\n\n</div>'
  )
  assert.equal(changesSection({ en: ['Only English'] }), '- Only English')
})

test("puts the notes in place of the template's placeholder, and nothing else", () => {
  const body = withChanges(template, notes)
  assert.ok(!body.includes('Fixed some minor bugs'))
  assert.ok(body.includes(`### What's Changed:\n\n${changesSection(notes)}\n\n<hr />`))
  const [before] = template.split("### What's Changed:")
  assert.ok(body.startsWith(before))
  assert.ok(body.endsWith(template.split('<hr />').at(-1)))
})

test('a second promotion replaces the notes instead of adding to them', () => {
  const once = withChanges(template, notes)
  const twice = withChanges(once, { en: ['Newer'] })
  assert.equal(twice, withChanges(template, { en: ['Newer'] }))
})

test('a body without the section gets it at the end', () => {
  assert.equal(withChanges('Downloads below.', { en: ['A'] }), "Downloads below.\n\n### What's Changed:\n\n- A\n")
  assert.equal(withChanges(null, { en: ['A'] }), "### What's Changed:\n\n- A\n")
})

test('promoting GitHub writes the notes into the release', async () => {
  const store = fakeStore({ 'GET /releases/tags/v6.6.2': { id: 5, draft: false, assets: readyAssets(), body: template } })
  await promoteGitHub(store.client, 'v6.6.2', notes)
  const { body } = store.sent('PATCH', '/releases/5')[0]
  assert.equal(body.make_latest, 'true')
  assert.equal(body.body, withChanges(template, notes))
})

test('publishing a pre-release writes the notes into it', async () => {
  const draft = { id: 7, tag_name: 'v6.8.0-pre.1', draft: true, assets: readyAssets(), body: template }
  const store = fakeStore({ 'GET /releases': [draft] })
  await publishPreRelease(store.client, 'v6.8.0-pre.1', notes)
  assert.equal(store.sent('PATCH', '/releases/7')[0].body.body, withChanges(template, notes))
})
