# Reference measurements · Cosmic Depths v1.0.0

Windows x64 · 1280 × 720 viewport plus controls · 1920 × 1080 intensity field · no screen recorder. Six runs per scene, each with 60 warm-up intervals excluded and 900 measured intervals. Values are medians of run statistics. FPS measures submissions, not display refresh or GPU time.

| Scene | Population | FPS | P95 interval (ms) | P99 (ms) |
|---|---:|---:|---:|---:|
| Galaxy | 100K | 82.05 | 15.67 | 18.81 |
| Galaxy | 250K | 51.25 | 25.68 | 28.59 |
| Bloom | 100K | 92.57 | 13.81 | 17.75 |
| Helix | 100K | 73.33 | 16.99 | 20.57 |
| Infinity | 100K | 64.71 | 19.70 | 23.10 |

Run `StormII.exe --250k halo orbit sky` from PowerShell with ` .\StormII.exe --250k halo orbit sky 2> results.txt`. Other scene names: `rose`, `helix`, `knot`. The third number after `F` is the interval in nanoseconds. Changing the window size, driver, CPU or recording settings can affect results. Video encoding at 60 fps is not a claim of 60 unique frames per second.
