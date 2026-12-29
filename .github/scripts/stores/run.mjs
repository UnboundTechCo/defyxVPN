import { StoreError } from './http.mjs'

const STORE_OF = {
  play_phone: 'play', play_tv: 'play', ios: 'apple', macos: 'apple', microsoft: 'microsoft', github: 'github',
  play_phone_beta: 'play', play_tv_beta: 'play', testflight_ios: 'testflight', testflight_macos: 'testflight',
  github_beta: 'github_beta'
}

/** Destinations handled in one go: Play's apps and tracks share a submission. */
export const groupsOf = (list) => {
  const destinations = [...new Set((list ?? '').split(',').map((name) => name.trim()).filter(Boolean))]
  if (destinations.length === 0) throw new Error('No destination given')
  const groups = []
  for (const destination of destinations) {
    if (!Object.hasOwn(STORE_OF, destination)) throw new Error(`Unknown destination ${destination}`)
    const store = STORE_OF[destination]
    const play = store === 'play' && groups.find((group) => group.store === 'play')
    if (play) play.destinations.push(destination)
    else groups.push({ store, destinations: [destination] })
  }
  // The pre-release appears on GitHub after it was sent to the stores.
  return groups.sort((a, b) => (a.store === 'github_beta') - (b.store === 'github_beta'))
}

/** What may be said in public: our own messages, else only the kind of error. */
const describe = (error) => (error instanceof StoreError ? error.message : `${error.name} while talking to the store`)

const pendingOf = async (client, destinations, status, isDone) => {
  const pending = []
  for (const destination of destinations) {
    if (!isDone(destination, await status(client, destination))) pending.push(destination)
  }
  return pending
}

/**
 * Acts on each group, then reads every destination's state. One store's failure
 * leaves the others alone. `isDone` tells from the state, for a store that has
 * it, which destinations need no action; an error of the action is not theirs.
 * When that first look fails nothing is sent, which is no failure for a
 * destination that turns out to be done. Once a store took an action, not being
 * able to read its state is no failure; nor is it for a mere status check when
 * the store's refusal passes by itself (`error.passes`).
 */
export const run = async ({ groups, connect, act, isDone = {}, status }) => {
  const results = []
  for (const { store, destinations } of groups) {
    let client = null
    let failure = null
    let pending = destinations
    let looked = !isDone[store]
    try {
      client = await connect[store]()
      if (!looked) pending = await pendingOf(client, destinations, status[store], isDone[store])
      looked = true
      if (pending.length > 0) await act[store]?.(client, pending)
    } catch (error) {
      failure = describe(error)
    }
    for (const destination of destinations) {
      let state = { state: 'unknown' }
      let problem = pending.includes(destination) ? failure : null
      const accepted = Boolean(act[store]) && !failure
      if (client) {
        try {
          state = await status[store](client, destination)
          if (!looked && isDone[store](destination, state)) problem = null
        } catch (error) {
          if (accepted) state.detail = `accepted, but its state could not be read: ${describe(error)}`
          else if (!act[store] && error.passes) state.detail = describe(error)
          else problem ??= describe(error)
        }
      }
      results.push({ destination, ...state, ...(problem && { error: problem }) })
    }
  }
  return results
}
