#!/usr/bin/env bash
# Decides what a run of build.yml does. Its plan job runs this with:
#
#   GITHUB_REF, GITHUB_EVENT_NAME, GITHUB_SHA, GITHUB_OUTPUT,
#   GITHUB_STEP_SUMMARY  as GitHub sets them
#   GH_TOKEN, GH_REPO    for gh
#   DXCORE_TOKEN         reads the DXcore-private releases (dxcore_lock_status.sh)
#   VERSION              the version in pubspec.yaml, without +build
#   BUILD_NUMBER         the +build in pubspec.yaml (read from it if unset)
#   PUBLISH_INPUT        Run workflow's "publish" (empty on a push)
#   FROM_RUN             Run workflow's "from-run" (empty on a push)
#   ONLY                 Run workflow's "only" (empty on a push)
#
# and writes to GITHUB_OUTPUT:
#
#   build         true to build the apps
#   publish       true to publish
#   version       the version built or published, X.Y.Z
#   tag           the tag published: vX.Y.Z, or vX.Y.Z-pre.N on pre-release
#   prerelease    true on the pre-release track
#   from-run      the run whose files are published; empty for this run
#   destinations  where to publish, as a JSON list
#   pin           true when held only because the DXcore lock is not the
#                 newest DXcore release: build.yml then opens the pull
#                 request that pins it, into this branch
#
# Two branches publish:
#
# - release publishes a new version, vX.Y.Z, from one commit only: the
#   first publishing run tags it there before it builds. Runs of that commit
#   (re-runs) may publish again; other commits with that version can't.
# - pre-release publishes vX.Y.Z-pre.N to testers: Google Play's internal
#   tracks, TestFlight, the Snap Store's beta and Telegram; never a GitHub
#   release or the Microsoft Store. The run tags vX.Y.Z-pre.N (N counts up
#   per version) at its commit; re-runs publish again under that tag.
#
# Both publish something new (nothing tagged at the commit yet) only when
# (hold_new_publish):
#
# - the version is above the newest release;
# - the build number is above every build already released or pre-released:
#   Google Play and TestFlight refuse a build number they have seen, and the
#   two tracks share them;
# - the DXcore lock pins the newest DXcore release. If not, pin=true and
#   build.yml opens a pull request pinning it into the branch. Merging it
#   pushes the same version with the new core, which then publishes.
#
# These are checked in that order and before anything is tagged, so a held
# push burns no version. A push that is held builds nothing; Run workflow
# fails on release and only builds on pre-release, except when held for
# DXcore, which builds nothing either way.
set -euo pipefail

# Not the Microsoft Store: promote.yml submits a release there (ONLY).
all='["github-release","google-play","testflight-ios","testflight-macos","snap-store","telegram"]'
testers='["google-play","testflight-ios","testflight-macos","snap-store","telegram"]'
build=true
publish=false
prerelease=false
from_run=""
held=""
pin=false
BUILD_NUMBER=${BUILD_NUMBER:-$(sed -n 's/^version: *[0-9.]*+\([0-9][0-9]*\).*/\1/p' pubspec.yaml)}

# shellcheck source=.github/scripts/release_tags.sh
source "$(dirname "${BASH_SOURCE[0]}")/release_tags.sh"
# shellcheck source=.github/scripts/plan_from_run.sh
source "$(dirname "${BASH_SOURCE[0]}")/plan_from_run.sh"
# shellcheck source=.github/scripts/dxcore_lock_status.sh
source "$(dirname "${BASH_SOURCE[0]}")/dxcore_lock_status.sh"

# Before this commit publishes something new: sets held to the reason it
# may not, and pin=true when that reason is an old DXcore lock.
hold_new_publish() {
  local newest floor b t
  newest=$(latest_release)
  if [ -n "$newest" ] && ! version_gt "$VERSION" "${newest#v}"; then
    held="$VERSION is not above $newest, the newest release. Raise the version in pubspec.yaml."
    return
  fi
  floor=0
  for t in $newest $(latest_prerelease); do
    b=$(build_at "$t")
    [ -z "$b" ] || [ "$b" -le "$floor" ] || floor=$b
  done
  if [ "$BUILD_NUMBER" -le "$floor" ]; then
    held="build $BUILD_NUMBER is not above $floor, the newest build already published, so Google Play and TestFlight would refuse it. Raise the +build in pubspec.yaml (Release a New Version does)."
    return
  fi
  dxcore_lock_status .github/dxcore.lock "$track"
  if [ "$dxcore_current" != true ]; then
    pin=true
    held="DXcore $dxcore_latest is out and the lock pins ${dxcore_pinned:-nothing}. The pull request pinning $dxcore_latest into $track opens now; merging it publishes this version with the new core."
  fi
}

case "$GITHUB_REF" in
  refs/heads/release) track=release ;;
  refs/heads/pre-release) track="pre-release" ;;
  *) track="" ;;
esac

only=${ONLY:-all}
case "$only" in
  all) destinations=$all ;;
  github-release | google-play | testflight-ios | testflight-macos | microsoft-store | snap-store | telegram)
    destinations="[\"$only\"]"
    ;;
  *) fail "Unknown destination '$only'." ;;
esac
if [ "$track" = pre-release ]; then
  prerelease=true
  [ "$only" != microsoft-store ] || fail "Pre-releases don't go to the Microsoft Store."
  [ "$only" != github-release ] || fail "Pre-releases don't get a GitHub release."
  [ "$only" != all ] || destinations=$testers
fi

if [ -n "${FROM_RUN:-}" ]; then
  plan_from_run
elif [ -z "$track" ]; then
  tag="v$VERSION"
  why="Build only: publishing is done from the release and pre-release branches."
elif [ "$GITHUB_EVENT_NAME" != push ] && [ "${PUBLISH_INPUT:-}" != true ]; then
  tag="v$VERSION"
  why="Build only: publish was not ticked."
elif [ "$track" = pre-release ]; then
  tag=$(prerelease_tag_at "$GITHUB_SHA")
  if [ -n "$tag" ]; then
    publish=true
    why="Publishing $tag, which is tagged at this commit, to testers ($only)."
  else
    tag="v$VERSION"
    if [ -n "$(tagged_commit "$tag")" ]; then
      held="$tag is already released. Raise the version in pubspec.yaml to pre-release a new one."
    else
      hold_new_publish
    fi
    if [ -z "$held" ]; then
      last=$(tags_matching "v$VERSION-pre.*" | sed 's/.*-pre\.//' | sort -n | tail -n 1)
      tag="v$VERSION-pre.$((${last:-0} + 1))"
      # Creating a ref fails when it exists, so of two runs racing for one
      # number only one gets it.
      gh api "repos/$GH_REPO/git/refs" -f ref="refs/tags/$tag" -f sha="$GITHUB_SHA" --silent ||
        fail "Could not create the tag $tag; if another run took it, re-run this one."
      publish=true
      why="Publishing $tag (build $BUILD_NUMBER), now tagged at this commit, to testers ($only)."
    fi
  fi
  if [ -n "$held" ]; then
    # A push that can't pre-release builds nothing; Run workflow still
    # builds, so a build can be had on demand, but not with an old core.
    if [ "$GITHUB_EVENT_NAME" = push ] || [ "$pin" = true ]; then
      build=false
      why="Nothing built: $held"
    else
      why="Build only: $held"
    fi
  fi
else
  tag="v$VERSION"
  commit=$(tagged_commit "$tag")
  # A version tagged at this commit publishes again (a re-run); a new one
  # must pass the checks first.
  [ -n "$commit" ] || hold_new_publish
  if [ -n "$held" ]; then
    # Merging pre-release into release lands here when it keeps the
    # pre-release's version: nothing is built, and Release a New Version
    # raises it past the pre-releases. An old DXcore lock lands here too,
    # and build.yml opens the pull request that pins the new one.
    [ "$GITHUB_EVENT_NAME" = push ] || [ "$pin" = true ] || fail "Not published: $held"
    build=false
    why="Nothing built: $held"
  elif [ -z "$commit" ]; then
    # Creating a ref fails when it exists, so of two runs racing for one
    # version only one gets the tag.
    if gh api "repos/$GH_REPO/git/refs" -f ref="refs/tags/$tag" -f sha="$GITHUB_SHA" --silent; then
      commit=$GITHUB_SHA
    else
      commit=$(tagged_commit "$tag")
      [ -n "$commit" ] || fail "Could not create the tag $tag."
    fi
  fi
  if [ -n "$held" ]; then
    : # Said above.
  elif [ "$commit" = "$GITHUB_SHA" ]; then
    publish=true
    why="Publishing $tag, which is tagged at this commit, to $only."
  elif [ "$GITHUB_EVENT_NAME" = push ]; then
    # Only a push that brings a new version builds: merging dev or a
    # DXcore pin into release doesn't.
    build=false
    why="Nothing built: $tag was released from ${commit:0:7}, and a push to release builds only a new version (Release a New Version). Use Run workflow to build anyway."
  else
    why="Build only: $tag is tagged at ${commit:0:7}, not at this commit. Raise the version in pubspec.yaml to publish this one."
  fi
fi

{
  echo "build=$build"
  echo "publish=$publish"
  echo "version=$VERSION"
  echo "tag=$tag"
  echo "prerelease=$prerelease"
  echo "from-run=$from_run"
  echo "destinations=$destinations"
  echo "pin=$pin"
} >> "$GITHUB_OUTPUT"

echo "::notice title=$tag::$why"
{
  echo "### $tag"
  echo
  echo "$why"
  if [ "$publish" = true ]; then
    echo
    echo "Each upload is a job of its own. If one fails, choose **Re-run failed jobs** on this run, or re-run that job: it sends the same files again and repeats neither the builds nor the uploads that worked. If an upload job itself needs fixing, fix it, then use Run workflow on ${track:-release} with publish ticked, from-run ${from_run:-$GITHUB_RUN_ID} and the destination under only."
  fi
} >> "$GITHUB_STEP_SUMMARY"
