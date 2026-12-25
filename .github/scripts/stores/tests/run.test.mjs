import assert from 'node:assert/strict'
import { test } from 'node:test'
import { StoreError } from '../http.mjs'
import { groupsOf, run } from '../run.mjs'

const promote = (destinations, act) => run({
  groups: groupsOf(destinations),
  connect: { play: () => 'p' },
  act: { play: act },
  isDone: { play: (_, destination) => destination === 'play_tv' },
  status: { play: (_, destination) => ({ state: destination === 'play_tv' ? 'in_review' : 'idle' }) }
})

test('a destination that is done is left alone and still reported', async () => {
  const results = await promote('play_tv', () => assert.fail('nothing to do'))
  assert.deepEqual(results, [{ destination: 'play_tv', state: 'in_review' }])
})

test('only the destinations acted on carry the error', async () => {
  const acted = []
  const results = await promote('play_phone,play_tv', (_, destinations) => {
    acted.push(...destinations)
    throw new StoreError('Google Play: busy')
  })
  assert.deepEqual(acted, ['play_phone'])
  assert.deepEqual(results, [
    { destination: 'play_phone', state: 'idle', error: 'Google Play: busy' },
    { destination: 'play_tv', state: 'in_review' }
  ])
})
