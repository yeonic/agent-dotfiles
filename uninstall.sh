#!/usr/bin/env bash
# Remove symlinks that point into this repo, and the dotfiles plugin.
# Mirrors install-agents.sh targets. Does NOT restore backups — those remain as
# <path>.backup.<timestamp> and can be restored manually.
#
# Usage:
#   ./uninstall.sh                 # all targets (claude, codex)
#   ./uninstall.sh claude codex    # selected targets
#   DRY_RUN=1 ./uninstall.sh       # show actions only

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN="${DRY_RUN:-0}"

CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_DIR:-$HOME/.codex}"

MARKETPLACE="agent-dotfiles"   # names from .claude-plugin/marketplace.json
PLUGIN="dotfiles@$MARKETPLACE"

log()  { printf '\033[1;34m[uninstall]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }

run() {
  if [[ "$DRY_RUN" == "1" ]]; then
    printf '  DRY:'; printf ' %q' "$@"; echo
  else
    "$@" || warn "failed: $*"
  fi
}

# Remove dest only if it is a symlink pointing back into this repo.
unlink_if_ours() {
  local dest="$1"
  if [[ -L "$dest" ]]; then
    local target; target="$(readlink "$dest")"
    if [[ "$target" == "$ROOT/"* ]]; then
      log "rm    $dest"
      [[ "$DRY_RUN" == "1" ]] || rm "$dest"
      return
    fi
    warn "skip  $dest (links elsewhere: $target)"
  elif [[ -e "$dest" ]]; then
    warn "skip  $dest (not a symlink)"
  fi
}

uninstall_codex() {
  log "target: codex ($CODEX_DIR)"
  unlink_if_ours "$CODEX_DIR/AGENTS.md"
  run codex plugin remove "$PLUGIN"
  run codex plugin marketplace remove "$MARKETPLACE"
}

uninstall_claude() {
  log "target: claude ($CLAUDE_DIR)"
  unlink_if_ours "$CLAUDE_DIR/CLAUDE.md"
  unlink_if_ours "$CLAUDE_DIR/statusline-command.sh"
  run claude plugin uninstall "$PLUGIN"
  run claude plugin marketplace remove "$MARKETPLACE"
}

targets=("$@")
[[ ${#targets[@]} -eq 0 ]] && targets=(claude codex)

[[ "$DRY_RUN" == "1" ]] && warn "dry-run mode (no changes)"
for t in "${targets[@]}"; do
  case "$t" in
    claude) uninstall_claude ;;
    codex)  uninstall_codex ;;
    *) warn "unknown target: $t (expected claude|codex)"; exit 1 ;;
  esac
done

log "done. backups (if any) remain at *.backup.<timestamp>."
