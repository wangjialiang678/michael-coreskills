# Phase 0: Closed-Loop Feasibility

**Purpose**: turn "will this stop and ask me something?" from unpredictable into
**something you can compute before the run starts**.

This is where the workflow's founding assumption gets checked: *any task that can
verify itself, AI can complete without human guidance* — a task whose acceptance
the agent can evaluate on its own needs no human in the middle. Phase 0's job is
to confirm that premise actually holds for **this** PRD, and to pull the human in
**once, up front**, for the parts where it does not.

**Starting a run is a promise: I will not interrupt you again.** Starting with
open gaps breaks that promise.

> History: in v1 this was `closed-loop-test` steps 1–2 (feasibility judgement and
> environment pre-check, including the hard "external API dependency check" rule
> that refuses "I'll provide the key later"). The v2 refactor recorded removing
> the "closed-loop-test indirect reference" as "core logic inlined into phase-1",
> but only step 3 (the test plan) was inlined. Steps 1 and 2 were neither inlined
> nor replaced, which left the only surviving API-key check in Phase 3 — *after*
> merging, i.e. exactly once the user believed they could walk away.

---

## 0.1 Every acceptance criterion needs an executable verdict

For **each** acceptance criterion in the PRD, find a check the agent can run on
its own with a deterministic result:

| Criterion | Verdict type | Command / artifact | Expected | Self-verifiable? |
|---|---|---|---|---|
| Register endpoint works | exit code | `pytest tests/test_register.py` | 0 | ✅ |
| Exported video is playable | artifact probe | `ffprobe out.mp4` | duration > 0 | ✅ |
| Speech recognition accuracy is acceptable | human judgement | — | — | ❌ needs human |

Verdict types: `exit code` / `file exists or content matches` / `output matches` /
`test count passes` / `HTTP status` / `screenshot diff` / **`human judgement`
(= not self-verifiable)**.

**Rule**: a verdict must be *deterministic* — the same input yields the same
conclusion twice. "Looks right" is not a verdict.

## 0.2 Environment and credential inventory

Mark each item `ready` / `auto-installable` / `needs human`:

```
[ ] Language runtime and version
[ ] Package manager / dependencies installable
[ ] Build tooling
[ ] Test framework (unit + E2E)
[ ] E2E browsers (playwright install etc.)
[ ] External API keys / tokens        <- critical, see below
[ ] Ports free, database reachable
[ ] Mock services required
[ ] Test data / fixture assets
```

### A missing API key is a hard block

**Ask for it now. Do not accept "I'll provide it later."**

This rule comes from experience: accepting "later" meant the entire P1 suite
could not run — LLM calls and report generation all needed real credentials, and
everything built before that point had to wait anyway.

Once provided, **verify the key works** (issue one minimal real request). Do not
settle for "the config file has a line for it".

## 0.3 Closed-loop gap list

Everything marked ❌ in 0.1, plus everything marked `needs human` in 0.2 that was
not resolved on the spot. For each gap record:

- **What is missing** (which criterion, which credential)
- **What the human must do** (provide a key, grant access, judge manually,
  supply hardware or assets)
- **Consequence of not filling it**: which criteria degrade to manual residue,
  and how much of the deliverable that affects

## 0.4 Decision gate (must be explicit)

Present the gap list and have the user choose one:

| Option | Meaning | Consequence |
|---|---|---|
| **A — full closed loop** | No gaps, or gaps filled now | No interruptions after this point |
| **B — fill then run** | Gaps exist, human supplies them now | Returns to A |
| **C — accept degradation** | Gaps exist and are accepted | Those parts are excluded from automated verification and **shipped as manual residue** |

**Gaps that are neither filled nor explicitly accepted block Phase 1.**

This step **blocks** and is answered **in the current main agent**. Do not
introduce external notification channels (chat apps, email) — generality first,
so this works on someone else's machine with no private setup.

## 0.5 Output

**`docs/closed-loop-contract.md`**: the verdict table from 0.1, the gap list from
0.3, and the decision from 0.4. Phase 2 acceptance and the Phase 3 delivery report
both read from this contract.

**`workflow-state.json`** gains:

```json
{
  "closed_loop_contract": {
    "decided_at": "{timestamp}",
    "mode": "full | degraded",
    "criteria_total": 12,
    "criteria_self_verifiable": 10,
    "manual_residue": [
      { "criterion": "Speech recognition accuracy", "reason": "human judgement", "owner": "human" }
    ]
  }
}
```

`manual_residue` is carried verbatim into the Phase 3 delivery report — **manual
residue must be delivered explicitly, never quietly dropped.**

---

## Phase 0 Completion Checklist (all must be ✓)

- [ ] Every acceptance criterion has a verdict row (self-verifiable, or marked ❌)
- [ ] Environment inventory has a conclusion per item — no "TBD"
- [ ] All required API keys provided **and verified working**
- [ ] Gap list is complete
- [ ] User has explicitly chosen A / B / C
- [ ] `docs/closed-loop-contract.md` written
- [ ] `workflow-state.json.closed_loop_contract` written
- [ ] If mode=degraded, `manual_residue` is non-empty and every entry has an owner
