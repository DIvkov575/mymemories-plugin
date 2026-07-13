# mymemories

A Claude Code **plugin** that gives agents persistent, per-project memory backed
by one central git repo — plus a hand-invoked memory-consolidation ("dream")
skill. Install the plugin; your actual memories live in a separate **private**
git repo the plugin reads and writes.

## What it does

Claude Code auto-loads agent memory from `~/.claude/projects/<mangled-cwd>/memory/`,
one silo per project, with no central location and no version control. This
plugin inverts that: all memories live in one private git repo, and each
project's partition is *symlinked* back into the path the harness loads from.

- **Central sync** — every partition is a subdir of one private git repo. The
  SessionStart hook symlinks the current project in and pulls the repo down
  (`git pull --ff-only`, backgrounded). `/memorize` commits and pushes it up.
  Same memories on every device.
- **Lazy load** — opening project X loads only partition X's `MEMORY.md` index;
  leaf facts are read on demand, other projects' partitions aren't loaded at all.
- **Consolidation ("dream")** — a hand-invoked skill reflects on recent session
  transcripts and curates the partition (add / update / supersede / merge). It's
  deliberately non-forcing: most runs save little or nothing. See [DREAM.md](DREAM.md).

## Install

```
/plugin marketplace add DIvkov575/mymemories-plugin
/plugin install mymemories@mymemories
```

Then set up the private memories repo the plugin reads/writes (default location
`~/workplace/mymemories`; override with the `MEM_HOME` env var):

```bash
git clone <your-private-memories-remote> ~/workplace/mymemories
bash "$(/plugin root mymemories 2>/dev/null || echo ~/.claude/plugins/*/mymemories)"/install.sh
```

`install.sh` symlinks each partition listed in `~/workplace/mymemories/manifest.tsv`
into the Claude Code memory path. New projects are auto-linked by the SessionStart
hook the first time they're opened with memories.

## Contents

```
.claude-plugin/plugin.json       plugin manifest
.claude-plugin/marketplace.json  so `/plugin marketplace add DIvkov575/mymemories-plugin` works
commands/memorize.md             the /memorize command
hooks/hooks.json                 registers the SessionStart hook
hooks/session-start.sh           autolink + git pull --ff-only (backgrounded)
skills/memory-consolidation/     the hand-invoked "dream" skill
dream.py                         the two-pass propose/apply consolidator
autolink.sh                      symlink one project into the central repo
install.sh                       symlink all partitions from the manifest
format.md                        compressed/technical memory format convention
DREAM.md                         consolidation method, guards, tuning
```

## The memory format

One fact per file, with frontmatter (`name`, `description`, `type`). Only each
partition's `MEMORY.md` index auto-loads; leaf facts load lazily. See
[format.md](format.md).

## Consolidation

Invoke the skill (or run `dream.py` directly). Always dry-run first:

```bash
python3 dream.py --partition <name> --dry-run   # propose only; writes nothing
python3 dream.py --partition <name>             # apply + commit + push
```

Method, guards, and tuning are in [DREAM.md](DREAM.md). Grounded in Mem0,
Generative Agents, Reflexion, MemGPT/Letta, A-MEM, and Anthropic's memory-tool
guidance.

## License

MIT — see [LICENSE](LICENSE).
