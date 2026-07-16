---
name: auto-dev
description: "Autonomous dev workflow v2: PRD → Init → Parallel Worktree Dev → Integration Verify → Deliver. Trigger: auto-dev, /auto-dev, 自主开发, 自动开发. Requires PRD file path or content."
---

# Auto-Dev v2.1 — Router

Fully automated: PRD → Init → Parallel Worktree Dev → Integration Verify → Deliver.

## Workflow Overview

```
Phase 1: Init           → PRD parse + config + scenario-first test plan + No-Placeholder tasks + test skeletons + hooks + base commit
Phase 2: Parallel Dev   → TDD gates (red/green evidence) + Worktree baseline + Codex/sub-agents + two-stage code review + verification-before-completion
Phase 3: Integration    → Environment pre-check + merge with incremental P0 + P1/scenario verify loop + delivery report
```

**All sub-agents use Opus model (model: "opus").**

## Router Logic

1. Read `.claude/workflow/workflow-state.json`
2. **Not found** or phase=completed/stopped → Start from Phase 1
3. **Found and PRD matches** → Resume from current Phase
4. **Found but PRD mismatch** → Archive old state to `.claude/workflow/archive_{timestamp}/`, restart

**Load phase file based on phase value**:
- `phase-1` → `phases/phase-1-init.md` (relative to this SKILL.md)
- `phase-2` → `phases/phase-2-dev.md`
- `phase-3` → `phases/phase-3-verify.md`

**Always also load**:
- `checklists/safety-rules.md`
- `checklists/fallbacks.md`

Execute according to loaded Phase file. Must complete the checklist at the end of each Phase file before proceeding.

## State Files

```
.claude/workflow/
├── workflow-state.json    # Current phase, config, counters
├── task-pool.json         # Task list, status, dependencies
└── hooks/                 # Workflow hooks (deployed in Phase 1)
```

## Usage

```
/auto-dev path/to/prd.md
/auto-dev (then paste PRD content)
```

User interaction points: Phase 1 config confirmation, Phase 3 delivery report review.
Other scenarios handled automatically per fallbacks.md.
