// Promotes a release to the stores and says how far it is. promote.yml runs it:
//
//   ACTION        promote, rollout, halt, withdraw or status
//   TAG           the release, vX.Y.Z, or a pre-release, vX.Y.Z-pre.N, which
//                 goes to beta testers only
//   DESTINATIONS  play_phone, play_tv, ios, macos, microsoft, github, and for beta
//                 testers play_phone_beta, play_tv_beta, testflight_ios,
//                 testflight_macos, github_beta (commas)
//   TRACK         the Play track without "tv:": production, beta or a closed one
//   FRACTION      the share of users on Play, 0 < f <= 1
//   PHASED        true for Apple's phased release
//   REPLACE_REVIEW  true cancels a review in progress on Google Play, the App
//                 Store or TestFlight, so that this version takes its place
//   NOTES         {"en":["…"],"fa":[…]}, for promote
//   RESULT        the file for the result, one entry per destination
import { writeFileSync } from 'node:fs'
import { connectApple } from './app_store.mjs'
import { appleStatus, changePhasedRelease, promoteApple, withdrawApple } from './apple.mjs'
import { connectGitHub, githubStatus, promoteGitHub, readRelease, submitMicrosoft } from './github.mjs'
import { preReleaseStatus, publishPreRelease } from './github_beta.mjs'
import { StoreError } from './http.mjs'
import { connectMicrosoft, microsoftStatus } from './microsoft.mjs'
import { parseNotes } from './notes.mjs'
import { changeRollout, connectPlay, isPlayPromoted, playStatus, promotePlay } from './play.mjs'
import { UPLOAD_WAIT_MS } from './play_upload_wait.mjs'
import { requirePromotable } from './promotion_rules.mjs'
import { groupsOf, run } from './run.mjs'
import { promoteTestFlight, testFlightStatus } from './testflight.mjs'

const env = process.env

const appStoreConnect = () => connectApple({
  keyId: env.APPSTORE_API_KEY_ID, issuerId: env.APPSTORE_API_KEY_ISSUER, privateKey: env.APPSTORE_API_PRIVATE_KEY
})

const stores = {
  // Only what sends a change is worth the wait; the panel repeats a status check anyway.
  play: () => connectPlay(env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON, {
    uploadWaitMs: ['promote', 'rollout', 'halt'].includes(env.ACTION) ? UPLOAD_WAIT_MS : 0
  }),
  apple: appStoreConnect,
  testflight: appStoreConnect,
  microsoft: () => connectMicrosoft({
    tenantId: env.PARTNER_CENTER_TENANT_ID, clientId: env.PARTNER_CENTER_CLIENT_ID, clientSecret: env.PARTNER_CENTER_CLIENT_SECRET
  })
}

const github = connectGitHub(env.GH_TOKEN, env.GH_REPO)
const groups = groupsOf(env.DESTINATIONS)
const fraction = Number(env.FRACTION || '1')
if (!(fraction > 0 && fraction <= 1)) throw new Error('FRACTION must be above 0 and at most 1')
const track = env.TRACK || 'production'
if (!/^[A-Za-z0-9 _.-]+$/.test(track)) throw new Error('TRACK is not a track name')

const release = {
  ...(await readRelease(github, env.TAG)),
  tag: env.TAG,
  track,
  fraction,
  phased: env.PHASED === 'true',
  replaceReview: env.REPLACE_REVIEW === 'true',
  halt: env.ACTION === 'halt',
  ...(env.ACTION === 'promote' && { notes: parseNotes(env.NOTES) })
}

if (env.ACTION === 'promote') {
  await requirePromotable(github, release, groups.flatMap((group) => group.destinations))
}

const refuse = (message) => async () => {
  throw new StoreError(message)
}
const unsupported = (store) => refuse(`${store} has no staged rollout here`)

const actions = {
  promote: {
    play: (play, destinations) => promotePlay(play, destinations, release),
    apple: (apple, [destination]) => promoteApple(apple, destination, release),
    testflight: (apple, [destination]) => promoteTestFlight(apple, destination, release),
    microsoft: async (microsoft) => {
      const { state } = await microsoftStatus(microsoft, release)
      if (['idle', 'failed', 'rejected', 'draft'].includes(state)) await submitMicrosoft(github, release)
    },
    github: () => promoteGitHub(github, release.tag, release.notes),
    github_beta: () => publishPreRelease(github, release.tag, release.notes)
  },
  rollout: {
    play: (play, destinations) => changeRollout(play, destinations, release),
    apple: (apple, [destination]) => changePhasedRelease(apple, destination, release),
    testflight: unsupported('TestFlight'),
    microsoft: unsupported('Microsoft Store'),
    github: unsupported('GitHub'),
    github_beta: unsupported('GitHub')
  },
  withdraw: {
    // Its API refuses to put the live release back in place of a newer one, as a
    // downgrade, and a track sent without the live release might lose it.
    play: refuse('Google Play can only do this in Play Console: Publishing overview, Changes in review, Remove changes'),
    apple: (apple, [destination]) => withdrawApple(apple, destination, release),
    testflight: refuse('TestFlight has no way to end a beta review without expiring the build for good'),
    microsoft: refuse('Microsoft Store: cancel the certification in Partner Center'),
    github: refuse('GitHub has no review'),
    github_beta: refuse('GitHub has no review')
  },
  status: { play: null, apple: null, testflight: null, microsoft: null, github: null, github_beta: null }
}
actions.halt = actions.rollout

// The other stores' promotions check this themselves.
const isDone = env.ACTION === 'promote' ? { play: isPlayPromoted } : {}

const status = {
  play: (play, destination) => playStatus(play, destination, release),
  apple: (apple, destination) => appleStatus(apple, destination, release),
  testflight: (apple, destination) => testFlightStatus(apple, destination, release),
  microsoft: (microsoft) => microsoftStatus(microsoft, release),
  github: () => githubStatus(github, release.tag),
  github_beta: () => preReleaseStatus(github, release.tag)
}

if (!Object.hasOwn(actions, env.ACTION)) throw new Error(`Unknown action ${env.ACTION}`)
const connect = { ...stores, github: () => github, github_beta: () => github }
const results = await run({ groups, connect, act: actions[env.ACTION], isDone, status })
writeFileSync(env.RESULT, JSON.stringify({ tag: release.tag, build: release.build, action: env.ACTION, results }, null, 2))
for (const { destination, state, fraction: share, detail, error } of results) {
  const line = [destination, state, share && share < 1 && `${share * 100}%`, detail, error].filter(Boolean).join(' · ')
  const level = error ? '::error::' : state === 'unknown' ? '::warning::' : ''
  console.log(level + line)
}
process.exitCode = results.some((result) => result.error) ? 1 : 0
