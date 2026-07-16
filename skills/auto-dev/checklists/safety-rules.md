# Per-Phase Rules (must read every phase)

These rules apply in every Phase and must be followed:

## Must Ask User
- Skip an entire Phase
- Architecture or design changes
- All tasks blocked
- Total fix budget exceeded (directional problem)

## State Discipline
- **Immediately** write workflow-state.json on every Phase transition
- Update task-pool.json on every task status change
- Must complete the Phase file's end checklist before proceeding

## Stop Conditions
- Single task max retries: 3
- Total fix budget: 10
- Same test fails 3 consecutive times → stop that item
- Max verification rounds: 3 (Phase 3)
- Cross-test oscillation: track test pass/fail history across rounds (matrix: test × round).
  If fixing test_A causes test_B to flip PASS→FAIL, increment oscillation counter for (A, B).
  Same (A, B) pair oscillates ≥ 2 rounds → mark both as "oscillating", stop fixes.
  Report: "{test_A} and {test_B} are oscillating. Manual investigation needed."

## TDD Gate Rule (Phase 2)
- Sub-agent output that lacks Gate 1 (red light evidence) or Gate 2 (green light evidence) → task is NOT done, must re-dispatch
- Main agent must VERIFY gate evidence exists in sub-agent output before marking any task done
- Gate evidence must contain FULL test runner output (not summaries or claims)
- If sub-agent skips TDD gates after 2 re-dispatches → mark task blocked, report to user

## Verification-Before-Completion Rule (Phase 2 + Phase 3)
- NO task can be marked "done" without fresh verification evidence
- "Fresh" means: executed during THIS sub-agent session, not cached or from previous runs
- Main agent must independently re-run tests (`{verification_command}`) — never trust sub-agent output alone
- Prohibited language in completion claims: "should", "probably", "seems to", "likely"
- All verification results must be logged to docs/dev-log.md with timestamps
- Check the ACTUAL command exit code / test report (e.g. JUnit XML), NOT a piped `tail`/`grep` line — `$?` after a pipe is the pipe's last stage, and a green-looking log line ≠ a passing test.
- Verification must be FALSIFIABLE: use real/representative inputs (no mock that short-circuits the unit under test; no silent/empty input), and assert OUTPUT CONTENT against a known oracle. A test that stays green when the feature is deliberately broken is invalid — that is exactly what the TDD Gate-1 red-light proves (see `closed-loop-test` skill).

## Parallel-Worktree Completion & Safety (Phase 2)
- **Completion signal = a NEW commit on the worktree's branch** (a durable artifact), NOT the orchestrator's runtime status. Runtime status flaps (idle↔working) and mislabels killed jobs as "failed"; poll the branch (`git log <branch>` / HEAD ≠ start-base), not the status.
- **Secure before destroy**: NEVER kill/remove a worktree (or its driver job) before its work is committed. Sub-agents often finish the work but skip the final `git commit`, or hang on a self-spawned reviewer. If so, the main agent commits from the worktree itself, THEN merges. Removing a worktree discards uncommitted changes permanently.
- **A committed branch survives worktree removal**: if a worktree was already destroyed, the commit on its branch still exists — recover via `git merge <branch>` (check `git branch -a` / `git fsck` BEFORE declaring work "lost").
- **Beware completion races**: a single HEAD/status read can land mid-commit. Re-check a poll later before concluding "not done" or "lost" — never act destructively on one instantaneous read.
