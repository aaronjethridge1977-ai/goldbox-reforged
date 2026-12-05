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
| The fight with Tyranthraxus | built; its first screen differs (below) | frames only |
| The ending (after Tyranthraxus) | **not built**: ours plays Pool's closing pages | main chat 200 builds it |
| Dagger Falls (the Beholder Corps) | not on the route; not walked | |

Fights: Combat's traces equal the original's dice on the Player's recorded fights. Five big fights open on a different
first screen and turn order than the original (the slug in the Pit, the temple's chapel, Dexam, the high priest,
Tyranthraxus): known-differences, Combat's queue. Nobody has played the whole route in ours in one go: the checks are
spots along it.

## 2. What blocks a test build

1. **Curse's ending** (PROGRAM 8): six screens, then the party healed and raised, the hall's menu (any class trains,
   no fee), "You've won. Save before quitting?" and the game ends. Ours plays Pool's ending in its place.
2. **The paladin's HEAL and CURE on VIEW** (lay on hands, cure disease): not built.
3. No known crash. The launcher lists Curse as playable when its folder is found.

## 3. The paladin and the ranger

| What | State |
|---|---|
| Creation: the class lists, ability minimums, alignment, 18/xx Strength, XP split, first HP | built, checked (692-696: a paladin rolled twice, a half-elf cleric/ranger) |
| Joining: "paladins do not join with evil scum", "too many rangers", "will tolerate no evil" | built, seen (main chat 183) |
| TRAIN: a ranger over 8 picks a spell and knows the druid spells | built, checked (691) |
| TRAIN: a paladin's cleric slots (as an earlier class at the class change) | built, checked (690) |
| TRAIN: a plain paladin 9's cleric slots, a plain ranger 8's slots | built, not checked |
| Caster levels (paladin 9+, ranger 8+) | built (Combat's), not checked in a fight |
| HEAL (lay on hands) and CURE (cure disease) on VIEW, the 7-day refill | not built (main chat 200) |
| The ranger's damage against flagged foes, the paladin's fight rules | Combat's; not checked |
