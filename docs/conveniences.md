# Conveniences: what the originals do first

Main chat 200, 2026-12-05, for the Lead's 07:47 request (Jeremy, ideas Decisions 2026-12-05 07:47): a Conveniences
menu for Pool and Curse, every option off in a new game, checks and replays with them off: (1) auto identify, (2) auto
train ((a) keep the experience the original cuts, (b) level up anywhere, no hall, no fee). This page writes down what
each game's halls and identify do today, from ours' code (built to the original, checked in DOSBox), Talonius'
rebuilds (read only, nothing copied) and the checks. Nothing here is built yet.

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
