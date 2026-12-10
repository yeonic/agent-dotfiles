# agent-dotfiles

Personal agent harness for **Claude Code** and **Codex CLI**, from a single
source of truth: always-loaded instructions are symlinked, and skills ship as
one plugin both tools install. A rule written once applies in both.

## Why multi-tool

The instruction conventions overlap enough to share one source:

| Tool | User-level instructions | Models |
|---|---|---|
| Codex CLI | `~/.codex/AGENTS.md` (native) | OpenAI |
| Claude Code | `~/.claude/CLAUDE.md` | Anthropic |

`docs/integrated/` holds the rules about how we work; the plugin's output style
holds the language and conversation rules. `build.sh` produces one file per
tool from them:

- `agent/CLAUDE.md` = `docs/integrated/*`. Claude Code gets the language rules
  from the output style, which the plugin applies automatically.
- `agent/AGENTS.md` = `docs/integrated/*` + the output style's text. Codex has
  no output styles, so its file carries the same rules inline.

What goes where:

| Kind of rule | Home |
|---|---|
| Applies to every session and cannot be found in code or tools | `docs/integrated/` |
| Voice, language, response format | `plugin/output-styles/korean.md` |
| A procedure for one kind of task | `plugin/skills/` |
| Must hold with no exceptions | a hook (none yet) |

## Layout

```
agent-dotfiles/
├── .claude-plugin/
│   └── marketplace.json   # Lists the plugin. Claude Code and Codex both read it.
├── plugin/                # The `dotfiles` plugin
│   ├── .claude-plugin/plugin.json
│   ├── output-styles/     # Language and conversation rules (Claude Code)
│   └── skills/            # Shared skills
├── agent/                 # BUILT FILES — do not edit (run ./build.sh)
│   ├── CLAUDE.md          # for Claude Code
│   └── AGENTS.md          # for Codex
├── docs/
│   ├── integrated/        # Always-loaded rules. ./build.sh concats in name order.
│   │   └── 0-*.md         # Use numeric prefixes to control order.
│   └── standards/         # Coding/testing standards (personal reference; not injected).
├── statusline/            # Claude Code status line (cwd, model, ctx%, 5h/7d, PR+CI)
│   └── statusline.sh
├── build.sh
├── install-agents.sh
└── uninstall.sh
```

## Install

```bash
./install-agents.sh                 # all available targets (claude, codex)
./install-agents.sh claude codex    # selected targets
DRY_RUN=1 ./install-agents.sh       # show actions only
CLAUDE_DIR=/tmp/c ./install-agents.sh claude   # override a target dir
```

What each target does:

| Target | Action |
|---|---|
| `claude` | Links `CLAUDE.md` → `agent/CLAUDE.md`, `statusline-command.sh` → `statusline/statusline.sh`; registers this repo as a plugin marketplace and installs `dotfiles@agent-dotfiles` |
| `codex` | Links `AGENTS.md` → `agent/AGENTS.md`; registers this repo as a plugin marketplace and installs `dotfiles@agent-dotfiles` |

- Real files are backed up to `<path>.backup.<timestamp>` before being replaced.
- Existing symlinks are replaced silently; re-running is safe.
- The plugin commands add the marketplace and the enabled plugin to each tool's
  own settings (`~/.claude/settings.json`, `~/.codex/config.toml`).

After install, day-to-day:

```bash
# add or edit an always-loaded rule, or a language rule (applies to both tools)
$EDITOR docs/integrated/NN-<topic>.md
$EDITOR plugin/output-styles/korean.md
./build.sh                   # regenerates agent/*.md (symlinks propagate)
# Claude Code / Codex: new session
```

```bash
# add or edit a skill
$EDITOR plugin/skills/<name>/SKILL.md
# Claude Code: new session or /reload-plugins (reads this folder directly)
./install-agents.sh codex    # Codex: uses a copy, so refresh it
```

## How instructions reach each tool

| Source | Claude Code | Codex CLI |
|---|---|---|
| `docs/integrated/*` | `CLAUDE.md` symlink | `AGENTS.md` symlink |
| `plugin/output-styles/korean.md` | plugin output style, applied automatically | inlined into `AGENTS.md` by `build.sh` |
| `plugin/skills/*` | plugin, read in place | plugin, copied to `~/.codex/plugins/cache` |

### Claude Code status line

`statusline/statusline.sh` (symlinked to `~/.claude/statusline-command.sh`)
renders `cwd (branch) Model [ctx:N%] [5h:N% 7d:N%] PR#N ✓/✗/●`. Claude
Code passes subscription usage **natively** in the status line stdin JSON
(`.rate_limits.five_hour/.seven_day.used_percentage`, Pro/Max only, present after
the first API response). PR + CI check counts come from `gh pr view`, cached per
branch (60s TTL) and refreshed in a detached background process so rendering
never blocks. `settings.json` already points `statusLine` at
`~/.claude/statusline-command.sh`, so install only swaps the symlink target.

## Skills

Skills live in `plugin/skills/` and reach both tools through the `dotfiles`
plugin. Plugin skills are namespaced, so `grill-me` is invoked as
`dotfiles:grill-me`.

Local-only skills in `~/.claude/skills` or `~/.codex/skills` are separate from
the plugin and left untouched.

## Uninstall

```bash
./uninstall.sh                 # all targets (claude, codex)
./uninstall.sh claude codex    # selected targets
DRY_RUN=1 ./uninstall.sh       # show actions only
```

Removes only symlinks that point back into this repo, and uninstalls the plugin
and its marketplace entry from both tools. Backups remain in place (`<path>.backup.<timestamp>`) for manual restore.

## What is NOT managed here

Runtime state, secrets, caches, or upstream-provided files, left untouched:

- `auth.json`, `mcp-oauth/`, `mcp.json`
- `*-cache.json`, `*-usage.json`, `*.log`
- `sessions/`, `bin/`, `npm/`
- `~/.claude/settings.json`, `~/.claude/commands/`
