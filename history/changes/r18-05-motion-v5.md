# Motion v5: body texture flows up to the bandana

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r18-04-motion-v4.md) · [Next change](r18-06-motion-v6.md)

Remove the fixed skin strip behind the bandana while protecting the head and cloth artwork.

Status: review pending. Change date: 2026-11-28.

Date follows the recorded implementation session. Motion studies remain separate from artistic approval of the fixed arena.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

A short exposed neck strip belonged to the rigid head image, while an 18 px RGB blend locked nearby scales to the head. Both made the neck appear disconnected during eating.

A measured row-by-row mask extends body texture coordinates through exposed skin up to the bandana. The cloth covers the transition to the head. The master silhouette, dark contour and cloth pixels remain protected.

The retained native pixel report checks changing neck skin against unchanged opaque head and cloth pixels. Deforming the production neck for other views remains separate work.

## Videos

### motion-v5.mp4

<video controls preload="metadata" src="../assets/aa/aa5a507ca2055aadf22aea8ba8a4a6747e1847f96bc533dc0f902937a87a1725.mp4" poster="../assets/45/4543e0e8b1c688ebf612d818f3d125f1d9eb7962b4a9e1ac1be6a5fbd591c1e5.png"></video>

[Open video](../assets/aa/aa5a507ca2055aadf22aea8ba8a4a6747e1847f96bc533dc0f902937a87a1725.mp4)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v5.mp4](../../versions/epsilon/art/previews/round-18-motion/motion-v5.mp4)

## Images and artwork

### motion-complete-v5.png

![motion-complete-v5.png](../assets/86/86c91da37120863e39392daa706f4282a40a05228c874b40dbdee6342908b073.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-complete-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-complete-v5.png)

### motion-contact-v5.png

![motion-contact-v5.png](../assets/03/03110b8ece759b5e32939fa748497b4a76fd3e6e3fc9ca34f2f286978d71a481.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-contact-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-contact-v5.png)

### motion-digestion-v5.png

![motion-digestion-v5.png](../assets/61/6129a8c26ff9035d059fe54d6a100cece3a81054b036a4af4b3d68bdc25b060a.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-digestion-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-digestion-v5.png)

### motion-growth-early-v5.png

![motion-growth-early-v5.png](../assets/8d/8d40b0d85a255b9ec93cb738038b6c45440c329daca2fe4b2e0f0003afc677a0.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-early-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-early-v5.png)

### motion-growth-late-v5.png

![motion-growth-late-v5.png](../assets/fc/fc18a985fb8f87710f0b09569a8db17436c328c3e68b4314f264f30eba0546fa.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-growth-late-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-growth-late-v5.png)

### motion-resumed-v5.png

![motion-resumed-v5.png](../assets/9f/9f8ecaf12293478b9f2df7d83072d16289058703eb9fb6c8b79c95430431d1f1.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-resumed-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-resumed-v5.png)

### motion-start-guides-v5.png

![motion-start-guides-v5.png](../assets/d8/d87bfa505841d60c0407bb464fd9576af27114b31f888bded7b99786b091abc2.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-guides-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-guides-v5.png)

### motion-start-v5.png

![motion-start-v5.png](../assets/9f/9fe9501f97052fb16fc1ba78b15010ae07f0abc8f2b16cb1d4f53306dbbef2ee.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-start-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-start-v5.png)

### motion-travel-end-v5.png

![motion-travel-end-v5.png](../assets/cc/ccafb90b68c3f390ce822fb13aa62de08b9d461c5b106837ae7a40191df1f052.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-travel-end-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-travel-end-v5.png)

### motion-turn-guides-v5.png

![motion-turn-guides-v5.png](../assets/8d/8d07a63e9fa3d22d77d1b1288b1f2c1b9e5e027023164335bff8e32706e4418e.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-guides-v5.png)

### motion-turn-v5.png

![motion-turn-v5.png](../assets/39/39c84a4b8cb7068b7886680cbd45abd587aeac8aa931b6ce2a437ef82096f8c1.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-turn-v5.png](../../versions/epsilon/art/previews/round-18-motion/motion-turn-v5.png)

### motion-v5.proof.png

![motion-v5.proof.png](../assets/45/4543e0e8b1c688ebf612d818f3d125f1d9eb7962b4a9e1ac1be6a5fbd591c1e5.png)

Live source: [versions/epsilon/art/previews/round-18-motion/motion-v5.proof.png](../../versions/epsilon/art/previews/round-18-motion/motion-v5.proof.png)

## Sources, prompts and reports

- [motion-neck-checks-v5.json](../assets/f1/f186c70efa321f43325b01d48c6e64217f35eea00915f124aeb3dc5dc2e7639b.json) — [versions/epsilon/art/previews/round-18-motion/motion-neck-checks-v5.json](../../versions/epsilon/art/previews/round-18-motion/motion-neck-checks-v5.json)
- [motion-v5.json](../assets/c3/c3d78f98edfc981657222e3b0ec056097764ef0e53eac697ba2fe0a621612d92.json) — [versions/epsilon/art/previews/round-18-motion/motion-v5.json](../../versions/epsilon/art/previews/round-18-motion/motion-v5.json)

## Related documentation

- [Motion study and reproduction](../../versions/epsilon/art/previews/round-18-motion/README.md)
- [Coordination rules](../../versions/epsilon/COORDINATION.md)

## Archive record

15 source files, 15 distinct file contents. [Entry metadata](../entries/r18-05-motion-v5.json) · [Snapshot hashes and provenance](../index.json)
