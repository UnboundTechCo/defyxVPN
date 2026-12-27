import assert from 'node:assert/strict'
import { test } from 'node:test'
import { StoreError } from '../http.mjs'
import { groupsOf, run } from '../run.mjs'

const promote = (destinations, act) => run({
  groups: groupsOf(destinations),
  connect: { play: () => 'p' },
  act: { play: act },
  isDone: { play: (_, { state }) => state === 'in_review' },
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

const refusedRead = () => { throw new StoreError('Google Play 403 PERMISSION_DENIED (GET)') }
const runWith = (act) => run({
  groups: groupsOf('play_phone_beta'), connect: { play: () => 'p' }, act: { play: act }, status: { play: refusedRead }
})

test('an accepted change does not fail because its state cannot be read', async () => {
  const [result] = await runWith(() => {})
  assert.equal(result.state, 'unknown')
  assert.equal(result.error, undefined)
  assert.match(result.detail, /^accepted, .*403 PERMISSION_DENIED/)
})

test('a refused change or a failed status check is still an error', async () => {
  const [refused] = await runWith(() => { throw new StoreError('Google Play: busy') })
  assert.deepEqual(refused, { destination: 'play_phone_beta', state: 'unknown', error: 'Google Play: busy' })
  const [check] = await runWith(null)
  assert.deepEqual(check, { destination: 'play_phone_beta', state: 'unknown', error: 'Google Play 403 PERMISSION_DENIED (GET)' })
})

test('a status check does not fail over a refusal that passes, a promotion does', async () => {
  const passing = () => { throw Object.assign(new StoreError('Google Play: try again later'), { passes: true }) }
  const runPassing = (act) => run({
    groups: groupsOf('play_phone'), connect: { play: () => 'p' }, act: { play: act }, status: { play: passing }
  })
  assert.deepEqual(await runPassing(null), [{ destination: 'play_phone', state: 'unknown', detail: 'Google Play: try again later' }])
  assert.deepEqual(await runPassing(passing), [{ destination: 'play_phone', state: 'unknown', error: 'Google Play: try again later' }])
})

/** The first look at the store is refused, the next one answers `state`. */
const afterRefusedLook = async (state) => {
  let looks = 0
  const [result] = await run({
    groups: groupsOf('play_phone_beta'),
    connect: { play: () => 'p' },
    act: { play: () => assert.fail('nothing may be sent blindly') },
    isDone: { play: (_, status) => status.state === 'live' },
    status: { play: () => (looks++ === 0 ? refusedRead() : { state }) }
  })
  return result
}

test('a refused first look is no failure when the build turns out to be live', async () => {
  assert.deepEqual(await afterRefusedLook('live'), { destination: 'play_phone_beta', state: 'live' })
})

test('a refused first look is a failure when the build still has to be sent', async () => {
  assert.deepEqual(await afterRefusedLook('idle'), {
    destination: 'play_phone_beta', state: 'idle', error: 'Google Play 403 PERMISSION_DENIED (GET)'
  })
})
