# Serugai Addon Suite

A small World of Warcraft addon containing a collection of chat commands and quality-of-life effects.

## Features

### Movement Speed

Check the movement speed of your character or your current target.

```text
/speed
/spd
```

- Your own speed is shown when no target is selected or when the target is you.
- Your target's speed is shown when you have a different player targeted.

### Dress-Up Preview

Open the Dressing Room and show the current player or target without equipped clothing.

```text
/naked
/nakey
/nude
```

### Random Poker Hand

Draw five random cards and print the hand to the chat frame.

```text
/poker
/pkr
```

### Rainbow Text

Print a message using repeating rainbow colors.

```text
/rainbow Hello, Azeroth!
/rb Hello, Azeroth!
```

Run a command with no text, `help`, or `?` to display that command's usage.

### 100 Roll Announcement

When a roll from a system chat message is exactly 100, the addon prints a special "perfect 100" announcement in chat.

### Level-Up Sound

The addon plays `audio/ff7.mp3` instead of the default level-up sound when a character gains a level.

## Main Commands

| Command | Description |
| --- | --- |
| `/sas` or `/serugai` | Display the available addon commands |
| `/speed` or `/spd` | Check movement speed |
| `/naked`, `/nakey`, or `/nude` | Undress the player or target in the Dressing Room |
| `/poker` or `/pkr` | Print a random five-card hand |
| `/rainbow` or `/rb` | Print text with rainbow colors |

## Installation

1. Download or clone this repository.
2. Place the `Serugai_Addon_Suite` folder inside the World of Warcraft addon directory:

   ```text
   <WoW installation>/_retail_/Interface/AddOns/
   ```

3. Start or restart World of Warcraft.
4. Enable **Serugai Addon Suite** from the AddOns menu on the character selection screen.

## Requirements

- World of Warcraft Retail
- The `audio/ff7.mp3` file must remain in the addon's `audio` folder.

## Files

- `core.lua` — addon commands and event handlers
- `Serugai_Addon_Suite.toc` — World of Warcraft addon metadata
- `audio/ff7.mp3` — custom level-up sound
- `images/Glorp.tga` — addon icon artwork
