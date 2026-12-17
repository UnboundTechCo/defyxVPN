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
# - pre-release publishes vX.Y.Z-pre.N to testers: GitHub (as a
#   pre-release), Google Play's internal tracks, TestFlight and Telegram,
#   never the Microsoft Store. A push publishes when its build number is
#   above every build already released or pre-released, and its version
#   has not been released; the run tags vX.Y.Z-pre.N (N counts up per
#   version) at its commit. Otherwise it only builds, and says why.
#
# Google Play and TestFlight refuse a build number they have seen, and both
# tracks share them, so release also refuses a build number that is not
# above the last pre-release's.
set -euo pipefail

all='["github-release","google-play","testflight-ios","testflight-macos","microsoft-store","telegram"]'
testers='["github-release","google-play","testflight-ios","testflight-macos","telegram"]'
build=true
publish=false
prerelease=false
from_run=""
held=""
BUILD_NUMBER=${BUILD_NUMBER:-$(sed -n 's/^version: *[0-9.]*+\([0-9][0-9]*\).*/\1/p' pubspec.yaml)}

fail() {
  echo "::error::$1"
  exit 1
}

# The commit a tag points at (for an annotated tag, ls-remote lists the
# commit last), or nothing when there is no such tag.
tagged_commit() {
  git ls-remote --tags origin "refs/tags/$1" "refs/tags/$1^{}" | awk '{ c = $1 } END { print c }'
}

# The names of the tags matching a pattern, oldest version first.
tags_matching() {
  git ls-remote --tags --refs origin "refs/tags/$1" | sed 's|.*refs/tags/||' | sort -V
}

# The +build of pubspec.yaml at a commit or tag.
build_at() {
  gh api "repos/$GH_REPO/contents/pubspec.yaml?ref=$1" --jq .content | base64 -d |
    sed -n 's/^version: *[0-9.]*+\([0-9][0-9]*\).*/\1/p'
}

# The newest release tag (vX.Y.Z) and pre-release tag (vX.Y.Z-pre.N).
latest_release() { tags_matching 'v*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | tail -n 1; }
latest_prerelease() { tags_matching 'v*-pre.*' | tail -n 1; }

# The pre-release tag of this version at a commit, if it has one.
prerelease_tag_at() {
  local t
  for t in $(tags_matching "v$VERSION-pre.*"); do
    if [ "$(tagged_commit "$t")" = "$1" ]; then
      echo "$t"
      return
    fi
  done
}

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
  [ "$only" != all ] || destinations=$testers
fi

if [ -n "${FROM_RUN:-}" ]; then
  # Send the files of an earlier run again, with the workflows of this run.
  [ -n "$track" ] ||
    fail "Publish an earlier run from its branch: pick release or pre-release under \"Use workflow from\"."
  [ "${PUBLISH_INPUT:-}" = true ] || fail "Tick publish to send the files of run $FROM_RUN."
  [[ $FROM_RUN =~ ^[0-9]+$ ]] ||
    fail "'$FROM_RUN' is not a run number: it is the number after /runs/ in the run's address."

  info=$(gh api "repos/$GH_REPO/actions/runs/$FROM_RUN" --jq '[.path, .head_branch, .head_sha] | @tsv') ||
    fail "Found no run $FROM_RUN."
  IFS=$'\t' read -r path branch sha <<<"$info"
  [ "$path" = .github/workflows/build.yml ] || fail "Run $FROM_RUN is not a build.yml run ($path)."
  [ "$branch" = "$track" ] || fail "Run $FROM_RUN built $branch, not $track."

  VERSION=$(gh api "repos/$GH_REPO/contents/pubspec.yaml?ref=$sha" --jq .content | base64 -d |
    sed -n 's/^version: *\([0-9][0-9.]*\).*/\1/p') || VERSION=""
  [ -n "$VERSION" ] || fail "Could not read the version that run $FROM_RUN built."
  if [ "$track" = release ]; then
    tag="v$VERSION"
    [ "$(tagged_commit "$tag")" = "$sha" ] ||
      fail "Run $FROM_RUN built ${sha:0:7}, but $tag is not tagged there, so that run did not release $tag."
  else
    tag=$(prerelease_tag_at "$sha")
    [ -n "$tag" ] || fail "Run $FROM_RUN built ${sha:0:7}, which has no v$VERSION-pre tag, so that run did not pre-release it."
  fi

  build=false
  publish=true
  from_run=$FROM_RUN
  why="Publishing the files of run $FROM_RUN ($tag) to $only; nothing is built."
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
