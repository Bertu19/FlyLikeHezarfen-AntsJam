# Fly Like Hezarfen

A 2D pixel-art endless flyer created in 27 hours for **Antsjam**, inspired by the 17th-century flight of Hezarfen Ahmed Çelebi over the Bosphorus from Galata Tower.

- **Play on itch.io:** https://qertu23.itch.io/fly-like-hazarfen
- **Repository:** https://github.com/Bertu19/FlyLikeHezarfen-AntsJam

## Gameplay & Features

- **Wings with Physical Handling Differences:**
  - **Classic Wing:** Balanced flight and gliding.
  - **Engine Wing:** +22% stronger upward lift for faster climbs.
  - **Phoenix Wing:** Lighter gravity for smoother glides plus a +25% bonus to earned Akce.
- **Customizable Particle Trails:** Switch between Wind Streams, Fire Sparks, and Gold Dust trails in the workshop.
- **Mid-Air Akce & Tailwind Gusts:** Collect floating Akce coins and pass through Tailwind rings for temporary hazard protection.
- **Escalating Difficulty:** Scroll speed, spawn frequency, multi-enemy waves (seagulls and launched stones), and speed multipliers scale with distance.
- **Audio & Feedback:** Scene-aware music transitions across menu, workshop, and gameplay, procedurally synthesized retro sound effects (`AudioStreamGenerator`), and impact screen shake.
- **Save & High Score:** Automatically saves `gold`, `best_distance`, unlocked/equipped wings, and particle effects to `user://save.cfg`.

## Controls

- **Flap / Climb:** `Space` (release to glide)
- **Menus & Workshop:** `Mouse`

## Project Structure

- `scenes/`: `MainMenu.tscn`, `Game.tscn`, `WingDesigner.tscn`, `Player.tscn`, `Seagull.tscn`, `Rock.tscn`, `Coin.tscn`, `Tailwind.tscn`
- `scripts/`: `Game.gd`, `GameManager.gd`, `MusicManager.gd`, `Player.gd`, `Rock.gd`, `Coin.gd`, `Tailwind.gd` (plus menu, workshop, and obstacle scripts)
- `assets/`: Sprites, backgrounds, and audio files

## Jam Compliance & Credits

- **Engine:** Godot Engine 4
- **Visuals & Code:** Custom hand-drawn pixel sprites and game systems created during the jam period with AI assistance in accordance with jam rules.
- **Music:**
  - *"Sahara Sunset – Oriental Relax (ambiance)"* by **djovan** (via Pixabay)
  - *"Medina Lights – Soft Oud & Kanun"* by **djovan** (via Pixabay)
- **SFX:** Procedurally generated in-engine via Godot's `AudioStreamGenerator`.