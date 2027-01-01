import { StoreError } from './http.mjs'
import { withChanges } from './release_body.mjs'
import { missingSelfUpdateFiles } from './self_update_files.mjs'

/** The release of a tag, drafts included: asking by tag shows only published ones. */
const findRelease = async (github, tag) =>
  (await github('GET', '/releases?per_page=100')).find((release) => release.tag_name === tag)

/**
 * Publishes the draft that build.yml made of a pre-release, never as the
 * latest release. The notes, when given, go under its "What's Changed".
 */
export const publishPreRelease = async (github, tag, notes) => {
  const release = await findRelease(github, tag)
  if (!release) throw new StoreError(`GitHub: ${tag} has no draft with its files`)
  const missing = missingSelfUpdateFiles(release.assets)
  if (missing.length > 0) throw new StoreError(`GitHub: ${tag} lacks ${missing.join(', ')}`)
  await github('PATCH', `/releases/${release.id}`, {
    draft: false,
    prerelease: true,
    make_latest: 'false',
    ...(notes && { body: withChanges(release.body, notes) })
  })
}

export const preReleaseStatus = async (github, tag) => {
  const release = await findRelease(github, tag)
  return { state: release && !release.draft ? 'live' : 'idle' }
}
