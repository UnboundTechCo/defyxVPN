// Before a Google Play upload: stops a release while Play is reviewing a
// production or open-testing release, and only warns for a pre-release
// (PRERELEASE=true), which goes to testers (review_guard.mjs).
import { connectPlay, tracksInReview } from './play.mjs'
import { reviewVerdict } from './review_guard.mjs'

const TRACKS = ['production', 'beta', 'tv:production', 'tv:beta']

try {
  const play = await connectPlay(process.env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON)
  const verdict = reviewVerdict(await tracksInReview(play, TRACKS), process.env.PRERELEASE === 'true')
  if (verdict) {
    console.log(`::${verdict.stop ? 'error' : 'warning'}::${verdict.message}`)
    if (verdict.stop) process.exitCode = 1
  }
} catch (error) {
  console.log(`::warning::Could not ask Google Play for reviews in progress (${error.message}); uploading anyway.`)
}
