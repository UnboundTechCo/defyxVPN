// Google Play refuses reads with 403 for a while after an upload or a promotion
// (17 minutes on 2026-12-27), whatever the account may do.
import { sleep, StoreError } from './http.mjs'

const PAUSE_MS = 30_000
/** promote.yml stops after 40 minutes, and the other stores need some of them. */
export const UPLOAD_WAIT_MS = 25 * 60_000

const refused = () =>
  Object.assign(
    new StoreError('Google Play refuses reads for a while after an upload or promotion (403 PERMISSION_DENIED); try again in 30 minutes'),
    { status: 403, passes: true }
  )

/**
 * The Play client `play`, repeating refused reads for at most `waitMs`, counted
 * once for all its reads from the first refusal. Changes are never repeated,
 * and once one is committed there is nothing left to wait for: Google Play has
 * it, and refuses reads again because of it.
 */
export const waitingOutUploads = (play, waitMs, { wait = sleep, now = Date.now } = {}) => {
  let deadline = null
  return async (method, path, body) => {
    for (;;) {
      try {
        const answer = await play(method, path, body)
        if (path.includes(':commit')) deadline = now()
        return answer
      } catch (error) {
        if (method !== 'GET' || error.status !== 403) throw error
        deadline ??= now() + waitMs
        if (now() + PAUSE_MS > deadline) throw refused()
        await wait(PAUSE_MS)
      }
    }
  }
}
