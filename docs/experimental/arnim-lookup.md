# Consult the knowledge library before non-trivial work

The arnim MCP (`search_knowledge` / `read_knowledge`) holds retrospectives of
past Claude Code sessions and PRs plus synthesized concept pages. It only pays
off when consulted, so consult it at these moments:

- **Before starting a non-trivial task** in a repo it covers (rms-server,
  linq-infra, linq-workflow, ...): search with the task's concrete nouns
  (feature, file, endpoint, error string), read the top concept's gotchas
  section, and name the ref you used in one line. Skip for trivial edits.
- **When an error or unexpected behavior appears**: search the error string or
  symptom before debugging from scratch.
- **When dispatching a subagent** for such work: name the relevant concept ref
  in its prompt so it starts with context instead of none.

Search is keyword-based: prefer specific nouns over abstract phrases. If nothing
relevant comes back, say so in a few words and move on — never force a
citation.
