# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the
codebase.

## Before exploring, read these

- **`GLOSSARY.md`** at the repo root: the glossary. Versioned with the repo. Use its vocabulary everywhere.
- **`Wiki/ADR-Verzeichnis.md`**: the index of every architecture decision. Read it first, then open
  the ADRs that touch the area you're about to work in as `Wiki/ADR-NNNN.md`.

This repo has **no `docs/adr/` directory**. ADRs live in the project's GitHub wiki, of which `Wiki/`
is a local clone: a repository of its own, with its own remote, excluded from this one through
`.gitignore`.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest
creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and
`/improve-codebase-architecture`) creates them lazily when terms or decisions actually get resolved.

## Where a new decision goes

Read `.claude/rules/fork.md`, section "Wo Entschiedenes hingehört", before you record a decision, a
research finding or a term, and before you name an ADR in code. It is the only place for these rules.
Claude Code loads it at session start.

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a refactor proposal, a hypothesis, a
test name), use the term as defined in `GLOSSARY.md`. Don't drift to synonyms the glossary explicitly
avoids.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language
the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR 0007 (event-sourced orders), but worth reopening because…_
