# Serugai Forever

A World of Warcraft addon containing a launcher for future games and tools.

## Usage

Run:

```text
/sf
```

Use the **Soundboard** entry to open the murloc soundboard. Use **Main Menu** to return to the launcher.

## Custom Background

To replace the main-frame background:

1. Create or save a PNG as exactly `640 × 480` pixels.
2. Place it in:

   ```text
   wow/Serugai_Forever/assets/main-background.png
   ```

3. Reload the addon UI with `/reload` in World of Warcraft.

The launcher frame already loads `assets/main-background.png`; no Lua changes are needed after renaming the image correctly.

## Installation

1. Place the `Serugai_Forever` folder inside:

   ```text
   <WoW installation>/Interface/AddOns/
   ```

2. Start or restart World of Warcraft.
3. Enable **Serugai Forever** from the AddOns menu.

No custom artwork or sound files are required, but a custom main-frame PNG is supported.

## Files

- `core.lua` — launcher window and slash command
- `soundboard.lua` — murloc soundboard pane
- `Serugai_Forever.toc` — addon metadata and Lua load order
