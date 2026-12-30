import assert from 'node:assert/strict'
import { test } from 'node:test'
import { reviewVerdict } from '../review_guard.mjs'

test('lets an upload through when nothing is in review', () => {
  assert.equal(reviewVerdict([], false), null)
  assert.equal(reviewVerdict([], true), null)
})

test('stops a release while a review is in progress', () => {
  const verdict = reviewVerdict(['tv:production'], false)
  assert.equal(verdict.stop, true)
  assert.match(verdict.message, /reviewing tv:production\. Uploading now would restart that review/)
})

test('uploads anyway when it may, with a warning', () => {
  const verdict = reviewVerdict(['production', 'tv:production'], true)
  assert.equal(verdict.stop, false)
  assert.match(verdict.message, /reviewing production, tv:production\. Uploading to the testers anyway: that review starts over/)
})
