---
schema: goal/v1
id: 20270101-determine-runner-per-run-concurrency
title: Determine-runner calls do not cancel other runs
scope: repo
fixture_dir: evals/fixtures/github.com/hutch-fail/github-runner-then-fallback/20270101-determine-runner-per-run-concurrency
f2p_check: check.sh
p2p_check: p2p-smoke.sh
solver: none
---

# Executive overview

Several pull requests updated at the same moment must each get a runner. The
determine job's concurrency group was shared by every run of a workflow, and
GitHub keeps one waiting job per group, so a third run cancelled the second.

# Decision

A pass lets us claim the group is scoped to one workflow run and keeps every
waiting call in it. A pass does not prove that callers have moved to the
version with the fix.

# User outcome

Marking a stack of pull requests ready at once does not fail their checks.

# Scope

| Covered | Not covered |
| --- | --- |
| Group, `cancel-in-progress` and `queue` in `determine-runner.yml` | Version pins in caller repositories |
| The README inline example | Which runner the meters choose |

# Success criteria

| Criterion | What we look at |
| --- | --- |
| Runs do not share a group | Group is `runner-determination-${{ github.run_id }}` |
| Calls in one run wait, not cancel | `queue: max` with `cancel-in-progress: false` |

# Dataset

No train/test split. Hermetic checks of the workflow YAML and README.

# Grading

| Criterion | Who grades it | Why |
| --- | --- | --- |
| Concurrency shape | F2P `check.sh` | The bug is a static setting in the workflow |

# Acceptance gates

Set before the run.

| Gate | Pass | Fail |
| --- | --- | --- |
| Red on main before the fix | check exits non-zero | Already green |
| Green on branch | check exits 0 | Shared group or default queue remains |

# Limitations

The check does not run Actions. Live runs are recorded in the result file.
