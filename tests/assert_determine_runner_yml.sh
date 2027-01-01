#!/usr/bin/env bash
# Assert the determine job's concurrency group cannot cancel another run's job,
# or another call in the same run.
set -euo pipefail

ROOT="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
f="${ROOT}/.github/workflows/determine-runner.yml"
readme="${ROOT}/README.md"
[[ -f "$f" ]] || {
  echo "missing .github/workflows/determine-runner.yml" >&2
  exit 1
}

# Lines of each `concurrency:` block, without comments.
blocks() {
  awk '
    /^[[:space:]]*#/ { next }
    { match($0, /^ */); ind = RLENGTH }
    inside && NF && ind <= base { inside = 0 }
    /^ *concurrency:[[:space:]]*$/ { inside = 1; base = ind; next }
    inside { print }
  ' "$1"
}

check() {
  local file="$1" name="$2" block
  block="$(blocks "$file")"
  # shellcheck disable=SC2016 # literal GitHub expression
  grep -Eq '^ *group: runner-determination-\$\{\{ github\.run_id \}\}$' <<<"$block" || {
    echo "${name}: group must be runner-determination-\${{ github.run_id }} (one queue per run)" >&2
    exit 1
  }
  grep -Eq '^ *cancel-in-progress: false$' <<<"$block" || {
    echo "${name}: cancel-in-progress must be false" >&2
    exit 1
  }
  grep -Eq '^ *queue: max$' <<<"$block" || {
    echo "${name}: queue must be max (the default cancels a third call in one run)" >&2
    exit 1
  }
  if [[ "$(grep -Ec '^ *group:' <<<"$block")" -ne 1 ]]; then
    echo "${name}: expected exactly one concurrency group" >&2
    exit 1
  fi
}

check "$f" determine-runner.yml
check "$readme" "README.md inline example"

echo determine_runner_yml_ok
