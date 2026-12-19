# The GBR launcher: design note (main chat 182, 2026-12-02; for Jeremy before building)

Jeremy's decision (ai-business-ideas Decisions 2026-12-02 11:10, through the Lead): a game library as the first screen.
This note says how it fits the engine as it stands and asks three questions (end).

## What the player sees

- **The library** (the first screen): one row a game, columns **Title, Series, Year, Status, Last played**. Status is
  *Playable* (found, supported, the right version), *Found, not yet supported* (a Gold Box title ours can't play yet),
  *Not found* (dimmed) or *Wrong version* (found, but its key file's fingerprint isn't one we know). Sort by any column
  (click the header), a filter box (any text in title or series). Mouse: click selects, double-click opens; keys:
  arrows and Enter (Home / End / Page keys as the game menus).
- **The shelf (P161, direction E; main chat 254; mockup docs/design/p161/shelf-vga-E.html)** replaces the table as
  the first screen: a bevelled top bar (GOLD BOX REFORGED, the sort, the version); **Your games** as big cards (the
  title picture, title, year and status: Playable, Another version, or Found · Coming soon for a title found but not
  yet supported, Silver Blades by its marker in content/library.json); **The rest of the Gold Box** as small cards
  (title, series, year); a line naming the chosen game; and the bottom menu as the games' own: *Choose a game: Play
  Load New party Sort Settings Exit*, by its lit letter or the mouse. Arrows move between cards, Enter plays, Esc
  exits; Sort (O) cycles your games first / by year / by title / last played. Load and New party open the game's own
  start menu for now; Settings is still the folder dialog below (P198's SETTINGS screen to come).
- **Every supported game is listed even when not found**, and the other Gold Box titles as *not yet supported* (title,
  series, year from content; no files needed). The list is content: one `content/<game>/game.json` per supported game
  (as now), and one `content/library.json` for the titles not yet supported.
- **Opening a game** goes to its own start menu as now (Continue / Load / New Game); a "Library" item there goes back.
- **Settings** (a button on the library): the **library folder**, searched (with its subfolders, two levels) for every
  game's marker file (`game.json` "marker" and "marker_not", as now); a **per-game folder** that overrides it; each row
  shows where its game was found. Global settings and per-game settings (ORIGINAL'S BUGS, the QoL switches per game).
  Saves and settings stay in GBR's user data, never in a game folder (as the quick save now; the original's lettered
  saves stay in the game folder because the original reads them there).
- **Art:** each row's picture is the player's choice (a file they pick); **the default comes from the game's own
  files, nothing shipped**: Pool's TITLE.DAX block 2 (its 320x200 picture); Curse's TITLE.DAX block 2 (the painting,
  320x200) with block 3 (the logo, 240x112) over it as its title screen draws them (block 4 is the series banner).
  Which block, and the overlay's place, are content (`game.json` "title_art").
- **The version fingerprint:** `game.json` "fingerprint": the SHA-256 of one key file (START.EXE) for each known
  version (Pool: the GOG copy's; Curse: the GOG copy's; more as players report them). Unknown: *Wrong version*, still
  openable with a warning (the player's choice).

## How it fits the engine

- The game is a **setting chosen once per process** (`GameData.game_id()`; EclScript, RecordMap and the class and spell
  tables cache the game's content on first use). The launcher therefore runs **before anything game-specific loads**:
  its own scene (`scenes/launcher.tscn`), which sets the game and then loads `scenes/main.tscn`. Going back to the
  library from a game **restarts the program** with no game chosen (`OS.create_process` on the same executable, then
  quit): no state from one game can leak into the next. The command line (`--game=`, `GBR_GAME`) still skips the
  launcher, so the lab, the checks and the bot run as now.
- Searching the library folder reads only directory listings and the marker files (fast; no game data loaded).
- "Last played": a time per game in GBR's settings, written when a game is opened.
- Nothing changes in play, saves or the checks; Pool's start is unchanged when it is the only game found (the
  library still shows, with Pool selected, so Enter opens it).

## Order of work (each step its own push)

**Jeremy's answers (2026-12-02 11:50, through the Lead): all three (a)** (restart; the library shown with one game; a
wrong version openable with a warning). **Step 1 done (main chat 183):** `scenes/launcher.tscn`, `scripts/launcher/`
(`GameLibrary`: the rows from content and the folders; `Launcher`: the list, sort, filter, keys and mouse);
`content/library.json` (the titles not yet supported); `series` and `year` in each game.json. Not yet the first
screen: step 2 makes it so.
**Step 2 done (main chat 183):** the library is the first screen (`run/main_scene` = `scenes/launcher.tscn`); a run with
any argument after `--`, or `GBR_GAME`, or `--game=` / `--game-path=` skips it to `scenes/main.tscn` as before (the lab,
the checks, the bot, the replays). Opening a game: `GameData.choose()` (the game and its folder, before anything of
the game loads), "Last played" written ([launcher] last_<id>), the game's scene. The start menu's **OTHER GAMES** (LIBRARY until P230, main chat 267) (only
when opened from the library) restarts the program (`Launcher.restart`).
**Step 3, the folders (main chat 183):** the library's Settings: the library folder and each supported game's own
folder (typed or Browse; saved to GBR's settings: [launcher] folder, [game] path / path_<id>, the keys the game
already reads), the list read again. **The per-game settings (main chat 184):** ORIGINAL'S BUGS and the QoL switches
are kept per game (`GameData.setting()` / `set_setting()`): Pool's in [qol] as before (its old keys are Pool's),
another game's in [qol_<id>], a switch that game has never set reading Pool's (a new game starts with the player's
choices; the lab's and the checks' settings files write [qol] and serve every game); the start menu's SETTINGS shows and
changes the open game's. The player's own (the display, the mouse, the sound, RECORD MY GAME, the save list's look:
`GameData.GLOBAL_SETTINGS`) stay one set in [qol]. A recording carries the open game's switches as before.
**Step 4 done (main chat 183):** each row's picture beside the list: the player's own (Settings: a PNG or JPG per
game, [launcher] art_<id>) or the game's title from its own files (game.json "title_art": Pool TITLE.DAX block 2;
Curse block 2 with block 3 drawn at 48,88, the original's title screen pixel for pixel in DOSBox: lab
`data/c183/tt_5.png`); the start menu's title uses the same (ours' Curse title had no logo).
**Step 5 done (main chat 183):** the version check: game.json "known_copies" ("<START.EXE MD5> <GAME.OVR MD5>": what it
is; Pool GOG 1.3 as GameCopy's KNOWN, Curse's GOG copy) read by GameCopy (the report line) and the library: an unknown
pair shows *Wrong version*, and opening it asks first ("Open anyway"). All five steps landed, and step 3's
second half in main chat 184: the launcher is done.

1. The library scene with the list from content and the folder search (status, sort, filter, keys and mouse).
2. Opening a game and the way back (restart); "Last played".
3. Settings: the library folder, per-game folders, per-game settings.
4. Art from the game's files (Pool, Curse), the player's own picture.
5. The version fingerprints.

## Questions for Jeremy

1. **Going back to the library from a game:** (a) restart the program (recommended: clean, simple, a second's wait);
   (b) switch in place (every cache made resettable: more code to keep right as the engine grows).
2. **When only one game is found:** (a) show the library anyway, that game selected (recommended: one screen to learn,
   and the other titles show what's coming); (b) open the game straight away.
3. **Wrong version:** (a) listed and openable with a warning (recommended); (b) listed, not openable.
