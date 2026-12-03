# Document Web proof builds and acceptance evidence

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r20-04-epsilon-web-proof-v1.md) · [Next change](r20-06-grid-aligned-web-arena-v2.md)

Provide the installation, build, browser-check and retained-package guide for the representative Epsilon Web proof.

Status: verified documentation. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

Document exact editor/template pins, local serving, responsive review controls, startup/retry behavior, pixel-preserving imports and desktop verification. Retain a raw Markdown snapshot of the guide separately from the frozen implementation archive.

The guide distinguishes successful desktop and cache-free source-copy checks from real-phone acceptance, artistic approval, clean-checkout reconstruction and byte reproducibility. It links the package and final evidence, and identifies earlier corrected test captures.

## Verification

Build instructions and reported counts reviewed against the retained toolchain, build/native/browser reports and package. History build and scoped factory verification pass; device and artistic acceptance remain open as described in the guide.

```sh
python3 history/tools/history.py build
python3 tools/factory.py verify --session epsilon-web-proof-v1
```

## Sources, prompts and reports

- [README.md](../assets/35/353d86e3b94331453b044a2538609c716f50f5a3c2b71b08df0decebc93d0cf4.md.txt) — [versions/epsilon/art/previews/round-19-web-proof/README.md](../../versions/epsilon/art/previews/round-19-web-proof/README.md)

## Related documentation

- [Web proof implementation and retained evidence](r20-04-epsilon-web-proof-v1.md)

## Archive record

1 source files, 1 distinct file contents. [Entry metadata](../entries/r20-05-web-proof-build-guide.json) · [Snapshot hashes and provenance](../index.json)
