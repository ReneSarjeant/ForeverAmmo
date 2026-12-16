# ForeverAmmo

Automatic ammunition management for World of Warcraft Forever.

Version 1.1.0 targets WoW Forever 1.60.1 (interface 16001).

ForeverAmmo keeps your current ammunition until it runs out or you change to a weapon that needs a different type. It checks your bags for arrows for bows and crossbows, or bullets for guns, and skips ammunition above your level.

The addon ranks ammunition by DPS from English tooltips. It prefers readable DPS values and uses item level to break ties or estimate the best choice when no DPS values are available.

## In combat

ForeverAmmo attempts to reload during a fight. **In-combat equipping has passed simulated Lua tests but still needs confirmation in WoW Forever.** If the swap fails, equip ammunition manually or use `/fammo retry` once your cursor is clear.

## Install

1. Choose **Code → Download ZIP** on GitHub and extract the archive.
2. Rename the extracted folder containing `ForeverAmmo.toc` and `ForeverAmmo.lua` to `ForeverAmmo`.
3. Place that folder in `World of Warcraft/_forever_/Interface/AddOns/`. Check that the file path ends in `AddOns/ForeverAmmo/ForeverAmmo.toc`.
4. Restart WoW, enable ForeverAmmo in the AddOns list, and type `/fammo` in chat.

## Commands

| Command | Action |
| --- | --- |
| `/fammo` | Show loaded ammunition and the best compatible replacement in your bags. |
| `/fammo retry` | Retry a failed reload. Keeps compatible ammunition if you still have some loaded. |

## Verify a combat reload

Carry two compatible ammunition types. Leave only a few shots of the loaded type across all bags. Check the expected replacement with `/fammo`, then use the last shots in a low-risk fight. While still in combat, check that the replacement is loaded and shooting continues. If it fails, record the chat warning and any Blizzard error.

## License

[MIT](LICENSE)
