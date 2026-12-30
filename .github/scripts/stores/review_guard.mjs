// What a Google Play upload does while Play is reviewing a production or
// open-testing release: committing any edit cancels that review and submits
// it again. A release waits for the review, unless build.yml's restart-review
// is ticked; a pre-release reaches its testers anyway. Both then only warn.

/** null when nothing is in review; otherwise `{ stop, message }`. */
export const reviewVerdict = (busy, anyway) => {
  if (busy.length === 0) return null
  const tracks = busy.join(', ')
  return anyway
    ? { stop: false, message: `Google Play is reviewing ${tracks}. Uploading to the testers anyway: that review starts over.` }
    : { stop: true, message: `Google Play is reviewing ${tracks}. Uploading now would restart that review: re-run this job once it is done.` }
}
