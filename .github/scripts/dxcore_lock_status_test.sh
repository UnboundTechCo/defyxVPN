#!/usr/bin/env bash
# Tests dxcore_lock_status.sh with a stand-in gh that serves made-up DXcore
# releases.   bash .github/scripts/dxcore_lock_status_test.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=0

# The stand-in gh answers releases/latest with $LATEST and the release list
# with $TAGS (one per line, as the --jq filter prints them).
mkdir "$work/bin"
cat > "$work/bin/gh" << 'EOF'
#!/usr/bin/env bash
case "$*" in
  *releases/latest*) echo "$LATEST" ;;
  *releases\?per_page*) printf '%s\n' "$TAGS" ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH" DXCORE_TOKEN=test

lock() {
  {
    echo "tag=$1"
    for asset in android ios linux windows; do
      echo "DXcore-$asset.zip=$(printf '%064d' 0)"
    done
  } > "$work/lock"
}

# expect NAME WANT_LATEST WANT_CURRENT TRACK (GITHUB_REF when TRACK is "")
expect() {
  local got
  # shellcheck source=.github/scripts/dxcore_lock_status.sh
  if got=$(source "$here/dxcore_lock_status.sh" &&
    dxcore_lock_status "$work/lock" "$4" > /dev/null 2>&1 &&
    echo "$dxcore_latest $dxcore_current"); then :; else got="(failed)"; fi
  if [ "$got" = "$2${3:+ $3}" ]; then
    echo "ok   $1"
  else
    echo "FAIL $1: got '$got', want '$2${3:+ $3}'"
    failed=1
  fi
}

export LATEST=r7.1.0
export TAGS=$'r7.1.1-pre.2\nr7.1.1-pre.10\nr7.1.0\nr6.9.9\nr7.5.0-vwarp\nr7.1.1-pre.1'
lock r7.1.0
expect "release takes the newest release" r7.1.0 true release
expect "pre-release takes the newest pre-release, counting N as a number" r7.1.1-pre.10 false pre-release
lock r7.1.1-pre.10
expect "a lock on it is current" r7.1.1-pre.10 true pre-release
lock r7.0.1-pre.1
expect "a release lock on an older pre-release is not current" r7.1.0 false release

TAGS=$'r7.1.1-pre.10\nr7.1.1\nr7.1.0'
expect "a release is newer than its own pre-releases" r7.1.1 false pre-release

lock r7.1.0
GITHUB_REF=refs/heads/pre-release expect "the track follows GITHUB_REF" r7.1.1 false ""
GITHUB_REF=refs/heads/release expect "release is the default track" r7.1.0 true ""

LATEST=r7.1.1
lock r7.1.2-pre.4
expect "release won't go back from a newer pre-release" "(failed)" "" release
lock r7.1.1-pre.4
expect "release moves from a pre-release to its release" r7.1.1 false release

LATEST=r7.2.0-pre.1
expect "release refuses a pre-release as latest" "(failed)" "" release
expect "an unknown track fails" "(failed)" "" beta

exit "$failed"
