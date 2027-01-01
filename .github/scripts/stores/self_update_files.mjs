// The release files that Defyx builds from outside a store update themselves
// from. defyxAPI reads the latest GitHub release and gives the app each file's
// link, size and SHA-256 (FlowLine `downloads`, docs/AUTO_UPDATE.md), so a
// release becomes the latest only with all of them uploaded and hashed.
export const SELF_UPDATE_FILES = [
  'DefyxVPN-Android-arm64-v8a.apk',
  'DefyxVPN-Android-armeabi-v7a.apk',
  'DefyxVPN-Android-x86_64.apk',
  'DefyxVPN-Android-universal.apk',
  'DefyxVPN-Windows-Installer-x64.exe',
  'DefyxVPN-Linux.AppImage',
  'DefyxVPN-macOS.dmg'
]

const DIGEST = /^sha256:[0-9a-f]{64}$/

const isReady = (asset) =>
  asset.state === 'uploaded' && asset.size > 0 && DIGEST.test(asset.digest ?? '')

/** The self-update files that `assets` (a GitHub release's) lack or haven't finished. */
export const missingSelfUpdateFiles = (assets) =>
  SELF_UPDATE_FILES.filter((name) => !assets.some((asset) => asset.name === name && isReady(asset)))
