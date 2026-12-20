#!/usr/bin/env bash
# Compares a DXcore lock with the newest DXcore its track takes. Sourced by
# plan_release.sh and update-dxcore-lock.yml.
#
# Needs DXCORE_TOKEN: a token that reads UnboundTechCo/DXcore-private.
#
# dxcore_lock_status [lock] [track] sets:
#
#   dxcore_latest   the newest DXcore the track takes: on release the newest
#                   release, such as r6.6.11; on pre-release the newest
#                   release or pre-release, such as r7.1.1-pre.2, so testers
#                   get a core before users do
#   dxcore_pinned   the release the lock pins; empty when it pins none
#   dxcore_current  true when the lock pins dxcore_latest with the SHA-256
#                   of every required asset (DXcore-macos.zip is optional)
#
# and fails when the newest release can't be read, or when a release lock
# pins a DXcore pre-release newer than the newest DXcore release. lock
# defaults to .github/dxcore.lock; track (release or pre-release) to the
# branch of GITHUB_REF, as plan_release.sh, which passes none, builds it.

dxcore_api() {
  GH_TOKEN="$DXCORE_TOKEN" gh api "$@"
}

# Of the tags on stdin, the newest rX.Y.Z or rX.Y.Z-pre.N; a release is
# newer than the pre-releases of its own version.
dxcore_newest_tag() {
  awk '/^r[0-9]+\.[0-9]+\.[0-9]+(-pre\.[0-9]+)?$/ {
    n = split(substr($0, 2), p, /[.-]/)
    printf "%d %d %d %d %d %s\n", p[1], p[2], p[3], (n == 3), (n == 3 ? 0 : p[5]), $0
  }' | sort -n -k1,1 -k2,2 -k3,3 -k4,4 -k5,5 | tail -n 1 | awk '{ print $6 }'
}

dxcore_lock_status() {
  local lock=${1:-.github/dxcore.lock} track=${2:-} hashes
  if [ -z "$track" ]; then
    track=release
    [ "${GITHUB_REF:-}" != refs/heads/pre-release ] || track=pre-release
  fi
  case "$track" in
    release)
      dxcore_latest=$(dxcore_api repos/UnboundTechCo/DXcore-private/releases/latest --jq .tag_name)
      ;;
    pre-release)
      dxcore_latest=$(dxcore_api --paginate 'repos/UnboundTechCo/DXcore-private/releases?per_page=100' \
        --jq '.[] | select(.draft | not) | .tag_name' | dxcore_newest_tag)
      ;;
    *)
      echo "::error::'$track' is no track: release or pre-release"
      return 1
      ;;
  esac
  # A release track never takes a pre-release.
  if [ "$track" = release ] && ! [[ "$dxcore_latest" =~ ^r[0-9]+(\.[0-9]+)*$ ]]; then
    echo "::error::'$dxcore_latest' is not a DXcore release tag such as r6.2.0"
    return 1
  fi
  if ! [[ "$dxcore_latest" =~ ^r[0-9]+(\.[0-9]+)*(-pre\.[0-9]+)?$ ]]; then
    echo "::error::'$dxcore_latest' is not a DXcore tag such as r6.2.0 or r6.2.1-pre.1"
    return 1
  fi
  dxcore_pinned=$(sed -n 's/^tag=//p' "$lock" | tr -d '\r')
  # A promoted pre-release may pin a DXcore pre-release that DXcore has not
  # released yet: pinning the newest release would take an older core than
  # testers had.
  if [ "$track" = release ] && [[ "$dxcore_pinned" == *-pre.* ]] &&
    [ "$(printf '%s\n%s\n' "$dxcore_latest" "${dxcore_pinned%-pre.*}" | dxcore_newest_tag)" != "$dxcore_latest" ]; then
    echo "::error::The lock pins DXcore $dxcore_pinned, a pre-release, and the newest DXcore release is $dxcore_latest, older. Release DXcore ${dxcore_pinned%-pre.*} first."
    return 1
  fi
  hashes=$(grep -cE '^DXcore-(android|ios|linux|windows)\.zip=[0-9a-f]{64}$' "$lock" || true)
  if [ "$dxcore_pinned" = "$dxcore_latest" ] && [ "$hashes" = 4 ]; then
    dxcore_current=true
  else
    dxcore_current=false
  fi
}
