# Phase 1: Init

Complete all preparation: PRD parsing, config selection, test plan, hooks deployment, base code commit.

> **Precondition**: Phase 0 is complete and `workflow-state.json` carries a
> `closed_loop_contract`. If not, go back to `phases/phase-0-feasibility.md` —
> starting without the feasibility gate means promising "I won't interrupt you"
> without being able to keep it.
> The test plan in 1.6 must follow Phase 0's verdict table rather than inventing
> its own acceptance criteria.

---

## 1.1 Read PRD

Read the user-provided PRD file, extract:
- Project name, tech stack, project type
- Feature list (description + acceptance criteria)
- Dependencies (which features depend on which)
- Non-functional requirements (record only, deferred to later)

## 1.2 Init Project

**New project**: Create directory + git init + base project structure (per tech stack).

**Existing project**: Check `.claude/workflow/workflow-state.json`:
- Not found → Normal init
- Found and PRD matches, phase not completed/stopped → Resume, jump to that Phase
- Found but PRD mismatch → Archive to `.claude/workflow/archive_{timestamp}/`, re-init

## 1.3 Config Selection

Confirm two options with user:

**Closed-loop verification**: Enable P0/P1 closed-loop testing?
- On (recommended) — run P0/P1 verification after merge
- Off — basic build check only

**Coder**: Who does the coding?
- Codex (default) — `tcd start` into auto-dev's own worktree (no `--worktree`; see phase-2 2.2)
- Claude Code sub-agent — Agent(isolation="worktree")

Record to `workflow-state.json` config field.

### Codex preflight (coder=codex only)

```bash
tcd --version   # must be >= 0.6.0 (caller-owned worktree acceptance)
tcd doctor      # exit 0 = pass, 1 = warnings, 2 = errors
```

`tcd doctor` reports whether each provider CLI is present and whether the pane
strings tcd matches on still hold. Every readiness and completion decision is a
substring match against upstream TUI wording, so an upstream CLI upgrade breaks
detection *silently* — the job reads as working forever or idle immediately, and
you only find out at timeout. Run it after upgrading Codex.

- exit 2 (errors) → fix before dispatching, or switch coder to Claude Code
- exit 1 (warnings) → log to dev-log.md and continue; ghost-job warnings are
  cleared by `tcd jobs`

## 1.4 Split Tasks (No-Placeholder Standard)

Split PRD features into independently developable task units.

### Key Principles
- Each task's file scope must not overlap (prevent worktree conflicts)
- Shared interfaces/type definitions committed as base in this Phase
- Lower-level modules have higher priority

### Task Description Standard

Each task in task-pool.json MUST meet the No-Placeholder standard:

```json
[{
  "id": "feat-xxx",
  "description": "Concrete description (PROHIBITED: 'implement X', 'add Y' — MUST say what, where, how to verify)",
  "files": ["src/xxx/handler.ts", "src/xxx/types.ts"],
  "dependencies": ["feat-yyy"],
  "test_criteria": [
    "POST /api/xxx returns 200 with valid payload {example}",
    "Invalid payload returns 400 with error message containing 'field required'"
  ],
  "test_files": ["tests/xxx.test.ts"],
  "verification_command": "npm test -- --testPathPattern=xxx",
  "expected_output_pattern": "Tests: \\d+ passed, 0 failed",
  "priority": 1,
  "status": "pending",
  "worktree_branch": null,
  "retries": 0
}]
```

### Prohibited in task descriptions
- "add error handling" → must specify which errors and how to handle
- "implement X" → must specify files, functions, and expected behavior
- "TBD", "TODO", "as needed", "etc."
- "improve", "optimize" without specific metric

### Merge Criteria (prevent serialization chains)
- Two tasks with strong dependency AND overlapping files → merge into one
- Trivial task (single file, single type def) → merge with most related task
- Serial dependency chain > 3 levels → re-evaluate, merge tightly coupled middle nodes
- Goal: maximize parallelism, minimize serial bottlenecks

Generate `.claude/workflow/workflow-state.json`:
```json
{
  "prd_path": "path/to/prd.md",
  "project_type": "node-ts",
  "phase": "phase-1",
  "created_at": "ISO timestamp",
  "tasks_total": 5,
  "tasks_done": 0,
  "tasks_failed": 0,
  "current_round": 0,
  "max_rounds": 3,
  "max_parallel": 3,
  "config": { "closed_loop": true, "coder": "codex" },
  "stop_conditions": { "max_retries_per_task": 3, "max_total_fixes": 10 }
}
```

## 1.5 Deploy Workflow Hooks

Create `.claude/settings.json` (create if not exists, merge hooks field if exists):

```json
{
  "hooks": {
    "Stop": [{
      "matcher": "",
      "hooks": [{ "type": "command", "command": "bash .claude/hooks/workflow-continue.sh" }]
    }],
    "PreCompact": [{
      "matcher": "",
      "hooks": [{ "type": "command", "command": "bash .claude/hooks/workflow-snapshot.sh" }]
    }],
    "SessionStart": [{
      "matcher": "compact",
      "hooks": [{ "type": "command", "command": "bash .claude/hooks/workflow-reinject.sh" }]
    }]
  }
}
```

Copy the three hook scripts from this skill's `hooks/` directory to `.claude/hooks/` and chmod +x.

## 1.6 Test Plan (Scenario-First)

### Step 1: Read Scenario Documents (MANDATORY)

Read ALL of the following (in order):
1. `docs/design/scenarios.md` (primary)
2. PRD user scenario sections
3. `docs/design/user-stories.md` (if exists)

If NO scenario document found → STOP and ask user:
"No scenario document found. Please provide scenarios.md or mark the user scenario sections in the PRD."

### Step 2: Generate Scenario Test Matrix

For EACH scenario in the document, generate:

| Scenario | Steps | Happy Path Test | Error Path Test | Boundary Test |
|----------|-------|-----------------|-----------------|---------------|
| e.g. User login | Open page → Enter → Submit → Redirect | ✅ | ✅ Wrong password | ✅ Oversized input |

### Step 3: P0 Survival Tests (4-6 items)

Generate per tech stack, each item format:
```markdown
- [ ] {Check name}
  Criteria: {Deterministic assertion, e.g.: exit code = 0}
  Suggested command: `{specific command}`
```

Typical P0: dependency install, TypeScript compile, unit tests pass, main entry loadable.

### Step 4: P1 Core Feature E2E (5-8 items)

Extract core features from PRD (max 5), convert to verifiable test items:
- Tag type: [backend] / [frontend] / [e2e] / [CLI] / [file]
- Separate criteria (locked) from suggested commands (adjustable)
- Hardware-dependent features: backend via fixtures, frontend interactions tagged [manual]

### Step 5: P1-E2E Scenario Cases (required)

**Generate end-to-end scenario test cases from scenario documents**:
1. Write E2E test cases for each complete user scenario, covering **the full flow from start to finish**
2. Each scenario test must include:
   - Complete user journey (enter → operate each step → submit → verify results)
   - Key data validation (submitted content correctness, display data correctness)
   - Error paths (network failure, invalid input, boundary conditions)
3. **No step skipping**: Scenario tests must simulate the real user's complete operation path
4. Tag all scenario cases as [scenario] type

### Step 6: Write Complete Test Code (TDD pre-requisite)

**Before Phase 2 development begins**, concrete test code files must be written:
1. Write unit test skeleton files for each task (`describe/it` blocks with `TODO` assertions)
2. Write E2E test skeleton files for scenario cases (complete test steps, key assertions as `TODO`)
3. Test files committed with base code (Phase 1.8)
4. Phase 2 sub-agents must first fill in test assertions, run tests (red), then write implementation code (green)

### Step 7: Traceability Matrix

test-plan.md must include a traceability matrix linking scenarios to tests:

| Scenario Doc Section | Test File | Test Cases | Type |
|---------------------|-----------|------------|------|
| scenarios.md §2.1 "First-time user login" | tests/e2e/login.test.ts | login-happy, login-error, login-boundary | [scenario] |
| PRD §3.2 "Data export" | tests/unit/export.test.ts | export-csv, export-json | [feature] |

Save to `docs/test-plan.md`. Initialize `docs/dev-log.md` with verification table header:

```markdown
## Phase 2: Development Verification

| Time | Task | Gate1 (Red) | Gate2 (Green) | Review A (Spec) | Review B (Quality) | File Scope | Independent Test |
|------|------|-------------|---------------|-----------------|--------------------| -----------|-----------------|

## Phase 3: Integration Verification

| Time | Action | P0 Result | P1 Result | Details |
|------|--------|-----------|-----------|---------|
```

Test skeleton files saved to project test directory (e.g., `tests/`).

### Deploy Closed-Loop Rules to Project CLAUDE.md

Append closed-loop rules section to project CLAUDE.md (don't modify existing content):
- Coding discipline: run P0+P1 after each logical unit
- Failure handling: FAIL → analyze → fix → re-verify → log to dev-log
- Verification discipline: criteria locked, commands adjustable but must log changes
- Stop conditions: single item fails ≥ 3 times, total fixes ≥ 10 → stop

## 1.8 Commit Base Code

```bash
git add -A && git commit -m "feat: project scaffold + shared interfaces + test skeletons + test plan"
```

Update workflow-state.json: `phase = "phase-2"`

---

## Phase 1 Completion Checklist (all must be ✓)

- [ ] workflow-state.json created, phase updated to "phase-2"
- [ ] task-pool.json created with No-Placeholder standard, all tasks status=pending
- [ ] Each task has: test_files, verification_command, expected_output_pattern
- [ ] Serial dependency chains ≤ 3 levels (merge criteria applied)
- [ ] 3 hook scripts deployed to .claude/hooks/
- [ ] .claude/settings.json configured with hooks
- [ ] Scenario documents read and test matrix generated
- [ ] docs/test-plan.md generated with traceability matrix
- [ ] Test skeleton files created (unit tests + E2E scenario tests)
- [ ] docs/dev-log.md initialized with verification table headers
- [ ] Base code + test skeletons committed
