---
name: writing-documents
description: Use when asked to write or draft a document others will read — a PRD, design spec, RFC, issue or PR comment, ADR, review note, report, Slack share-out, or similar prose artifact.
---

# Writing Documents

## Overview

A document is read by people who weren't in the conversation that produced it.
Write so a cold reader understands it: plainly, with the reasoning kept — not
compressed into dense jargon.

## 1. Pick the document type

The type is the document's **shape** (what the content is), not where it's
posted. A request often names both — "write this up as an ADR and post it as a
GitHub issue." The shape word (ADR / PRD / design doc / spec) picks the type; the
destination (a GitHub issue, a PR, a file) is only where it goes and does not
change the type. So "post it as an ADR to a GitHub issue" → ADR shape, posted to
an issue — not the proposal-comment shape.

Infer the type from context. If a shape is named or clear, proceed — don't ask.
Ask only when no shape is named and context leaves it genuinely ambiguous.

| Type | Use for | Template |
|---|---|---|
| PRD | product/feature requirements: problem, goals, scope | `templates/prd.md` |
| Design spec | technical design before building: alternatives, trade-offs | `templates/design-spec.md` |
| ADR | one architecture decision, recorded immutably | `templates/adr.md` |
| Decision material | data or investigation that sets up one or more decisions for others to make: options, trade-offs, a recommendation, and the evidence behind them | `templates/decision-material.md` |
| Proposal / decision comment | a decision or proposal posted to a thread, when **no formal shape above is named** | `templates/proposal-comment.md` |

For anything not in the table, write it with the tone and readability rules
below — don't force-fit a template.

## 2. Draft from the template

Fill the template's sections. Drop sections that don't apply; don't pad to fill
them. The template scaffold (headers) stays in English; write the **content** in
the working language — Korean by default, per the Language standards.

## Tone & manner — what a good document IS

A recipe for the finished shape, not a list of don'ts.

- **Stands alone.** Anything a third party will read — a report, PR body,
  issue, document, review comment — must be readable with zero session context.
  Every reference must resolve *within* the artifact itself: no option numbers
  or labels from the conversation ("Option B에서 말한"), no symbols or item
  numbering coined during the session (①, "항목 3"), no chapter/section numbers
  that exist only in an earlier message, no "앞서 논의한 대로". Re-state the
  referent in the artifact's own text. Before delivering, scan once for any
  reference a cold reader would have to ask about. (Same principle as the "no
  session-local jargon" rule for code comments.)
- **Self-explaining, but only for real terms.** Define genuine jargon,
  acronyms, and API names (KQL, ADR) in a short clause at the point they first
  appear, so a reader who wasn't there still follows (same bar as the
  term-tagging rule in the Communication standards). Don't dress a plain phrase
  up as a term: if a phrase already reads plainly, it needs no "this means…"
  preamble. A definition is a few inline words, not a standalone sentence
  opening the section.
- **Decision and reason, balanced.** State what was decided *and* why — both.
  Not a bare conclusion, not rambling rationale.
- **Plain words over jargon.** Don't reach for a technical term to compress;
  the ordinary word reads faster. Density is not brevity — a noun-stack is
  short to write and slow to read.
- **Concise by default, but explain the earned parts.** Keep it tight — except
  any point that was clarified, questioned, or argued during the conversation
  with the requester. Those earned their attention; carry that explanation into
  the document instead of compressing it back out.
- **Meaning first, symbol in parentheses.** When a set, group, or option gets a
  short label (A, B, C, Option 1), write what it is first and put the label in
  parentheses: "orders from returning customers (A)", not "A". Never let a bare
  symbol stand in for the thing in running text, headings, or diagram labels.
- **Cut what doesn't change the reader's decision or understanding.** For each
  section ask: if this were gone, would the reader decide or understand
  anything differently? If not, drop it. Prefer a number that informs the
  judgment now over a description of what might be done later.
- **State the counting unit with every count.** Say what one item is (one email
  record vs. one parent group, archived items included or not) and how
  duplicates were collapsed (e.g. by a source ID). The same number means different things under
  different units, and readers will assume the wrong one.

## Readability — how it lands on the page

Content can be right and still read badly. Two things decide that: how the
destination renders your line breaks, and whether the page has visual structure.

**Never hard-wrap paragraphs. Write one paragraph as one line.**

Some destinations join soft line breaks into a flowing paragraph; others render
every newline as a literal line break. You usually cannot tell by looking at the
source, and getting it wrong turns a document into a ragged left-hugging column
with no visible paragraph boundaries.

| Destination | Single newline inside a paragraph |
|---|---|
| GitHub issue / PR / comment | rendered as a **line break** — hard-wrapping breaks the layout |
| Markdown file in a repo, most static renderers | joined into one paragraph |
| Slack, chat surfaces | rendered as a line break |

Writing one paragraph per line is correct everywhere, so do that by default —
including in files, where it also keeps diffs to the paragraph that actually
changed instead of reflowing a whole block.

**Give the page structure.** A wall of prose reads slowly no matter how good the
sentences are.

- Bullets are the default unit, not paragraphs. One fact per bullet; detail
  goes in a nested bullet. Use a prose paragraph only where splitting into
  bullets would break the line of reasoning. Summaries are always bullets.
- Blank line between every block. That is the only paragraph separator that
  survives both rendering modes.
- A comparison with enumerable facts goes in a table, with the reasoning in
  bullets around it — not stuffed into the cells.
- A flow, command sequence, directory tree, or sample payload goes in a code
  block, never in prose.
- A section that runs past roughly a screen without a heading, list, table, or
  code block needs one.
- Headings are short descriptive names for the section ("Data sources",
  "Option comparison"), not sentences summarizing its conclusion. The conclusion
  goes in the section's first bullet.

**Keep the heading language consistent.** Don't mix English and Korean headings
in one document — either the template scaffold stays English throughout, or the
whole outline is translated. Half-and-half reads as an unfinished draft.

**On GitHub, add breathing room before headings.** GitHub's default heading
margins are tight, so section boundaries don't register while scrolling. Put a
`<br/><br/>` line before every top-level section heading and a single `<br/>`
before each subheading, separated from the heading by blank lines.

**Never three or more `<br/>` in a row.** Two is the ceiling. More than that
reads as a gap in the document rather than a section break, and it pushes the
next heading off the fold for no gain.

This is a GitHub-only measure — `<br/>` is HTML, not Markdown, so a renderer
that doesn't allow inline HTML will show the tag as literal text. Skip it for
files whose destination doesn't render HTML, and never put it inside a code
fence.

## Slack share-outs

Use a short, descriptive title such as `[주제 공유] 내용` and write in Korean
습니다체. Organize the message with short section headings and bullets. For an
investigation, start with why it was done and what it was meant to answer, then
give the criteria or findings (use a table when it helps compare them), explain
where to look in any attachment, and end with the specific questions for
discussion. Match the title to what was actually examined and keep the sections
relevant to the message.

## 3. Finalize — review before publishing

When the requester moves to confirm/finalize the draft (e.g. "확정하자",
"let's ship it", "post it"), then BEFORE publishing, dispatch a subagent to
review the document on two lenses — **facts** (hallucinations, unsupported
claims, overstated certainty) and **shape** (thin sections, examples not in code
blocks, places a table or diagram would read faster, manufactured "term:"
definitions). Use `document-review-prompt.md`, passing it the draft and the
context/sources the draft was built from. Fix what it surfaces, then publish.

A fresh subagent catches both, because the author is blind to their own
fabrications and their own bloat. This is a gate at finalize time — not a pass on
every draft.

## Common mistakes

- Compressing reasoning into noun-stacks ("server-side filtering", "byte
  invariant") and calling it done — opaque to a cold reader.
- Stating a conclusion with no why, or why with no conclusion.
- Thin sections that don't earn their place; examples buried in prose instead of
  a code block.
- Paragraphs where bullets would do; headings written as conclusion sentences.
- Bare labels (A, B − C) the reader has to look up; counts with no unit.
- Publishing a factual or external-facing document without the adversarial pass.
