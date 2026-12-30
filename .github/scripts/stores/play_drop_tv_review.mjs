// build.yml's drop-tv-review, before its Google Play uploads: takes the TV
// app's store release out of review (play_withdraw.mjs). That review takes long,
// and until it ends play_guard.mjs holds every release. When this fails the job
// stops, so nothing is uploaded over a review that is still going on.
import { connectPlay } from './play.mjs'
import { withdrawTrack } from './play_withdraw.mjs'

const TRACK = 'tv:production'
/** Google Play can refuse reads for a while (play_upload_wait.mjs); the job has 30 minutes. */
const WAIT_MS = 15 * 60_000

try {
  const play = await connectPlay(process.env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON, { uploadWaitMs: WAIT_MS })
  const codes = await withdrawTrack(play, TRACK)
  console.log(codes.length > 0
    ? `::notice::Took build ${codes.join(', ')} out of review on ${TRACK}. It is a draft now; promoting it or a newer build starts a new review.`
    : `Nothing is in review on ${TRACK}.`)
} catch (error) {
  console.log(`::error::Could not take ${TRACK} out of review, so nothing is uploaded (${error.message}).`)
  process.exitCode = 1
}
