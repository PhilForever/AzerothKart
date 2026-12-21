# Minimap button

Added 2026-12-21 at the owner's request: "Let's add an optional minimap icon yeah? on by default but able to turn off in settings." Offline-tested; client check NOT RUN.

![The icon at 1x, 2x and 8x on a plain dark disc](minimap-button.png)

## What it does

A round button on the minimap's rim with a kart in it (`addon/AzerothKart/MinimapButton.lua`):

| Action | Result |
|---|---|
| Click | Opens or closes the window, as `/azkart` does (closing during a race ends the race, as the Close button does) |
| Right-click | Opens the window on Settings. During a race the window just shows; in a party room the room's screen stays (both are `Menu.Show`'s own rules) |
| Drag | Moves the button round the rim; the place is saved when the drag ends |
| Hover | A tooltip: "Azeroth Kart", then "Click to open or close.", "Right-click for Settings." and "Drag to move it round the minimap." |

It shows by default. **Settings → Minimap button** hides it and shows it again; the choice is saved at once. With the button hidden, `/azkart` still opens the window and Settings.

## Place

- The angle is in degrees, anticlockwise from the minimap's right. The default is 200: on the left, a little low.
- The button's centre sits 5 units outside the minimap's edge (`MinimapButton.RIM`), anchored to the minimap's centre.
- Minimap addons may make the minimap square or partly square and say so through `GetMinimapShape()`. A round quarter keeps the button on the rim; a square one slides it along the edge, with the corner at 45 degrees. The shapes read are `SQUARE`, `CORNER-X` (only that corner round), `SIDE-X` (the two quarters on that side round) and `TRICORNER-X` (all but the corner opposite X round). Anything else, or a `GetMinimapShape` that fails, counts as round.
- Those addons may reshape the minimap after Azeroth Kart loads, so the button finds its place again at the end of every loading screen (`PLAYER_ENTERING_WORLD`).

## Art

- **The kart:** `addon/AzerothKart/Assets/UI/MinimapIcon.tga`, 32 × 32, 4 KiB, from `scripts/build_minimap_icon.py` (`--check` verifies its bytes, `--preview` writes the picture above). It is the Steam Tank's own sprite-sheet frame side on, without its soft shadow, averaged down. No new art.
- **Why the Steam Tank:** six karts, side on and three-quarter, with and without shadow, were compared inside the ring at 22 and 34 screen pixels (18 UI units at about 1080p and at 1440p). The brass tank side on read best: a vehicle with wheels, standing out from the dark disc.
- **Why 32 texels:** the kart is drawn 18 × 18 UI units, and a TGA stores no smaller copies (mipmaps), so the texture is about the size it is drawn.
- **The AddOn list's icon** is the same file: `## IconTexture: Interface\AddOns\AzerothKart\Assets\UI\MinimapIcon.tga` in both TOCs (since 2026-12-21; before, the list showed the client's question mark for Azeroth Kart). Forever's AddOn list reads the field; other Forever addons give it a 32 × 32 TGA too. `validate_project.py` checks that both TOCs name this file and that the addon ships it.
- **The ring, the dark disc and the hover glow** are the client's own textures, by file ID: 136430 (`Interface\Minimap\MiniMap-TrackingBorder`), 136467 (`Interface\Minimap\UI-Minimap-Background`) and 136477 (`Interface\Minimap\UI-Minimap-ZoomButton-Highlight`), the same three that other addons' minimap buttons use. All three are in the 1.60.1 client's files. Nothing from the client is stored in the repository.
- **Layout** (UI units, from the button's top left; the button is 31 × 31): the ring 53 × 53 at 0, 0, so its gold circle is centred near 16, −16; the disc 20 × 20 at 6, −6; the kart 18 × 18 at 7, −7, a unit further down and right while the button is held.

## Saved

Two fields in `AzerothKartDB.preferences` (version 1, written by `Menu.lua`'s `save`):

| Field | Values | Default |
|---|---|---|
| `minimap` | boolean | true (shown) |
| `minimapAngle` | a finite number, kept in [0, 360) to a tenth of a degree | absent: 200 |

Anything else falls back to the default. The button is made once when the addon loads. If it cannot be built, it is hidden, the chat says "Azeroth Kart: minimap button unavailable (…); /azkart opens the window." and the Settings check only changes the saved choice.

## Budget

The button is one frame and three textures on the minimap, outside the window's pool. The Settings check adds a check button and two labels to the window's pool, which is now 135 frames, 247 textures and 297 font strings. Nothing runs per frame except while the button is dragged.

## Tests (offline)

`tests/test_menu.lua` runs against a stand-in minimap (140 × 140) and tooltip:

- the default place; the offsets on round, square, `CORNER-`, `SIDE-` and `TRICORNER-` minimaps and an unknown shape;
- click, a second click, right-click to Settings, the tooltip's lines and its hiding;
- the Settings check hiding and showing the button, and saving;
- a drag: the held kart, no tooltip, following the cursor at two minimap scales, the saved place, nothing created;
- a square shape found at the end of a loading screen, and a failing `GetMinimapShape`;
- no Settings over a race in progress;
- a hidden button and its place after a reload; no minimap at all; a minimap the button cannot use; a button made without preferences.

Eighteen deliberate faults in the button and its preferences were each caught. The budget checks in `tests/test_menu.lua` and `tests/test_ui.lua` count the new check.

## Client check (NOT RUN)

See [the manual checklist](../../../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-minimap-button-check-proposed).
