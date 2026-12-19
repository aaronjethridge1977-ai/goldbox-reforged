# Ruleset interface inventory

Purpose: a list of every rules question the engine asks today, where each answer lives, and how
tangled it is with the engine. It is input for a possible later "house ruleset" (for example one
built on the D&D SRD 5.2.1, see ideas/ideas/crpg-engine-platform.md). No refactor is planned or
implied; nothing in the code was changed to write this. Written 2026-12-19 from grep and targeted
reads, so line numbers drift and some details may be missed.

## Reading this

- Tangle: **clean** = one function or class others call; **scattered** = several places compute
  it; **hard-wired** = values or tables baked into UI, combat flow, ECL ops or data readers.
- Two facts shape every row. (1) The engine reproduces the originals byte for byte. The
  character is a raw record (`PartyMember.raw`, the original's save layout) and many rules
  read or write its byte offsets directly. (2) "Data-driven" here mostly means tables read out of
  the original game's own files (START.EXE, DAX, GAME.OVR data segment), not a ruleset file we own.
  `content/<game>/*.json` holds per-game switches and text, not rules tables (Pool's game.json is
  about 1.6 KB; Curse 37 KB and Silver Blades 44 KB are mostly quirk flags).
- Per-game selection: `GameData.game_id()` (game_data.gd) picks the folder; code then reads
  `GameData.game().get("flag")` at the point of use (about 50 flags, see the last table row).

## Inventory

| Area | What the engine asks | Where it lives | Tangle | Notes |
|---|---|---|---|---|
| To-hit | Needed roll vs AC: THAC0 - AC - bonuses, nat 1/20, held targets always hit | combat.gd `attack()` ~2168-2310 (need computed ~2237); `CombatSpells.hit_bonus()`, `armour()`; `SpecialAffects.hit_bonus()`; `script_hit_mod` | scattered | Formula is inline in the attack flow with backstab, rear AC, blink, giant slaying, free-miss and invisibility mixed in. |
| THAC0 and AC values | Character's THAC0 and AC | `PartyMember.recalculate()` (party_member.gd:1254), `ClassTables.thac0_at()`; AC from armour byte, plus, shield, Dex (`dex_ac_bonus`) | scattered | Armour bytes come from item-type tables; recalc also does weight, saves, movement in one pass. Cached in raw record bytes. |
| Damage | Weapon dice, plus, Str bonus, specials, vs-size dice | combat.gd `attack()` (`roll(dice...)+plus`), `_extra_attacks`, `_on_hit_specials`; `PartyMember.strength_damage_bonus()`, `attacks_text()`; `CombatSpells.damage_after()` | scattered | Dice come from item/monster records. Str bonus is a small clean function; special hits (drain, poison, paralysis) are in combat.gd. |
| Attacks per round | Number of attacks, missile rate, off-hand | `Combat.attacks_for()` (747), `_rate()` (1208), `speed_half()`, `SilverRules._attacks()` | scattered | Fighter/ranger levels and weapon rate are in code; Silver Blades has its own version. |
| Saving throws | Save table by class/level; roll and modifiers | `ClassTables.saves_at()`; `CombatSpells._save_roll()` (combat_spells.gd:854) and `save()`; ECL `_save_roll` (ecl_vm.gd:1492); `ecl_save_handlers()`; `SpecialAffects.save_bonus()`; `SilverRules._saves()` | scattered | Same rule written three times (combat, ECL, camp). Bonuses (Shield, Prayer, Blind -4, curse, race) hard-coded by effect id. Five save kinds (poison, petrify, wand, breath, spell). |
| Initiative, turn order | Who acts when; surprise; delay | `Combat.start_round()` (376: d6 + Dex reaction, surprise -6), `_pick_next()` (577: d100 tie-break), `delay()`, `keep_turn()`, `_figure_order()` | scattered | Order logic is clean enough as one block in combat.gd but welded to the combatant dictionaries and the original's draw order. |
| Movement and combat moves | Squares per round, terrain/diagonal costs, free attacks, guard | `Combat.step()` (1820), `free_attacks()`, `guard_attacks()`, `PartyMember.movement_at()` (1369), `cached_move()`; `walk_pace.gd` (overland) | scattered | Movement in squares, armour step 3/6/9/12, load penalties, Haste/Slow/Speed boots. Rows of Curse-only step cost flags (`step_cost_under`). |
| Ranged attacks | Range, line of sight, missiles/shots, rate | `Combat.shoot()` (1008), `range_between()`, `clear_line()`, `why_not_shoot()`, `_spend_shot()`, `PartyMember.use_shot()` | scattered | Range bands are fixed in code. |
| Spell list | Which spells exist, class, level, target, area, range, duration | `SpellTable` (spell_table.gd; read from the game's data) with `spell_class/level/target/when/effect/range_for/duration_for`; Silver Blades `content/silverblades/game.json spell_table` | clean (reads) | Metadata is behind one class. The meaning of each spell is not (next row). |
| Spell effects | What each spell does | combat_spells.gd `_resolve_spell()` (1589-2147, one big match by spell id), `_effects()`, `_damage()`; out of combat `spell_caster.gd` (838 lines) | hard-wired | About 3000 lines keyed on the original's spell ids and effect ids. A new spell needs code. Highest cost area. |
| Areas of effect | Shape, cells hit, aiming | `area_code()`, `aim_kind()`, `radius()`, `area_cells()`, `cone_targets()`, `_bolt_cells()`, clouds `_lay_cloud()` | scattered | Area codes come from the spell table; the shapes are code. Grid-bound (presentation-coupled). |
| Casting rules | Casting time, interruption, who can cast, silence | `begin_cast()` (2465), `resolve_pending()`, `delay_cast()`, `why_not()`, `silence_turn()`, `_cond9_cancels()` | scattered | Casting time is a turn-delay in initiative; interruption by damage is partial. |
| Memorization and slots | Slots per class/level, memorize, scribe, learn, rest to re-memorize | `PartyMember.slots()`, `ready_spells()`, `slots_left()`, `scribe_*`, `learn_*`, `ClassTables.slots_at()`; camp_screen.gd memorize/learn UI; `SilverRules._slots()` | scattered | Slots from class tables; Wisdom bonus slots in `apply_class_tables()`. Vancian only. UI holds part of the flow. |
| Effects and conditions | Held, charmed, asleep, poisoned, afraid, stoned, blind, silenced, haste, etc. | `PartyMember.has_affect()`, `SpecialAffects` (782 lines, effect ids and handlers), `CombatSpells.tick()` (398), `_add_spell_effect()`, `held()`, `Combat.stone()` (4084), `_apply_special` | hard-wired | One effect list per character, keyed by the original's effect ids; handlers by "condition" category. Each condition's consequence is checked ad hoc where it matters (`CombatSpells.held(tm)` inside to-hit, etc). |
| Dying, bleeding, bandage | HP 0 = unconscious, negative = dying, death after 10 rounds, bandage stops it | `Combat._bleed()` (789), `first_dying()`, `bandage()` (888), `PartyMember.take_damage()` (1018), STATUS_* constants | scattered | Constants (`> 9` rounds) in combat flow; camp and temple repeat part of it. |
| Magic resistance, immunities | Resistance %, immune to type/level, item and race blocks | `CombatSpells.resists()` (969), `SpecialAffects.blocks()` (315), `_no_spell_level()`, `_protected_from()`, `image_*` | scattered | Data on monster/char records plus handlers by effect id. |
| Turn undead | Who may turn, column by level, result | `Combat.turn_undead()` (2985), `turn_level()`, `turn_column()` (2940-2980); Curse earlier-cleric rule | hard-wired | Table baked into combat flow; per-game `turn_undead` and `turn_earlier_cleric` flags. |
| Healing and resting | HP per day, rest interruption, spell healing, temple cures | camp_screen.gd `_heal_day()` (1415), `_rest_go()`, `_stop_rest()`, `_fix_heal`; `SpellCaster`; temple_screen.gd `_heal()`, `free_cure()`, cure prices | hard-wired | 1 HP per 24 hours is in the camp screen. Temple cure/raise price tables live in temple_screen.gd (967 lines). `camp_rest` per-game flag. |
| Raise dead, level drain | CON loss, restore, drained levels | `PartyMember.raised_from_dead()` (1487), `LevelDrain` (232 lines), temple `_free_raise()` | scattered | Memory note: no character keeps CON lost to a raise; done by save edit today. |
| Leveling | XP table, level cap, HP per level, training cost, class/race limits | `ClassTables.needed()`; `PartyMember.training_plan()` (1705), `train()` (1747), `pay_training()`; `CurseTraining` (474 lines), `SilverRules.plan()/train()`; `class_change.gd`; `LevelDrain.race_capped()` | scattered | Three training implementations (Pool, Curse, Silver). Level caps per race and per class partly in `CreationRules.classes_for()` and tables. Training halls are ECL scripts that set class-mask variables. |
| Dual and multi-class | Class levels per class, split XP, switch class | `level_in()`, `set_level()`, `class_indices()`, `class_change.gd`, `CurseTraining.old_level()/earlier()`, `SilverRules.old_level()/earlier()` | scattered | Class ids 0-7 base, 8-16 multi/other; the id list is baked into `gain_experience()` (`match class_id`). |
| XP awards | XP per monster/event, split, ability bonus | `Spoils.award()` (spoils.gd:124 equal split), `PartyMember.experience_worth()` (1044), `gain_experience()` (1056, 10% bonus by prime stat, halves for multi-class); ECL `_award_experience()` (ecl_vm.gd:1805) | scattered | Prime-stat bonus rules in code with game flags (`xp_bonus_paladin_ranger`, `xp_bonus_cleric_over`). |
| Ability scores, bonus tables | Str hit/damage, Dex AC/reaction/missile, Con HP, Int/Wis, load allowance | `strength_hit_bonus()` (1137), `strength_damage_bonus()`, `dex_ac_bonus()`, `dex_missile_bonus()`, `load_allowance()`, `strength_group()` (1117); `Strength` class (spell changes); `SilverRules.con_bonus()` | clean (small functions) | Best seam today: each is a short function on `PartyMember`, but with raw table values inline, and Str 18/xx packed into byte pairs. |
| Character creation | Race/class/alignment limits, ability rolling, age, starting HP, gold | `CreationRules` (creation_rules.gd, reads the original's data segment: race limits, class minimums, age marks), `CurseCreation`, `SilverCreation`, `start_record()`, `roll_abilities()`, `_roll_rest()`; UI in main.gd | scattered | Rules tables are read from the original's GAME.OVR offsets (`DS_LIMITS`, `DS_CLASS_MIN`); original bugs toggled by `OriginalBugs`. One reader class per game. |
| Encumbrance | Coin/item weights, load bands, can take | `recalculate()` (weight), `load_allowance()`, `max_load()` (1530), `can_take_item()`, `encumbrance()` (1593), `coins_room()` | scattered | Weight in coins, bands in code. |
| Items: magic bonuses | Plus to hit/damage/AC, saves, special powers | item records (`GameItem`); `ItemTypes` (item_types.gd, from game data); `recalculate()`; `ItemPowers` (510 lines: codes, `changed()`, `curse_recalc()`) | hard-wired (powers), clean (plus) | Item "powers" are numeric codes with game-specific handlers; Curse has its own code set (`curse_item_codes`). |
| Items: who can use what | Class/alignment/race restrictions, hands, readying | `ItemTypes` class masks, `ItemPowers.refuse()` (107), `aligned()`, `Combat.hands_used()`, `can_take_item()` | scattered | Class mask bits (`ClassTables.CLASS_MASKS`) are an original-format constant. |
| Magic item use | Wand/scroll/potion charges and effects | `SpellCaster`, `CombatSpells.ai_use_item()`, `spend_scroll_spell()` | scattered | Effects reuse spell ids. |
| Morale and fleeing | When monsters flee, surrender, step morale | `Combat.morale_base`, `combat_morale`, `_step_morale`, `enemies_all_running()`, `continue_battle()`; ECL sets morale | hard-wired | Morale value comes from the encounter script; tests are in combat flow with Curse-only `step_morale`. |
| Thief skills | Skill % by class/level/race/Dex | `ClassTables.thief_skill()` (286), `PartyMember.thief_skill()` (1640), `thief_level()`; backstab `_can_backstab()`; ECL ops for locks/traps | clean | Table data read from START.EXE; backstab rule separate in combat.gd. |
| Treasure and money | Treasure generation, coin types, value, shop prices | `TreasureMaker` (396 lines, original's treasure types), `Spoils.gather()`; `PartyMember.pay_gold()`, `money_text()`; shop_screen.gd (966) prices, `appraise_one()` in temple; treasure_screen.gd | hard-wired | Prices and coin rates inside screens. Seven coin kinds. |
| Monsters | Stats, AC, HD, attacks, specials, XP value | monster files (DAX) read into `PartyMember` records (`is_monster`); `experience_worth()`; `Combat._setup_figure()` (152) | hard-wired | A monster is a character record; no monster data format of our own. |
| Time and light | Game clock, spell duration in rounds/turns, light | `game_clock.gd`, `duration_for()`, `CombatSpells.tick()`, camp time passes | scattered | Durations in the spell table, ticking in two places (combat, camp). |
| Alignment, reputation | Alignment limits by class, parlay/reaction | `CreationRules.alignments_for()`, `ItemPowers.aligned()`; ECL parlay (`parlay_col` in game.json) | scattered | Small. |
| ECL script ops | Rules inside the adventure scripts: damage, saves, XP award, treasure, skill checks, party checks | ecl_vm.gd (2984 lines): `_damage()` (1510), `_save_roll()` (1492), `_award_experience()` (1805), `_script_roll()` (2974), `_hurt()` | hard-wired | Scripts call ops that apply rules directly. Original adventures need this; a new ruleset needs its own ops or a rules call underneath. |
| Per-game switches | Which variant of a rule runs | `GameData.game()` flags read at point of use (e.g. `turn_undead`, `xp_bonus_*`, `camp_rest`, `step_morale`, `backstab_curse`, `curse_*`, `luck_effect`, `speed_effect`); `SilverRules.active()`, `ItemPowers.curse_codes()`, `CombatSpells.curse_blink` style helpers; `Combat.curse_view()` | scattered | About 50 flags and several `if curse` branches. Mix of true rule variants and bug-for-bug fidelity flags. No single "ruleset" object. |

## Data-driven versus code

- From the original game files (not ours to change): class tables (XP, THAC0, saves, HD, thief
  skills), spell table metadata, item types and armour bytes, monster records, creation limits,
  treasure types, effect lists.
- From `content/*.json` (ours): per-game flags, menus, text, area names, quests. Almost no
  numeric rules.
- In code: every formula, bonus table (Str, Dex, Con, load), all spell and effect behaviour,
  turn undead, morale, resting, prices, XP bonus.

## Seams that would be needed

Ranked by effort, easiest first.

1. **Ability bonus table** (`Abilities`): hit, damage, AC, reaction, HP, load, slots. Small
   functions already exist on `PartyMember`; move the numbers behind one lookup. Low effort.
2. **Progression** (`Progression`): XP needed, level cap, HP on level, THAC0/attack bonus, saves,
   slots per day, training. `ClassTables` is the natural home; the three training paths
   (Pool, Curse, Silver) would fold into it. Medium.
3. **Check resolver** (`Checks`): one place that answers to-hit, save, skill and ability checks
   (roll, modifiers, result). Today the save rule exists three times and to-hit sits inside
   `attack()`. Medium; this is where d20 + modifier vs DC would replace THAC0.
4. **Rest, heal and death rules** (`Recovery`): rest heal, bleed/death, raise, level drain,
   temple prices. Extract from camp_screen.gd, temple_screen.gd and combat.gd. Medium.
5. **Item and economy rules**: who can use what, magic plus, prices, treasure. Needs an item
   format of our own instead of the original's records. Medium to high.
6. **Condition model**: effects keyed by name with data-described hooks (modifies to-hit, blocks
   action, ticks) instead of the original's effect ids and handler categories. High.
7. **Spell effects as data**: a small effect vocabulary (damage dice, save, condition, area,
   duration) so spells are content, not a 3000-line match. Highest; also drags in areas and
   casting time. ECL ops would then call the same layer.
8. **Character and monster record**: today the raw original byte record. A ruleset with new
   stats (proficiency, 5e-style) needs a record of our own. This underlies every other seam, so
   it comes first in practice even though it is listed last by effort.

## Low-cost habits from now

- New rules logic (any formula, table or threshold) goes in a named static function on a rules
  class, not inline in a screen, `attack()` or an ECL op; callers pass in a character and get a
  number back.
- New per-game variants read one `ruleset` value or a single helper, not a fresh
  `GameData.game().get()` at each use; and keep rule variants apart from bug-fidelity flags.
