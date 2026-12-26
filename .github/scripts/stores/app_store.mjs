// App Store Connect: the client and the lookups that the App Store and TestFlight share.
import { jsonClient, StoreError } from './http.mjs'
import { signJwt } from './jwt.mjs'

export const APP = '6746811872'
export const PLATFORM = { ios: 'IOS', macos: 'MAC_OS' }

export const connectApple = ({ keyId, issuerId, privateKey }) => {
  const now = Math.floor(Date.now() / 1000)
  const claims = { iss: issuerId, iat: now, exp: now + 1100, aud: 'appstoreconnect-v1' }
  const token = signJwt('ES256', { kid: keyId }, claims, privateKey)
  return jsonClient('App Store', 'https://api.appstoreconnect.apple.com/v1', { Authorization: `Bearer ${token}` })
}

export const query = (params) => `?${new URLSearchParams(params)}`
export const link = (type, id) => ({ data: { type, id } })

/** The app's newest versions on a platform. */
export const listVersions = async (apple, platform) =>
  (await apple('GET', `/apps/${APP}/appStoreVersions${query({ 'filter[platform]': platform, limit: '20' })}`)).data

export const stateOf = (version) => version.attributes.appVersionState

const CHECKS = 12
const CHECK_EVERY_MS = 10_000
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms))

/** Repeats `check` until it answers something, as Apple takes a while to end a review; null when it never does. */
export const untilApple = async (check, wait = sleep) => {
  for (let count = 0; count < CHECKS; count++) {
    const answer = await check()
    if (answer) return answer
    await wait(CHECK_EVERY_MS)
  }
  return null
}

/** The processed build, unless it expired; `orExpired` finds it then too. */
export const findBuild = async (apple, platform, { version, build }, { orExpired = false } = {}) => {
  const { data } = await apple('GET', `/builds${query({
    'filter[app]': APP,
    'filter[version]': String(build),
    'filter[preReleaseVersion.version]': version,
    'filter[preReleaseVersion.platform]': platform,
    'filter[processingState]': 'VALID',
    ...(!orExpired && { 'filter[expired]': 'false' })
  })}`)
  if (data.length === 0) throw new StoreError(`App Store: no processed ${platform} build ${version} (${build})`)
  return data[0]
}
