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

export const findBuild = async (apple, platform, { version, build }) => {
  const { data } = await apple('GET', `/builds${query({
    'filter[app]': APP,
    'filter[version]': String(build),
    'filter[preReleaseVersion.version]': version,
    'filter[preReleaseVersion.platform]': platform,
    'filter[processingState]': 'VALID',
    'filter[expired]': 'false'
  })}`)
  if (data.length === 0) throw new StoreError(`App Store: no processed ${platform} build ${version} (${build})`)
  return data[0]
}
