# Preset Fallback Plans

These scenarios do NOT need user confirmation — execute fallback and log:

| Scenario | Fallback | Log Location |
|----------|----------|--------------|
| Codex TURN0_STUCK | `tcd check --json` warnings contains TURN0_STUCK → `tcd kill` (nothing committed yet, so it cleans), switch to Claude Code Agent | workflow-state.json |
| Codex context blown | `tcd check --json` exit code = 2 → mark task blocked (needs splitting) | task-pool.json |
| Codex explicit failure | state = failed, turn_count > 0 → retry twice → switch to Claude Code | workflow-state.json |
| Codex provider error | warnings contains `PROVIDER_ERROR` (bad model id / API outage) → kill and re-dispatch; it will not recover on its own | workflow-state.json |
| `tcd kill` keeps the worktree | Means the task left uncommitted work — inspect it, merge or salvage it, then `tcd kill --force`. Do NOT `tcd clean --force`, that deletes the only record of where the worktree is | task-pool.json |
| Single task retries exceeded | Mark blocked, continue other tasks | task-pool.json |
| P1 test failure | Auto-fix (within fix budget) | docs/dev-log.md |
| Shell escaping issues | Use temp script file instead of inline | — |
| Worktree creation fails | Retry once → fall back to branch-only (no worktree isolation) | task-pool.json |
| Worktree merge conflicts | Try auto-resolve → try `git checkout --theirs` for non-overlapping → mark needs_manual_merge | task-pool.json |
| Worktree cleanup fails | `git worktree prune` → force remove directory | — |
| Sub-agent returns unexpected format | Check worktree branch git log + run tests to determine result | — |
| Sub-agent skips TDD gates | Re-dispatch with explicit gate instructions (max 2 retries) → mark blocked | task-pool.json |

## Codex Switch Rules (tcd native signals)

Detection via `tcd check --json <job_id>` (poll every 30 seconds):

| Condition | Meaning | Action |
|-----------|---------|--------|
| warnings contains `TURN0_STUCK` | Codex never started executing | Kill → switch to Claude Code Agent |
| exit code = 2 | Context limit reached | Mark task blocked (too large, needs splitting) |
| exit code = 4 | The job itself failed (tcd >= v0.6.0; it used to return 0) | Read `error`, retry or abandon — do not treat as success |
| state = `failed`, turn_count > 0 | Codex tried but failed | Retry twice → switch to Claude Code Agent (salvage the worktree first if kill keeps it) |
| exit code = 1, turn_count > 0 | Working normally | Do NOT intervene, no timeout |
| exit code = 0 | Turn went idle — **not** proof of completion | Verify deliverables (2.5); if incomplete, `tcd send <job_id> "continue: ..."` resumes the same session |

**Key principle**: Long execution is normal. Do NOT use time thresholds.

**Always release finished jobs with `tcd kill <job_id>`.** The tmux session
stays alive for follow-ups until killed; leaving them behind is what produced
dozens of jobs stuck at `running` with runtimes measured in days.

After switching to Claude Code Agent:
1. Update config.coder in workflow-state.json
2. Log switch reason
3. All subsequent tasks in this batch use Claude Code Agent
