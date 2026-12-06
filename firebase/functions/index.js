const { onRequest } = require('firebase-functions/v2/https')
const { GoogleAuth } = require('google-auth-library')
const { createDesktopCrashHandler } = require('./intake')

const auth = new GoogleAuth({
  scopes: ['https://www.googleapis.com/auth/logging.write']
})

async function writeEntry(entry) {
  const [project, client] = await Promise.all([auth.getProjectId(), auth.getClient()])
  await client.request({
    method: 'POST',
    url: 'https://logging.googleapis.com/v2/entries:write',
    retry: false,
    timeout: 8000,
    data: {
      logName: `projects/${project}/logs/defyx-desktop-crash`,
      resource: { type: 'global', labels: { project_id: project } },
      entries: [entry]
    }
  })
}

exports.desktopCrash = onRequest(
  {
    region: 'europe-west3',
    invoker: 'public',
    serviceAccount: 'defyx-crash-writer@',
    cors: false,
    maxInstances: 2,
    concurrency: 8,
    timeoutSeconds: 10
  },
  createDesktopCrashHandler(writeEntry)
)
