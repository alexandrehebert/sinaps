# Assembled cloth appearance study — v5

Alexandre rejected the live v4 appearance. This study addresses the flat strap, detached triangle and bulky knot using a complete garment drawn on the neck before extracting any parts. It changes concept artwork and review documentation only. **The live map still runs v4, whose art is rejected.**

![Smaller assembled East and North concepts](../../source/round-61-bandana-study/assembled-cloth-v2.png)

[Earlier larger concept](../../source/round-61-bandana-study/assembled-cloth-v1.png) · [Game references and proposed production workflow](game-references-v1.md) · [Exact first prompt](../../source/round-61-bandana-study/prompt-assembled-v1.txt) · [Exact refinement prompt](../../source/round-61-bandana-study/prompt-assembled-v2.txt).

## Appearance

The triangle is a continuous side fold of the wrap, rather than a separate triangular badge. East places it against the cream flank with one upper knot opposite. North places the triangle on screen right and one left knot opposite. A curved hem, rust shadow and peach highlight suggest folded cloth. The second image shortens the flap, knot and wrap relative to the first generated version.

An independent visual review found no obvious detached triangle, duplicate knot or same-side placement in these two concepts. The wrap remains relatively thick and the gold mark conspicuous; both need judgment at game scale. The first version was visibly too large.

![Approximate small-size readability, enlarged nearest 4×](readability-nearest4x-v2.png)

This thumbnail is a 192×96 nearest-neighbor reduction of the whole generated board, enlarged 4×. It is **not** a calibrated native engine capture or a registered production sprite. [Thumbnail readback checks](thumbnail-checks-v2.json).

## Evidence and limits

The built-in image-generation tool used the current East close-up and Alexandre's straight North screenshot as edit targets. Both raw outputs, exact prompts and the original straight/bent screenshots are retained under [source](../../source/round-61-bandana-study/). [Source manifest](../../source/round-61-bandana-study/generation-manifest-v1.json).

Visual inspection covers the raw two-pose images and the reduced-size board. PNG structure/CRC/dimensions and original task runtime hashes are checked separately. [Static checks](study-checks-v1.json) · [Independent review](independent-review-v1.txt).

No game code, exported runtime sprites or settings changed. The prior Godot test results are not new evidence for this concept. Exact original anatomy/pixel preservation, other directions, registered layer extraction, motion continuity, Web and phone behavior remain unverified. Artistic acceptance remains open.

The proposed production path is to agree on the complete garment appearance first, author it through the directional poses on shared registered canvases, extract cloth layers with stable neck anchors, then inspect both turn senses in the actual renderer. The existing flexible neck remains authoritative.

