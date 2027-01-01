---
schema: result/v1
id: 20270101-determine-runner-per-run-concurrency
title: Determine-runner calls do not cancel other runs (result)
---

# Executive outcome

Each workflow run has its own determine-runner queue, so runs started together
all get a runner.

# Result

**Recommendation:** Adopt

# Outcome

Pass. Four runs started at once, with three determine calls each, finished with
12 successes and no cancellations. Calls within a run went one at a time.

# Proof

```text
HERMES_EVAL_REPO_ROOT=<origin/main archive> .../check.sh -> FAIL (group must be per run)
HERMES_EVAL_REPO_ROOT=<branch> .../check.sh -> determine_runner_per_run_concurrency_ok
```

# Manual verification

| Ran by hand | Observed | Automated check | Tier |
| --- | --- | --- | --- |
| Four dispatches at once, three calls each: runs 53161519710, 53161519724, 53161519773, 53161519955 | 12 of 12 determine jobs succeeded; no overlap within a run | F2P check.sh | live-proof |
| Cancelled consumer run on v1.2.0 | `Canceling since a higher priority waiting request for runner-determination-app- exists` | F2P rejects the shared group | live-proof (pre-fix) |

# Blocking findings

None.

# Comparison

Main: group is the workflow name plus `github.job`, which is empty when GitHub
works out the group, so all runs of a workflow share it.
Branch: group is the run id, with `queue: max`.

# Evidence and limitations

The live runs used a temporary branch whose smoke workflow called the picker
three times and had no workflow-level concurrency. Callers pinned to v1.2.0
keep the old behaviour until they move.

# Next action

Merge, release, then move the callers' pins.
