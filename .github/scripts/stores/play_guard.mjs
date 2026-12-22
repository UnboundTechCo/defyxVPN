// Fails when Google Play is reviewing a production or open-testing release: an
// upload to another track would cancel that review and submit it again.
import { connectPlay, tracksInReview } from './play.mjs'

const TRACKS = ['production', 'beta', 'tv:production', 'tv:beta']

try {
  const play = await connectPlay(process.env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON)
  const busy = await tracksInReview(play, TRACKS)
  if (busy.length > 0) {
    console.log(`::error::Google Play is reviewing ${busy.join(', ')}. Uploading now would restart that review: re-run this job once it is done.`)
    process.exitCode = 1
  }
} catch (error) {
  console.log(`::warning::Could not ask Google Play for reviews in progress (${error.message}); uploading anyway.`)
}
