# Dino Runner Game

A landscape endless-runner arcade game built with **Flutter** and **Flame**, featuring a green-arcade overlay system, parallax backgrounds, Hive persistence, a checkpointed preload flow, and a dynamic life-pickup mechanic.

## Author

- *AmmarDev99*

## Features

- **Preload Flow (`PreloadMenu` / `PreloadScene`):** Glassmorphic loading card with a skewed `GAME` badge, tabular percentage counter, checkpoint slowdowns (25%, 50%, 75%, 100%), safe sprite/GIF fallback handling, and a jump sound cue on completion.
- **Green Arcade Overlays:** Styled `MainMenu` (with Dino GIF preview and music toggle), `Hud`, `PauseMenu`, `GameOverMenu`, and `SettingsMenu`.
- **Dynamic Life Pickup (`LifePickup`):** Spawns on the track every `lifeInterval` points (default `25`) when `lives < 5`. Rendered as a scalable vector heart path (`Path`, no circle aura) so Dino can collect (`+1` life, capped at `5`, with SFX) or miss it off-screen.
- **HUD Heart Indicator:** Displays filled/border red-accent heart icons (`Icons.favorite` / `Icons.favorite_border`) while `lives < 5`.
- **Audio & Persistence:** Background music and SFX toggles (`AudioManager`) backed by Hive (`PlayerData` and `Settings`).
