#!/usr/bin/env bash
# For plan_release.sh, which sources this file: checks that FROM_RUN is a
# run of build.yml that published on this track, and sets the plan to send
# that run's files again with the workflows of this run. Needs track, only
# and the helpers of release_tags.sh.

# It reads and sets plan_release.sh's variables (only, track, build, ...).
# shellcheck disable=SC2034,SC2153,SC2154
plan_from_run() {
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
}
