#!/usr/bin/env bash
# Decides what a run of build.yml does. Its plan job runs this with:
#
#   GITHUB_REF, GITHUB_EVENT_NAME, GITHUB_SHA, GITHUB_OUTPUT,
#   GITHUB_STEP_SUMMARY  as GitHub sets them
#   GH_TOKEN, GH_REPO    for gh
#   VERSION              the version in pubspec.yaml, without +build
#   PUBLISH_INPUT        Run workflow's "publish" (empty on a push)
#   FROM_RUN             Run workflow's "from-run" (empty on a push)
#   ONLY                 Run workflow's "only" (empty on a push)
#
# and writes to GITHUB_OUTPUT:
#
#   build         true to build the apps
#   publish       true to publish
#   version       the version built or published, X.Y.Z
#   from-run      the run whose files are published; empty for this run
#   destinations  where to publish, as a JSON list
#
# A version is published from one commit only: the first publishing run
# tags v<version> there before it builds. Runs of that commit (re-runs)
# may publish again; other commits with that version can't.

set -euo pipefail

all='["github-release","google-play","testflight-ios","testflight-macos","microsoft-store","telegram"]'
build=true
publish=false
from_run=""

fail() {
  echo "::error::$1"
  exit 1
}

# The commit a tag points at (for an annotated tag, ls-remote lists the
# commit last), or nothing when there is no such tag.
tagged_commit() {
  git ls-remote --tags origin "refs/tags/$1" "refs/tags/$1^{}" | awk '{ c = $1 } END { print c }'
}

only=${ONLY:-all}
case "$only" in
  all) destinations=$all ;;
  github-release | google-play | testflight-ios | testflight-macos | microsoft-store | telegram)
    destinations="[\"$only\"]"
    ;;
  *) fail "Unknown destination '$only'." ;;
esac

if [ -n "${FROM_RUN:-}" ]; then
  # Send the files of an earlier run again, with the workflows of this run.
  [ "$GITHUB_REF" = refs/heads/release ] ||
    fail "Publish an earlier run from the release branch: pick release under \"Use workflow from\"."
  [ "${PUBLISH_INPUT:-}" = true ] || fail "Tick publish to send the files of run $FROM_RUN."
  [[ $FROM_RUN =~ ^[0-9]+$ ]] ||
    fail "'$FROM_RUN' is not a run number: it is the number after /runs/ in the run's address."

  info=$(gh api "repos/$GH_REPO/actions/runs/$FROM_RUN" --jq '[.path, .head_branch, .head_sha] | @tsv') ||
    fail "Found no run $FROM_RUN."
  IFS=$'\t' read -r path branch sha <<<"$info"
  [ "$path" = .github/workflows/build.yml ] || fail "Run $FROM_RUN is not a build.yml run ($path)."
  [ "$branch" = release ] || fail "Run $FROM_RUN built $branch, not release."

  VERSION=$(gh api "repos/$GH_REPO/contents/pubspec.yaml?ref=$sha" --jq .content | base64 -d |
    sed -n 's/^version: *\([0-9][0-9.]*\).*/\1/p') || VERSION=""
  [ -n "$VERSION" ] || fail "Could not read the version that run $FROM_RUN built."
  tag="v$VERSION"
  [ "$(tagged_commit "$tag")" = "$sha" ] ||
    fail "Run $FROM_RUN built ${sha:0:7}, but $tag is not tagged there, so that run did not release $tag."

  build=false
  publish=true
  from_run=$FROM_RUN
  why="Publishing the files of run $FROM_RUN ($tag) to $only; nothing is built."
else
  tag="v$VERSION"
  if [ "$GITHUB_REF" != refs/heads/release ]; then
    why="Build only: publishing is done from the release branch."
  elif [ "$GITHUB_EVENT_NAME" != push ] && [ "${PUBLISH_INPUT:-}" != true ]; then
    why="Build only: publish was not ticked."
  else
    commit=$(tagged_commit "$tag")
    if [ -z "$commit" ]; then
      # Creating a ref fails when it exists, so of two runs racing for one
      # version only one gets the tag.
      if gh api "repos/$GH_REPO/git/refs" -f ref="refs/tags/$tag" -f sha="$GITHUB_SHA" --silent; then
        commit=$GITHUB_SHA
      else
        commit=$(tagged_commit "$tag")
        [ -n "$commit" ] || fail "Could not create the tag $tag."
      fi
    fi
    if [ "$commit" = "$GITHUB_SHA" ]; then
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
fi

{
  echo "build=$build"
  echo "publish=$publish"
  echo "version=$VERSION"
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
    echo "Each upload is a job of its own. If one fails, choose **Re-run failed jobs** on this run, or re-run that job: it sends the same files again and repeats neither the builds nor the uploads that worked. If an upload job itself needs fixing, fix it, then use Run workflow on release with publish ticked, from-run ${from_run:-$GITHUB_RUN_ID} and the destination under only."
  fi
} >> "$GITHUB_STEP_SUMMARY"
