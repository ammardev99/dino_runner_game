
# Changelog

All notable changes to **Dino Runner Game** by **AmmarDev99**.

## [Unreleased]

### Added

- **Life Pickup Mechanic (`LifePickup`):** Spawns a collectible heart on the runner track every `lifeInterval` points (default `25`) when `lives < 5`, incrementing lives up to `5` with SFX on collision and despawning off-screen if missed.
- **HUD Life Icon:** Added conditional heart indicators (`Icons.favorite` / `Icons.favorite_border`) when `lives < 5`.
- **Preload Experience:** Added `PreloadMenu` and `PreloadScene` with checkpointed progress (25%, 50%, 75%, 100%), safe sprite/GIF fallbacks, skewed `GAME` badge, and completion jump SFX.

### Fixed

- Resolved `Matrix4` import collisions between Flame and Flutter using `hide Matrix4`.
- Prevented `LateInitializationError` and asset crashes with null-safe sprite handling and GIF fallbacks.
- Replaced `TextPainter` icon rendering on the track with a `Canvas` `Path` heart (glow circle removed) and tied sizing to `LifePickup.size`.

## [1.0.0] - 2026-12-18

### Commits on `main`

- `fd849b2` (via `82f5743`): Set app name and icon (`life interval` / branding updates).
- `82f5743` (via `bbd2dd8`): Redesigned game overlays with green arcade theme, GIF preview, and music controls.
- `bbd2dd8` (via `0d320ed`): Created game config (`DinoRun`, `Dino`, `EnemyManager`, `AudioManager`).
- `0d320ed` (via `17de964`): Created models and enums (`PlayerData`, `Settings`, `EnemyData`, Hive adapters).
- `17de964` (via `b6d905e`): Created menu, settings, pause, and game over widgets.
- `b6d905e` (via `61eb6c7`): Added game branding and image assets.
- `61eb6c7` (via `2d0acad`): Initial game setup.
- `2d0acad`: Initialized `main` branch.
