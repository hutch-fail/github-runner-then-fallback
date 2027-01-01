#!/usr/bin/env bash
# F2P: the determine job's concurrency group is per run and keeps every waiting call.
set -euo pipefail

root="${HERMES_EVAL_REPO_ROOT:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "HERMES_EVAL_REPO_ROOT unset" >&2; exit 1; }

# Use this checkout's assertion, so an older tree fails on its workflow and not
# on a missing test file.
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "${here}/../../../../../.." && pwd)"
bash "${repo}/tests/assert_determine_runner_yml.sh" "${root}"

echo determine_runner_per_run_concurrency_ok
