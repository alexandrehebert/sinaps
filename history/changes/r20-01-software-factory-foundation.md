# Enforce significant-change history and establish the delivery factory

[Main changelog](../../CHANGELOG.md) · [History guide](../README.md) · [Previous change](r19-07-loading-screen-plan.md) · [Next change](r20-02-keep-gameplay-guides-current.md)

Require recorded source evidence before significant changes can pass local delivery or CI, with scoped agent instructions and a repository delivery skill.

Status: verified tooling. Change date: 2026-11-28.

Files first archived on 2026-11-28. This page displays immutable snapshots; source links open working files.

## What changed

Root instructions now route to scoped Epsilon and history contracts and a repository delivery skill. The canonical factory workflow defines acceptance, file ownership, relevant verification, immutable history and completion. A contribution guide, review template and architecture decision record make the same contract available to people and agents.

The factory gate compares exact changed file hashes with new dated history entries and requires actual verification metadata. Unrelated entries, missing deleted-path records, stale generated pages and reassigned older artifact bindings fail the gate. Historical asset bytes and media links remain verified independently.

Local sessions record a starting baseline. Owned path scopes separate concurrent tasks in a shared checkout, while archive integrity stays global and CI checks the whole committed delta. This first tool bootstrap captured starting hashes before implementation and declared ownership when concurrent product work appeared; the starting hashes and previous artifact bindings were not reset.

The CI workflow defines read-only pull-request, default-branch push and merge-group checks, plus a manual archive audit. It does not deploy. The workflow has been checked locally but has not run on GitHub; making delivery-gate a required merge check remains a repository activation step after a real run.

This entry also imports previously unrecorded, unchanged sources that were already in the working tree when the factory task began. Those attachments are an available-state adoption baseline for the first Git integration, not code newly implemented by this request. Concurrent product changes and their existing records remain separate.

An independent temporary-fixture delivery passed the actual skill workflow and exact source-hash checks. Missing history and post-snapshot source drift were rejected. The rehearsal exposed a real inline-code link parsing bug, which is fixed and covered by regressions. The repository delivery gate is the final completion check after the history is built.

```mermaid
flowchart LR
  Task[Bounded task] --> Baseline[Starting state and file ownership]
  Baseline --> Implement[Implementation]
  Implement --> Checks[Relevant component checks]
  Checks --> History[New entry and immutable sources]
  History --> Gate[Delivery gate]
  Gate --> Report[Verified result and change-page link]
```

## Verification

Eight history regressions and seventeen factory regressions pass. Skill validation, workflow YAML checks and an independent isolated delivery rehearsal pass. The scoped final delivery gate and full archive-only gate pass; 1017 current maintained file states are covered for initial Git adoption. No real GitHub Actions run, remote required-check activation, deployment or Godot test run is claimed for this tooling-only change.

```sh
python3 -m unittest discover -s history/tools -p 'test_*.py'
python3 -m unittest discover -s tools -p 'test_*.py'
python3 /Users/axoune/.codex/skills/.system/skill-creator/scripts/quick_validate.py .agents/skills/sinaps-delivery
python3 history/tools/history.py build --recorded-on 2026-11-28
python3 tools/factory.py verify --session factory-foundation
python3 tools/factory.py verify --archive-only
```

## Sources, prompts and reports

- [SKILL.md](../assets/e7/e781b6065c5fcda425a3855dbfb68f2512591bef81d3087dded9b54666283e9f.md.txt) — [.agents/skills/sinaps-delivery/SKILL.md](../../.agents/skills/sinaps-delivery/SKILL.md)
- [openai.yaml](../assets/ac/acb36227749f10a4f86e9c0ec4eb8866ad3653f4db77e740b7d200bbe6d55f6f.yaml) — [.agents/skills/sinaps-delivery/agents/openai.yaml](../../.agents/skills/sinaps-delivery/agents/openai.yaml)
- [pull_request_template.md](../assets/59/59aeca5013e9d600fa7b1155fcc1c6ef3398a165bbff0b392f012322977a63fd.md.txt) — [.github/pull_request_template.md](../../.github/pull_request_template.md)
- [quality.yml](../assets/c1/c153106f52a0faeadf37ef891af757e9b34c13c1127078a0e46f8ec0aac6dfb5.yml) — [.github/workflows/quality.yml](../../.github/workflows/quality.yml)
- [.gitignore](../assets/28/28180d9cade4521c6cb27e4f2b841479921e2b5466a0b44387bb19c502c066cf) — [.gitignore](../../.gitignore)
- [AGENTS.md](../assets/aa/aadea1c8107587e1657af96691ebfbb7e7403dca5b9fd19e47ea6e516f087dcb.md.txt) — [AGENTS.md](../../AGENTS.md)
- [CONTRIBUTING.md](../assets/e8/e86d7739fa7fd92612784169414b3d5566514a2d7e88d2d3acc76e82060abee9.md.txt) — [CONTRIBUTING.md](../../CONTRIBUTING.md)
- [README.md](../assets/b9/b9e1a4aeaeff14936ba27cffd033213eb5f9771b6f8f4d893c4eea0d5bddbaed.md.txt) — [README.md](../../README.md)
- [README.md](../assets/1e/1ef043d1ed0192e096257125033ea7ad0840591a687028fe4e7305b004ca640c.md.txt) — [versions/delta/assets/README.md](../../versions/delta/assets/README.md)
- [0001-evidence-based-delivery.md](../assets/39/395a0f8360ab8fe874a3ffdc078ed825a501b8545bb75fd8db77d85763d0b84b.md.txt) — [docs/decisions/0001-evidence-based-delivery.md](../../docs/decisions/0001-evidence-based-delivery.md)
- [FACTORY.md](../assets/d1/d1be8050c614f109fa456a551865183a79edec92f3669d820206497058592259.md.txt) — [versions/epsilon/docs/engineering/FACTORY.md](../../versions/epsilon/docs/engineering/FACTORY.md)
- [.gitignore](../assets/9e/9ec9adb3624ce1d73aa2bf0584529f9d6782ebfcc71134e5142b7914454832ed) — [versions/epsilon/.gitignore](../../versions/epsilon/.gitignore)
- [.godot-version](../assets/63/634cccc0c5b9c9f13a953a9540f166d819710263c66344465beb9ec3743b0403) — [versions/epsilon/.godot-version](../../versions/epsilon/.godot-version)
- [AGENTS.md](../assets/eb/eb8a5ac044b65b0a2cc07686810aaf548861a9fff4048ebedfc39ac8aea131e0.md.txt) — [versions/epsilon/AGENTS.md](../../versions/epsilon/AGENTS.md)
- [ART-DIRECTION.md](../assets/ff/ff4908b33727dc36b99da909384b4d6abb9a8478398193e6e2ef21023c20037a.md.txt) — [versions/epsilon/ART-DIRECTION.md](../../versions/epsilon/ART-DIRECTION.md)
- [FOOD-AND-BIOMES.md](../assets/63/6342676e1ed6b17e29a68809322222db729f26f20f73cd22f7cc5083b8a2234d.md.txt) — [versions/epsilon/FOOD-AND-BIOMES.md](../../versions/epsilon/FOOD-AND-BIOMES.md)
- [GAME-DESIGN.md](../assets/f7/f77c3d8395455acd7e54d3cf0938f0b925f9940ec1111be8b20761f8167fac23.md.txt) — [versions/epsilon/GAME-DESIGN.md](../../versions/epsilon/GAME-DESIGN.md)
- [Launch-arena.command](../assets/5f/5f2e9a38e9a45aa1767aca6dde0ed73cf62aa18b45f199d9d8615b1743ac4694.command) — [versions/epsilon/Launch-arena.command](../../versions/epsilon/Launch-arena.command)
- [STACK.md](../assets/72/724b4e297be3b97534ff3f0cd1553e2572c5fbfec3e8f0daaaef5a0ca4e3ea9a.md.txt) — [versions/epsilon/STACK.md](../../versions/epsilon/STACK.md)
- [README.md](../assets/66/663b8e02de2e61024c1c52eb7306b7686b910565d76770777f4b40c8ac47cc72.md.txt) — [versions/epsilon/art/previews/round-01/README.md](../../versions/epsilon/art/previews/round-01/README.md)
- [README.md](../assets/b7/b7e57d1db9adeee60167c5efd4055325e18adda766481153bf45782ef284d55a.md.txt) — [versions/epsilon/art/previews/round-09-biome-food/README.md](../../versions/epsilon/art/previews/round-09-biome-food/README.md)
- [README.md](../assets/98/98c2ff4cc8e452f643e0431ce7e4172b72ecaa13ee4726aff5368402059adf58.md.txt) — [versions/epsilon/art/previews/round-10-interface/README.md](../../versions/epsilon/art/previews/round-10-interface/README.md)
- [README.md](../assets/cb/cb7316d9559d4d54585b499da17c26d82d2d799f628c0247c1fa51e124d4469d.md.txt) — [versions/epsilon/art/previews/round-11-reference/README.md](../../versions/epsilon/art/previews/round-11-reference/README.md)
- [README.md](../assets/e6/e6d6f253fc43d49ea6595ba713d0fdba961cda114707c7e5e608ba9492b0fa1d.md.txt) — [versions/epsilon/art/previews/round-12-coordination/README.md](../../versions/epsilon/art/previews/round-12-coordination/README.md)
- [README.md](../assets/eb/ebb3de0d0bfa784288e779e926724e9fdb59ed68d49635164ccd55a26511aaf0.md.txt) — [versions/epsilon/art/previews/round-12-coordination/charlie/README.md](../../versions/epsilon/art/previews/round-12-coordination/charlie/README.md)
- [README.md](../assets/87/87cc4fe75409f23131bc9a80315fe8b35a714cc961bcc084a7297ed5b4f70e07.md.txt) — [versions/epsilon/art/previews/round-13-directional/README.md](../../versions/epsilon/art/previews/round-13-directional/README.md)
- [README.md](../assets/81/81f04d905db5152a8cace539cef45fe76cde446747664f355323bff6c3fb8828.md.txt) — [versions/epsilon/art/previews/round-14-arena/README.md](../../versions/epsilon/art/previews/round-14-arena/README.md)
- [README.md](../assets/40/404132c1cd544f7b0347e27ba74c045305c2757687f3b30e3ec63240742fb0ff.md.txt) — [versions/epsilon/art/previews/round-17-arena/README.md](../../versions/epsilon/art/previews/round-17-arena/README.md)
- [food-catalogue.json](../assets/b7/b795e410d353bfab1e2868e11a2a7a2cde9b0acd7198d19f6e492f39160741e8.json) — [versions/epsilon/data/design/food-catalogue.json](../../versions/epsilon/data/design/food-catalogue.json)
- [arena_raster.gd](../assets/d5/d5c45969e1f2b559955b2d7591510175c85b69e062c3036efb4aeef3ec6744b3.gd) — [versions/epsilon/presentation/arena/arena_raster.gd](../../versions/epsilon/presentation/arena/arena_raster.gd)
- [twilight_forest_review_layout.gd](../assets/26/266b61ec13a8131b54ff27bc6fd7c4d049420b9235771dc89e89d5b4ff3f68cb.gd) — [versions/epsilon/presentation/arena/twilight_forest_review_layout.gd](../../versions/epsilon/presentation/arena/twilight_forest_review_layout.gd)
- [arena_comparison_pose.gd](../assets/9a/9ac1f0a59b9a06e1080b62c919912c60a0d1ec6f726a951a77b5803331b188b4.gd) — [versions/epsilon/presentation/arena_comparison_pose.gd](../../versions/epsilon/presentation/arena_comparison_pose.gd)
- [arena_review.gd](../assets/77/77f40e691dac9d1819320fac253a477ca47ecdc042192a1445733f08ce62a5fd.gd) — [versions/epsilon/presentation/arena_review.gd](../../versions/epsilon/presentation/arena_review.gd)
- [arena_review.tscn](../assets/48/48a2ac4e8699a77920fa3522962d381fe0fdb8be5e621d8a35c00ad24aeb566d.tscn) — [versions/epsilon/presentation/arena_review.tscn](../../versions/epsilon/presentation/arena_review.tscn)
- [arena_review_v2.gd](../assets/bd/bdf55924d4f342cbd389d7b95f5c44d1046f872929ba3c83239a8cdfff504648.gd) — [versions/epsilon/presentation/arena_review_v2.gd](../../versions/epsilon/presentation/arena_review_v2.gd)
- [arena_review_v2.tscn](../assets/a6/a6fd31a854b3b36ae6be2801c6d98a9f22844e026780842996f1707d94b1fc07.tscn) — [versions/epsilon/presentation/arena_review_v2.tscn](../../versions/epsilon/presentation/arena_review_v2.tscn)
- [arena_review_v3.gd](../assets/9f/9f76c301e9f16588dd763196e77891a26af07767b6dfd06fec325e97e3726a3b.gd) — [versions/epsilon/presentation/arena_review_v3.gd](../../versions/epsilon/presentation/arena_review_v3.gd)
- [arena_review_v3.tscn](../assets/75/751d8af110ae8480560f77bc6657fb4c65e3c3f5763df0930dd8105c0f097e67.tscn) — [versions/epsilon/presentation/arena_review_v3.tscn](../../versions/epsilon/presentation/arena_review_v3.tscn)
- [arena_review_v4.tscn](../assets/91/9142607a0451d54f9a1be7a2058b4128c75b15cbbb5c5e1ab2871bb91c25119d.tscn) — [versions/epsilon/presentation/arena_review_v4.tscn](../../versions/epsilon/presentation/arena_review_v4.tscn)
- [food_atlas_manifest.gd](../assets/f8/f8a9e5ee39b602e6c397e44842d298952da24138ef876be8dc13809f8290e31c.gd) — [versions/epsilon/presentation/assets/food_atlas_manifest.gd](../../versions/epsilon/presentation/assets/food_atlas_manifest.gd)
- [texture_loader.gd](../assets/29/29cb8139a83f932c8690be31a71131cf427f79adb89f3455ae8840b352ccc96d.gd) — [versions/epsilon/presentation/assets/texture_loader.gd](../../versions/epsilon/presentation/assets/texture_loader.gd)
- [coordinated_head.gd](../assets/10/1031c8fae6e05a31430db71773cd528a9b0a67c51d9b6ecf8576093477ef3130.gd) — [versions/epsilon/presentation/coordinated_head.gd](../../versions/epsilon/presentation/coordinated_head.gd)
- [coordinated_path.gd](../assets/e8/e8036cbe930de5c8b31014321c0f02919ac26b6ad3844eeea6a9143ef20d3e43.gd) — [versions/epsilon/presentation/coordinated_path.gd](../../versions/epsilon/presentation/coordinated_path.gd)
- [coordinated_snake.gd](../assets/21/21792d59c4d311bdf1b6ccb817654381ff33a475ce5d2d50789d22d91f91a0ce.gd) — [versions/epsilon/presentation/coordinated_snake.gd](../../versions/epsilon/presentation/coordinated_snake.gd)
- [coordination_scene.gd](../assets/41/4141bd72d3264ab9e808de3966b32a76f0f42b42d91823bfd4b515d018b54e37.gd) — [versions/epsilon/presentation/coordination_scene.gd](../../versions/epsilon/presentation/coordination_scene.gd)
- [coordination_scene.tscn](../assets/49/49be62fe96a97eea8775f0cbb343dea95653c94958488b2f4a658d2f7802a40f.tscn) — [versions/epsilon/presentation/coordination_scene.tscn](../../versions/epsilon/presentation/coordination_scene.tscn)
- [directional_review.gd](../assets/b7/b7bb326cb6653c9f56b7fb591c9fa5988d3d20ea75149236754d6a06541b2997.gd) — [versions/epsilon/presentation/directional_review.gd](../../versions/epsilon/presentation/directional_review.gd)
- [directional_review.tscn](../assets/d0/d053d3c5bfd3f59d529d635570832c2f5dc401061a494f9f55933a63b73cbee6.tscn) — [versions/epsilon/presentation/directional_review.tscn](../../versions/epsilon/presentation/directional_review.tscn)
- [food_lab.gd](../assets/13/13b41f7ea31efdfd1ccce580e83d00eb90b0e83699c06db237c3f0e635cc5cdb.gd) — [versions/epsilon/presentation/food_lab.gd](../../versions/epsilon/presentation/food_lab.gd)
- [food_lab.tscn](../assets/20/2086bbc115d5e1598455b407a0bf01143d086261114788b5ef82b6f90f72492a.tscn) — [versions/epsilon/presentation/food_lab.tscn](../../versions/epsilon/presentation/food_lab.tscn)
- [food_library.gd](../assets/23/23bccb8567bc97a2d34b88d2a6bb49ec835cc73ab3eebcc5c8b983732545824c.gd) — [versions/epsilon/presentation/food_library.gd](../../versions/epsilon/presentation/food_library.gd)
- [east_study_art.gd](../assets/00/00a7f79f9d89498cbfc23b7ce9b65112115c456ed7c07f538f207728f9055f74.gd) — [versions/epsilon/presentation/motion/east_study_art.gd](../../versions/epsilon/presentation/motion/east_study_art.gd)
- [grid_study_route.gd](../assets/6e/6e15840e70d8b961a5f3622838201403f96ad7cac4f221cd4445b7b48988ccf4.gd) — [versions/epsilon/presentation/motion/grid_study_route.gd](../../versions/epsilon/presentation/motion/grid_study_route.gd)
- [ribbon_mesh.gd](../assets/e4/e4537c24ae7389caf6e417a49718c4ccee6a1deba39e30031aeec4819468109d.gd) — [versions/epsilon/presentation/motion/ribbon_mesh.gd](../../versions/epsilon/presentation/motion/ribbon_mesh.gd)
- [motion_contact_calibration.gd](../assets/f1/f11c5e4d05a946d02606c4a001adb1abd223ec56c954be521fa1256dd0058e13.gd) — [versions/epsilon/presentation/motion_contact_calibration.gd](../../versions/epsilon/presentation/motion_contact_calibration.gd)
- [reference_scene.gd](../assets/25/255ab3acfb8c52cef1eb2418527889fb491b7da27cd4779e9e470e9e79e35e8c.gd) — [versions/epsilon/presentation/reference_scene.gd](../../versions/epsilon/presentation/reference_scene.gd)
- [reference_scene.tscn](../assets/38/38f25ca4c7b06979decba592ba21da6dd5dc6c0ec85c0c8e5e9502e1ecb92620.tscn) — [versions/epsilon/presentation/reference_scene.tscn](../../versions/epsilon/presentation/reference_scene.tscn)
- [reference_snake.gd](../assets/e1/e11d7be5ef547ef2e953ddb9d3455877fbe5c89263774c711b1d8c3ce6ff29d5.gd) — [versions/epsilon/presentation/reference_snake.gd](../../versions/epsilon/presentation/reference_snake.gd)
- [sprite_lab.gd](../assets/e4/e40167ed66fdd6004f36843e26e2112c412bfb5a9a14b7c5aa4203d879a7fe56.gd) — [versions/epsilon/presentation/sprite_lab.gd](../../versions/epsilon/presentation/sprite_lab.gd)
- [sprite_lab.tscn](../assets/75/75ff0dab9667d590d0635d302d44cd718cbfe6eba1b2db764a56bfcb733f077f.tscn) — [versions/epsilon/presentation/sprite_lab.tscn](../../versions/epsilon/presentation/sprite_lab.tscn)
- [project.godot](../assets/67/6784b1c705404c845c6dd71966fd2330a26da37cf402334c019aa2d0303fda37.godot) — [versions/epsilon/project.godot](../../versions/epsilon/project.godot)
- [capture_arena_review.gd](../assets/de/de985f1695aba44a0f7f6db60f69e21d2d74a9dfc264e11b60962fb1ff9c8cd1.gd) — [versions/epsilon/tests/capture_arena_review.gd](../../versions/epsilon/tests/capture_arena_review.gd)
- [capture_coordination.gd](../assets/ae/ae52bcbccaf625fd93bbaf2e16a584d27b79b2317b2294f26d4397214f84073d.gd) — [versions/epsilon/tests/capture_coordination.gd](../../versions/epsilon/tests/capture_coordination.gd)
- [capture_directional_review.gd](../assets/48/48b4f1d5bde06d1930812ff75580036e4a1315c817ca2fb6c50c2231a2aecb8f.gd) — [versions/epsilon/tests/capture_directional_review.gd](../../versions/epsilon/tests/capture_directional_review.gd)
- [capture_reference.gd](../assets/fe/fe33321ec9d68f56d9427d61ef6c34b3eb997d1626537f6a693df4a228ad3771.gd) — [versions/epsilon/tests/capture_reference.gd](../../versions/epsilon/tests/capture_reference.gd)
- [capture_review.gd](../assets/9d/9db99d019aaaa97860fa0cf8e2f5a8399bc9d685a8c02f73e9feed71926bcf7b.gd) — [versions/epsilon/tests/capture_review.gd](../../versions/epsilon/tests/capture_review.gd)
- [record_coordination.gd](../assets/91/91c19b772b5e15531aed126a4b50413b6d064027711541a5dac5b13065437c03.gd) — [versions/epsilon/tests/record_coordination.gd](../../versions/epsilon/tests/record_coordination.gd)
- [test_arena_review.gd](../assets/bc/bc42af7b013da307f93bbf0c247098f15181db79d82d98e97cdb628852c160bc.gd) — [versions/epsilon/tests/test_arena_review.gd](../../versions/epsilon/tests/test_arena_review.gd)
- [test_arena_review_v2.gd](../assets/8a/8a75dd37cba6f7b3825d35c437ae22c62c4054dcb7da0f6e0b09864206264f2d.gd) — [versions/epsilon/tests/test_arena_review_v2.gd](../../versions/epsilon/tests/test_arena_review_v2.gd)
- [test_arena_review_v3.gd](../assets/75/75e49d854ba19c39d4964f04074427d66d9d5daf59de5f9ff9a80fb9e8a67b85.gd) — [versions/epsilon/tests/test_arena_review_v3.gd](../../versions/epsilon/tests/test_arena_review_v3.gd)
- [test_arena_review_v4.gd](../assets/79/799051f6b6d4784b6bd9b8c7a71c495113eca9bf73e3626394451cb6c9fedeaa.gd) — [versions/epsilon/tests/test_arena_review_v4.gd](../../versions/epsilon/tests/test_arena_review_v4.gd)
- [test_coordinated_head.gd](../assets/21/213813019d62929184aa26b0c6a52e713c5aba9e6df7b0e67c7d39aa76d71433.gd) — [versions/epsilon/tests/test_coordinated_head.gd](../../versions/epsilon/tests/test_coordinated_head.gd)
- [test_coordination.gd](../assets/3a/3ac7ecc74f1d6b7a73eb03847e5b66acde22524dfe51bab576f87588e0a482af.gd) — [versions/epsilon/tests/test_coordination.gd](../../versions/epsilon/tests/test_coordination.gd)
- [test_directional_review.gd](../assets/40/40217511cdd6e300f27a503d936f5a9e73b8f87c9eee0ae65b1e68fa438ad547.gd) — [versions/epsilon/tests/test_directional_review.gd](../../versions/epsilon/tests/test_directional_review.gd)
- [test_food_library.gd](../assets/d1/d1a29ed267b9bbc99b4b70712d50cbcbe33253d1c6fc4644ec7a419f1092a54b.gd) — [versions/epsilon/tests/test_food_library.gd](../../versions/epsilon/tests/test_food_library.gd)
- [test_reference_scene.gd](../assets/ad/adb8adf61d80bab82694d7a0deff9950361ae3b814f15f928c896a7894f08c63.gd) — [versions/epsilon/tests/test_reference_scene.gd](../../versions/epsilon/tests/test_reference_scene.gd)
- [test_sprite_lab.gd](../assets/50/50a89a691ee57b26231767236f374acda0e04a52c24bffcc2b98a5ceb1f6ea64.gd) — [versions/epsilon/tests/test_sprite_lab.gd](../../versions/epsilon/tests/test_sprite_lab.gd)
- [build_directional_comparison.swift](../assets/5a/5ac1b98afc88ee0c9f47da66cea6b198ad921bb2446562da3caeb7c5f79f8025.swift) — [versions/epsilon/tools/build_directional_comparison.swift](../../versions/epsilon/tools/build_directional_comparison.swift)
- [build_food_overview.swift](../assets/bd/bd4e2a024a2a3c15a66e6064570fb53bc929d3f2074ddfdfeacb6c769b5bd838.swift) — [versions/epsilon/tools/build_food_overview.swift](../../versions/epsilon/tools/build_food_overview.swift)
- [build_reference_comparison.swift](../assets/1e/1e7be83e0ae1e50bfcaa5f091d4f78a188ae6cd324e290b9d6287975dfe4c854.swift) — [versions/epsilon/tools/build_reference_comparison.swift](../../versions/epsilon/tools/build_reference_comparison.swift)
- [godot.sh](../assets/5e/5e9bb6cb333cbdb7d7c72b7557478a8d59c1c3a40aa08ef9ea4722252ff9669e.sh) — [versions/epsilon/tools/godot.sh](../../versions/epsilon/tools/godot.sh)
- [Launch-arena-v1.command](../assets/56/56e4bdde7cbc155079b7a57d374a08a5b63c20e108fcfdf3af431e9710d1ecfc.command) — [versions/epsilon/tools/launchers/Launch-arena-v1.command](../../versions/epsilon/tools/launchers/Launch-arena-v1.command)
- [Launch-arena-v2.command](../assets/b9/b94928e7ce75aa85d1a928706db584ef80dfea797cd27ff04fb2ae28f82fc610.command) — [versions/epsilon/tools/launchers/Launch-arena-v2.command](../../versions/epsilon/tools/launchers/Launch-arena-v2.command)
- [Launch-arena-v3.command](../assets/35/35fdae63f6c4551e80d35de9635aee255f97f809ea3dfde52f5be2a064829832.command) — [versions/epsilon/tools/launchers/Launch-arena-v3.command](../../versions/epsilon/tools/launchers/Launch-arena-v3.command)
- [Launch-coordination.command](../assets/9d/9dcfd3e1038d4cdf8a938219f367670286395ec307ddbdc954304f0b9db2ec48.command) — [versions/epsilon/tools/launchers/Launch-coordination.command](../../versions/epsilon/tools/launchers/Launch-coordination.command)
- [Launch-directions.command](../assets/87/87750462251636cc8ffaf0cac2f7f63cda63b574307cb0af90ee8fd3b5fef1d4.command) — [versions/epsilon/tools/launchers/Launch-directions.command](../../versions/epsilon/tools/launchers/Launch-directions.command)
- [Launch-reference.command](../assets/0c/0cf5d60b132b0aa703d32c770e2a3eb88ad35ae97751c0be48af969a32538a88.command) — [versions/epsilon/tools/launchers/Launch-reference.command](../../versions/epsilon/tools/launchers/Launch-reference.command)
- [Launch-sprite-lab.command](../assets/1c/1c0274e6db3b370aed5a24544efca63e818faa5ca0d8fa3deb48547df753530e.command) — [versions/epsilon/tools/launchers/Launch-sprite-lab.command](../../versions/epsilon/tools/launchers/Launch-sprite-lab.command)
- [pack_arena_charlie.swift](../assets/79/7985f5c3b1afb4056aa507aa02767606d52c09c1319f4a6e8582a0f799aa8da8.swift) — [versions/epsilon/tools/pack_arena_charlie.swift](../../versions/epsilon/tools/pack_arena_charlie.swift)
- [pack_biome_food.swift](../assets/05/05356d11e58e8c5f7af273ca948df7e5a4a4148482de6b63bfd8186536588af4.swift) — [versions/epsilon/tools/pack_biome_food.swift](../../versions/epsilon/tools/pack_biome_food.swift)
- [pack_clearing_food.swift](../assets/e5/e5ce5f405fd2f093b7fbd65b3826478fb9cff4e6eff9b8bdec39664a65400a56.swift) — [versions/epsilon/tools/pack_clearing_food.swift](../../versions/epsilon/tools/pack_clearing_food.swift)
- [pack_coordinated_charlie.swift](../assets/36/36250ec02c1a88ed71c8273d160cb3210638118967f653348ee7d39b1f355098.swift) — [versions/epsilon/tools/pack_coordinated_charlie.swift](../../versions/epsilon/tools/pack_coordinated_charlie.swift)
- [pack_directional_charlie.swift](../assets/e6/e6fd73787930194f0809a31d0f7288118ae28ea3ce901789124422b6cc7884dd.swift) — [versions/epsilon/tools/pack_directional_charlie.swift](../../versions/epsilon/tools/pack_directional_charlie.swift)
- [pack_forest_rim.swift](../assets/ee/ee4f76a5be1e9fe6222eeb30a595f1cececc05a5485e584c8c3a7afd92580b9e.swift) — [versions/epsilon/tools/pack_forest_rim.swift](../../versions/epsilon/tools/pack_forest_rim.swift)
- [pack_pilot.swift](../assets/4f/4f276bd23c5bbfaccbe4106f0b5a475ecb765110134f1dc0a45736682e56b763.swift) — [versions/epsilon/tools/pack_pilot.swift](../../versions/epsilon/tools/pack_pilot.swift)
- [pack_reference_charlie.swift](../assets/c7/c7bc7a32d7d0d66b67169f7ef1087e41e8fd7315c150aeb6421f02d3d7a4909b.swift) — [versions/epsilon/tools/pack_reference_charlie.swift](../../versions/epsilon/tools/pack_reference_charlie.swift)
- [pack_reference_terrain.swift](../assets/93/93425c46586b803da9fae79c4f68081244a2a5bd6862a3064b738cc32e3683f5.swift) — [versions/epsilon/tools/pack_reference_terrain.swift](../../versions/epsilon/tools/pack_reference_terrain.swift)
- [record_coordination.sh](../assets/ba/ba27a07e111c9f0f101ca6059eb58c1422a51c2ce47116c3fb602f6804a54ae7.sh) — [versions/epsilon/tools/record_coordination.sh](../../versions/epsilon/tools/record_coordination.sh)
- [validate_food_exports.swift](../assets/45/45a8df2f1401741801c8e23fccce4ef08a18db0c0de98f2192e4fb04fbd3f64a.swift) — [versions/epsilon/tools/validate_food_exports.swift](../../versions/epsilon/tools/validate_food_exports.swift)
- [AGENTS.md](../assets/a5/a5209e4a24178defed10058fcd5a415b023b03287328d3f15717e0ffac49f060.md.txt) — [history/AGENTS.md](../AGENTS.md)
- [verification.txt](../assets/b8/b8d307a8d6e0a56ffbae8124374d6a591ebfc2c3c14fb9b429167323d235507f.txt) — [history/inbox/factory-foundation/verification.txt](../inbox/factory-foundation/verification.txt)
- [history.py](../assets/84/84c78fcd8b3c382f140e73e2f57a0d1b70dadebd17868b87827fe59a01bac8bb.py) — [history/tools/history.py](../tools/history.py)
- [test_history.py](../assets/a5/a50d4d7873139bf3f88bf35c7c717500c97648619f9e757e8b2a95d3bd7ddae5.py) — [history/tools/test_history.py](../tools/test_history.py)
- [factory.py](../assets/6b/6b1f71e28b20ede9a513cee28946cbdad8fbfee2c28381d1f3e3c23c0559299b.py) — [versions/epsilon/tools/factory.py](../../versions/epsilon/tools/factory.py)
- [test_factory.py](../assets/ef/ef1f39980342a21afd4cf5c738efd1e3287c45e13b1323d9d4f82a78623a5e70.py) — [versions/epsilon/tools/test_factory.py](../../versions/epsilon/tools/test_factory.py)
- [.gitignore](../assets/6b/6bc59aa898c3fe1a61ae6914e913abe4bc9acb837781e0bfb89b37c6340f9a30) — [versions/zeta/.gitignore](../../versions/zeta/.gitignore)
- [.nvmrc](../assets/68/68ca3fba3b7e864770cb61aeb306d4bd4354b68ab4dd38450860c5d823e42a53) — [versions/zeta/.nvmrc](../../versions/zeta/.nvmrc)
- [AGENTS.md](../assets/57/57bfb6d77df729aaa3213081189c98fdeeed7a9a738e31fa5938dd8a2b2c0efe.md.txt) — [versions/zeta/AGENTS.md](../../versions/zeta/AGENTS.md)
- [ARCHITECTURE.md](../assets/a6/a61f0501218044bf879dc84db3926423c49632aa5c246dd4b2c73c07da11ad90.md.txt) — [versions/zeta/ARCHITECTURE.md](../../versions/zeta/ARCHITECTURE.md)
- [PLAN.md](../assets/81/81cb38e603623b0d46f86b507b90049d9b1a47987b3cd2a8d65f9ace76b091f1.md.txt) — [versions/zeta/PLAN.md](../../versions/zeta/PLAN.md)
- [README.md](../assets/54/54bb89925dc2e8f795a96bd5db1f1043fcc5524b8fc8795620a9fc1b157f0c7c.md.txt) — [versions/zeta/README.md](../../versions/zeta/README.md)
- [index.html](../assets/dd/dd27327d864a280011804a2895172f4938765686983f6f3608116506d05ed0d4.html) — [versions/zeta/index.html](../../versions/zeta/index.html)
- [package-lock.json](../assets/f5/f5a45fa962052c067c1b0f1e690c30d61ab0535bba04785802f1a01f40d68a41.json) — [versions/zeta/package-lock.json](../../versions/zeta/package-lock.json)
- [package.json](../assets/1d/1d1427bd83b4512a7e2e04bd017b3c6ee142280cca4cc21152e473af860eaf8c.json) — [versions/zeta/package.json](../../versions/zeta/package.json)
- [contracts.ts](../assets/6c/6ccd8b5e97aefcf9b5337d76aefa5b30cd7cf8981f1f2ff6c42c4cacb5d25908.ts) — [versions/zeta/src/assets/contracts.ts](../../versions/zeta/src/assets/contracts.ts)
- [registration.ts](../assets/aa/aaf9761137ba2d70c38ec112e9b3dc042fd86a656a6e3e9af04361f94dbf7779.ts) — [versions/zeta/src/domain/registration.ts](../../versions/zeta/src/domain/registration.ts)
- [review-clock.ts](../assets/e8/e8d1baebbdfc185a392ba75676652493cfd48a3c6a1dc60d1f8245b922b208b4.ts) — [versions/zeta/src/domain/review-clock.ts](../../versions/zeta/src/domain/review-clock.ts)
- [lifecycle.ts](../assets/42/4242f4c89c9951b3d6f495c564063454959f478bb04b87e896f4abfa29ad247a.ts) — [versions/zeta/src/game/lifecycle.ts](../../versions/zeta/src/game/lifecycle.ts)
- [loading.ts](../assets/9c/9cb6976a6bac985d56e60ccf4fa4b88d3d7cf8f28eb38254f965ef1c6e5b04df.ts) — [versions/zeta/src/game/loading.ts](../../versions/zeta/src/game/loading.ts)
- [BootScene.ts](../assets/84/8443c753ff44fa20ccbd07a7c28638b1c15fe010de462c8e49a7a16ceef79a5d.ts) — [versions/zeta/src/game/scenes/BootScene.ts](../../versions/zeta/src/game/scenes/BootScene.ts)
- [ReviewScene.ts](../assets/55/55cf3905c770595a1aee70097f14619e4c0ab99ed9ca820ade5ca6fdc557a8e7.ts) — [versions/zeta/src/game/scenes/ReviewScene.ts](../../versions/zeta/src/game/scenes/ReviewScene.ts)
- [FittedHead.ts](../assets/c1/c187c6c96173326f5d1b3aff797b9db96a1ca8048df8d52bfcefe3c8b209d3db.ts) — [versions/zeta/src/game/views/FittedHead.ts](../../versions/zeta/src/game/views/FittedHead.ts)
- [RopeStudy.ts](../assets/9a/9a07e6f89852266c9dd66af8e79b3c81a36020ac0fd17dd34691a9da71e2a3d8.ts) — [versions/zeta/src/game/views/RopeStudy.ts](../../versions/zeta/src/game/views/RopeStudy.ts)
- [main.ts](../assets/3c/3c7a8cec6ac97df84be36ab0cf6a2b614f9217ee4f73ee7403c1531f80752be4.ts) — [versions/zeta/src/main.ts](../../versions/zeta/src/main.ts)
- [style.css](../assets/ae/ae69f6e5cb81eb8220d3fe3c3d2fed982140ddc8a7e64636080ce5d94646849e.css) — [versions/zeta/src/style.css](../../versions/zeta/src/style.css)
- [review-ui.ts](../assets/60/608ea23326563c00fd9ec0d5d54106ea1da84a86517a1d9e879da65547a4e23d.ts) — [versions/zeta/src/ui/review-ui.ts](../../versions/zeta/src/ui/review-ui.ts)
- [contracts.test.ts](../assets/ac/ac9562783f8e3553ac65735c21594a2878a6850dc819fab6dd4a2a869051a400.ts) — [versions/zeta/tests/contracts.test.ts](../../versions/zeta/tests/contracts.test.ts)
- [lifecycle.test.ts](../assets/64/64c60d29a2cc6316d53b71f65634c6948e11ca14b80ceedc37d07a48c7599879.ts) — [versions/zeta/tests/lifecycle.test.ts](../../versions/zeta/tests/lifecycle.test.ts)
- [prepare-assets.mjs](../assets/4c/4c4eb54a3240361a9429afdb21d2330c7e04e9098bd7194699dcc2085b47089b.mjs) — [versions/zeta/tools/prepare-assets.mjs](../../versions/zeta/tools/prepare-assets.mjs)
- [prepare-assets.test.mjs](../assets/eb/eb11da46a9774a2085d0aa377047b078feab167194dbed256be4771d79f11d91.mjs) — [versions/zeta/tools/prepare-assets.test.mjs](../../versions/zeta/tools/prepare-assets.test.mjs)
- [tsconfig.json](../assets/e2/e2e4078dc837a2ecbf94ebe98692495a74999a7fd2fd4337a50b798b03f7e88c.json) — [versions/zeta/tsconfig.json](../../versions/zeta/tsconfig.json)
- [vite.config.ts](../assets/6b/6b9352967b2cc69f9ca1392e71a9d7783a8560e26ddef4b07fb6525a9459f133.ts) — [versions/zeta/vite.config.ts](../../versions/zeta/vite.config.ts)

## Related documentation

- [Factory workflow and phased roadmap](../../versions/epsilon/docs/engineering/FACTORY.md)
- [Contribution guide](../../CONTRIBUTING.md)
- [Repository agent instructions](../../AGENTS.md)
- [Repository delivery skill](../../.agents/skills/sinaps-delivery/SKILL.md)
- [Architecture decision](../../docs/decisions/0001-evidence-based-delivery.md)
- [CI workflow](../../.github/workflows/quality.yml)

## Archive record

132 source files, 132 distinct file contents. [Entry metadata](../entries/r20-01-software-factory-foundation.json) · [Snapshot hashes and provenance](../index.json)
