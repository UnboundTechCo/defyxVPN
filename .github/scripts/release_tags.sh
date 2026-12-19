#!/usr/bin/env bash
# Tag and build-number lookups for plan_release.sh, which sources this file.
# Needs GH_REPO and VERSION; uses git ls-remote against origin and gh api.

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

# Whether version $1 (X.Y.Z) is above version $2.
version_gt() {
  [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" = "$1" ]
}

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
