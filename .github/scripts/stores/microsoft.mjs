import { accessToken, jsonClient } from './http.mjs'

const APP = '9N0QTBZZ4KX4'
const RESOURCE = 'https://manage.devcenter.microsoft.com'

export const connectMicrosoft = async ({ tenantId, clientId, clientSecret }) => {
  const token = await accessToken('Microsoft', `https://login.microsoftonline.com/${tenantId}/oauth2/token`, {
    grant_type: 'client_credentials',
    client_id: clientId,
    client_secret: clientSecret,
    resource: RESOURCE
  })
  return jsonClient('Microsoft Store', `${RESOURCE}/v1.0/my/applications/${APP}`, { Authorization: `Bearer ${token}` })
}

const STATE = {
  PendingCommit: 'draft', None: 'draft', CommitStarted: 'in_review', PreProcessing: 'in_review',
  Certification: 'in_review', PendingPublication: 'approved', Release: 'approved', Publishing: 'approved',
  Published: 'live', Canceled: 'idle', CommitFailed: 'failed', PreProcessingFailed: 'failed',
  CertificationFailed: 'rejected', ReleaseFailed: 'failed', PublishFailed: 'failed'
}

/** The submission's state when it carries this version (packages are X.Y.Z.0). */
export const microsoftStatus = async (microsoft, { version }) => {
  const app = await microsoft('GET', '')
  for (const key of ['pendingApplicationSubmission', 'lastPublishedApplicationSubmission']) {
    if (!app[key]?.id) continue
    const submission = await microsoft('GET', `/submissions/${app[key].id}`)
    const packages = (submission.applicationPackages ?? []).filter((p) => p.fileStatus !== 'PendingDelete')
    if (!packages.some((p) => p.version === `${version}.0`)) continue
    const state = STATE[submission.status] ?? 'unknown'
    // The API has no call for "Publish now", so a held submission needs a click there.
    const held = state === 'approved' && submission.targetPublishMode === 'Manual'
    return { state, ...(held && { detail: 'held: press Publish now in Partner Center' }) }
  }
  return { state: 'idle' }
}
