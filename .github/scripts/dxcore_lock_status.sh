#!/usr/bin/env bash
# Compares a DXcore lock with the newest DXcore release. Sourced by
# plan_release.sh and update-dxcore-lock.yml.
#
# Needs DXCORE_TOKEN: a token that reads UnboundTechCo/DXcore-private.
#
# dxcore_lock_status [lock] (default .github/dxcore.lock) sets:
#
#   dxcore_latest   the newest DXcore release, such as r6.6.11
#   dxcore_pinned   the release the lock pins; empty when it pins none
#   dxcore_current  true when the lock pins dxcore_latest with the SHA-256
#                   of every required asset (DXcore-macos.zip is optional)
#
# and fails when the newest release can't be read.

dxcore_lock_status() {
  local lock=${1:-.github/dxcore.lock} hashes
  dxcore_latest=$(GH_TOKEN="$DXCORE_TOKEN" gh api repos/UnboundTechCo/DXcore-private/releases/latest --jq .tag_name)
  if ! [[ "$dxcore_latest" =~ ^r[0-9]+(\.[0-9]+)*$ ]]; then
    echo "::error::'$dxcore_latest' is not a DXcore tag such as r6.2.0"
    return 1
  fi
  dxcore_pinned=$(sed -n 's/^tag=//p' "$lock" | tr -d '\r')
  hashes=$(grep -cE '^DXcore-(android|ios|linux|windows)\.zip=[0-9a-f]{64}$' "$lock" || true)
  if [ "$dxcore_pinned" = "$dxcore_latest" ] && [ "$hashes" = 4 ]; then
    dxcore_current=true
  else
    dxcore_current=false
  fi
}
