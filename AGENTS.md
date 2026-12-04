# Working in SINAPS

## Project version

- Foxtrot is the current version. Use it by default for version-specific requests and follow any version the user explicitly names.
- Use the selected version’s README, plan and nearest `AGENTS.md` under [`versions/`](versions/README.md).
- Version-specific code, art, plans, tools and delivery workflows belong inside their version folder. Epsilon’s factory workflow applies only to Epsilon and its delivery tooling.

## Shared repository material

- Keep the immutable project history, shared artwork/reference assets, repository overview, this guidance, contribution overview, and GitHub configuration at the root. Keep shared decision records in `docs/decisions/`; each record states its affected version.
- Preserve previous versions, exact source artwork and prompts, immutable history, and changes from other tasks. Commit, push, deploy and send external messages only when requested.
- User instructions take precedence. Apply the nearest version-scoped `AGENTS.md` in addition to these repository rules.

## Repository checks

- The history archive is shared. Its guide is [`history/README.md`](history/README.md). Run `python3 -m unittest discover -s history/tools -p 'test_*.py'` for history tooling.
- For Epsilon only, use its [delivery skill](versions/epsilon/.agents/skills/sinaps-delivery/SKILL.md) and [factory workflow](versions/epsilon/docs/engineering/FACTORY.md).
- GitHub workflow files remain at `.github/workflows/` because GitHub requires that location.

## Version-specific verification

- For Foxtrot, keep Codex-initiated Godot runs headless unless the user explicitly asks for a visible editor or game window. See [Foxtrot's verification instructions](versions/foxtrot/AGENTS.md) for checks that require rendering.
- For Epsilon and Foxtrot, run every Godot invocation outside the restricted sandbox on the first attempt. This includes editor launches, previews, captures, tests, imports, exports and scripts that start Godot. Use the version’s documented launcher and check logs before reporting success.
