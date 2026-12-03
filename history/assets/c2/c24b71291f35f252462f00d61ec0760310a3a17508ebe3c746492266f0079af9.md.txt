---
name: sinaps-delivery
description: Complete substantive SINAPS Epsilon code, art, tooling, configuration or documentation changes with verified evidence and an immutable changelog entry. Applies only to Epsilon and its delivery workflow.
---

# SINAPS delivery

For Epsilon work and changes to its delivery documentation or tooling, apply the repository's `AGENTS.md`, nearest scoped instructions and [factory workflow](../../../docs/engineering/FACTORY.md). For Foxtrot work, use the [Foxtrot prototype documentation](../../../../foxtrot/README.md).

## Start and implement

- Before edits, run `python3 versions/epsilon/tools/factory.py start <task-id>` from the repository root. Use the same session through delivery. Preserve unrelated working changes; the baseline makes them visible without attributing them to this task.
- When tasks share a checkout, declare all owned code, documentation and media with repeated `start --scope` globs before edits. Keep the original starting hashes; local scopes separate concurrent work and CI checks the full commit.
- State the intended result and acceptance checks from the current plan. Delegate independent work with distinct file ownership. The coordinator integrates shared contracts and owns history/index generation.
- Implement within the authorized scope and run checks appropriate to the changed component. Epsilon rendering changes require native evidence at the agreed camera and grid scale. Use the macOS launcher rule in `epsilon/AGENTS.md`.

## Record and verify

- After the change and relevant checks are complete, create a new `history/entries/` record. Capture every changed maintained source and generated asset using explicit paths when necessary. Preserve exact art prompts and all image/video versions. List deleted paths in `removed`.
- Record a supported date, the result and actual commands in `verification.commands` and `verification.outcome`. Add a Mermaid diagram when it clarifies a mechanism. Passing tests, art approval and platform verification have separate meanings.
- Use `python3 history/tools/history.py add` or write the entry JSON and run `build`. See [the history guide](../../../../../history/README.md#record-the-next-change) for the asset workflow. An existing entry’s snapshot bytes and artifact bindings are frozen; prose can be clarified. A new file state requires a new entry even when its working filename is reused.
- Update affected documentation and plan status, then run `python3 versions/epsilon/tools/factory.py verify --session <task-id>`. Resolve failures before reporting delivery. If a required check cannot run, report the actual limit and leave that acceptance item incomplete.
- Report the result, actual checks, material limits and new change-page link. Read-only assistance creates no entry. Do not commit, push or deploy without the user's instruction.
