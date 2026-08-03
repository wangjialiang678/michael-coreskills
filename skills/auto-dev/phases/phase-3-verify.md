# Phase 3: Integration & Verification

Merge all worktree branches, run P0/P1 verification loop, generate delivery report.

---

## 3.0 Environment Pre-Check (automatic)

> Phase 0 already did a full environment and credential inventory before the run
> started; this is a **re-check** (are dependencies still intact, is the port
> still free). **Discovering a missing API key here means Phase 0 was done
> badly** — log it to dev-log, because it means this run interrupted the user
> and broke the promise Phase 0's go-ahead made.

**Before merging and testing, automatically check the environment needed for closed-loop verification**:

```
Checks (auto-determined by tech stack):
1. Dependency integrity: node_modules / venv / go.sum up to date
2. Build tools: compiler, bundler available
3. Test framework: test runner installed (vitest/jest/playwright/pytest etc.)
4. Port availability: if service needs to start, check port is free
5. External services: if mock services needed (e.g. ASR), check mock config is ready
6. Browsers: E2E test browsers installed (playwright install)
7. Environment variables: env vars referenced in test-plan.md are set
```

- All checks pass → proceed to 3.1
- Check fails → **auto-fix** (e.g. `npm install`, `npx playwright install`)
- Auto-fix fails → STOP, report missing environment dependencies
- Log to dev-log.md: `| {timestamp} | ENV_CHECK | {passed}/{total} checks | {failed items if any} |`

## 3.1 Merge Worktree Branches (with incremental P0)

Merge to main branch in **dependency topological order**, with P0 after each merge:

```
for task in sorted_by_dependency(done_tasks):
    git merge --no-ff {task.worktree_branch} -m "merge({task.id}): {task.description}"

    # If conflict (should be none if file scopes don't overlap):
    #   Try auto-resolve → if unable, mark needs_manual_merge, skip

    # Incremental P0 (ALWAYS, regardless of closed_loop setting)
    Run P0 survival tests
    Log to dev-log.md: "| {timestamp} | merge({task.id}) | P0: ✅ PASS / ❌ FAIL | {details} |"

    if P0 FAIL:
        git revert -m 1 HEAD   # Revert this merge
        Mark task as merge_failed in task-pool.json
        Log: "{task.id} merge caused P0 failure, reverted"
        continue  # Try merging other tasks

# After all merges complete, proceed to 3.2
```

Note: `git merge --no-ff` is correct here **because auto-dev owns the worktrees** —
Phase 2 dispatches Codex without `--worktree`, so tcd never created a branch of
its own and `tcd merge` would have nothing to merge. This is not a workaround.

If you ever do dispatch with `--worktree`, the inverse holds: the work lives on
`tcd/<job_id>`, and you must use `tcd merge <job_id>` rather than raw git — that
command is also what restores the auto-stash and removes the worktree. Merging by
hand and then killing the job is how uncommitted user changes ended up stranded
in `git stash` for weeks.

If you ever use `tcd merge --squash`, note it stops before cleanup (tcd >=
v0.6.0): `git merge --squash` only stages, so you must commit before the
worktree and branch are released. It will tell you so rather than reporting a
merge that did not happen.

P0 is fast (compile + unit tests + entry loadable, ~30 seconds).

## 3.2 Verification Loop

### closed_loop = false

After all merges, do basic build check (`npm run build` / `go build` etc.), exit code=0 is pass.
Failure → fix and retry (max 3 times). All pass → proceed to delivery.

### closed_loop = true

Run P1 verification loop per `docs/test-plan.md` (P0 already done per-merge in 3.1):

```
for round in range(1, max_rounds + 1):
    update workflow-state: current_round = round

    # --- P1 Core Feature E2E ---
    Run P1 tests (feature E2E + scenario E2E)
    Log results to docs/dev-log.md:
    "| {timestamp} | P1 round {round} | {passed}/{total} PASS | {failed_test_names} |"

    if all PASS → proceed to delivery

    # --- Fix ---
    for failed_test in p1_failures:
        if this test failed >= 3 consecutive times → mark blocked, skip
        Fix (directly on main, or launch sub-agent worktree fix then merge)
        total_fixes += 1
        if total_fixes >= 10 → STOP("total fix budget exceeded")
```

## 3.3 STOP Handling

When any stop condition triggers:
1. Update workflow-state: phase = "stopped"
2. Generate stop report (reason, completed tasks, failed tests, suggestions)
3. Show to user, await decision:
   - Fix manually then say "continue" → resume verification loop
   - Abandon → clean up state

## 3.4 Delivery Report

After all verification passes, generate `.claude/workflow/delivery-report.md`:

```markdown
# Auto-Dev Workflow — Delivery Report

## Summary
- PRD: {prd_path}
- Project: {project_name}
- Config: closed_loop={closed_loop} | coder={coder}
- Total tasks: {N} | Done: {done} | Failed: {failed}
- Verification rounds: {rounds}
- Result: P0: ✅ {n}/{n} PASS | P1: ✅ {n}/{n} PASS

## Task List
| Task | Status | Files | Retries | Gate1 | Gate2 | ReviewA | ReviewB |
|------|--------|-------|---------|-------|-------|---------|---------|
| ... | ... | ... | ... | ... | ... | ... | ... |

## Verification Log
{Copy verification table from dev-log.md}

## Remaining Issues
- {List blocked tasks and tests, or "None"}

## Manual Residue (from the Phase 0 closed-loop contract)
{List every entry of workflow-state.json closed_loop_contract.manual_residue:
 the criterion / why the agent cannot verify it / who owns it.
 If there are none, write "None — this run was fully closed-loop".}
```

**Manual residue must appear in the delivery report.** Phase 0 got the user to
explicitly accept that these parts stay outside automated verification; delivery
is where that debt is handed back. Otherwise they will assume everything passed.

Update workflow-state.json: `phase = "completed"`

**Show delivery report to user.**

---

## Phase 3 Completion Checklist (all must be ✓)

- [ ] Environment pre-check passed (3.0)
- [ ] All done tasks' branches merged to main (with per-merge P0)
- [ ] P0 + P1 all PASS (closed_loop=true) or build check passed (closed_loop=false)
- [ ] Scenario E2E tests all PASS
- [ ] dev-log.md contains complete verification log
- [ ] delivery-report.md generated with full task + verification details
- [ ] workflow-state.json phase = "completed"
- [ ] Delivery report shown to user
- [ ] If Phase 0 decided `degraded`, the report lists every manual_residue entry
