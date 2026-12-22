// What a Google Play upload does while Play is reviewing a production or
// open-testing release: committing any edit cancels that review and submits
// it again. A release waits for the review; a pre-release reaches its testers
// anyway and only warns.

/** null when nothing is in review; otherwise `{ stop, message }`. */
export const reviewVerdict = (busy, prerelease) => {
  if (busy.length === 0) return null
  const tracks = busy.join(', ')
  return prerelease
    ? { stop: false, message: `Google Play is reviewing ${tracks}. Uploading this pre-release to testers anyway: Play may start that review again.` }
    : { stop: true, message: `Google Play is reviewing ${tracks}. Uploading now would restart that review: re-run this job once it is done.` }
}
