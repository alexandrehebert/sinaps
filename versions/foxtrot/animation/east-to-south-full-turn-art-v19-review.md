# Full-snake artwork in the Foxtrot replay

The default Foxtrot scene uses the approved full-snake concepts as its
art source. Five unique head and bandana cels come directly from the
approved sheets. Eighteen additional angles come from new full-snake
sheets. Both turn strips share the exact down-facing drawing. The
body and tapered tail use paint sampled from the approved straight
flank, with two gold markings and the cream scutes in the repeat.

- [Native east, south, turning and west poses](../art/review/sluice-b-full-turn-art-v19/godot-poses.png)
- [Native before-and-after at 60 fps](../art/review/sluice-b-full-turn-art-v19/motion-before-after-60fps.mp4)
- [Approved full turn](../art/review/sluice-b-bandana-turn-concepts-v17/full-turn.png) and [down-to-left study](../art/review/sluice-b-bandana-turn-concepts-v17/down-to-left.png)
- [New east-to-south angles](../art/source/sluice-b-full-turn-v19/east-to-south-missing-angles.png) and [south-to-west angles](../art/source/sluice-b-full-turn-v19/south-to-west-missing-angles.png)
- [Exact east-to-south prompt](../art/source/sluice-b-full-turn-v19/east-to-south-missing-angles-prompt.txt) and [exact south-to-west prompt](../art/source/sluice-b-full-turn-v19/south-to-west-missing-angles-prompt.txt)

The [manifest](east-to-south-full-turn-art-v19.json) records the full
source panel of every sprite. The [head preparation](../tools/animation/prepare_sluice_full_turn_heads.py)
cuts the approved and generated heads from their panels. The factory
registers those cutouts at the existing sockets. The
[body preparation](../tools/art_pipeline/prepare_sluice_full_turn_body.py) builds
the repeat from the approved board image.

```sh
python3 versions/foxtrot/tools/animation/prepare_sluice_full_turn_heads.py
python3 versions/foxtrot/tools/art_pipeline/prepare_sluice_full_turn_body.py
python3 versions/foxtrot/tools/animation/animation_factory.py register \
  versions/foxtrot/animation/east-to-south-full-turn-art-v19.json /tmp/foxtrot-v19
```

The rendered geometry uses the existing rail and playback controls.
The angles on generated panels are visual approximations to the planned
gaze keys. Both cadence modes match the earlier timing, sockets and
cel selections across 313 samples. The [native factory validation](../art/review/sluice-b-full-turn-art-v19/validation.json)
reported zero findings. All 16 animation tests passed. The
[v18 scene](../archive/turn_studies/sluice_twelve_pose_turns_stable_flap_v18.tscn) keeps the
previous art available.
