# First Bites rendered frame times

Godot 4.6.3 Compatibility WebGL2, Foxtrot Web export, macOS 26.7.3 arm64. Playwright 1.64.0 ran headless Chromium 156.0.8078.4 with a 1460 × 888 canvas, DPR 1, using ANGLE Metal on Apple M1 Pro and ANGLE Vulkan SwiftShader on the same machine. All rows below use the final resize-aware scene. The three measurements ran sequentially with no screenshots taken during the timed windows. [Exact commands](commands.md)

After warm-up, the browser collected approximately 32 seconds of Godot RenderingServer.frame_post_draw timestamps per condition. Steering used normal game physics and restarted the winning route. Samples were published in ten-frame batches, so durations differ slightly. The table gives the number of sampled post-draw events in RUNNING phase in addition to the total. These are rendered frames. Browser presentation latency, hardware energy use and individual GPU shader timings were not instrumented.

| Backend and condition | Intervals | Seconds | FPS | P99 ms | Frames over 18 ms | Moving frames | Raw sample |
|---|---:|---:|---:|---:|---:|---:|---|
| Apple M1 Pro · Metal | 1920 | 32.00 | **60.00** | 18.52 | 90 | 1869 | [Intervals](reviewed/bench-metal.json) |
| SwiftShader · complete scene | 560 | 32.51 | **17.23** | 66.42 | 560 | 540 | [Intervals](reviewed/bench-swiftshader.json) |
| SwiftShader · scenery and soil hidden | 630 | 32.01 | **19.68** | 63.18 | 630 | 608 | [Intervals](reviewed/bench-no-scenery-swiftshader.json) |

The renderer change moved the full scene from 17.23 to 60.00 FPS on this machine. Hiding the entire prototype painting, including its soil and foliage, gave 19.68 FPS on SwiftShader. This control retains the live board, actor, HUD and their rendering passes. The software backend accounts for a larger difference here than drawing the prototype scenery. No retrospective frame trace exists for the old still’s 7 FPS reading. Screenshot collection and renderer startup can affect the HUD value.

Foxtrot requires an average of at least 59.5 FPS and zero intervals above 18 ms in the documented physical-device release check. The hardware sample recorded 90 intervals above 18 ms. Both software samples missed the 60 FPS target. Performance sign-off is **unverified**. The oldest supported phones, low-power computer and native macOS player were outside this Web prototype measurement. [Foxtrot verification standard](../../../../../../VERIFICATION.md)

Final Web pack SHA-256: `074177871cf289791f04f6107624d178d438cd64ac0bde62472a2ac904261e38`.
