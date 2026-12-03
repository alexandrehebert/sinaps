# ADR 0001 — Evidence-based delivery and immutable change history

Date: 2026-11-28

Status: accepted. Epsilon’s [delivery workflow](../../versions/epsilon/docs/engineering/FACTORY.md) is scoped to Epsilon.

## Context

SINAPS has accumulated visual concepts, source artwork, engine studies and several prototypes. Its approved fixed scene, moving studies and tested behavior are different kinds of evidence. Agent instructions alone can be overlooked, and a mutable working export cannot reliably represent an older change.

Alexandre requested that significant changes always update the changelog and that the repository gradually acquire a software-factory workflow. Epsilon remains the current project; this decision does not replace its product roadmap.

## Decision

Keep the delivery workflow inside Epsilon, with concise repository guidance pointing to its version-scoped instructions and skill. Keep instructions concise and link operational details instead of duplicating them.

Require a new history entry for significant changes. The entry describes the result, records actual verification and snapshots its changed sources and generated media. Existing artifact lists and immutable bytes remain preserved. The main changelog and per-change pages are generated from the recorded metadata.

Use the same Python factory gate locally and in CI. Local sessions compare against a baseline taken before editing; CI compares against its Git base. The gate requires the changed file states to appear in new history entries and checks the archive and generated documentation. Missing or unrelated changelog work fails completion.

Declare owned scopes before local edits when independent tasks share a workspace, retaining the original baseline hashes. Those scopes isolate local change attribution and unrecorded-file coverage. Snapshot integrity and shared generated indexes remain global, and CI checks the whole commit without local scopes. Prefer an isolated checkout when the relevant state is tracked by Git.

Keep engine verification, native visual evidence, artistic approval and platform checks distinct. Choose verification according to the change rather than running the engine for every prose edit. Record architectural decisions when they establish a lasting contract, with context and consequences.

Adopt further factory capabilities incrementally, beginning with reproducible engine builds and selective CI. Configure remote required-check rules after the workflow has run in the repository. This decision does not authorize a commit, push, deployment or remote settings change.

## Consequences

- Each significant delivery carries a browsable explanation and preserved evidence, including unsuccessful or superseded studies.
- Checks can detect missing history, unrelated entries, stale generated pages and modified snapshots; they cannot determine visual quality or replace a human review.
- Starting a local session becomes part of implementation work. A forgotten baseline must be reported and recovered honestly rather than fabricated after the change.
- The archive grows with retained assets. Content deduplication limits repeated bytes; broader storage changes need their own decision when justified.
- The repository has a delivery foundation now. Reproducible exports, phone automation and release operations remain future phases until verified.

This record uses the small context–decision–consequences form described in [Documenting Architecture Decisions](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions).
