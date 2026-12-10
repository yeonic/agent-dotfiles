---
name: evolve-harness
description: Review a day's agent sessions to find where the agent didn't follow instructions, lost direction, or had to be corrected — then propose concrete, harness-level changes (rules, hooks, skills) that would prevent the same friction. Use when the user says "evolve the harness", "오늘 세션 회고", "review today's sessions", "하네스 진화", "agent 개선점 잡아줘", or asks what to tune in the agent setup based on recent usage.
---

# evolve-harness

Turn a day of real sessions into a short list of **harness evolutions**: changes to *this* agent's configuration that would have prevented the friction you observe. The deliverable is not "the agent should try harder" — it is a specific edit to a specific knob, justified by session evidence and framed from the model's own point of view (why did I go wrong, and what configuration would have stopped me).

Four phases. **Do not skip ahead, and do not write any file until Phase 4 is approved.**

---

## Phase 0: Know the knobs (read first, every run)

Before judging anything, load what already exists so you propose **gaps, not duplicates**. First resolve the dotfiles repo root from the plugin marketplace registration (the repo lives at a different absolute path on each machine, and Codex runs this skill from a cached copy; never hardcode `~/dev/...`):

```bash
# Claude Code
DOT="$(jq -r '."agent-dotfiles".source.path' ~/.claude/plugins/known_marketplaces.json)"
# Codex
DOT="$(codex plugin marketplace list | awk '$1=="agent-dotfiles"{print $2}')"
```

Then read:

- `$DOT/docs/integrated/*.md` — always-on rules compiled into `CLAUDE.md` / `AGENTS.md`.
- `$DOT/plugin/output-styles/korean.md` — language and conversation rules.
- `$DOT/plugin/hooks/` — deterministic gates and checks, if present.
- `$DOT/plugin/skills/*/` — reusable workflows.

If a friction is already covered by an existing rule/gate, that is itself a finding: the rule exists but **did not fire** → the problem is enforcement or salience, not absence.

### The knob map (proposals must land on one of these)

| Knob | Use when | How to apply |
|------|----------|--------------|
| `plugin/skills/<name>/` | A procedure or standard needed only for one kind of task, or a recurring multi-step task done ad hoc each time. | Add or edit the skill. Its body loads only when used. |
| `plugin/hooks/hooks.json` | A rule with no exceptions that the model can (and did) ignore; needs a hard ask/deny or an automatic check. | Add a hook entry and its script. |
| `plugin/output-styles/korean.md` + `./build.sh` | The friction is about voice, language, or response format. | Edit the style, rebuild (Codex gets it through `AGENTS.md`). |
| `docs/integrated/*.md` + `./build.sh` | A rule that applies to every session and cannot live in a skill, hook, or the output style. | Edit source, rebuild. Keep these files short. |

Bias toward the **least invasive, most reversible** knob. Prefer a skill or a hook over another always-loaded rule.

---

## Phase 1: Extract signals

Run the bundled extractor (resolve its path against this skill's directory):

```bash
python3 <skill_dir>/signals.py            # today, all projects
python3 <skill_dir>/signals.py --date YYYY-MM-DD
python3 <skill_dir>/signals.py --grep rms-server     # one project
```

It prints a compact, capped report (quotes truncated) covering: interrupts (user hit Esc), corrections/redirects, repeated instructions, frustration markers, gated-git the agent ran on its own, tool-error loops, and long unattended stretches. **Work from this report — do not read whole session files into context.**

When a flagged moment needs more context to classify, deep-read only that region: open the session file at the relevant timestamp/quote (grep for it, read a small window). Never load an entire session.

---

## Phase 2: Diagnose (LLM point of view)

For each meaningful friction cluster, classify the **root cause** — why the model behaved that way. Be honest; this is a retro on the model, written by the model.

| Cause | Signature in the sessions |
|-------|---------------------------|
| **Absent** — no rule covered it | One-off correction, novel situation, no relevant rule in Phase 0 |
| **Buried / unread** — rule existed but lost in context | Rule is in Phase 0 but in a long/old context; happened late in a big session |
| **Ambiguous** — rule existed but underspecified | Model followed a rule but interpreted it wrong; user clarifies an edge |
| **Unenforced** — text rule the model can skip | Repeated instruction, or the model did a gated thing anyway |
| **Missing capability** — no reusable path | Same multi-step task reconstructed ad hoc; tool-error loops from not knowing the command |
| **Context loss** — thread dropped | Long unattended stretch, post-compaction confusion, redoing settled work |
| **Over-eagerness / habit** — unrequested scope | Ran checks/builds/edits nobody asked for; interrupts right after a wrong move |

Rules for honest diagnosis:
- **Frequency × severity ranks it.** A redirect that recurred 4× with frustration outranks a polite one-off.
- **Separate "model was wrong" from "user changed their mind."** Only the former is a harness signal.
- **Skip noise:** session-opening task specs, skill/template injections, and the user exploring/asking questions are not failures.
- If the evidence is thin, say "weak signal" rather than inventing a rule.

---

## Phase 3: Propose (no writing yet)

Produce a ranked list. For each evolution point:

> ### N. <one-line title>  ·  cause: <taxonomy>  ·  seen ×<count>
> **Evidence:** `<session path>` @ HH:MM — "<quote>" (+ others)
> **What I did & why (model POV):** <1–2 honest sentences>
> **Proposed evolution:** <exact knob> — <what to add/change>
> **Draft:**
> ```
> <the actual rule text / hook entry / skill outline>
> ```
> **Why this knob:** <why this is the right, least-invasive lever; note if it upgrades an existing-but-unfired rule>

Then stop and ask:

> "Which of these should I apply? (nothing is committed)"

Constraints:
- Prefer **one rule per proposal**, phrased as a crisp, testable instruction with a short rationale and — where it disambiguates — one example.
- For `unenforced` causes, prefer a **hook** over yet another text rule.
- Don't propose more than the evidence supports. 2 strong proposals beat 8 speculative ones.

---

## Phase 4: Apply (only approved items)

For each approved proposal:

- **Skill:** create or edit `$DOT/plugin/skills/<name>/SKILL.md` (`$DOT` resolved as in Phase 0); keep changes small and self-contained.
- **Hook:** add the entry to `$DOT/plugin/hooks/hooks.json` and its script beside it (validate the JSON).
- **Always-loaded or language rule:** edit the `$DOT/docs/integrated/` source or `$DOT/plugin/output-styles/korean.md`, then run `$DOT/build.sh`.

Claude Code picks up plugin edits at the next session. Codex uses a copy, so run `$DOT/install-agents.sh codex` to refresh it.

Finally:
- Summarize what was written and where (paths).
- **Do not `git commit` or `git push`.** Mutating git needs separate explicit permission.

---

## Anti-patterns (avoid)

- **Restating existing rules** as if new — Phase 0 exists to prevent this.
- **"Try harder" advice** — every proposal must be a concrete config edit on a named knob.
- **Blaming the user's mind-changes** on the harness — only model errors count.
- **Reading whole sessions** — use the extractor, deep-read only flagged regions.
- **Inventing rules from one weak signal** — rank by frequency × severity; say so when weak.
- **Writing before approval, or committing anything** — Phase 4 is opt-in and never commits.
