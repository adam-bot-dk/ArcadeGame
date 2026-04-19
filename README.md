# StackerGame

Mobile-first tap-to-drop stacking game for **Godot 4.x**. Target platforms: **iOS** and **Android**, with desktop for testing.

## How to play

1. Open the project folder in Godot (or open `project.godot`).
2. Run the main scene (**F6**) or run the project (**F5**).
3. Tap **START GAME**.
4. A block moves left and right along the top of the playfield. **Tap anywhere** (or left-click on desktop) when it lines up with the stack to drop it.
5. **Close alignment** with the block below scores more and builds **combo**; **wide misses** reduce score. **Game over** happens only when the new block has **less than ~10 px** of horizontal **overlap** with the block under it (not center distance).
6. Speed **increases** as your score rises (capped at a maximum speed).

## Gameplay flow

- **Start screen** → tap **START GAME** → gameplay.
- **Game over** → **RESTART** returns to the start screen (tap **START GAME** again to play).

## Project structure

```
StackerGame/
├── project.godot          # Viewport size, stretch, portrait orientation
├── export_presets.cfg     # Export presets (e.g. Android)
├── README.md
├── QUICK_START.md
└── scenes/
    ├── main.tscn          # UI + playfield layout (phone-sized logical resolution)
    └── main.gd            # Rules, scoring, input, block lifecycle
```

## Architecture (mobile-ready)

| Piece | Role |
|--------|------|
| **Main** (`Node2D`) | Runs game logic: movement, drops, scoring, game over, UI visibility. |
| **Background** / **ScoreBoard** | Full-screen and HUD `Control`s with **`mouse_filter = IGNORE`** so touches reach `Main` during play (otherwise the background would eat input). |
| **StartScreen** / **GameEndScreen** | Modal overlays; buttons use normal **`STOP`** focus so taps work on **START** / **RESTART**. |
| **StackContainer** (`Node2D`) | Parent for all blocks at the bottom of the screen; horizontal playfield width comes from **`get_viewport().get_visible_rect()`** (Godot 4 root is a **Window**, not a **Viewport** — do not call `get_viewport_rect()` on `/root`). |

Design resolution is **390×844** (portrait, iPhone-style logical size) with **canvas_items** stretch and **expand** aspect so exports scale to real devices.

## Reference values (current code)

| Topic | Value |
|--------|--------|
| Viewport | 390 × 844 (portrait) |
| Block speed | 250 → 450 px/s (ramps with score) |
| Perfect drop | ≤ 15 px horizontal error vs previous |
| Good drop | ≤ 30 px |
| Game over | horizontal overlap with block below &lt; ~10 px |
| Block width | 160 px (`±80` half-width) |

## Exporting

- **Android**: Project → Export → Android; set package name; build APK/AAB.
- **iOS**: Project → Export → iOS; set bundle id; open exported Xcode project and sign.

## Development

- **Godot**: 4.6.x (see `project.godot` `config/features`).
- **Testing**: Desktop uses **mouse**; devices use **touch** — both are handled in `main.gd`.

---

Built with Godot Engine — April 2026
