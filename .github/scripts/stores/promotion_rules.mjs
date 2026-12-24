/** Where beta testers get a build; every other destination is for all users. */
const BETA_DESTINATIONS = ['play_phone_beta', 'play_tv_beta', 'testflight_ios', 'testflight_macos', 'github_beta']

const isPreRelease = (tag) => tag.includes('-pre.')

const isOnBranch = async (github, branch, sha) => {
  const { status } = await github('GET', `/compare/${branch}...${sha}?per_page=1`)
  return ['identical', 'behind'].includes(status)
}

/**
 * A pre-release goes to beta testers only; a release goes to them and on to
 * production. Each must come from its own branch, whatever its tag says.
 */
export const requirePromotable = async (github, { sha, tag }, destinations) => {
  if (isPreRelease(tag)) {
    const others = destinations.filter((name) => !BETA_DESTINATIONS.includes(name))
    if (others.length > 0) throw new Error(`${tag} is a pre-release: it never goes to ${others.join(', ')}`)
  } else if (destinations.includes('github_beta')) {
    throw new Error(`${tag} is a release: github_beta takes only pre-releases`)
  }
  const branch = isPreRelease(tag) ? 'pre-release' : 'release'
  if (!(await isOnBranch(github, branch, sha))) throw new Error(`${tag} is not on the ${branch} branch`)
}
