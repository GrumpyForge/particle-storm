<h1 align="center">Particle Storm · Cosmic Depths</h1>

<p align="center"><a href="https://github.com/anomalyco/blood"><img alt="Windows x64 · Blood · Direct3D 12" src="assets/platform.svg"></a></p>

<p align="center">
  <a href="https://github.com/GrumpyForge/particle-storm/releases/download/v1.0.0/Particle-Storm-250K.mp4"><img src="assets/250K-Infinity.png" alt="Download the 70-second Particle Storm demo (MP4)" width="100%"></a><br>
  <a href="https://github.com/GrumpyForge/particle-storm/releases/download/v1.0.0/Particle-Storm-250K.mp4"><strong>↓ Download the full demo · 1:10 · 1080p · MP4 · 193 MB</strong></a><br>
  <sub>Open the downloaded MP4 in your video player. The screenshot is not an embedded player.</sub>
</p>

<p align="center"><strong>A lightweight, real-time 3D particle experiment built with <a href="https://github.com/anomalyco/blood">Blood</a> and Direct3D 12.</strong><br>
250,000 interactive particles · four procedural worlds · native Windows x64</p>

<table>
<tr><td align="center">
<h2>Built with <a href="https://github.com/anomalyco/blood"><img src="assets/blood.png" width="26" alt=""> Blood</a></h2>
<p>Drag a galaxy out of shape and watch it settle back into orbit. With <a href="https://github.com/anomalyco/blood"><strong>Blood</strong></a>, we wrote both the mathematics that move 250,000 particles and the controls that put them in your hands.</p>
<p><strong>Thank you to the entire team at Anomaly</strong> for building the language and SDK, and for sharing the source that let us take this experiment further.</p>
</td></tr>
</table>

## ✨ What it is

Particle Storm II, **Cosmic Depths**, is a native Windows application that calculates its scenes while it runs. It does not play a prerecorded animation and does not need internet access, Python or an external asset pack at runtime.

- Up to **250,000** active particles
- Four procedural scenes: **Galaxy, Bloom, Helix and Infinity**
- Mouse attraction and release waves
- 3D orbit camera, zoom, palettes, halos and procedural nebulae
- Custom HLSL pixel composition through **Direct3D 12**
- Compact release executable: approximately **1.18 MB**

[**↓ Windows v1.0.0**](https://github.com/GrumpyForge/particle-storm/releases/download/v1.0.0/StormII.exe) · [Release notes & checksums](https://github.com/GrumpyForge/particle-storm/releases/tag/v1.0.0)

## 🌌 Four worlds · one simulation

| Galaxy · orbital arms | Bloom · folding petals |
|:---:|:---:|
| ![Galaxy](assets/250K-Galaxy.png) | ![Bloom](assets/250K-Bloom.png) |
| **Helix · twin spirals** | **Infinity · interwoven trails** |
| ![Helix](assets/250K-Helix.png) | ![Infinity](assets/250K-Infinity.png) |

The demonstration video uses the real application, manipulated continuously. Its music is **“Adrift Among Infinite Stars” by Scott Buckley**, used under CC BY 4.0. The music is not part of the application executable.

## 🖥️ Requirements

- Windows x64
- Direct3D 12 graphics with Shader Model 6.0 support and an up-to-date driver
- Microsoft Visual C++ runtime where required by the target Windows installation
- Updated graphics drivers are recommended

Tested on one Windows x64 system. Frame rates vary with the processor, graphics device, driver and window size.

## ▶ Installation

1. Open [Release v1.0.0](https://github.com/GrumpyForge/particle-storm/releases/tag/v1.0.0) and expand **Assets**.
2. Download `StormII.exe` and `SHA256SUMS.txt`.
3. In PowerShell, from the download folder, verify the file:

   ```powershell
   Get-FileHash .\StormII.exe -Algorithm SHA256
   ```

4. Compare the result with the matching line in `SHA256SUMS.txt`.
5. Run `StormII.exe`. It is an unsigned experimental executable, not an installer. Keep Windows security enabled.

If Windows reports a missing `VCRUNTIME140.dll`, install the official [Microsoft Visual C++ x64 Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe). If motion is slow, select **10K** or **1K**. If Direct3D 12 or the graphics driver cannot initialize the renderer, the application may fail to start. The source and build instructions are included for developers who want to investigate or adapt the experiment.

## 🎮 Controls

- **Drag in the image**: attract particles, then release a wave
- **Camera + drag**: orbit the view
- **Scroll**: zoom
- **Galaxy / Bloom / Helix / Infinity**: change the procedural world
- **Palette**: cycle colors
- **Halo / Cosmos**: toggle visual layers
- **Particle count**: cycle `100K → 250K → 1K → 10K → 100K`
- **F2**: hide or show controls
- **F3**: start the interactive showcase
- **F4**: camera mode
- **F11**: fullscreen
- **Esc**: restore controls, stop the showcase, or quit

## 🧩 How it works

| Part | Role |
|---|---|
| [**Blood**](https://github.com/anomalyco/blood) source | Input, UI, fixed-step particle motion, camera, projection and interaction logic on the CPU |
| HLSL shader | Procedural nebulae, star field, halo, palette and lens composition |
| Direct3D 12 host | Windows presentation path and GPU shader execution |
| External assets at runtime | None |

The particle positions and interactions are calculated procedurally. The shader receives compact intensity fields and parameters, then composes the final image on the graphics device. This is a focused experiment, not a general-purpose game engine or a scientifically accurate astrophysics simulation.

## 📊 Reference measurements

Measured on the reference machine, with a 1,280 × 720 application image and no simultaneous recording. These are application submission intervals, not optical display measurements:

| Scene | Particles | Median FPS |
|---|---:|---:|
| Galaxy | 100,000 | 82.05 |
| Galaxy | **250,000** | **51.25** |
| Bloom | 100,000 | 92.57 |
| Helix | 100,000 | 73.33 |
| Infinity | 100,000 | 64.71 |

See [`MEASUREMENTS.md`](MEASUREMENTS.md) for the complete campaign and limitations.

## 🛠️ Build from source

This experiment targets [**Blood**](https://github.com/anomalyco/blood) **0.0.22**, SDK commit [`0d07ddc`](https://github.com/anomalyco/blood/tree/0d07ddcf89721ce27cff19f8a346029fc0f28937). Pre-release toolchains can change.

Build orchestration uses Python 3, but Python is not required to run the release executable. Windows x64 development also needs the matching [**Blood**](https://github.com/anomalyco/blood) distribution, Clang/LLD, the Windows SDK and DXC.

1. Put the matching [**Blood**](https://github.com/anomalyco/blood) distribution under `BLOOD_HOME`, containing `bin/blood.exe` and the [pinned SDK archive](https://codeload.github.com/anomalyco/blood/zip/0d07ddcf89721ce27cff19f8a346029fc0f28937) renamed to `source.zip`.
2. Set `BLOOD_CC` to the full path to `clang.exe` and `DXC` to the full path to `dxc.exe`.
3. From a fresh checkout of `src`, run:

   ```powershell
   python .\build.py
   ```

The script creates a private working SDK copy, applies the Windows Direct3D 12 experiment only there, embeds `cosmos.hlsl`, and produces `StormII.exe`. Do not use a shared SDK directory as the working tree.

## 📁 Repository layout

- `src/` — Cosmic Depths source and reproducible build script
- `classic/` — preserved Particle Storm Classic source
- `assets/` — reference capture stills
- `MEASUREMENTS.md` — measured results and limits
- `notices/` — [**Blood**](https://github.com/anomalyco/blood) SDK and third-party notices
- [GitHub Releases](https://github.com/GrumpyForge/particle-storm/releases) — Windows executable, video and checksums

## Project & ecosystem

| <a href="https://github.com/GrumpyForge"><img src="https://avatars.githubusercontent.com/u/262408063?v=4" width="32" alt="GrumpyForge"></a> | <a href="https://github.com/anomalyco/opencode"><img src="assets/opencode.png" width="32" alt="OpenCode"></a> | <a href="https://github.com/anomalyco/blood"><img src="assets/blood.png" width="32" alt="Blood"></a> |
|:---:|:---:|:---:|
| **[GrumpyForge](https://github.com/GrumpyForge)** | **[OpenCode](https://github.com/anomalyco/opencode)** | **[Blood](https://github.com/anomalyco/blood)** |
| Project creator | Related Anomaly project | Language & SDK |

Independent project by GrumpyForge. The [OpenCode icon](https://github.com/anomalyco/opencode/blob/e654298e91eaaa9c7f85722807dbd5a3b9f2ac2d/packages/ui/src/assets/favicon/favicon-96x96-v3.png) and [**Blood**](https://github.com/anomalyco/blood) [icon](https://github.com/anomalyco/blood/blob/377416d3004429fa65d90360000edeed9c10fe3b/site/public/favicon-32.png) identify their respective projects, not sponsorship or authorship.

## 🎵 Music credit

Music: **“Adrift Among Infinite Stars” by Scott Buckley**, excerpted (5:23–6:33), faded and synchronized to this video under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Source and attribution details: [scottbuckley.com.au](https://www.scottbuckley.com.au/library/adrift-among-infinite-stars/).

## ⚠️ License and notices

The original project code is not granted a separate open-source license yet. [**Blood**](https://github.com/anomalyco/blood) SDK and third-party notices apply only to their respective components. Please read [`notices/`](notices/) before reusing anything.
