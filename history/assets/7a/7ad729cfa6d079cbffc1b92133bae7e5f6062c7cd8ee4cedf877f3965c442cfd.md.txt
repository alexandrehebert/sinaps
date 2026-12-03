# Epsilon delivery workflow and software factory

The SINAPS delivery workflow applies only to Epsilon and its delivery documentation and tooling. Use the [Epsilon plan](../../PLAN.md) for product priorities and its [production guide](../../PRODUCTION.md) for engine verification. For Foxtrot, use its [README](../../../foxtrot/README.md) and [prototype plan](../../../foxtrot/PLAN.md). The factory baseline, delivery skill, mandatory history entry and local factory verification are outside the Foxtrot workflow.

## Significant changes

A change is significant when it changes behavior, gameplay, visible output, artwork, asset placement, architecture, dependencies, build or verification tooling, CI, agent instructions, or maintained documentation. Record it before reporting completion. One coherent change can include several files and small supporting corrections; it needs one new history entry rather than one entry per file.

Conversation-only answers and generated history navigation do not create a new product change. Do not classify a functional change as trivial to bypass the history gate. If a small wording or formatting correction belongs to active work, include it in that work's entry.

## Documentation housekeeping

Typos, formatting cleanup and broken-link repairs in existing Markdown can skip a changelog entry. Use `python3 versions/epsilon/tools/factory.py verify --session <task-id> --docs-housekeeping` for that local check. For Git comparisons, add the trailer `History-Exemption: docs-housekeeping` to the head commit message. Keep the trailer in the resulting commit message when squashing an exempt change.

The declaration applies to the whole checked change. The gate permits only edits to existing Markdown files under this exception and still checks links, generated history and archive integrity. Review the diff to confirm it contains only housekeeping. Changes to documented rules or design decisions and all gameplay, animation and visual changes require a history entry.

## Complete a change

1. Read the applicable instructions and current project plan. Define the result, acceptance checks and owned file boundaries. Start a local baseline before editing so unrelated work already in the shared workspace is preserved.
2. Split independent work into distinct file ownership when delegation helps. Workers return the files changed, checks actually run and remaining limitations. The coordinator owns shared indexes, manifests and final integration.
3. Implement the bounded change. Preserve source artwork and prompts, and give new visual iterations new version names. Add a short [decision record](../../../../docs/decisions/0001-evidence-based-delivery.md) when the change establishes or replaces an architectural decision.
4. Run checks appropriate to the changed behavior. For Epsilon scripts or exports, run `versions/epsilon/tools/check_godot.sh`. Rendering changes also require native captures at the approved comparison scale. Documentation-only changes use documentation, history and factory checks.
5. Create a new [history entry](../../../../history/README.md#record-the-next-change). Snapshot the changed sources and every generated image, video and exact prompt. Record deleted paths in `removed`, and record actual commands and outcomes in `verification`. Update the current plan when progress or scope changed.
6. Build the history and pass the factory gate. Review the resulting change page, the main changelog and the evidence before reporting completion.

Run from the repository root:

```sh
python3 versions/epsilon/tools/factory.py start descriptive-session-name
# Implement and verify the change, then create its new history entry.
python3 history/tools/history.py build
python3 versions/epsilon/tools/factory.py verify --session descriptive-session-name
```

The local baseline records the state when work starts. Keep the original starting hashes throughout the task; never reset the baseline after editing to make verification pass. It is not a commit, checkout or permission to overwrite someone else's changes. Keep it local; `versions/epsilon/.factory/` is working state rather than a deliverable.

### Parallel work in a shared workspace

Prefer an isolated checkout when the relevant work is tracked by Git. When independent tasks must share a workspace, the coordinator declares owned scopes before editing:

```sh
python3 versions/epsilon/tools/factory.py start documentation-task \
  --scope 'docs/**' --scope 'tools/**'
```

Repeat `--scope` for each owned path or pattern, including related files outside the main directories. Local delta and unrecorded-file coverage checks apply to those scopes, so another task's later edits are not attributed to this delivery. Immutable snapshot checks and generated shared indexes remain global; coordinate their integration. Scope boundaries must describe the real work, not omit a related file to hide a failure.

CI has no owned scopes and checks the whole commit. A local baseline only distinguishes the state at task start; it does not automatically establish ownership of later concurrent changes. A bootstrap exception must retain the original hashes and be described in the new history entry.

## History contract

The factory gate compares the significant changed files with the baseline or Git base. Each current file must appear, with its current hash, among the artifacts of a new history entry. Editing an old entry or adding an unrelated new entry does not satisfy that requirement. A renamed file is recorded as a removed path and a new path.

Use explicit Markdown paths when snapshotting documentation. The history tool retains them as raw source attachments, keeping archived instructions outside the live documentation hierarchy. Never overwrite an old snapshot or reassign its artifact list to current bytes.

New entry metadata records verification in this form:

```json
{
  "removed": ["path/to/a-deleted-file"],
  "verification": {
    "commands": ["the exact command actually run"],
    "outcome": "What passed, failed or remains unverified."
  }
}
```

Omit `removed` when no paths were deleted. Describe the affected flow and material limitations in the entry. An encoding check proves video integrity; an engine test proves its tested invariant; neither grants artistic approval or real-device verification.

Before recording the change, check whether it makes any current Markdown guides inaccurate. Update the affected guides and snapshot them in the same history entry. For Epsilon, use the documentation map in [its scoped instructions](../../AGENTS.md#keep-the-guides-current).

## Completion evidence

Before the final response, confirm that:

- The requested result is implemented and the appropriate checks passed, or the remaining blocker is stated accurately.
- Changed sources, generated media and prompts are recorded in a new history entry; the changelog, pages and hashes are consistent.
- The current plan reflects meaningful progress and unresolved work.
- The response names the outcome, verification and material limits, with links to the useful result.

Continue authorized work without introducing an extra approval step. Commit, push and deploy only when requested. Passing this workflow does not authorize those actions.

## Local and CI checks

```sh
# Structural checks without declaring a new implementation delta.
python3 versions/epsilon/tools/factory.py verify --archive-only

# Check a review against its actual Git base.
python3 versions/epsilon/tools/factory.py verify --base BASE_COMMIT --head HEAD
```

The current repository CI configuration runs the Git base comparison across the whole commit. It checks the history contract and generated documentation without silently rebuilding files to make a check pass. The Epsilon-only scope described here applies to the documented project workflow.

### First repository adoption

The working tree already contains 82 backfilled entries and Epsilon and Zeta files that are not yet tracked by Git. When the Git base has no `history/index.json`, the first CI comparison may use those entries to cover already archived media. It still requires a new, dated delivery entry with actual verification and snapshots of previously unrecorded current code. This one-time adoption does not invent earlier dates or test results. Once the base contains the history index, normal checks require new delivery entries for the changed states.

The workflow file makes the check available after it is committed and pushed. It does not itself enable a required merge check. Repository rules must require the successful job after a real run; that remote setting is a separate activation step. GitHub explains the distinction in its [status-check documentation](https://docs.github.com/en/pull-requests/reference/status-checks).

## Incremental factory roadmap

| Phase | Deliverable and acceptance |
| --- | --- |
| 1 — delivery foundation | Shared instructions, a delivery skill, local baselines, history enforcement, immutable artifacts and a CI check configuration. Validate locally; require the remote check once the workflow is available in the repository. |
| 2 — reproducible engine work | Add selective Godot CI, pinned export templates and representative deterministic fixtures. Reproduce an export from a clean checkout before calling the build reproducible. |
| 3 — platform and artifact operations | Add appropriately sized artifact storage, real-phone checks and useful timing or failure measurements. Preserve links between a change, its build and its recorded review. |
| 4 — release operations | Define release versions, rollback evidence and authorized publishing steps after a playable release exists. Keep release permissions separate from implementation checks. |

Advance a phase when its acceptance evidence exists. Do not add an orchestration platform, dashboards or additional agent roles solely to satisfy this roadmap.

## References

The repository follows the open [AGENTS.md convention](https://agents.md/) for scoped agent instructions and uses short decision records informed by [Michael Nygard's original ADR guidance](https://www.cognitect.com/blog/2011/11/15/documenting-architecture-decisions). These are practical conventions, not a claim of formal certification.
