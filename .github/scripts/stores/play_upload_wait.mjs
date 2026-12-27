// Google Play refuses reads with 403 for some minutes after an upload (seen up
// to 6 minutes after one, gone within 33), whatever the account may do.
import { sleep, StoreError } from './http.mjs'

const PAUSE_MS = 30_000
/** promote.yml stops after 15 minutes, and the other stores need some of them. */
export const UPLOAD_WAIT_MS = 8 * 60_000

const refused = () =>
  Object.assign(
    new StoreError('Google Play refuses reads for a while after an upload (403 PERMISSION_DENIED); try again in 30 minutes'),
    { status: 403 }
  )

/**
 * The Play client `play`, repeating refused reads for at most `waitMs`, counted
 * once for all its reads from the first refusal. Changes are never repeated.
 */
export const waitingOutUploads = (play, waitMs, { wait = sleep, now = Date.now } = {}) => {
  let deadline = null
  return async (method, path, body) => {
    for (;;) {
      try {
        return await play(method, path, body)
      } catch (error) {
        if (method !== 'GET' || error.status !== 403) throw error
        deadline ??= now() + waitMs
        if (now() + PAUSE_MS > deadline) throw refused()
        await wait(PAUSE_MS)
      }
    }
  }
}
