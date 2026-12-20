#!/usr/bin/env bash
# Compares a DXcore lock with the newest DXcore build for a track. Sourced
# by plan_release.sh and update-dxcore-lock.yml.
#
# Needs DXCORE_TOKEN: a token that reads UnboundTechCo/DXcore-private.
#
# The release track takes only DXcore releases (rX.Y.Z). The pre-release
# track takes the newest DXcore pre-release (rX.Y.Z-pre.N) when it is a
# newer version than the newest release, and that release otherwise, so
# testers run the core that release will get next.
#
# dxcore_lock_status [lock] [track] (defaults .github/dxcore.lock, release)
# sets:
#
#   dxcore_latest   the newest DXcore build of the track, such as r6.6.11
#   dxcore_pinned   the build the lock pins; empty when it pins none
#   dxcore_current  true when the lock pins dxcore_latest with the SHA-256
#                   of every required asset (DXcore-macos.zip is optional)
#
# and fails when the newest build can't be read.

dxcore_api=repos/UnboundTechCo/DXcore-private/releases

# The highest published DXcore pre-release tag, or nothing. Drafts come
# first in the list, so it reads every page and sorts by version.
dxcore_newest_prerelease() {
  GH_TOKEN="$DXCORE_TOKEN" gh api --paginate "$dxcore_api?per_page=100" \
    --jq '.[] | select(.prerelease and (.draft | not)) | .tag_name' |
    { grep -E '^r[0-9]+(\.[0-9]+)*-pre\.[0-9]+$' || true; } | sort -V | tail -n 1
}

# Whether pre-release tag $1 (rX.Y.Z-pre.N) is a newer version than
# release tag $2 (rX.Y.Z).
dxcore_prerelease_ahead() {
  local base=${1%%-pre.*}
  [ "$base" != "$2" ] && [ "$(printf '%s\n%s\n' "${base#r}" "${2#r}" | sort -V | tail -n 1)" = "${base#r}" ]
}

dxcore_lock_status() {
  local lock=${1:-.github/dxcore.lock} track=${2:-release} hashes pre
  dxcore_latest=$(GH_TOKEN="$DXCORE_TOKEN" gh api "$dxcore_api/latest" --jq .tag_name)
  if ! [[ "$dxcore_latest" =~ ^r[0-9]+(\.[0-9]+)*$ ]]; then
    echo "::error::'$dxcore_latest' is not a DXcore tag such as r6.2.0"
    return 1
  fi
  if [ "$track" = pre-release ]; then
    pre=$(dxcore_newest_prerelease) || return 1
    if [ -n "$pre" ] && dxcore_prerelease_ahead "$pre" "$dxcore_latest"; then
      dxcore_latest=$pre
    fi
  fi
  dxcore_pinned=$(sed -n 's/^tag=//p' "$lock" | tr -d '\r')
  hashes=$(grep -cE '^DXcore-(android|ios|linux|windows)\.zip=[0-9a-f]{64}$' "$lock" || true)
  if [ "$dxcore_pinned" = "$dxcore_latest" ] && [ "$hashes" = 4 ]; then
    dxcore_current=true
  else
    dxcore_current=false
  fi
}
