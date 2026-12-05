# Curse of the Azure Bonds: the first test build (0.2.0-test)

Main chat 200, 2026-12-05, for the Lead's 07:20 request (Jeremy: "When can I start testing Curse?") and the Lead's
07:55 request (the paladin and the ranger). From the record: docs/diff-checks.md (checks 676-749),
docs/curse-changes.md, docs/known-differences.md (Curse's section).

**Checked** means compared with the original in DOSBox, starting from the Player's or the lab's saves: the saves
were equal byte for byte and the screens equal. **Seen** means looked at in DOSBox with no sealed check.

## 1. What of Curse plays in ours today (the Player's route, curse.md 2a)

| Part | State | Checks |
|---|---|---|
| A new party: CREATE (paladin and cleric/ranger among them), the icon editor, SAVE | built, checked | 692, 693, 696 |
| Importing Pool characters (ADD, POOL / HILLSFAR / CURSE) and the join refusals | built, checked | 685, 699-703 |
| The hall: TRAIN (a ranger's spell pick, druid spells), HUMAN CHANGE CLASSES, QUIT | built, checked | 689-691, 694, 695, 697 |
| Tilverton: streets, bar, sage, inn, temple, shops | built, checked | 676-688, 698 |
| The overland map, journeys, the village screens, a fight on the map | built, checked | 704-711 (706: the patrol's fight, all 6905 dice draws equal) |
| The Thieves' Guild, the sewers, the Fire Knives' hideout | built, checked at the entries and rooms | 712, 713, 723 |
| Hap and its caves | built, checked | 714, 715 |
| Hap's Wizard's Tower (Dracandros) | built, seen (no check) | |
| Ashabenford, Hillsfar, Voonlar, Essembra | built, checked | 718-722, 731, 732 |
| Yulash and the Pit (Mogion, Alias) | built, checked | 707, 708, 716, 724-726 |
| Zhentil Keep, the Dark Shrine, the Cave of the Beholder | built, checked | 709-711, 727, 733-741 |
| Myth Drannor: the glen, the ruins, the temple of Bane | built, checked | 717, 728-730, 742-749 |
| The fight with Tyranthraxus | built, traced against the original (Combat 113: one run with Invisibility up still parts at draw 5383) | frames only |
| The ending (after Tyranthraxus) | built (main chat 200), compared with the Player's film of the original screen by screen; no sealed check (it needs the last fight replayed) | |
| Dagger Falls (the Beholder Corps) | not on the route; not walked | |

Fights: Combat's traces equal the original's dice on the Player's recorded fights; the big fights' first screens equal
the original's (Combat Chats 107, 111-112; known-differences). Nobody has played the whole route in ours in one go:
the checks are spots along it.

## 2. What blocks a test build

1. **Curse's ending** (PROGRAM 8): six screens, then the party healed and raised, the hall's menu (any class trains,
   no fee); the game ends there by EXIT TO DOS. **Built in main chat 200.**
2. **The paladin's HEAL and CURE on VIEW** (lay on hands, cure disease). **Built in main chat 200** (checks 750, 751).
3. No known crash. The launcher lists Curse as playable when its folder is found.

## 3. The paladin and the ranger

| What | State |
|---|---|
| Creation: the class lists, ability minimums, alignment, 18/xx Strength, XP split, first HP | built, checked (692-696: a paladin rolled twice, a half-elf cleric/ranger) |
| Joining: "paladins do not join with evil scum", "too many rangers", "will tolerate no evil" | built, seen (main chat 183) |
| TRAIN: a ranger over 8 picks a spell and knows the druid spells | built, checked (691) |
| TRAIN: a paladin's cleric slots (as an earlier class at the class change) | built, checked (690) |
| TRAIN: a paladin 8 to 9 (its cleric slot), a ranger 7 to 8 (its slots) | built, checked (752, 753; main chat 200) |
| Caster levels (paladin 9+, ranger 8+) | built (Combat's), not checked in a fight |
| HEAL (lay on hands) and CURE (cure disease) on VIEW | built, checked (750: HEAL at full HP, CURE ANYWAY; 751: HEAL on a hurt member) |
| CURE's 7-day refill (the uses come back when the effect ends) | built, checked (754: the effect poked to 3 minutes left, five steps) |
| The ranger's damage against flagged foes (effect 134), the paladin's fight rules (no TURN, Protection from Evil, half-attacks) | Combat's (Chat 111): seen in DOSBox, no sealed check |

## 4. The note for Jeremy: what to test, what's known broken

**Cut 2026-12-05 13:33: 0.2.0-test1** (Windows and Linux, from a7515d77; the full diffcheck 742/742, Pool's match gate
70/70, the smoke tests OK; Curse starts on the exported program). The note below sits beside each build as
CURSE-TEST-NOTE.txt. Not in it: chat 200's later USE / OOPS! fixes (on main after it).

**To test** (pick Curse in the launcher; the game's folder holds the DOS files):

- A new party with CREATE: a paladin and a ranger (or cleric/ranger) among them; and ADD with POOL to bring Pool
  characters in.
- The route from Tilverton on: the Thieves' Guild, Hap, Ashabenford, Hillsfar, Voonlar, Essembra, Yulash and the Pit,
  Zhentil Keep and the Cave of the Beholder, Myth Drannor, Tyranthraxus, then the ending and the hall after it.
- The paladin on VIEW: HEAL (once a day) and CURE (once a week per five levels); TRAIN at the halls for both
  classes (a ranger over 8 picks a druid spell).
- Anything that differs from your memory of the original, and any crash (the save and the steps).

**Known broken or unchecked:**

- The fights: the big fights' first screens now equal the original's (Combat's fixes, in this build); two later
  fixes are not in it: the rope's knots' colour in Curse's combat frame, and See Invisible cancelling Invisibility's
  -4 to hit (Tyranthraxus' blows on an invisible member). One traced finale with Invisibility up still parts from
  the original's dice (Combat's, open).
- The ending: ours shows no "LOADING" line between screens; the fireworks' sparks are random, so they won't match
  the original spark for spark.
- Hap's Wizard's Tower is seen, not checked. Dagger Falls isn't walked.
- The paladin's and ranger's caster levels in a fight: built by Combat, not checked against the original. The
  ranger's extra damage and the paladin's fight rules: seen in DOSBox, no sealed check.
- Nobody has played the whole route in ours in one go.
