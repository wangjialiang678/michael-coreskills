---
name: skill-curator
description: Hermes-style background skill review — scans ~/.claude/skills/ for stale, duplicate, or drifted user-created skills, proposes archives to ~/.claude/skills/.archive/, never deletes. Triggered by /curate, /skill-curator, "整理 skills"、"清理 skill"、"skill 体检"、"curate skills". Reads usage data from ~/.claude/skills/.lru.json (populated by PostToolUse hook on Skill tool) and config from ~/.claude/skills/.curator-config.yaml. Two-phase: deterministic time-window classification + LLM content review. Hub-installed (gstack-*, lark-*, lovstudio:*) and pinned skills are always protected.
---

# Skill Curator

You are running a curator pass — a Hermes-style review of `~/.claude/skills/`. Goal: **mark stale or duplicate skills for archival**, never delete, always recoverable. Hub-installed skills (gstack-*, lark-*, lovstudio:*) and pinned skills must stay untouched.

This is a 1:1 design port of Nous Research Hermes Agent's curator (see [docs/research/2026-05-09-hermes-curator-code-analysis.md](../../../AI工作流/docs/research/2026-05-09-hermes-curator-code-analysis.md) in user's workspace for source-level reference).

## Setup

```bash
SKILLS_DIR="$HOME/.claude/skills"
LRU="$SKILLS_DIR/.lru.json"
CFG="$SKILLS_DIR/.curator-config.yaml"
ARCHIVE="$SKILLS_DIR/.archive"
mkdir -p "$ARCHIVE"
echo "skills dir: $SKILLS_DIR"
ls "$LRU" 2>/dev/null || echo "(no LRU data yet — first run will rely on mtime fallback)"
cat "$CFG"
```

If `.curator-config.yaml` is missing, create it from the template above (paste from this skill).

---

## Phase 1 — Deterministic classification (no LLM)

```bash
python3 << 'PY'
import json, os, time, sys, re
from pathlib import Path

try:
    import yaml
except ImportError:
    os.system("pip3 install -q pyyaml 2>/dev/null")
    import yaml

skills = Path.home() / ".claude" / "skills"
cfg = yaml.safe_load((skills / ".curator-config.yaml").read_text())
lru = {}
lru_path = skills / ".lru.json"
if lru_path.exists():
    lru = json.loads(lru_path.read_text())

now = int(time.time())
DAY = 86400
stale = cfg["stale_after_days"] * DAY
archive = cfg["archive_after_days"] * DAY
min_first = cfg["min_first_seen_days"] * DAY
hub_prefixes = tuple(cfg["hub_prefixes"])
pinned = set(cfg.get("pinned", []))
system_skills = set(cfg.get("system_skills", []))

buckets = {"protected_hub": [], "protected_pin": [], "protected_system": [],
           "fresh": [], "stale": [], "archive_candidate": [], "no_data_unknown": []}

for d in sorted(skills.iterdir()):
    if not d.is_dir() or d.name.startswith("."): continue
    name = d.name
    skill_md = d / "SKILL.md"
    if not skill_md.exists(): continue

    # Protection layers
    if name in pinned:
        buckets["protected_pin"].append(name); continue
    if name in system_skills:
        buckets["protected_system"].append(name); continue
    if any(name.startswith(p) for p in hub_prefixes):
        buckets["protected_hub"].append(name); continue

    # Get last_used (from LRU) or fall back to mtime
    entry = lru.get(name, {})
    last_used = entry.get("last_used_at", int(skill_md.stat().st_mtime))
    first_seen = entry.get("first_seen_at", int(skill_md.stat().st_ctime))
    age_used = now - last_used
    age_first = now - first_seen

    if age_first < min_first:
        buckets["fresh"].append(f"{name} (added {age_first//DAY}d ago)")
    elif name not in lru and age_used > stale:
        buckets["no_data_unknown"].append(f"{name} (mtime {age_used//DAY}d, never invoked via Skill tool)")
    elif age_used > archive:
        buckets["archive_candidate"].append(f"{name} (last_used {age_used//DAY}d ago)")
    elif age_used > stale:
        buckets["stale"].append(f"{name} (last_used {age_used//DAY}d ago)")
    else:
        buckets["fresh"].append(f"{name} ({age_used//DAY}d)")

print("\n=== Curator Phase 1 — Deterministic ===\n")
for k in ["protected_hub","protected_pin","protected_system","fresh","stale","archive_candidate","no_data_unknown"]:
    print(f"\n[{k}] {len(buckets[k])}")
    for n in buckets[k][:30]:
        print(f"  {n}")
    if len(buckets[k]) > 30:
        print(f"  ... +{len(buckets[k])-30} more")

# Save for Phase 2
report = skills / ".curator-last-scan.json"
report.write_text(json.dumps({k: list(v) for k,v in buckets.items()}, indent=2, ensure_ascii=False))
print(f"\nReport saved: {report}")
PY
```

---

## Phase 2 — LLM content review (only the candidates)

For skills in `archive_candidate` and `no_data_unknown` buckets:

1. Read each candidate's SKILL.md frontmatter (name + description)
2. Cross-check against `fresh` skills' descriptions — is there overlap suggesting redundancy?
3. Read 1-2 candidates fully if their description is ambiguous

**Decision rules** (Hermes pattern, copy verbatim from CURATOR_REVIEW_PROMPT):

- **DO NOT** use usage counters as evidence of value. A skill with `count: 0` may be a perfectly good skill that just hasn't been needed yet.
- **DO** look at content: is this skill a near-duplicate of another? Has its triggering context become stale (referencing files/tools that no longer exist)? Does its description still match what it does?
- **DO NOT** archive defensively. If you're not sure, leave it. Less than 5 archives in a typical run = you're being lazy. More than 30 = you're being reckless.
- **DO** propose merges, not just archives. If two skills overlap, suggest which absorbs which and why.
- **Frustration signals are first-class skill signals** — if memory files (`~/.claude/projects/*/memory/`) reveal repeated frustration with a domain, that domain probably needs a skill, not less.

## Output format (structured YAML, mandatory)

```yaml
archives:
  - skill: <name>
    reason: <one line>
    confidence: high|medium|low
consolidations:
  - absorbing: <skill-name>
    absorbed: <skill-name>
    reason: <why the merge>
notes:
  - <free-form observation about skills health>
keep_all_else: true
```

After producing the YAML, **execute the archives** (only `confidence: high`):

```bash
ARCHIVE="$HOME/.claude/skills/.archive"
TS=$(date +%Y%m%d-%H%M%S)
mkdir -p "$ARCHIVE/$TS"
for name in <list>; do
  mv "$HOME/.claude/skills/$name" "$ARCHIVE/$TS/$name"
done
echo "Archived <N> skills to $ARCHIVE/$TS/"
```

For `medium`/`low` confidence: list them in the chat output and ask user to confirm before moving.

For consolidations: don't auto-execute — propose, let user approve, then move.

## Safety net

- **Never delete** — always `mv` to `.archive/<timestamp>/`. Recoverable.
- **Pre-run snapshot** (optional, recommended for first run): `tar czf $ARCHIVE/snapshot-$TS.tgz -C $HOME/.claude skills/ --exclude=skills/.archive`
- **Dry-run mode**: if user says `/curate dry`, do Phase 1 + Phase 2 but skip the actual `mv`.

## Sub-modes

- `/curate` — full review with auto-archive of high-confidence
- `/curate dry` — report only, no moves
- `/curate <name>` — review just one skill (focused mode)
- `/curate pin <name>` — add to `.curator-config.yaml` pinned list
- `/curate unpin <name>` — remove from pinned list

## Tool constraints

- Bash freely for ls/find/grep/cat/stat/mv (within `~/.claude/skills/`)
- **Never `rm -rf`** anything under `~/.claude/skills/`. The archive dir is recoverable; rm is not.
- Edit allowed on `.curator-config.yaml` only
- Don't touch `.lru.json` (it's hook-managed)

## Notes

- LRU data accrues from PostToolUse hook on `Skill` tool — see `~/.claude/hooks/skill_lru_tracker.py`. Skills invoked before the hook was installed (2026-05-09) will show `count: 0`, hence Phase 1's `no_data_unknown` bucket.
- `mtime` fallback is unreliable — gstack and lark sync touches all SKILL.md mtimes simultaneously, making age look uniform. The LRU JSON is authoritative once it has data.
- Pin list lives in `.curator-config.yaml` — edit by hand or via `/curate pin <name>`.
