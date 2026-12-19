#!/usr/bin/env bash
# Decides what a run of build.yml does. Its plan job runs this with:
#
#   GITHUB_REF, GITHUB_EVENT_NAME, GITHUB_SHA, GITHUB_OUTPUT,
#   GITHUB_STEP_SUMMARY  as GitHub sets them
#   GH_TOKEN, GH_REPO    for gh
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
#
# Two branches publish:
#
# - release publishes a new version, vX.Y.Z, from one commit only: the
#   first publishing run tags it there before it builds. Runs of that commit
#   (re-runs) may publish again; other commits with that version can't.
# - pre-release publishes vX.Y.Z-pre.N to testers: Google Play's internal
#   tracks, TestFlight and Telegram; never a GitHub release or the Microsoft
#   Store. A push publishes when its build number is above every build
#   already released or pre-released, and its version has not been released;
#   the run tags vX.Y.Z-pre.N (N counts up per version) at its commit.
#   Otherwise a push builds nothing, and Run workflow only builds.
#
# Google Play and TestFlight refuse a build number they have seen, and both
# tracks share them, so release also refuses a build number that is not
# above the last pre-release's.
set -euo pipefail

all='["github-release","google-play","testflight-ios","testflight-macos","microsoft-store","telegram"]'
testers='["google-play","testflight-ios","testflight-macos","telegram"]'
build=true
publish=false
prerelease=false
from_run=""
held=""
BUILD_NUMBER=${BUILD_NUMBER:-$(sed -n 's/^version: *[0-9.]*+\([0-9][0-9]*\).*/\1/p' pubspec.yaml)}

# shellcheck source=.github/scripts/release_tags.sh
source "$(dirname "${BASH_SOURCE[0]}")/release_tags.sh"
# shellcheck source=.github/scripts/plan_from_run.sh
source "$(dirname "${BASH_SOURCE[0]}")/plan_from_run.sh"

case "$GITHUB_REF" in
  refs/heads/release) track=release ;;
  refs/heads/pre-release) track="pre-release" ;;
  *) track="" ;;
esac

only=${ONLY:-all}
case "$only" in
  all) destinations=$all ;;
  github-release | google-play | testflight-ios | testflight-macos | microsoft-store | telegram)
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
  elif [ -n "$(tagged_commit "v$VERSION")" ]; then
    tag="v$VERSION"
    held="$tag is already released. Raise the version in pubspec.yaml to pre-release a new one."
  else
    floor=0
    for t in $(latest_release) $(latest_prerelease); do
      b=$(build_at "$t")
      [ -z "$b" ] || [ "$b" -le "$floor" ] || floor=$b
    done
    if [ "$BUILD_NUMBER" -le "$floor" ]; then
      tag="v$VERSION"
      held="build $BUILD_NUMBER is not above $floor, the newest build already published. Raise the +build in pubspec.yaml to pre-release this commit."
    else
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
    # builds, so a build can be had on demand.
    if [ "$GITHUB_EVENT_NAME" = push ]; then
      build=false
      why="Nothing built: $held"
    else
      why="Build only: $held"
    fi
  fi
else
  tag="v$VERSION"
  commit=$(tagged_commit "$tag")
  held=""
  if [ -z "$commit" ]; then
    pre=$(latest_prerelease)
    if [ -n "$pre" ]; then
      pre_build=$(build_at "$pre")
      if [ -n "$pre_build" ] && [ "$BUILD_NUMBER" -le "$pre_build" ]; then
        held="build $BUILD_NUMBER is not above $pre_build, the build of pre-release $pre, so Google Play and TestFlight would refuse it"
      fi
    fi
  fi
  if [ -n "$held" ]; then
    # Merging pre-release into release lands here when it keeps the
    # pre-release's version: nothing is built, and Release a New Version
    # raises the build number past the pre-releases.
    [ "$GITHUB_EVENT_NAME" = push ] || fail "Not published: $held. Raise the +build in pubspec.yaml."
    build=false
    why="Nothing built: $held. Run Release a New Version, which raises it."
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
