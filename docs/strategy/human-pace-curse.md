# A human's pace in Curse: Jeremy's play against the Player's (Gold Box Guide 17, 2026-12-13)

For the Lead and the Coach (KPI 7, "half a human's pace"). The first measured human pace for any Gold Box game we
play: Jeremy's own Curse in ours, Tilverton to the end of the Wizard's Tower, set beside Players 90-100 over the same
ground.

## In short

- **Jeremy: about 8 h 30 of play** from Tilverton's start to past Dracandros (2026-12-11 and 12, ours).
- **The Player: about 12 h 05 of run time** over the same ground (Players 90-100, 2026-12-02 09:59 - 12-03 09:12,
  the original in DOSBox).
- **Ratio about 1.4.** Most of the Player's extra time is in two places where it lost again and again: Tilverton's
  guard waves and Dracandros (19 tries over Players 97-100). On ordinary ground (the overland, the Cave of the
  Dracolich) the Player kept pace with Jeremy or beat him.
- **So Curse was not where the time went.** Curse in all: about 37 h (Players 89-128, Tyranthraxus included). Silver
  Blades: 145 h (evidence file section 1). The jump came after Curse, not in it.
- **The Lead's rest bug** (rest.py's false 300 s wait after each FIX or REST: Coach 3, board 08:10) is a Pools tool
  built 2026-12-12; it can't account for Curse or Silver Blades. Silver Blades' own rest cost was **broken rests**
  (finding M: ~95 retries, ~14 h, evidence 2c), a different cause from the same corner. Worth checking whether the
  two share a root (how a rest is judged finished or broken) before the fix is installed.

## How it was measured

- **Jeremy's side:** his recordings (SETTINGS: RECORD MY GAME), `%APPDATA%\Godot\app_userdata\Gold Box Reforged\recordings\`,
  read only with his leave (2026-12-13 08:24). Each .gbrrec has a header (the start time, the starting save's files)
  and one line a key with its time. **Play** is time between keys, less any gap of **5 minutes or more** (counted as
  away). Pauses under 5 minutes count as play, so the figure leans high. 20 sessions carry Curse's save files (.FX,
  .SWG); the rest from 2026-12-06 are new games or a quick load in the same days.
- **Where he was:** each session's starting SAVGAM*.DAT: the data set (byte 0), the block whose script matches the
  saved image best (as SaveSlots.area_block), the square (0x3201), the game day (cells 0x49CA-0x49CC), and each
  CHRDAT .SAV's XP (record 0x127). Area names from content/curse/areas.json.
- **The Player's side:** run start and end times from ai-business-ideas `plans/chat-log.md`; what each run did from
  `tools/original_player/README.md`. Run time only: waits between runs and overnight gaps aren't counted (the same
  rule as evidence 2d).
- **Not the same party:** Jeremy's came from Pool at about **160,000 XP a member** (159,463-160,057 in his Dec 6
  save; trimmed by the import to 90,000-160,000 by Tilverton); party A was far lower (the route log shows 29,000-76,000 a member at Pool's M12b, Player 82). That alone
  explains much of the Dracandros gap. **Not the same engine:** Jeremy played ours; the Player played the original.

## Jeremy's sessions (play minutes; breaks of 5 min or more taken out)

| Date | Start save | Where (game day) | Party XP (6 PCs) | Play |
|---|---|---|---|---|
| 12-11 | B | Tilverton (day 1) | 719,994 | 101 m |
| 12-11 | C | the sewers (day 4) | 802,506 | 64 m |
| 12-11 | D x3 | overland (day 19) | 700,227 (SIR KILLEMGOOD 0: a new start for him) | 46 m |
| 12-11 | E x3 | overland (days 59-68) | 727,977 - 793,665 | 46 m |
| 12-12 | C | overland (day 75) | 855,243 | 15 m |
| 12-12 | D | Hap (day 79) | 912,436 (Akabar joined) | 49 m |
| 12-12 | E x2 | the Cave of the Dracolich (days 84-87) | 1,062,765 - 1,315,397 | 107 m |
| 12-12 | E x6 | the Wizard's Tower (days 89-90) | 1,495,954 - 1,523,619 | 72 m |
| 12-13 | B | overland (day 96), after the tower | 1,730,521 | (today) |

Plus 9 m of a new game on 12-11 before slot B. **Total about 510 minutes.** Breaks of an hour or more with the game
open: 12-06 10:36-13:21, 12-11 09:49-14:00, and 12-12 16:19 to 12-13 08:21 (left running overnight; the save then
in slot B is the one loaded this morning).

## Stretch by stretch (boundaries approximate: saves and runs don't break at the same places)

| Stretch | Jeremy | Player | Runs | Where the Player's time went |
|---|---|---|---|---|
| Tilverton and the Thieves' Guild | ~1 h 40 | ~2 h 50 | 90-92 | the route plan, the tools' game setting (90), both guard waves (91) |
| The sewers and the Fire Knives' hideout | ~1 h 05 | ~1 h 50 | 93-94 | training at the secret hall; the CON item's import question |
| Overland, the halls, Hap | ~2 h 35 | ~2 h 10 | 95 | |
| The Cave of the Dracolich | ~1 h 45 | ~1 h 15 | 96 | the Cluebook's path |
| The Wizard's Tower and Dracandros | ~1 h 10 | ~4 h | 97-100 | **Dracandros: 5 + 5 + 5 losses, won on try 4 of 5 in Player 100** |
| **Total** | **~8 h 30** | **~12 h 05** | | |

## What it suggests (for the Lead; nothing decided)

1. **Losses are the cost, as in Silver Blades.** Where the Player didn't lose, it matched a human. The question for
   Silver Blades and Pools is why fights take 10+ tries (evidence KPI 1), not why walking is slow.
2. **Curse is the human benchmark we have.** KPI 7's "half a human's pace" needs a human figure per stretch; Curse's
   is the only one measured. Jeremy can't play Silver Blades or Pools in ours yet, so the per-stretch target there
   has to be estimated (the Cluebook's pages, or Curse's rate scaled).
3. **Check the rest fix against finding M.** If the false 300 s wait and Silver Blades' broken rests come from the
   same test of a finished rest, the fix may cover more than Pools; if not, M is still open for Pools' areas with
   wandering checks.
4. **Keep RECORD MY GAME on** in Jeremy's play of later games: it's the only clean human timing we get.

Open: the 2026-12-13 08:21 session was still open when read; Jeremy's Curse after the tower isn't measured yet.
