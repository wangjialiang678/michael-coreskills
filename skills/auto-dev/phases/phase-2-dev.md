# Phase 2: Parallel Development

Schedule tasks by dependency graph, develop in parallel using Worktree sub-agents or Codex, collect results.

---

## 2.1 Task Scheduling

Read `task-pool.json`, schedule in a loop:

```
while tasks with status=pending exist:
    ready = [t for t if t.status=="pending" and all deps done]
    if not ready and any in_progress → wait for current batch
    if not ready and none in_progress → error (circular dependency)
    batch = ready[:max_parallel]  # default 3
    for each task in batch: run 2.1.5 Worktree Setup
    launch in parallel, collect results, update task-pool.json
```

## 2.1.5 Worktree Setup & Baseline (per task)

Before dispatching sub-agent to a worktree:

1. **Create worktree**:
   ```bash
   git worktree add .worktrees/{task.id} -b auto-dev/{task.id} main
   ```
   Failure → retry once → if still fails, fall back to branch-only (no worktree isolation)

2. **Install dependencies** (in worktree):
   ```bash
   cd .worktrees/{task.id} && {install_command}
   ```

3. **Run baseline test** (in worktree):
   ```bash
   cd .worktrees/{task.id} && {test_command}
   ```
   - Baseline PASS → dispatch sub-agent
   - Baseline FAIL → log warning, still dispatch. Inform sub-agent: "Baseline tests fail. Only YOUR task tests need to pass."

4. **Worktree health check** (before dispatch):
   ```bash
   cd .worktrees/{task.id} && git status && test -d .git
   ```
   If check fails → trigger fallback (worktree recovery per fallbacks.md)

5. Record worktree path in task-pool.json

## 2.2 Launch Sub-Agents

Launch all tasks in the current batch **in a single message** (parallel).

### Coder = codex (default)

```bash
# Prompt via stdin. Task prompts contain quotes, backticks and newlines, and
# inline -m "..." has broken on shell escaping in practice.
cat > .claude/workflow/prompt-{task.id}.txt <<'PROMPT'
{task prompt per 2.3 template}
PROMPT

tcd start -p codex -m - -d {worktree_path} --timeout 20 --json \
  --require-commit \
  {for each file in task.files:}      --require-file {file} \
  --require-cmd "{task.verification_command}" \
  < .claude/workflow/prompt-{task.id}.txt
```

Read `job_id` from the JSON on stdout and record it in task-pool.json. Do not
grep it out of human-readable text — that is a silent drift point the moment
the wording changes.

`--require-commit` works here even though auto-dev owns the worktree: tcd
records HEAD at dispatch and acceptance asks whether it moved (tcd >= v0.6.0).

The `--require-*` flags declare the **acceptance contract** (tcd ≥ v0.5.0):
what must be true for this task to count as done. They come straight from the
task definition — `task.files` are the deliverables, `verification_command` is
the check, and `--require-commit` catches the agent that does the work and
forgets to commit. Phase 0's verdict table is the source for anything extra.

> ⚠️ **Do NOT pass `--worktree` here.** Phase 2.1.5 already created
> `.worktrees/{task.id}` on branch `auto-dev/{task.id}`, and that is the branch
> Phase 3 merges. `--worktree` makes tcd create a *second, nested* worktree and
> run Codex there on `tcd/<job_id>` instead — so every commit lands on a branch
> auto-dev never merges, Phase 3 reports "Already up to date", and the work is
> silently lost along with a leaked worktree and stash. One worktree per task,
> owned by auto-dev.

### Codex Status Polling (tcd native signals)

Poll every 30 seconds: `tcd check --json <job_id>`

| Detection | Condition | Action |
|-----------|-----------|--------|
| Not started | warnings contains `TURN0_STUCK` | Trigger fallback (switch to Claude Code) |
| Context exhausted | exit code = 2 | Mark task as blocked (task too large, needs splitting) |
| Explicit failure | state = `failed` | Decide by error field: retry or abandon |
| Working normally | exit code = 1, turn_count > 0 | Do not intervene, NO timeout |
| Provider outage / bad model | warnings contains `PROVIDER_ERROR` | Read the pane; if the API is failing, kill and re-dispatch — it will not recover |
| Turn idle | exit code = 0 | **Not** proof of completion — run `tcd verify <job_id>` |

**Key principle**: Long Codex execution is normal. Do NOT use time thresholds to judge "stuck".
Only auto-fallback on: `TURN0_STUCK` (never started) and exit code 2 (context blown).

> ⚠️ **exit 0 means the turn went idle, not that the task is done.** Codex
> spawns its own sub-agents and can return to an empty prompt mid-task (observed:
> it wrote the red-light tests, then stopped before implementing anything).
> Always check the deliverables in 2.5; if something is missing, `tcd send
> <job_id> "continue: X is not done yet"` resumes the same session — no need to
> re-dispatch.

### Coder = claude-code

```
Agent(
  subagent_type="Implementer",
  isolation="worktree",
  model="opus",
  prompt="{see 2.3 template}"
)
```

## 2.3 Sub-Agent Prompt Template

```markdown
You are a coding implementation expert. Complete the following task in this worktree.

## Task Info
- Task ID: {task.id}
- Description: {task.description}

## Tech Stack
{from workflow-state}

## File Scope
{task.files}
**Strictly only modify files within this scope. Do not modify files outside.**

## Acceptance Criteria
{task.test_criteria, listed one by one}

## Development Requirements (TDD flow, MANDATORY gates)

### Gate 1: Red Light Evidence (MUST complete before ANY implementation code)
1. Read existing test skeleton files (tests/ directory, file: {task.test_files})
2. Fill in test assertions: Replace ALL TODO placeholders with concrete assertions
3. Run tests: `{task.verification_command}`
4. **MANDATORY OUTPUT — paste the FULL test runner output showing failures**
   - Must show: test names + FAIL status + assertion error messages
   - If tests unexpectedly pass → something is wrong, investigate before proceeding
5. Only after Gate 1 evidence is produced, proceed to Gate 2

### Gate 2: Green Light Evidence (MUST complete before commit)
6. Write feature code to make tests pass incrementally
7. Run tests: `{task.verification_command}`
8. **MANDATORY OUTPUT — paste the FULL test runner output showing all tests pass**
   - Must show: test names + PASS status + summary line (e.g. "Tests: 8 passed, 0 failed")
   - NO PARTIAL RUNS — must be full test suite for this task
9. Commit: `git add {relevant files} && git commit -m "feat({task.id}): {brief}"`
10. If tests fail after implementation, analyze and fix (max 3 retries)

### PROHIBITED
- Writing ANY non-test implementation file before Gate 1 output exists
- Claiming "tests pass" without pasting full runner output
- Using words: "should work", "probably passes", "looks correct"
- Modifying anything in .claude/ or docs/ directory
- Modifying files owned by other tasks
- Installing dependencies not in PRD
- Skipping test steps and jumping to implementation
```

## 2.4 Two-Stage Code Review (after development)

After each task's sub-agent reports completion, run two sequential review stages.

### Stage A: Spec Compliance Review

Verify implementation matches task specification:

```bash
# Same stdin rule as 2.2 — review prompts contain brackets and quotes.
cat > .claude/workflow/review-a-{task.id}.txt <<'PROMPT'
SPEC COMPLIANCE REVIEW for task {task.id}.

Compare the code changes against these acceptance criteria:
{task.test_criteria, listed}

For each criterion, state: ✅ MET / ❌ NOT MET / ⚠️ PARTIAL
Output format:
[SPEC-PASS] Criterion — evidence
[SPEC-FAIL] Criterion — what's missing
[SPEC-PARTIAL] Criterion — what's incomplete

If ANY [SPEC-FAIL]: the implementing agent MUST fix before proceeding.
PROMPT

tcd start -p codex -m - -d {worktree_path} --timeout 10 \
  < .claude/workflow/review-a-{task.id}.txt
```

- ANY `[SPEC-FAIL]` → return to sub-agent for fix (counts as retry)
- ALL `[SPEC-PASS]` or `[SPEC-PARTIAL]` → proceed to Stage B

### Stage B: Code Quality Review

Verify code quality standards:

```bash
cat > .claude/workflow/review-b-{task.id}.txt <<'PROMPT'
CODE QUALITY REVIEW for task {task.id}.

Focus on:
1. Security (XSS, injection, path traversal, sensitive data exposure)
2. Logic errors (race conditions, null handling, boundary conditions)
3. Error handling completeness
4. Code consistency and readability

Output format:
[CRITICAL] Issue — file:line — must fix
[WARNING] Issue — file:line — should fix
[OK] Area checked — no issues found
PROMPT

tcd start -p codex -m - -d {worktree_path} --timeout 10 \
  < .claude/workflow/review-b-{task.id}.txt
```

- ANY `[CRITICAL]` → sub-agent must fix (counts as retry)
- `[WARNING]` → log to dev-log, fix if within retry budget
- `[OK]` only → proceed to result collection

## 2.5 Result Collection (Verification-Before-Completion)

After each sub-agent/Codex task reports completion:

1. **Verify fresh evidence exists** in sub-agent output:
   Required evidence (ALL must be present):
   - Gate 1 output (red light — test failures before implementation)
   - Gate 2 output (green light — all tests pass after implementation)
   - Stage A review result (spec compliance)
   - Stage B review result (code quality, if Stage A passed)

   **Missing ANY evidence** → task is NOT done, re-dispatch sub-agent with explicit instruction to provide missing gates

2. **File scope validation**:
   ```bash
   actual_files=$(git diff --name-only main..{branch})
   expected_files={task.files expanded to file list}
   extra_files = actual_files - expected_files
   ```
   If extra_files not empty → log warning to dev-log: "{task.id} modified out-of-scope files: {extra_files}"

3. **Independent verification** (main agent runs, NOT trusting sub-agent's claim):
   ```bash
   tcd verify {task.job_id}     # 0=complete, 1=incomplete, 2=no contract, 3=not found
   ```
   This evaluates the contract declared at dispatch — deliverable files exist,
   the verification command exits 0, the branch carries commits. It replaces
   hand-running the command, because it also catches "wrote the tests, never
   implemented" and "did the work, never committed".

   - exit 0 → task done
   - exit 1 → **not** done. `tcd verify --json` names the failing clause; feed
     that back with `tcd send {task.job_id} "continue: <clause> is not
     satisfied"` — the session resumes, no need to re-dispatch
   - exit 2 → the dispatch forgot its `--require-*` flags; fall back to running
     `{task.verification_command}` by hand and fix the dispatch
   - exit 3 → the job record is gone (someone ran `tcd clean`); re-dispatch
   - Repeated exit 1 beyond the retry budget → task failed, increment retries

4. Update task-pool.json: status → done/failed, record worktree_branch

5. **Release the Codex job** (coder=codex only):
   ```bash
   tcd kill {task.job_id}
   ```
   The tmux session stays alive for follow-ups until it is killed. Skipping this
   leaves the job marked `running` forever and the session resident — a run of
   auto-dev used to leave dozens behind. `tcd kill` will refuse to discard a
   worktree that still holds uncommitted work, which is the wanted behaviour
   here: it means the task is not actually finished. Since auto-dev owns the
   worktree (no `--worktree` on dispatch), tcd has nothing of its own to clean up.

6. Update workflow-state.json: tasks_done / tasks_failed counts

6. **Append to docs/dev-log.md** (verification log entry):
   ```
   | {timestamp} | {task.id} | {Gate1: ✅/❌} | {Gate2: ✅/❌} | {StageA: ✅/❌} | {StageB: ✅/❌} | {FileScope: ✅/⚠️} | {IndependentTest: ✅/❌} |
   ```

## 2.6 Failure Handling

- retries < max_retries_per_task → reset to pending, reschedule in next batch
- retries >= max_retries_per_task → mark blocked, continue other tasks

**Codex fallback** (per fallbacks.md):
- `TURN0_STUCK` detected → auto-kill and switch to Claude Code Agent
- exit code = 2 (context blown) → mark blocked (task needs splitting)
- Explicit failure, retry twice → still fails → switch to Claude Code Agent

## 2.7 Completion Criteria

- All tasks are either done or blocked
- If blocked tasks exist → report to user, handle per fallbacks.md

Update workflow-state.json: `phase = "phase-3"`

---

## Phase 2 Completion Checklist (all must be ✓)

- [ ] workflow-state.json phase updated to "phase-3"
- [ ] task-pool.json: all tasks are done or blocked
- [ ] tasks_done / tasks_failed counts are correct
- [ ] Each done task's worktree_branch is recorded
- [ ] Each done task has Gate 1 (red) + Gate 2 (green) evidence
- [ ] Each done task passed two-stage code review (no unresolved [CRITICAL] or [SPEC-FAIL])
- [ ] All tasks followed TDD flow (tests before implementation, verified by gates)
- [ ] dev-log.md verification table updated for each task
