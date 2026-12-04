#!/usr/bin/env bash
#
# Installs this repo's pro01 jobs as per-user launchd agents (macOS).
# Run as the logged-in user (kd), NOT as root: LaunchAgents live under
# ~/Library/LaunchAgents and load into the user's GUI session.
#
# Overridable for testing: LAUNCH_AGENTS_DIR, LOG_DIR, LAUNCHCTL_BIN.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
readonly REPO_ROOT
readonly LAUNCH_AGENTS_DIR="${LAUNCH_AGENTS_DIR:-${HOME}/Library/LaunchAgents}"
readonly LOG_DIR="${LOG_DIR:-${HOME}/Library/Logs/server-schedulers}"
readonly LAUNCHCTL_BIN="${LAUNCHCTL_BIN:-launchctl}"
readonly LABEL_PREFIX="local.server-schedulers"
readonly PRO01_JOBS=(
  "fetch-content-from-riverside"
)

require_non_root() {
  if [[ "${EUID}" -eq 0 ]]; then
    echo "error: run as your normal user, not root (try: ${0})" >&2
    exit 1
  fi
}

install_job() {
  local job_name="$1"
  local plist_file="${REPO_ROOT}/jobs/${job_name}/${job_name}.plist"
  local target_file="${LAUNCH_AGENTS_DIR}/${LABEL_PREFIX}.${job_name}.plist"

  if [[ ! -f "${plist_file}" ]]; then
    echo "error: missing plist for job '${job_name}': ${plist_file}" >&2
    exit 1
  fi

  install -m 644 "${plist_file}" "${target_file}"
  echo "installed ${target_file}"
}

load_job() {
  local job_name="$1"
  local label="${LABEL_PREFIX}.${job_name}"
  local target_file="${LAUNCH_AGENTS_DIR}/${label}.plist"
  local domain="gui/$(id -u)"

  # bootout first so re-running the installer picks up edited plists;
  # it fails harmlessly when the job is not loaded yet.
  "${LAUNCHCTL_BIN}" bootout "${domain}/${label}" 2>/dev/null || true
  "${LAUNCHCTL_BIN}" bootstrap "${domain}" "${target_file}"
  echo "loaded ${label}"
}

main() {
  require_non_root

  mkdir -p "${LAUNCH_AGENTS_DIR}" "${LOG_DIR}"

  for job_name in "${PRO01_JOBS[@]}"; do
    install_job "${job_name}"
  done

  for job_name in "${PRO01_JOBS[@]}"; do
    load_job "${job_name}"
  done

  echo "pro01 install complete."
}

main "$@"
