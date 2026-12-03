# Motion v3: growth texture correction, intermediate recording

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r18-02-motion-v2.md) · [Next change](r18-04-motion-v4.md)

Anchor existing scales during growth and expose two cells of resumed tail movement.

Status: intermediate study. Change date: 2026-11-28.

Date follows the recorded implementation session. Motion studies remain separate from artistic approval of the fixed arena.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The previous tail hold let the body texture advance, making skin slide past a stationary tip. Tail-relative coordinates now anchor the old body during its one-cell growth interval.

The study moves at 72 px/s and extends for 96 px after growth so the tail visibly resumes. This internal output is preserved before the follow-up body-relative digestion correction in v4.

## Videos

### motion-v3.mp4

<video controls preload="metadata" src="../assets/0f/0f4e062d2ff220e75d6e2edb0c44659c8ab2356f8fd15429fef8fa42011b8f1d.mp4" poster="../assets/b2/b2725bfa9070b3dde6711f11f070d943672cb53400460a1f27656ea3d6bbed09.png"></video>

[Open video](../assets/0f/0f4e062d2ff220e75d6e2edb0c44659c8ab2356f8fd15429fef8fa42011b8f1d.mp4)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v3.mp4](../../versions/epsilon/art/previews/round-18-motion/motion-v3.mp4)

## Images and artwork

### motion-complete-v3.png

![motion-complete-v3.png](../assets/be/bec61048387c8a865b10c793028716f0168b8e355a61056d20937909ba5e2d70.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-complete-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-complete-v3.png)

### motion-contact-v3.png

![motion-contact-v3.png](../assets/e0/e0e1f016607bd18bce1ece54bee795ddb36830d377de411898e76527d5ea3365.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-contact-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-contact-v3.png)

### motion-digestion-v3.png

![motion-digestion-v3.png](../assets/02/028d3d1b177a086e4b3eb7b53bb3588619f40a384737ca522a8263379e757cda.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-digestion-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-digestion-v3.png)

### motion-growth-early-v3.png

![motion-growth-early-v3.png](../assets/13/13b9558bd79a64eccda53f1ea6f5eeeef96aac89a910ce7295137ceac73b7bbe.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-early-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-early-v3.png)

### motion-growth-late-v3.png

![motion-growth-late-v3.png](../assets/6b/6b7ff48229d2d9ebac56eda76312995fccb94854259ef237e4d0956e6b5b31d6.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-late-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-late-v3.png)

### motion-resumed-v3.png

![motion-resumed-v3.png](../assets/eb/ebaed82b36ab74dbd56f822a05cacdfd3fa9ac6b323e0044860f7474cbe5a14b.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-resumed-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-resumed-v3.png)

### motion-start-guides-v3.png

![motion-start-guides-v3.png](../assets/79/79ec459cddad30fe540c4db0b4618ec56013a37715072e0e4698866583f922ac.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-guides-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-guides-v3.png)

### motion-start-v3.png

![motion-start-v3.png](../assets/dd/ddce1ee4180323a4a2930749cb892e9e4060fae024c95d423429963ead64ed65.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-v3.png)

### motion-travel-end-v3.png

![motion-travel-end-v3.png](../assets/cd/cd4cfa013c97f5a9c9909e8fa08c8cc483dd9d6415a7a437d65952a2fec82ca4.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-travel-end-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-travel-end-v3.png)

### motion-turn-guides-v3.png

![motion-turn-guides-v3.png](../assets/34/34e584aa8eb661a39ef7d8bc12334b04ca8eacf869847689e1a79442db5ee55f.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v3.png)

### motion-turn-v3.png

![motion-turn-v3.png](../assets/4c/4ced8706ae925a73b5ab15f7da0ac41b6836658fe36c2506c5847a8e30b84f93.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-v3.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-v3.png)

### motion-v3.proof.png

![motion-v3.proof.png](../assets/b2/b2725bfa9070b3dde6711f11f070d943672cb53400460a1f27656ea3d6bbed09.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v3.proof.png](../../versions/epsilon/art/previews/round-18-motion/motion-v3.proof.png)

## Sources, prompts and reports

- [motion-v3.json](../assets/6c/6cf6063beff065d9328c169e71707433fa528609ecb3dc4b6030c3911f58ac83.json) — [versions/epsilon/art/previews/round-18-motion/motion-v3.json](../../versions/epsilon/art/previews/round-18-motion/motion-v3.json)

## Related documentation

- [Motion study and reproduction](../../versions/epsilon/art/previews/round-18-motion/README.md)
- [Coordination rules](../../versions/epsilon/COORDINATION.md)

## Archive record

14 source files, 14 distinct file contents. [Entry metadata](../entries/r18-03-motion-v3.json) · [Snapshot hashes and provenance](../index.json)
