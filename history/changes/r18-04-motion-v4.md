# Motion v4: coordinated growth and digestion

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r18-03-motion-v3.md) · [Next change](r18-05-motion-v5.md)

Keep the head advancing through growth, resume the tail and move digestion independently.

Status: review pending. Change date: 2026-11-28.

Date follows the recorded implementation session. Motion studies remain separate from artistic approval of the fixed arena.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

The head keeps its speed while the tail and existing scale pattern hold for one 48 px step. Extra length appears behind the neck, then the tail resumes for two further cells.

The wave follows body material from swallowing time. Extending the neck no longer drags the bulge forward when head speed exceeds the wave’s speed.

Regressions distinguish actual post-growth tail motion from pre-meal travel and cover different contact distances. Saved native captures and the encoding report preserve this revision; moving-art approval remains pending.

```mermaid
flowchart LR
  Approach[Approach food] --> Contact[One accepted meal]
  Contact --> Growth[Head advances one cell]
  Contact --> Hold[Tail and existing scales hold]
  Growth --> Resume[Tail follows again]
  Hold --> Resume
  Contact --> Swallow[Independent digestive wave]
```

## Videos

### motion-v4.mp4

<video controls preload="metadata" src="../assets/f8/f835544c7ed2141f986ed6b28df77f072d4b39bba54a8dd9205ee0ce277909f1.mp4" poster="../assets/b2/b2725bfa9070b3dde6711f11f070d943672cb53400460a1f27656ea3d6bbed09.png"></video>

[Open video](../assets/f8/f835544c7ed2141f986ed6b28df77f072d4b39bba54a8dd9205ee0ce277909f1.mp4)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v4.mp4](../../versions/epsilon/art/previews/round-18-motion/motion-v4.mp4)

## Images and artwork

### motion-complete-v4.png

![motion-complete-v4.png](../assets/be/bec61048387c8a865b10c793028716f0168b8e355a61056d20937909ba5e2d70.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-complete-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-complete-v4.png)

### motion-contact-v4.png

![motion-contact-v4.png](../assets/e0/e0e1f016607bd18bce1ece54bee795ddb36830d377de411898e76527d5ea3365.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-contact-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-contact-v4.png)

### motion-digestion-v4.png

![motion-digestion-v4.png](../assets/00/00fab883920639bf8c7deed444f2fbc1ad5efac9bee9b3a6ea86e3cfae81ec26.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-digestion-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-digestion-v4.png)

### motion-growth-early-v4.png

![motion-growth-early-v4.png](../assets/13/13b9558bd79a64eccda53f1ea6f5eeeef96aac89a910ce7295137ceac73b7bbe.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-early-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-early-v4.png)

### motion-growth-late-v4.png

![motion-growth-late-v4.png](../assets/82/8282fd9da41ef8297922c5874beec0fc62a22be43baf732def620a84d891d799.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-late-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-late-v4.png)

### motion-resumed-v4.png

![motion-resumed-v4.png](../assets/e2/e27fde8f874fd83dad13a98d5048b283924c91e1c756609a055f95972ca684b8.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-resumed-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-resumed-v4.png)

### motion-start-guides-v4.png

![motion-start-guides-v4.png](../assets/79/79ec459cddad30fe540c4db0b4618ec56013a37715072e0e4698866583f922ac.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-guides-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-guides-v4.png)

### motion-start-v4.png

![motion-start-v4.png](../assets/dd/ddce1ee4180323a4a2930749cb892e9e4060fae024c95d423429963ead64ed65.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-v4.png)

### motion-travel-end-v4.png

![motion-travel-end-v4.png](../assets/7e/7ed6ce5cb899b81ed6e25ed843fb5a1cc9694faf1ce48fd98b35ad0d0cf7bd33.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-travel-end-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-travel-end-v4.png)

### motion-turn-guides-v4.png

![motion-turn-guides-v4.png](../assets/69/699016d5e7171aa27072e5472b47bcc3f0f4652dd92422c9755e84a8ad48bf8b.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v4.png)

### motion-turn-v4.png

![motion-turn-v4.png](../assets/b1/b1f446387ed00ab63c60a263a03eddc9e1f68a9cd81a7bcc3ebfc18e3cb3ca7c.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-v4.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-v4.png)

### motion-v4.proof.png

![motion-v4.proof.png](../assets/b2/b2725bfa9070b3dde6711f11f070d943672cb53400460a1f27656ea3d6bbed09.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v4.proof.png](../../versions/epsilon/art/previews/round-18-motion/motion-v4.proof.png)

## Sources, prompts and reports

- [motion-v4.json](../assets/2e/2e6a6a4b54869cf11372281e18f393fc1d0e038117b5f94a8b5857719a9d454a.json) — [versions/epsilon/art/previews/round-18-motion/motion-v4.json](../../versions/epsilon/art/previews/round-18-motion/motion-v4.json)

## Related documentation

- [Motion study and reproduction](../../versions/epsilon/art/previews/round-18-motion/README.md)
- [Coordination rules](../../versions/epsilon/COORDINATION.md)

## Archive record

14 source files, 14 distinct file contents. [Entry metadata](../entries/r18-04-motion-v4.json) · [Snapshot hashes and provenance](../index.json)
