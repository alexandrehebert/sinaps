# Eight-direction Charlie sprite study from the original illustration

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r24-39-bandana-v6-rejection-feedback.md) · [Next change](r25-02-raised-head-original-gameplay-v1.md)

Generated a transparent sprite atlas and 24 separate head, straight body, and tail PNGs covering eight compass headings.

Status: review pending. Change date: 2026-11-30.

Files first archived on 2026-11-30. This page displays immutable snapshots; source links open working files.

## What changed

The original SINAPS Twilight illustration supplied the character identity. The new pixel-art study keeps the jade scales, amber eyes, ivory jaw and coral bandana. Atlas rows are grouped by heading and individual exports retain the generated drawing scale.

The study lives outside the game projects. Its centered exports are intended for artwork review. Attachment registration, turns, and native rendering remain unverified.

## Verification

Visually checked all eight headings on the atlas and sampled individual crops. Confirmed all 24 individual files are 256 × 256 PNGs with alpha and the archived master matches the generator output byte for byte. All 27 history and factory unit tests passed. Attachment registration, motion and in-engine rendering remain unverified.

```sh
Visual inspection of the source atlas and sampled head, body and tail PNGs
sips -g pixelWidth -g pixelHeight -g hasAlpha art/original-snake-directions-v1/sprites/*.png
cmp /Users/axoune/.codex/generated_images/01a22f55-0d0d-7093-bd0b-d1773a37ede5/exec-4a40b532-539d-43fb-b546-606eb280ad9b.png art/original-snake-directions-v1/snake-atlas-v1.png
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
```

## Images and artwork

### snake-atlas-v1.png

![snake-atlas-v1.png](../assets/1c/1cb93c4ebb93efe0365a2d4d6e8e90a4fcc996a8e8c1c23e33e58284b9b1a31a.png)

Live source: [art/original-snake-directions-v1/snake-atlas-v1.png](../../art/original-snake-directions-v1/snake-atlas-v1.png)

### body-000-e.png

![body-000-e.png](../assets/bc/bc02a5bc0b1232688e862e9e86aed766258c360a768a87dab8b50700b1216527.png)

Live source: [art/original-snake-directions-v1/sprites/body-000-e.png](../../art/original-snake-directions-v1/sprites/body-000-e.png)

### body-045-se.png

![body-045-se.png](../assets/13/136178a893e2a191d8fc5d3029a4a066f84164ba618fc425bf060bd44e43dc4f.png)

Live source: [art/original-snake-directions-v1/sprites/body-045-se.png](../../art/original-snake-directions-v1/sprites/body-045-se.png)

### body-090-s.png

![body-090-s.png](../assets/6c/6ccf1ec6896e0afe3faa7a193000d316a7cb416d98e819185f3f6ea413b03958.png)

Live source: [art/original-snake-directions-v1/sprites/body-090-s.png](../../art/original-snake-directions-v1/sprites/body-090-s.png)

### body-135-sw.png

![body-135-sw.png](../assets/6c/6cc35426d6565a0397f01cfd7ec49b2f7ac3521cc64320771a5038b36a85c31b.png)

Live source: [art/original-snake-directions-v1/sprites/body-135-sw.png](../../art/original-snake-directions-v1/sprites/body-135-sw.png)

### body-180-w.png

![body-180-w.png](../assets/35/351f1f1e9c0d88db44387dd656645427e7bf373b8255d5173c039552f75582a1.png)

Live source: [art/original-snake-directions-v1/sprites/body-180-w.png](../../art/original-snake-directions-v1/sprites/body-180-w.png)

### body-225-nw.png

![body-225-nw.png](../assets/5b/5ba303b3316756c731eef03e4e0fd954ec8e827120ae9de419787ef816a15e09.png)

Live source: [art/original-snake-directions-v1/sprites/body-225-nw.png](../../art/original-snake-directions-v1/sprites/body-225-nw.png)

### body-270-n.png

![body-270-n.png](../assets/f8/f8bf5e8203520df93291ce40f18449d804266d18ae041483be2b06cbd0581e68.png)

Live source: [art/original-snake-directions-v1/sprites/body-270-n.png](../../art/original-snake-directions-v1/sprites/body-270-n.png)

### body-315-ne.png

![body-315-ne.png](../assets/03/03a88eddf7a0ea3710dd0eb814797c653b98ea2954e365207c0cda94797d759b.png)

Live source: [art/original-snake-directions-v1/sprites/body-315-ne.png](../../art/original-snake-directions-v1/sprites/body-315-ne.png)

### head-000-e.png

![head-000-e.png](../assets/ef/efb1daedfbcce68a5890a4aab2ec2dd034f6d188816b2f777f83dcf603201f4d.png)

Live source: [art/original-snake-directions-v1/sprites/head-000-e.png](../../art/original-snake-directions-v1/sprites/head-000-e.png)

### head-045-se.png

![head-045-se.png](../assets/13/13729b380458e5e67ac76142363d5db94a4f62b4734cdb04180d200d2b316c1c.png)

Live source: [art/original-snake-directions-v1/sprites/head-045-se.png](../../art/original-snake-directions-v1/sprites/head-045-se.png)

### head-090-s.png

![head-090-s.png](../assets/a9/a971495d931468884f121cbae70ce4315f7f801c6af24f2325d8ac362eebd1a6.png)

Live source: [art/original-snake-directions-v1/sprites/head-090-s.png](../../art/original-snake-directions-v1/sprites/head-090-s.png)

### head-135-sw.png

![head-135-sw.png](../assets/47/47e533b2f9cc4539aaa5d63516687240ca9529cc50203962eb3a5b798bd67c8f.png)

Live source: [art/original-snake-directions-v1/sprites/head-135-sw.png](../../art/original-snake-directions-v1/sprites/head-135-sw.png)

### head-180-w.png

![head-180-w.png](../assets/ad/ad931d292780517b1ddd7afe691a469f6af8a14ac4dafa66901c7a5c6445077a.png)

Live source: [art/original-snake-directions-v1/sprites/head-180-w.png](../../art/original-snake-directions-v1/sprites/head-180-w.png)

### head-225-nw.png

![head-225-nw.png](../assets/31/31d58e18e9f857a6a750bfa39340af84344ef5fbb726ab0cbf75ed5600ab47a7.png)

Live source: [art/original-snake-directions-v1/sprites/head-225-nw.png](../../art/original-snake-directions-v1/sprites/head-225-nw.png)

### head-270-n.png

![head-270-n.png](../assets/cf/cf988eabcaee1bc4838a99a60c62e78b84cdab20e26d1e7b8241b3aa1a568f6d.png)

Live source: [art/original-snake-directions-v1/sprites/head-270-n.png](../../art/original-snake-directions-v1/sprites/head-270-n.png)

### head-315-ne.png

![head-315-ne.png](../assets/73/731cfdda84718388fa37aa4e6901512c3b31e54a317968d78155b26d3f81d408.png)

Live source: [art/original-snake-directions-v1/sprites/head-315-ne.png](../../art/original-snake-directions-v1/sprites/head-315-ne.png)

### tail-000-e.png

![tail-000-e.png](../assets/2c/2c6659fa59a3fc32f9d16ca72a17eabdf758e9fb628c918b2e4d4af4973e76e2.png)

Live source: [art/original-snake-directions-v1/sprites/tail-000-e.png](../../art/original-snake-directions-v1/sprites/tail-000-e.png)

### tail-045-se.png

![tail-045-se.png](../assets/3b/3b0ce86c09c2833d88ee88af25e2e7b730a5b500df290455548bfc252f8bd99f.png)

Live source: [art/original-snake-directions-v1/sprites/tail-045-se.png](../../art/original-snake-directions-v1/sprites/tail-045-se.png)

### tail-090-s.png

![tail-090-s.png](../assets/80/806b6c12e3a6bf38e6568b3d0e2a625a7ff6ea79efca4b6d96b4f4997c318c78.png)

Live source: [art/original-snake-directions-v1/sprites/tail-090-s.png](../../art/original-snake-directions-v1/sprites/tail-090-s.png)

### tail-135-sw.png

![tail-135-sw.png](../assets/cf/cf3bf7c64a776a8c168f5951bdafb466ef2a29378bd1cc53f6aa80318d470a0f.png)

Live source: [art/original-snake-directions-v1/sprites/tail-135-sw.png](../../art/original-snake-directions-v1/sprites/tail-135-sw.png)

### tail-180-w.png

![tail-180-w.png](../assets/17/17368cf63d0ecbf9b430553269165fd07caa225e8552f54edfc5acfdf0c15953.png)

Live source: [art/original-snake-directions-v1/sprites/tail-180-w.png](../../art/original-snake-directions-v1/sprites/tail-180-w.png)

### tail-225-nw.png

![tail-225-nw.png](../assets/30/3010ad7566d914f01b30dc236d174409447721d1bd9dcb9399cce9d4215e2e53.png)

Live source: [art/original-snake-directions-v1/sprites/tail-225-nw.png](../../art/original-snake-directions-v1/sprites/tail-225-nw.png)

### tail-270-n.png

![tail-270-n.png](../assets/40/406de7b51573dcd385675311d9e875002cc2e24ff98e75894fa65d96b8a8f274.png)

Live source: [art/original-snake-directions-v1/sprites/tail-270-n.png](../../art/original-snake-directions-v1/sprites/tail-270-n.png)

### tail-315-ne.png

![tail-315-ne.png](../assets/e4/e47ce0e3c964961fae94fc580b22d71f6c8c27c99012c1d440fa12b43273d370.png)

Live source: [art/original-snake-directions-v1/sprites/tail-315-ne.png](../../art/original-snake-directions-v1/sprites/tail-315-ne.png)

## Sources, prompts and reports

- [README.md](../assets/7a/7ac77c20875596a76dacdcab613ed0846a737ec0adfa4faef42b2ef56cfae65a.md.txt) — [art/original-snake-directions-v1/README.md](../../art/original-snake-directions-v1/README.md)
- [crop-report-v1.txt](../assets/84/8445aadfd3645a0384f37e731409d7d6cf9384d0e90138039e4f5f9682cea83d.txt) — [art/original-snake-directions-v1/crop-report-v1.txt](../../art/original-snake-directions-v1/crop-report-v1.txt)
- [prompt-v1.txt](../assets/18/1899b6e1bec4c92d4eca96736b05074f81fa3205a0a644d6306c60939bde4cf0.txt) — [art/original-snake-directions-v1/prompt-v1.txt](../../art/original-snake-directions-v1/prompt-v1.txt)

## Archive record

28 source files, 28 distinct file contents. [Entry metadata](../entries/r25-01-original-snake-directions-v1.json) · [Snapshot hashes and provenance](../index.json)
