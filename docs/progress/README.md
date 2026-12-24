# Play progress logs (Jeremy, 2026-12-18)

"We're likely to be doing a fair amount of work like this in future. Working out our measurements now seems like a
sound idea." One log per game, `<game>.tsv`, written by the Player with `tools/progress.sh`, read by the Lead's
`progress.py` (measured hours per area, set fights, reloads, edits, usage points; finish estimates from the median).

**The Player logs, every time:** `start` on entering an area (Cluebook letter and name, e.g. "P Farr Windward"),
`done` when its last planned fight and errand are finished, `won` / `lost` for each set fight (area = the fight's
name), `reload` and `edit` with a few words why, `game-start` and `game-done`. Lines are never edited; a wrong line
is followed by a corrected one. Treasures' first lines (18 Dec, `backfill`) were rebuilt by the Lead from run
boundaries and are approximate. `games.md`: each game's start, finish, runs and hours.

**Area names (Lead, 2026-12-19):** always the Cluebook's letter and name, spelled the same every time (`P Farr Windward`,
not `6e` or `farr windward`): the script matches start to done by name. Each game gets `<game>-areas.txt` before play
starts: one area a line, in route order, with its monster XP where known; `progress.py <game>` reads it for what's left.

**Engine work** (`engine.tsv`, the Lead logs): each game's milestones in the engine lanes: research start, first
playable, test build, Jeremy's sign-off; runs and lanes between. Estimates for the next port come from these.

**Completion per port** (the Lead, 2026-12-24 12:57; main chat 300): `completion.md`, the share of each port's main-path
areas checked against the original in DOSBox, area by area with its evidence; the lane that checks an area updates its row.
