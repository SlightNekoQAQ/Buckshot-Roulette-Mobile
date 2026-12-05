# Android Build and Performance Handoff

This document is for the cloud build agent working on the `android-performance` branch of `SlightNekoQAQ/Buckshot-Roulette-Mobile`.

## Goal

Build an installable Android APK containing the current performance changes, then validate that they preserve the original presentation and gameplay. The goal is to improve runtime efficiency without lowering visual quality.

Do not change any of the following to improve frame rate:

- Rendering method (`Forward Plus`)
- Native render resolution or viewport scaling
- Shadow resolution (mobile directional shadow size is 1024)
- Texture quality, filtering, mipmaps, anti-aliasing, lighting, or post-processing quality
- Frame-rate cap or other settings that trade image quality or responsiveness for performance

Do not claim zero dropped frames or universal compatibility without measured evidence across a defined device matrix.

## Source and build

- Repository: `SlightNekoQAQ/Buckshot-Roulette-Mobile`
- Branch: `android-performance`
- Performance commit: `31404484964349de6713a19a018a893e9d5a5e11` (subject to newer commits on this branch)
- Godot version: `4.3`, matching the project and existing export preset
- Android export preset: `Android`
- Export an installable **debug APK** for owner acceptance. Do not publish a release or redistribute it.

Check out the branch with Git LFS enabled and verify that scenes, models, instances, and `main player` contain real files rather than LFS pointer text. The repository's existing `.github/workflows/mobile-build.yaml` also exports Android, but runs on macOS and builds iOS as well. There is an Android-only workflow at `.github/workflows/android-performance.yaml`; it is intended to run on pushes to `android-performance`.

Recommended local commands from the repository root, using the Godot 4.3 executable and installed Android export templates/SDK:

```sh
git lfs pull
git lfs fsck
godot --headless --editor --path . --quit
godot --headless --verbose --path . --export-debug Android build/android-performance.apk
```

Before export, confirm the Android debug keystore and SDK are configured for the build account. Preserve the checked-in `export_presets.cfg`; do not commit local SDK paths, keystore credentials, signing keys, or generated build output.

## Current changes to inspect

The performance commit changes only GDScript runtime behavior:

- Camera transitions, hand movement, camera shake, low-pass filter transitions, barrel segment fades, button presses, and text scaling disable their `_process` callback while idle and enable it while active.
- Empty `_process` callbacks were removed from `RoundClass`, `ShellBranch`, and `ShellSpawner`.
- Steam callbacks are skipped when the Steam singleton is unavailable.
- Defensive duration checks avoid division by zero in affected transitions.

Review callback lifecycle and animation completion for regressions. In particular, exercise repeated/overlapping button presses, interrupted camera transitions, hand pickup and return, barrel growth/fade, text firing, and scenes/platforms without Steam.

## Required validation

1. Import the full LFS-hydrated project using Godot 4.3; capture and fix all script parse, missing-resource, and import errors.
2. Export the Android debug APK and verify it is non-empty and signed/installable.
3. Install and launch it on available Android hardware. Do not treat a successful export as proof of runtime correctness.
4. Compare representative scenes against the original build at the same device resolution and rendering settings. Verify shadows, textures, transparency, UI layout, camera transitions, animations, and audio behavior are unchanged.
5. Measure frame-time and thermal behavior on more than one mainstream Android GPU family if hardware is available. Record device/GPU, Android version, renderer, scene, test duration, median and 95th-percentile frame time, and observed stutters. Compare against the unmodified build under the same conditions.
6. Report any untested device classes and remaining risks. Universal zero-stutter behavior cannot be established from one APK build.

## Deliverables

Return:

- APK artifact or secure artifact URL, with SHA-256 and file size
- Build commit SHA, Godot version, export preset, and success/failure logs
- Import and install/launch validation results
- Visual comparison and performance measurements, including test hardware
- Any fixes made, with commit SHAs; do not silently change visual-quality settings

The repository has no declared license in the checked-out source. Limit the APK to private owner evaluation unless redistribution rights are confirmed.
