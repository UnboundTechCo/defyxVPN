#!/usr/bin/env bash
# CI wrapper for scripts/build_release.sh: a production build of one
# platform (the number scripts/setup/menu.sh shows for it), keeping the
# version.
#
#   .github/scripts/build_release_retry.sh 3    # Android - Google Play
#
# Runs the build again when Gradle could not download a dependency because
# the server answered 429 Too Many Requests or a 5xx error. GitHub's runners
# share addresses, and Maven Central throttles them: every failed Android
# build from 6.1.0 to 6.1.1 was a 429. Any other failure fails at once.

set -uo pipefail

choice=${1:?usage: build_release_retry.sh <platform number>}
attempts=3
log="${RUNNER_TEMP:-/tmp}/build_release_$choice.log"

for attempt in $(seq 1 "$attempts"); do
  # Answers to the script's questions: 2 = production, the platform, and
  # 4 = keep the version.
  printf '2\n%s\n4\n' "$choice" | bash scripts/build_release.sh 2>&1 | tee "$log"
  status=${PIPESTATUS[1]}
  if [ "$status" -eq 0 ]; then
    exit 0
  fi

  if ! grep -qE 'Received status code (429|5[0-9][0-9]) from server' "$log"; then
    exit "$status"
  fi
  if [ "$attempt" -eq "$attempts" ]; then
    echo "::error::A dependency server still refused downloads after $attempts attempts."
    exit "$status"
  fi
  wait=$((attempt * 120))
  echo "::warning::A dependency server refused a download ($(grep -oE 'status code [0-9]+' "$log" | head -1)). Building again in $wait seconds (attempt $((attempt + 1)) of $attempts)."
  sleep "$wait"
done
