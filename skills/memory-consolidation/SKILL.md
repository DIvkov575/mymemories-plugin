---
name: memory-consolidation
description: Consolidate ("dream over") this project's persistent memory — reflect on recent session transcripts and curate the memory partition (add durable facts, augment, supersede contradictions, merge duplicates). Use when the user asks to consolidate/curate/clean up memory, "dream", run the memory pass, or review what recent sessions should be remembered. Non-forcing: most runs propose little or nothing.
user-invocable: true
allowed-tools:
  - Bash
  - Read
---

# Memory consolidation ("dream")

Reflect on recent session transcripts and curate the current project's memory
partition using `dream.py` — a two-pass, non-forcing consolidator. It is the
local analogue of Anthropic's Claude "Dreams": an agent reviewing past sessions
to keep memory fresh instead of letting it decay.

**It is deliberately non-forcing.** The bar for saving is high; most runs should
propose little or nothing, and a run that saves nothing is a correct outcome.
Never pressure it to save more than the transcripts genuinely warrant.

## How it works (so you can explain it)

1. **PROPOSE** — a headless `claude -p` call reads recent transcripts + the
   *entire* current memory partition and emits a JSON list of edit operations
   (`ADD / UPDATE / SUPERSEDE / MERGE / NOOP`). It writes nothing.
2. **APPLY** — deterministic Python validates every op against hard guards
   (evidence required, importance floor, per-run destructive budget, soft-delete
   only, path confinement, per-partition-scoped commit) and applies survivors,
   regenerates `MEMORY.md`, then commits + pushes the memories repo.

The model plans; code executes. Nothing destructive is in the model's hands.

## Steps

1. **Always dry-run first.** Determine the partition (usually the current
   project). Run:
   ```bash
   python3 "${CLAUDE_PLUGIN_ROOT}/dream.py" --partition <partition> --dry-run
   ```
   If the user didn't name a partition, run with no `--partition` to cover all,
   or infer it from the current project. Use `--since YYYY-MM-DD` to widen the
   window if the watermark is too recent.
2. **Show the user what it proposes** — the op count, each op's type, slug/target,
   and importance. If it's all NOOP, report that plainly: nothing durable to save
   this run. Do not try to force ADDs.
3. **Apply only if the user is happy** (or explicitly asked to just do it):
   ```bash
   python3 "${CLAUDE_PLUGIN_ROOT}/dream.py" --partition <partition>
   ```
   Add `DREAM_NO_PUSH=1` in front to commit locally without pushing.
4. **Report** what was written/committed. Every run is one git commit scoped to
   the partition — reversible with `git revert`.

## Tuning (env vars, prefix the command)

| var | default | effect |
|---|---|---|
| `DREAM_IMPORTANCE_FLOOR` | `6` | lower (3–4) to save more; raise to save less |
| `DREAM_MAX_DESTRUCTIVE` | `2` | max SUPERSEDE+MERGE per partition per run |
| `DREAM_MODEL` | `sonnet` | model alias for `claude -p` |
| `DREAM_NO_PUSH` | unset | commit locally but don't push |
| `MEM_HOME` | `~/workplace/mymemories` | private memories repo |

If the user wants a looser or stricter pass, adjust `DREAM_IMPORTANCE_FLOOR`
rather than editing the prompt.

## Notes

- The proposer is a non-deterministic LLM: op count varies run to run. The
  importance floor is a hard quality gate, not a fixed count cap.
- Superseded/merged files are soft-deleted to `<partition>/.superseded/`, not
  removed — recoverable alongside the git history.
- See `DREAM.md` in the plugin root for the full method, guards, and sources.
