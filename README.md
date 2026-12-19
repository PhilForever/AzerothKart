# Azeroth Kart

A top-down kart racer you play inside World of Warcraft: Forever. Race the
clock on fourteen tracks across Azeroth, or race your party.

Fan-made addon, not affiliated with or endorsed by Blizzard Entertainment.

## What is in it

- **Fourteen tracks in four cups.** Mirage Raceway; the Capital Cities Cup
  (Stormwind, Ironforge, Darnassus, Orgrimmar, Thunder Bluff, Undercity);
  the Scarlet Crusade Cup, four sprints through the Scarlet Monastery; and
  the Battlegrounds Cup (Warsong Gulch, Arathi Basin, Alterac Valley).
- **Ten karts** in three handling classes: balanced, heavy and agile.
- **Drift and boost.** Hold Space through a turn to charge a drift, let go
  for a boost.
- **Highscores** on every track. Your best time is saved, and times are
  exchanged automatically with guildmates and with people in your party or
  raid who also run the addon.
- **Party races for up to eight.** In a party or raid, one player opens a
  room and the rest join with one click.

## Install

1. Download the latest ZIP from [Releases](https://github.com/PhilForever/AzerothKart/releases).
2. Extract it into `World of Warcraft\_forever_\Interface\AddOns\`, so that
   the path ends in `Interface\AddOns\AzerothKart\AzerothKart.toc`.
3. Restart the game completely. On the character screen, open **AddOns**
   and make sure **Azeroth Kart** is ticked for the character you play.

## Play

Type `/azkart`.

| Key | What it does |
| --- | --- |
| W or Up | Accelerate |
| S or Down | Brake, then reverse |
| A / D or Left / Right | Steer |
| Space while turning (at speed) | Drift; hold it to charge |
| Release Space | Boost |
| Esc, or the Stop button | End your run |

Pass the gates in order; the screen names the next one. Most tracks are
three laps; the Scarlet Crusade tracks and Alterac Valley are sprints, one
run from start to finish. Grass, rough ground and deep snow slow you down,
walls scrub speed, and ice takes your grip.

## Multiplayer

Party races take up to eight players: a party of five, or a raid for more.
Everyone needs the same version of the addon.

1. Group up, then everyone types `/azkart` and clicks **Multiplayer**.
2. One player picks a track and clicks **Open Room**. The others see the
   room and click **Join**.
3. Everyone clicks **Ready**, and the host clicks **Start Race**.
4. After the race the host can pick another track and click **Next Race**.

A **two-player duel by name** on the same screen races one friend without
a group.

## Good to know

- Karts do not collide with each other; you race side by side.
- In a multiplayer race each player's time is the one their own game
  measured.
- Highscores travel between guildmates and people who group together.
  There is no realm-wide or global board.
- The keyboard is only taken over during a race you started, never in
  combat. Entering combat closes the game window.

## Credits

Goblin Mortar Trike: erwtenpeller and Chriz (Vast Graphics). Steam Tank,
Dwarven Biker, Gryphon Rider and Gyrocopter: the ITE project on wc3c.
Dwarf Car, Orc Demolisher, Meat Wagon and Glaive Thrower: Blizzard
Entertainment (Warcraft III). Goblin Pod Racer: Blizzard Entertainment
(World of Warcraft). The cities, the Scarlet Monastery and the
battlegrounds are painted from Blizzard Entertainment's Warcraft III art.
Where each picture comes from is recorded in
[docs/art/ASSET_SOURCES.md](docs/art/ASSET_SOURCES.md).

World of Warcraft and Warcraft are trademarks of Blizzard Entertainment, Inc.

## For developers

The addon is `addon/AzerothKart/`. Its simulation, race rules and network
protocols are plain Lua with offline tests in `tests/`; nothing in the
game is needed to run them.

- `python scripts/test_lua.py --runtime lua51` runs the Lua suite
  (`requirements-dev.txt` names its one dependency).
- `python scripts/build_release.py` builds the release ZIP into `release/`
  (needs numpy).
- [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) is the running development
  log, [docs/INDEX.md](docs/INDEX.md) lists the design documents, and
  [CHANGELOG.md](CHANGELOG.md) records every change.
