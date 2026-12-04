#!/usr/bin/env bash
#
# Exercises installers/install-pro01.sh against a stubbed launchctl and a
# temporary HOME so it can run on any machine, including CI.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT
WORK_DIR="$(mktemp -d)"
readonly WORK_DIR
trap 'rm -rf "${WORK_DIR}"' EXIT

readonly LABEL="local.server-schedulers.fetch-content-from-riverside"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

cat > "${WORK_DIR}/launchctl" <<STUB
#!/usr/bin/env bash
echo "\$@" >> "${WORK_DIR}/launchctl.log"
STUB
chmod +x "${WORK_DIR}/launchctl"

run_installer() {
  HOME="${WORK_DIR}/home" \
  LAUNCH_AGENTS_DIR="${WORK_DIR}/agents" \
  LOG_DIR="${WORK_DIR}/logs" \
  LAUNCHCTL_BIN="${WORK_DIR}/launchctl" \
    "${REPO_ROOT}/installers/install-pro01.sh"
}

run_installer >/dev/null
run_installer >/dev/null # idempotent on re-run

[[ -f "${WORK_DIR}/agents/${LABEL}.plist" ]] || fail "plist not installed"
[[ -d "${WORK_DIR}/logs" ]] || fail "log dir not created"
grep -q "^bootstrap gui/$(id -u) .*${LABEL}.plist$" "${WORK_DIR}/launchctl.log" \
  || fail "launchctl bootstrap not called"
[[ "$(grep -c '^bootout' "${WORK_DIR}/launchctl.log")" -eq 2 ]] \
  || fail "bootout should run once per install"

if command -v plutil >/dev/null; then
  plutil -lint "${REPO_ROOT}/jobs/fetch-content-from-riverside/fetch-content-from-riverside.plist" >/dev/null
elif command -v python3 >/dev/null; then
  python3 -c 'import plistlib,sys; plistlib.load(open(sys.argv[1],"rb"))' \
    "${REPO_ROOT}/jobs/fetch-content-from-riverside/fetch-content-from-riverside.plist"
fi

echo "PASS: install-pro01"
