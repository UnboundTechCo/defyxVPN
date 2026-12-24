import { jsonClient, StoreError } from './http.mjs'
import { missingSelfUpdateFiles } from './self_update_files.mjs'

export const connectGitHub = (token, repo) =>
  jsonClient('GitHub', `https://api.github.com/repos/${repo}`, {
    Authorization: `Bearer ${token}`,
    Accept: 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28'
  })

/** The version and build number of a release tag (vX.Y.Z), and its commit. */
export const readRelease = async (github, tag) => {
  if (!/^v\d+\.\d+\.\d+$/.test(tag)) throw new Error(`${tag} is not a release tag (vX.Y.Z)`)
  const { sha } = await github('GET', `/commits/${tag}`)
  const { content } = await github('GET', `/contents/pubspec.yaml?ref=${sha}`)
  const pubspec = Buffer.from(content, 'base64').toString('utf8')
  const [, version, build] = /^version: *(\d+\.\d+\.\d+)\+(\d+)/m.exec(pubspec) ?? []
  if (`v${version}` !== tag) throw new Error(`pubspec.yaml at ${tag} says ${version}`)
  return { version, build: Number(build), sha }
}

/**
 * Only what was built from the release branch may be promoted; a pre-release
 * stays with its internal testers, whatever its tag says.
 */
export const requireReleaseBranch = async (github, { sha, tag }) => {
  const { status } = await github('GET', `/compare/release...${sha}?per_page=1`)
  if (!['identical', 'behind'].includes(status)) {
    throw new Error(`${tag} is not on the release branch: a pre-release is never promoted`)
  }
}

/**
 * Makes the pre-release the latest full release, which defyxAPI then offers
 * to every GitHub build as its update: only with all self-update files.
 */
export const promoteGitHub = async (github, tag) => {
  const { id, draft, assets } = await github('GET', `/releases/tags/${tag}`)
  if (draft || assets.length === 0) throw new StoreError(`GitHub: ${tag} is not published with its files`)
  const missing = missingSelfUpdateFiles(assets)
  if (missing.length > 0) throw new StoreError(`GitHub: ${tag} lacks ${missing.join(', ')}`)
  await github('PATCH', `/releases/${id}`, { prerelease: false, make_latest: 'true' })
}

export const githubStatus = async (github, tag) => {
  const release = await github('GET', `/releases/tags/${tag}`)
  return { state: release.prerelease || release.draft ? 'idle' : 'live' }
}

/** Has build.yml send the MSIX of the run that built this release to Partner Center. */
export const submitMicrosoft = async (github, { sha, tag }) => {
  const { workflow_runs: runs } = await github('GET', `/actions/workflows/build.yml/runs?head_sha=${sha}&branch=release&per_page=50`)
  for (const run of runs) {
    const { artifacts } = await github('GET', `/actions/runs/${run.id}/artifacts?name=windows-store`)
    if (!artifacts.some((artifact) => !artifact.expired)) continue
    const inputs = { publish: 'true', 'from-run': String(run.id), only: 'microsoft-store' }
    await github('POST', '/actions/workflows/build.yml/dispatches', { ref: 'release', inputs })
    return
  }
  throw new StoreError(`GitHub: no run of ${tag} still has its Microsoft Store package`)
}
