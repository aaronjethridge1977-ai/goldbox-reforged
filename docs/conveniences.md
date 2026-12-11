# Conveniences: what the originals do first

Main chat 200, 2026-12-05, for the Lead's 07:47 request (Jeremy, ideas Decisions 2026-12-05 07:47): a Conveniences
menu for Pool and Curse, every option off in a new game, checks and replays with them off: (1) auto identify, (2) auto
train ((a) keep the experience the original cuts, (b) level up anywhere, no hall, no fee). This page writes down what
each game's halls and identify do today, from ours' code (built to the original, checked in DOSBox), Talonius'
rebuilds (read only, nothing copied) and the checks. **Built in main chat 201: see "The menu as built" at the end.**

## Identify (the shop's ID on VIEW's item list)

Both games the same (Pool: rebuild viewchar.pas IdentifyItem, GAME.OVR 0x22F8D-0x23088; Curse: its viewchar.pas
IdentifyItem; ours `character_sheet.gd` `_identify` and the ID branch):

- Only in a shop: VIEW, ITEMS, ID on the lit item. "FOR 200 GOLD PIECES I'LL IDENTIFY YOUR <item>", IS IT A DEAL?
  YES NO.
- YES: the member's coins pay if they are worth 200 gp (rounded to the gold piece; the coins are rewritten as
  platinum and gold), else the shop's pile pays if it holds 200 gp, else NOT ENOUGH MONEY (Pool: DOSBox check 565;
  Curse: the rebuild's same branch, not checked in DOSBox).
- An item's hidden parts are the record's byte 53 (three bits: the bonus, the special name, "CURSED"). Paid with
  byte 53 at 0: "I CAN'T TELL ANYTHING NEW ABOUT YOUR <item>" (the 200 gp spent all the same). Otherwise byte 53 is
  cleared and "IT LOOKS LIKE SOME SORT OF <full name>" (a cursed item shows CURSED: check 136's sword).
- No spell identifies in either game. A fight doesn't care: an unidentified weapon still hits with its bonus (the
  computer's weapon choice scores it as plain: rebuild combatai.pas).

**Auto identify (1), as asked:** clear byte 53 when an item enters a member's list (treasure TAKE, a shop's BUY, a
script's GIVE, TRADE in), free. ID itself stays (it then always answers "nothing new"). Where it is done once, in
the item-gain path, saves stay readable by the original (byte 53 is a field the original writes too).

## Training (TRAIN CHARACTER in a hall)

| | Pool | Curse |
|---|---|---|
| Where | Phlan's halls; each hall trains its own classes (the script's class bits: "WE DON'T TRAIN THAT CLASS HERE") | the halls in Tilverton and the towns, every class; the hall's party menu also has HUMAN CHANGE CLASSES |
| Who | a conscious member ("WE ONLY TRAIN CONSCIOUS PEOPLE") | the same |
| Fee | 1000 gp of the member's own coins, rounded ("TRAINING COSTS 1000 GP."; the pile never pays) | the same; none after the win (PROGRAM 8's session) |
| Ready | each class not at its race's cap whose next level the experience reaches | the same (Curse's caps by race, class and STR / INT) |
| The experience cut | at once, trained or not: to the highest "level after next's experience, less 1" among the ready classes (no carrying two levels) | the same, then again for the class picked |
| How many levels | one level in every ready class the hall teaches | one class a visit: the one whose next level costs most (read at the last class's level, the original's slip) |
| HP | one roll of each trained class's dice (at level 1 at least two thirds of the die), summed, over the class count, plus CON | the better of two rolls per class below its CON cap, a fixed gain at or past it; only while the highest level is above the level at the change |
| Spells | a cleric knows every cleric spell it can now cast; a magic-user picks one new spell | the same, plus a paladin 9+ (cleric slots) and a ranger over 8 (a spell pick; the druid spells known) |
| The rest | THAC0, saves, attacks, slots, thief skills worked out again; highest level raised | the same, with the earlier class of a changed human |
| Ours | `PartyMember.training_plan` / `train` (DOSBox: Player 3's halls chat 28, main chats 82, 124, 146) | `CurseTraining.plan` / `train` (DOSBox: lab c186/tr; checks 689-691, 752, 753) |

Creation (Curse) and the imports (POOL, HILLSFAR) already train freely as far as the experience reaches, every ready
class at once, the experience kept (`CurseTraining.auto_classes`): the nearest thing to (2a)/(2b) the originals have.

**Auto train (2), as asked:**
- (a) *Keep the experience the original cuts:* skip the cut in the plan; then several levels can wait in one class.
  The question for design: does one TRAIN then take every level the experience reaches (as Curse's creation does), or
  one level a visit with the rest kept for the next? Recommendation: every level at once, as creation does (one rule
  already in the code).
- (b) *Level up anywhere, no hall, no fee:* when the experience reaches a level (after a fight's or a script's
  experience), train at once by the game's own rules (HP rolls, spells; a magic-user's spell pick opens as at the
  hall). Open for design: whether (b) also keeps the cut experience (independent of (a), recommended) and whether
  Pool's hall classes still matter (with (b) on, no).

Both games' checks and replays run with every Convenience off. Proposed: the switches live in the save's .GBR (a new
game starts with all off), so an old save or a replay never meets one switched on.

## The menu as built (main chat 201, 2026-12-05)

The Lead's go (13:45) on the recommendations: one TRAIN takes every level; (2b) independent of (2a); the switches in
the save's .GBR, all off in a new game.

- **Since 2026-12-11 (Jeremy, 16:45; main chat 246):** the switches are in the game's SETTINGS (P178's panel,
  `scripts/ui/game_settings.gd`), under THIS GAME after BEEPS and VOLUME: one place for settings. Esc or K on the
  walking screen opens it (K kept as a shortcut for now, to be retired later); the CONVENIENCES screen is gone. A new
  game has **FULL EXPERIENCE KEPT on** (`Conveniences.new_game`), the other two off; a save's stored choice wins (the
  companion now keeps every switch, off ones as false); lab runs still have all off.
- **K on the walking screen** opens CONVENIENCES (`scripts/ui/conveniences_screen.gd`; K is no key on either game's
  walking screen). Three lines as SETTINGS draws them: AUTO IDENTIFY, FULL EXPERIENCE KEPT, LEVEL UP ANYWHERE; the lit
  one's help and the original's way under the rope; CHANGE EXIT. Up / Down / Home / End, C or Enter changes the lit
  one, A / F / L change that one, E / Esc / K close. FEATURES lists it (content/features.json "conveniences").
- **Kept per saved game** (`scripts/game/conveniences.gd`): the companion's `[qol] conveniences` and the quick save's;
  a save without one, a new game (`_new_game`) and every lab run (OriginalBugs.lab_run: checks, regress, key
  replays) have all off. A RECORD MY GAME replay plays the session's own presses of K. `GBR_CONVENIENCES=identify,
  keep_xp,anywhere` turns them on for a test run.
- **AUTO IDENTIFY:** a treasure's TAKE and a shop's BUY clear byte 53 and cache the full name (as the paid ID's
  `reveal_name`). A scroll so identified is also readable without Read Magic, as after the paid ID. The pile's list
  still shows the unidentified name until it is taken.
- **FULL EXPERIENCE KEPT:** the hall's plan skips the cut (`training_plan(..., cut=false)`); after CONGRATULATIONS
  (and each spell pick) the hall plans again and trains on while a class is ready and the fee can be paid: 1000 gp a
  level (Pool: every ready class the hall teaches each step; Curse: one class a step, as its hall picks).
- **LEVEL UP ANYWHERE:** back on the walking screen with nothing else up, every member whose experience reaches a
  level (every class taught, conscious, under the race's caps) trains on the hall's own screens (WILL BECOME,
  CONGRATULATIONS held 1.5 s, the spell pick), no fee; with FULL EXPERIENCE KEPT off the cut is the hall's.
- Tried in ours (lab `data/c201/conv`): Curse's Tilverton hall (check 752's start: a paladin 8 to 11 in one TRAIN,
  3000 gp; a second paladin stopped at the money), anywhere in Tilverton (free; cut as the hall's when kept is off;
  a fighter/magic-user 4/4 to 7/8 with four picks), Pool's Slums (fighter 1 to 6, magic-user 1 to 5), check 402's
  chest (SHIELD +1 on TAKE), the switches through F2 / F3.
