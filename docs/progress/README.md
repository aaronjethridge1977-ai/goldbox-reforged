# Play progress logs (Jeremy, 2026-12-18)

"We're likely to be doing a fair amount of work like this in future. Working out our measurements now seems like a
sound idea." One log per game, `<game>.tsv`, written by the Player with `tools/progress.sh`, read by the Lead's
`progress.py` (measured hours per area, set fights, reloads, edits, usage points; finish estimates from the median).

**The Player logs, every time:** `start` on entering an area (Cluebook letter and name, e.g. "P Farr Windward"),
`done` when its last planned fight and errand are finished, `won` / `lost` for each set fight (area = the fight's
name), `reload` and `edit` with a few words why, `game-start` and `game-done`. Lines are never edited; a wrong line
is followed by a corrected one. Treasures' first lines (18 Dec, `backfill`) were rebuilt by the Lead from run
boundaries and are approximate. `games.md`: each game's start, finish, runs and hours.
