---
id: 0008
title: consult arnim knowledge library before non-trivial work
date: 2026-09-10
status: experimental
knob: docs/experimental
target: docs/experimental/arnim-lookup.md
evidence: arnim sync healthy (535 sessions mined 09-09) and concept pages usable, but user felt no benefit because nothing ever queried it; rule makes the agent pull gotchas at task start, on errors, and when briefing subagents
review_by: 2026-09-24
tags: [knowledge,rule,arnim]
---

# consult arnim knowledge library before non-trivial work

## Why
The library is pull-only. Quality was fine (concept pages with gotchas, PR review feedback) but no workflow step ever read it, so it produced no value. The rule adds three trigger moments: task start, error seen, subagent dispatch.

## What
- `docs/experimental/arnim-lookup.md` — experimental rule injected by `hooks/inject-experimental.sh`.
- `~/.claude/commands/pr-review.md` (outside this repo) — Phase 1-5 queries arnim for past review feedback and gotchas in the PR's area.

## Links
- rms-server/sessions/arnim-zola-llm-wiki-ingestion.md (arnim ref)
