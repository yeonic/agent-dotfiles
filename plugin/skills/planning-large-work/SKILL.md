---
name: planning-large-work
description: Plan and split work that is too big to review in one sitting — several decisions, several repos, or a logic change over about 200 lines. Use when the user says "계획 세우자", "작업 쪼개자", "break this down", starts a large feature or refactor, or when a change in progress turns out larger than expected.
---

# planning-large-work

Decisions made together during planning disappear when the result arrives as one
large PR: neither the user nor the reviewers can see which lines belong to which
decision. This skill keeps each decision visible by turning the plan into small
pieces that are reviewed, and usually merged, one at a time.

Apply it when the logic change will exceed about 200 lines. Count changed logic
only: leave out tests, pure moves and renames, and migrations. Below that size,
work normally.

## 1. Plan

The user breaks the high-level requirement into smaller ones. Your part is to
find what the breakdown is missing, and say it before anything is built:

- **Unclear items.** Anything you would have to guess at.
- **Refactoring that should come first.** Where making the change on the code
  as it stands would add complexity that is hard to maintain, propose the
  refactoring as its own earlier piece.
- **Gaps between items.** Where two items do not connect without work nobody
  listed, propose the piece that bridges them.
- **Contracts between repos.** When the work spans repos, settle the API shape
  and the deploy order here. Each repo gets its own list of pieces.

Give every piece the decision it carries, in one line. Aim for one decision per
piece; the line count is only the ceiling.

Order the pieces so each one can merge on its own without breaking anything:

1. refactoring that does not change behavior
2. new code that nothing calls yet
3. switching callers over
4. deleting the old code

The plan is agreed when the user confirms the list. That list is the source for
everything below.

## 2. Work

- Work on one piece at a time, and show it to the user before moving on. The
  user reads at most one piece in a sitting.
- Inside an agreed piece, proceed without re-asking. Stop when you find
  something that contradicts the plan, when the scope grows, or when the piece
  is heading past 200 lines. In that last case, propose a new split instead of
  finishing it.
- When the work spans repos, run one session per repo. A new session knows
  nothing from the planning conversation, so its brief carries the full list of
  pieces, the decisions, and the contracts between repos.

## 3. Pull requests

Follow the repo's own branch and PR conventions (branch names, PR template,
any extra PR such as one against a staging branch). This skill adds two things.

**One PR per piece, in order.** Each piece gets its own branch cut from the
up-to-date main branch, after the previous piece has merged. This needs no
long-lived branch, so the repo's normal flow applies unchanged.

Use an integration branch only when pieces cannot merge alone — a migration
that must ship with its code, or a contract change several repos must take at
once. Then the small PRs target the integration branch and one final PR takes
it to main.

Do not stack PRs on each other's branches: later PRs then show earlier pieces'
commits, and reviewers lose track of what they are reviewing.

**The task list goes in every PR body.** Reviewers need to see where this PR
sits in the whole. Copy the agreed list, mark this PR's piece, and link the
pieces that already have a PR. Link only the PR against the main branch, not
any staging or QA copy.

```markdown
## 전체 작업
- [x] first piece: <link to its main PR>
- [x] second piece: <link to its main PR>
- [ ] **third piece ← 이 PR**
- [ ] fourth piece
```

- When the work spans repos, group the list by repo.
- The list reflects the moment the PR is opened. Do not go back and edit
  earlier PR bodies when later pieces open.
- Put the decision this piece carries in the PR's "why" section.
