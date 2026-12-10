#!/usr/bin/env bash
# Install this harness into one or more agent tools.
#
# Single source of truth = this repo. Per tool:
#   claude  -> ~/.claude        (CLAUDE.md, status line) + the dotfiles plugin
#   codex   -> ~/.codex         (AGENTS.md) + the dotfiles plugin
#
# Claude Code reads the plugin from this folder. Codex copies it, so re-run
# `./install-agents.sh codex` after editing anything under plugin/.
#
# Usage:
#   ./install-agents.sh                # all available targets
#   ./install-agents.sh claude codex   # selected targets
#   DRY_RUN=1 ./install-agents.sh      # show actions only
#
# Real files are backed up to <path>.backup.<timestamp>; symlinks are replaced
# silently.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"
DRY_RUN="${DRY_RUN:-0}"

CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_DIR:-$HOME/.codex}"

PLUGIN="dotfiles@agent-dotfiles"   # names from .claude-plugin/marketplace.json

log()  { printf '\033[1;34m[install]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[err]\033[0m %s\n' "$*" >&2; }

run() {
  if [[ "$DRY_RUN" == "1" ]]; then
    printf '  DRY:'; printf ' %q' "$@"; echo
  else
    "$@"
  fi
}

# link <abs-src> <abs-dest>
link() {
  local src="$1" dest="$2"
  if [[ ! -e "$src" ]]; then err "source missing: $src"; return 1; fi
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" ]]; then
    local current; current="$(readlink "$dest")"
    if [[ "$current" == "$src" ]]; then log "ok    $dest"; return 0; fi
    log "relink $dest (was -> $current)"; run rm "$dest"
  elif [[ -e "$dest" ]]; then
    warn "backup $dest -> $dest.backup.$TS"; run mv "$dest" "$dest.backup.$TS"
  else
    log "new   $dest"
  fi
  run ln -s "$src" "$dest"
}

build_agents() {
  [[ -x "$ROOT/build.sh" ]] || return 0
  log "building agent/CLAUDE.md and agent/AGENTS.md"
  if [[ "$DRY_RUN" == "1" ]]; then echo "  DRY: $ROOT/build.sh"; else "$ROOT/build.sh"; fi
}

install_codex() {
  log "target: codex ($CODEX_DIR)"
  [[ -d "$CODEX_DIR" ]] || { warn "skip codex (no $CODEX_DIR)"; return 0; }
  link "$ROOT/agent/AGENTS.md" "$CODEX_DIR/AGENTS.md"
  run codex plugin marketplace add "$ROOT"
  run codex plugin add "$PLUGIN"
}

install_claude() {
  log "target: claude ($CLAUDE_DIR)"
  [[ -d "$CLAUDE_DIR" ]] || { warn "skip claude (no $CLAUDE_DIR)"; return 0; }
  link "$ROOT/agent/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
  link "$ROOT/statusline/statusline.sh" "$CLAUDE_DIR/statusline-command.sh"
  run claude plugin marketplace add "$ROOT"
  run claude plugin install "$PLUGIN"
}

targets=("$@")
[[ ${#targets[@]} -eq 0 ]] && targets=(claude codex)

log "ROOT=$ROOT"
[[ "$DRY_RUN" == "1" ]] && warn "dry-run mode (no changes)"
build_agents

for t in "${targets[@]}"; do
  case "$t" in
    claude) install_claude ;;
    codex)  install_codex ;;
    *) err "unknown target: $t (expected claude|codex)"; exit 1 ;;
  esac
done

log "done."
