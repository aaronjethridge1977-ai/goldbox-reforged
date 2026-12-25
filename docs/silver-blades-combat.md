# Silver Blades: fights (Combat's lane)

Silver Blades is lab only (docs/silver-blades-changes.md is main's record of the game; this file is the fights').
Sources: Talonius' Silver Blades reconstruction (read only: rules and formats, nothing copied) and DOSBox frames.

## 1. The first stretch's fights, checked (Combat Chat 173, 2026-12-16)

Main 262's list (docs/silver-blades-changes.md section 18 item 3), in the main path's order.

- **The Well's faction ambush, 4,1 (ECL1.33), ATTACK MAGES** (BC VETERAN x5, BC NECROMANCER x2; the priests watch).
  The original from save A by main's `st262/well.sh` (keys enter, left, up, up, up, enter); ours by `ours_tele.sh`
  the same. Frames in the lab, combat173/op/a10 (the first) and b11-b20 (six QUICKs), ours oursC/, oursQ2/.
  **Fixed (commit 33de8c4d):** no combat palette (black panel, grey floor), monster and party icons' colour 8 black,
  the fight's frame from the fixed symbols, no TURN, the menu's light on MOVE each time, Left / Right / 4 / 6 and
  Enter at the menus. After: the field's pixels equal but for the turn order's box and two facings (the dice: in the
  original a soldier acted first and turned the figure it struck).
  **Open:** a QUICK member's begun spell (FAELAR's Minor Globe) showed "SPELL: MINOR GLOBE OF INVULNERABILITY" in the
  panel, not SPELL:<name> on row 23 (oursQ2/b28); not seen in the original yet; may be every game's (a begun spell's
  resolve path), to look at in Pool first.
- **The hatchlings (A3DC: SMALL RED DRAGONS, RED HATCHLING x8) and the sub-adults (RED DRAGON x3)**: not reachable
  from save C. Event 25 (5,5, 10,5, 5,10, 10,10 in GEO1 block 33's third plane) runs the hatchlings, event 26 (6,6,
  9,6, 6,9, 7,9, 9,9) the sub-adults; each exits when its done bit is set ([4C5E] bit 7, [4C5F] bit 0). From C,
  stepping onto 5,5 and back onto 6,6 printed nothing (op/d5, e5): C's party has fought both (bits not read). Needs a
  save from before them.
- **The Tremendous Wyrm, Marcus' house, the headquarters**: wait for main 263's saves.

## 2. Effects: Silver Blades numbers its own (plan, not built)

Ours reads a Silver Blades monster's MON1SPC effects as Pool's ids (Curse has `effects_own`; Silver Blades has none).
The two reconstructions' handler tables compared by name (lab combat173/eff_cmp.txt): **95 of 123 slots differ from
Curse's**, most from 58 up. The ids MON1's monsters carry (lab combat173/mon1_effects.txt): 6, 24 (38 monsters: the
humans, the dragons), 37, 56, 58, 59, 60, 64, 65, 66, 67, 70, 73, 79, 80, 81, 83, 86, 88, 90, 92, 93, 96, 98, 99, 103,
104. Today in ours, for example: MEDUSA's 58 is Pool's stirge latch (it never moves) and 59 a troll's regeneration
wait; COCKATRICE's 65 a poison at +4. Effect 24 (38 monsters) is See Invisible in all three (Silver Blades' handler is
EffNone, but effhndlr.pas tests SEE_INVISIBLE = 24): the same, so a name comparison alone over-counts.

**Step 1 (every Silver Blades fight):** game.json `effects_own` for Silver Blades listing every id whose meaning
differs from Pool's, picked id by id against ours' Pool rules (eff_cmp.txt is the starting list, not the answer), so
no Pool rule runs for them; then each id the stretch's monsters carry built as Silver Blades' own, one at a time,
each seen in DOSBox where a fight offers it.

## 3. Marcus' house: the gaze and petrify rule (plan for that fight)

AF30 (ECL1.16, after the trap): COCKATRICE x3 (effect 65), FIRE GIANT x3 (93: immune to fire), MEDUSA x2 (64, 59,
58). What it needs, from Talonius' Silver Blades effhndlr.pas (read only):

1. **The medusa's gaze (58)**: a target picked as spell 61's (the cast-target routine), an enemy only; the line
   "<NAME> GAZES...", COMSPR picture 18 flown to the target (4 steps, 45 ms); a failed save vs petrification (+0):
   "<TARGET> IS TURNED TO STONE" (Pool's text is "IS STONED"), status petrified. When it runs in the turn: to find
   (the effect's category in the turn's loop).
2. **The reflection (59 on the gazer, 72 on the target)**: when the gazer has 59 and the target has 72, "<TARGET>
   REFLECTS IT!", the picture flown back, and the gazer saves instead. Effect 72 is a bare marker that a **readied**
   mirror gives (viewchar.pas ToggleItemEffect: an item whose special kind is 0 runs its effect's handler when readied
   and unreadied; Player 133 saw carrying it do nothing). To find: the mirror's item record (its special byte) and
   whether Silver Shield +5 gives the same 72 (main's open line in silver-blades-changes.md).
3. **The cockatrice's touch (65)**: after its hit, its target ("other") saves vs petrification (+0) or "IS TURNED TO
   STONE".
4. **The medusa's bite (64)**: poison, PoisonTarget at +0 (Pool's 0x40 the same, to confirm the texts).
5. **Seen in DOSBox** before building past the plan: a gaze, a reflection with a readied mirror, a touch; a save at
   Marcus' door from main 263.

## 4. Built (Combat Chat 174, 2026-12-16), each seen in DOSBox first

From main 263's saves (F at Marcus' door, C before the hatchlings; lab combat174/sb, its watch.py logging every panel
change while the party fights on QUICK):

- **58, the medusa's gaze** (combat.gd `_sb_gaze`): with the turn's other condition-14 powers, a target picked as spell
  61's, an enemy only; MEDUSA / GAZES... on its own panel, then the view on the target and TOMAS / IS TURNED TO / STONE
  (frames m1_1, m1_2); a saved gaze prints nothing more (m1.log 10.27, 13.91). The reflection (59 on the gazer, 72 on
  the target: REFLECTS IT!) is built from the rebuild but not seen (what lends 72: this section's last item).
- **65, the cockatrice's touch** (combat.gd `_on_hit_specials`): any hit's target saves vs petrification or IS TURNED
  TO STONE under the cockatrice's panel (m1_6).
- **83 / 104, the dragons' breath** (combat.gd `_curse_breath` with Silver Blades' differences): RED HATCHLING /
  BREATHES FIRE, then one line per figure in the cone, TAKES n POINTS / OF DAMAGE with no element words (h1.log
  6.28-7.68); held back when anyone of its own side is in the cone.
- **63, Minor Globe of Invulnerability** (game.json effects_own; SpecialAffects.minor_globe): ours read it as Pool's 63
  (a null handler), so it blocked nothing; now spells of levels 1-3 and BC NECROMANCER / IS PROTECTED (save J, c1.log
  10.96).
- **(CASTING)** on the panel's status row for a figure with a begun spell (game.json panel_casting; charhlp.pas
  CombatPrintCreatureInfo): save J's necromancer, c1.log 6.62-7.92.
- Not built: 93 (the fire giant's fire immunity), 73 (immune to breath: no breath reaches a dragon while breaths are
  enemies-only), the headquarters' fights (save J).
- **What lends 72** (found at the run's end, read only): the Mirror (ITEM1.DAX blocks 16 and 99; type 48) and Silver
  Shield +5 (ITEM3.DAX block 81; type 37, plus 5) both hold byte 61 = 72, byte 62 = 128 (kind 0: readying runs 72's
  handler). So the shield reflects by the same effect.

## 5. Combat Chat 175 (2026-12-16): the reflection seen and built

- **Kind 0 was already a grant in ours; the ids were wrong.** Pool's item code 0x80 and Curse's grant are the same
  constant in ours (ItemPowers.CURSE_EFFECT), so a readied Mirror already gave effect 72 (174's "ours can't yet" was a
  misread). But 72 then ran Pool's 0x48 (the thief's 95% invisibility each round), and Boots of Speed 74, the Giant
  Slaying swords 75 and the Periapt 76 the stirge's rules (0x4C latches on a hit). Now 72, 74, 75, 76, 78 are Silver
  Blades' own (game.json effects_own); 56, 61, 89 (the rings, the cloak) are Pool's and Curse's rules too. Kind-0 items
  in ITEM1-3 (lab combat175/kinds.py): Mirror 72, Silver Shield +5 72, Cloak of Displacement 89, Ring of Invisibility 56,
  Ring of Fire Resistance 61, Boots of Speed 74, Giant Slaying 75, Periapt of Health 76, Stone of Good Luck 78; kinds 1
  (Ring of Wizardry), 3 (Gauntlets of Ogre Power), 5 (Girdle) keep Pool's codes in ours (not compared).
- **The grant, seen in the original's own saves:** every readied kind-0 item has its record (id, 0 minutes, 255, end 1) in
  the .SFX (saves E and H: 72, 74, 76, 78, 61, 56, 89); save G's carried, unreadied Mirrors none.
- **REFLECTS IT!, seen in DOSBox** (a lab-made save F: save F's game file with Marcus' guards beaten, save E's six
  character files over F's slots, all with readied Mirrors; combat175/sb/orig.sh FROM_E=1): MEDUSA / GAZES... /
  NESSA / REFLECTS IT! (the medusa saves), GARRET / REFLECTS IT! then MEDUSA / IS TURNED TO / STONE (n1.log
  1.85-6.11, both medusas; frames n1_1-n1_6); a third run filmed (filmp/q.mkv; q1.log 2.21-2.52): the gaze's picture,
  a small green spark, flies medusa -> KELVAN after GAZES... (f018-f019) and back after KELVAN / REFLECTS IT! (f022-f023),
  the lines kept up through both flights; IS TURNED TO STONE under the medusa's panel still HITPOINTS 27, no status
  (f026).
- **The picture is COMSPR 5** (the spell's spark): the gaze flies icon 18, and the start-up loads COMSPR blocks 0-11
  into icons 13-24 (gameinit.pas, read only; 174's "COMSPR 18" was the icon slot); 4 steps with 45 ms after each (the
  spark's 30 ms is ours' 240 px/s, so 160).
- **Ours** (combat.gd `flown`, combat_screen.gd FLY_MARK): the picture flown both ways, REFLECTS IT! under GAZES...,
  the lines kept through the flights, the gazer's panel held as it gazed (ours drew HITPOINTS 0 and STONED from
  GAZES... on). Ours' film on the same save (ours4): the same layout. Its one jump of ~2 s (frames z021-z022, a stone
  line and the next gaze missing while the log has them in order) is most likely x11grab dropping frames on the loaded PC (not confirmed: a second film would tell).
- **93, the fire giant's fire immunity** (EffImmuneFire: a fire attack nullified; fxengine.pas InflictNonWeaponDamage
  prints nothing for no damage, as Curse's): seen in DOSBox (the same made save, NESSA's Fireball aimed at a FIRE GIANT:
  COCKATRICE, GARRET, MEDUSA, COCKATRICE, KELVAN, DURGIN each TAKES n POINTS OF DAMAGE FROM FIRE, no line for the giant,
  its panel HITPOINTS 54 throughout and after; s2.log 0.27-5.25, frames s2_1-s2_11). Built: SpecialAffects.SB_IMMUNE_FIRE
  beside Pool's 0x70, game.json damage_none_silent (Pool's IS UNAFFECTED not printed). Ours on the same save (sb/ours5, planfight
  nessa_fb.plan): NESSA's Fireball aimed at a FIRE GIANT at 25,12: MEDUSA, GARRET, COCKATRICE, NESSA, DURGIN TAKE ... FROM
  FIRE, no line for the giant.
  Also seen: a caster hit before its turn has no CAST on its menu (NESSA, r1.log 1.05), as ours (GAME.OVR 0x9F46).
- **Kinds 1 / 3 / 5, read only (for the next run; not built, not seen):** Silver Blades' ToggleItemEffect (viewchar.pas)
  runs kind 1 (the Ring of Wizardry: doubles the level-5 magic-user slots readied; works them out again and drops the
  extra level-5 spells unreadied), kinds 3 and 5 (RecalcAbility on Strength: kind 3 the Gauntlets 18/00, kind 5 a Girdle
  by byte 61, 1-6 -> 19-24), 9 (the hammer); no other kind. Ours runs Pool's codes for them: 0x83 (Pool's Gauntlets,
  18/00: likely the same), 0x85 (a lent effect 5: a Girdle gives no Strength), 0x81 (a lent effect 0: the Ring of
  Wizardry does nothing). Each wants a DOSBox look (save E's NESSA wears a Ring of Wizardry readied) before a build.
- **Open:** 73, the headquarters' fights (save J), kinds 1 / 3 / 5 against the original (done: section 6).

## 6. Combat Chat 176 (2026-12-17): kinds 1, 3, 5 seen and built

- **Seen in DOSBox** (save E booted on :99, camp; frames lab combat176/op): **NESSA** (magic-user 14, Ring of Wizardry
  readied, record 0x147 5 5 5 4 8 2 1, two Cloud Kills): MEMORIZE's MAGIC-USER SPELLS 0 0 3 1 6 1 1 (e3); the ring off,
  0 0 3 1 2 1 1 (e9: level 5 worked out again, 4, both kept); on, 6 again. Six Cone of Cold memorized, the ring off with
  them pending: all six learnt on REST (CAST: CLOUD KILL (2), CONE OF COLD (6), r3); on, off: **three kept** (CLOUD
  KILL (2), CONE OF COLD, r4); memorized back to eight, on, off: three again (r5). The rebuild's count starts unset;
  the original's starts at 1. **KELVAN** (permanent 18/75, Gauntlets of Ogre Power readied): STR 18(00) * THAC0 1
  1D8+10 (k1); the Gauntlets off 18(75) THAC0 2 1D8+7 (k2); on 18(00) 1 1D8+10 (k3). No Girdle in the saves: kind 5
  is Curse's (seen in Combat 106).
- **Ours before:** Pool's codes; the ring and the Gauntlets did nothing (NESSA 8 slots and eight spells kept, KELVAN
  18/00 off). **Built** (game.json item_codes; ItemPowers handler, curse_recalc, curse_wizardry): Curse's codes with
  Silver Blades' kinds (0, 1, 3, 5, 9), kind 3 18/00, effect 113 STR 21 (not seen), the ring's level 5 with the count
  from 1. Headless (lab combat176/t/kinds.gd): the same numbers as each frame above.
- **73, immune to breath (code only, not seen):** EffImmuneBreath nullifies an attack whose mask has the breath bit
  (0x20; the dragons' breaths 0x21 fire, 0x22 cold, the fire breathers' 67 and 80 0x21). The dragon breath (magic.pas)
  goes only when everyone in its cone is the breather's foe, so a dragon meets one only charmed onto the party's side;
  no save offers that, so it is built from the code: in Silver Blades' breath a target with 73, or with 93 under fire,
  takes nothing and has no line, after its save (dice unchanged). Ours before: the full damage.
- **QUICK bandages (the commander's fight, save J):** the original's computer-run party member first bandages the first
  dying member, its turn ended (combatai.pas AiMoveAttack; DOSBox, Combat 174's c1.log 14.78: DURGIN down dying, TOMAS /
  DURGIN / IS BANDAGED), as Curse's; ours kept Pool's rule (QUICK never bandages; ours6 let DURGIN bleed, YOUR TEAMMATE IS
  DYING). Now game.json quick_bandage as Curse's: ours on the same save (lab combat176/sb/ours1, seed 1): DURGIN, then
  ALWYN, IS BANDAGED by the next member to act. The rest of the fight's lines as the original's kinds (delayed casts,
  (CASTING), Lightning Bolt, Minor Globe's IS PROTECTED, Slow's IS SLOWED, GUARDING).
- **Boots of Speed (74), the movement:** RecalcMovement doubles it for 74 after the armour, the load, Haste and Slow.
  DOSBox (save E, GARRET): MOVEMENT 12 with the boots off, 24 on (frames lab combat176/op g2, g3); in a fight MOVE LEFT
  = 24 (175's n1.log 4.64, s1). Ours kept 12; now game.json speed_effect (PartyMember.movement_at). Not built: the
  boots' AC +2 (EffBootsOfSpeed; the sheet's AC -3 both ways; in n1.log GARRET's first panel shows AC -5, then -3: open)
  and a slowed bearer with an odd movement (the original halves first).
- **For the next run (read only, not built, not seen): the kind-0 items' fight rules.** 74 (Boots of Speed): cbtacts.pas
  runs RecalcStats on the defender and then its condition-11 effects before each attack roll, and EffBootsOfSpeed adds 2
  to both armour classes (better): the bearer is 2 harder to hit; the panel then shows the raised AC until the next
  RecalcStats (175's n1.log 4.64: GARRET's AC -5, later -3). 75 (Giant Slaying; the handler is EffHolyWater): the
  attacker's condition 10: against a target with targetFlags bit 0, the damage becomes 6d6 + the Strength bonus and the
  attack roll +1. 78 (Stone of Good Luck): condition 12 in RollSavingThrow, +1 to the roll. Each wants a dice trace in
  DOSBox (save E's GARRET for 74, DURGIN for 78) before a build.

## 7. Combat Chat 177 (2026-12-17): the kind-0 items' fight rules, each with a dice trace

- **The dice trace for Silver Blades** (lab combat177/strace.py): START.EXE's Random patched in DOSBox's memory as the
  lab's trace.py does for Pool and Curse (Silver Blades holds Curse's bytes at image 0xD2B2, 0x4C before NextRand); each
  draw logged with its GAME.OVR caller (the attack d20 at 0x36E40), beside the fight's lines and the watched members'
  record bytes +0x1A9..+0x1AE. A private lab for the original (combat177/olab, Xvfb :87, its own sbroot copy).
- **74, Boots of Speed's AC when struck: seen and built.** Marcus' pets (save F with save E's party, FROM_E; lab
  combat177/m1.log): before every roll at GARRET his record's AC bytes +0x1AB / +0x1AC go 0x3F / 0x3D -> 0x41 / 0x3F (AC
  -3 / rear -1 -> -5 / -3), back at his own turn. **Draw 176:** a MEDUSA (MON1CHA 33, to-hit 47 = THAC0 13; the area's
  monster THAC0 modifier 0) rolls 16 at GARRET: 63 would hit AC -3, 65 is needed against -5: AND MISSES. The rebuild
  (cbtacts.pas RollAttacks, effhndlr.pas EffBootsOfSpeed, read only) works the struck figure out again and runs its
  condition-11 effects before each roll, so the +2 holds for every attack and isn't cumulative. **Ours before:** AC -3.
  **Built:** CombatSpells.armour (both ACs 2 better, before Shield's cap); the panel shows the raised AC from a blow at the
  bearer until its own turn or attack (Combat 175's s2.log 4.64: GARRET AC -5). Ours on the same fight (lab sb/ours1):
  plays through, MEDUSA ATTACKS GARRET AND MISSES. Headless (proj/boots74.gd): GARRET -3 / -1 -> -5 / -3, the boots off
  -3. Pool and Curse unchanged (no speed_effect).
- **78, the Stone of Good Luck: seen and built.** The trace now also holds the game one draw ahead of the reader and
  records, for a save's d20 (GAME.OVR 0x36F34, RollSavingThrow: total at DS:0x87D2 after the condition-12 effects, type
  0x87E7; its result byte 0x87E8 is set to 1 at entry, so it is only good when the next draw isn't a save), the saving
  creature (the far pointer in RollSavingThrow's frame). The commander's fight from save J with save E's DURGIN (Stone
  readied) over J's (lab combat177/j2.log): DURGIN 7 -> 8 (modifier 0) and 16 -> 15 (a -2 spell), his save bonus +0x19A
  0; GARRET, KELVAN, TOMAS, ALWYN the d20 plus the modifier; NESSA +2 (her save bonus). Control, save J's own DURGIN
  (j3.log): 10 -> 8, 13 -> 13. **Ours before:** no +1. **Built:** CombatSpells.luck_save (game.json luck_effect), in a
  fight's save and the ECL's (ecl_save_handlers). Not built: the camp's Reduce (spell_caster.gd, Pool's own rule).
- **75, Giant Slaying, and 105, the ranger's bonus: seen and built.** No save holds a Giant Slaying sword: a lab file
  (combat177/made/CHRDATE6.STF: save E's KELVAN, ranger 13, his Scimitar's slot holding ITEM1.DAX block 99's Two-Handed
  Sword of Giant Slaying, his Mirror and Eyes put away) and the sword READIed in the game (VIEW, ITEMS: the effect is
  attached there; readied in the file alone it isn't). Marcus' pets (lab combat177/g5.log, draws 249-264): KELVAN's d20,
  6d6 (condition 10, then replaced), the sword's 3d6 against a large target, 6d6 = 20 (condition 4: 6d6 + Strength 6
  replaces the damage), + his ranger level 13: **HITTING FOR 39**. Control without the effect (g4.log, draws 311-314):
  3d6 13 + 8 + 13 = **34**. GAME.OVR's handler at 0x13162 is the rebuild's EffHolyWater (targetFlags +0x15E bit 0; MON1CHA's
  six giants), TriggerEffectsWithCondition runs 75 at 10 and at 4 and the ranger's 105 after it (fxengine.pas,
  effhndlr.pas EffRangerDamageBonus: distance 1, creatureTypeFlags +0x15D bit 3; read only). **Ours before:** 75 did
  nothing, and **a Silver Blades ranger's 105 ran Pool's 0x69: 50% magic resistance, no bonus against giants** (KELVAN
  in every save; chargen gives it to each new ranger). **Built:** effects_own 105, type_flags_at 0x15D, SB_GIANT_SLAYING
  (hit_bonus +1, the condition-10 6d6 drawn, weapon_damage 6d6 + Strength), SB_RANGER. Headless (proj/k105.gd): 34 and
  39 against the FIRE GIANT, the MEDUSA 21; KELVAN without 0x69.
- **The headquarters' fights: Feeblemind (93), seen and built.** The HQ's monsters (ECL1 block 34: MON1 65 BC
  NECROMANCER, 66 BC WIZARD, 67 BC TROOPER, 68 BC VETERAN, 69 BC LORD; 37 NEO OTYUGH at 5%) carry no effect beyond 24;
  their spells are Curse's ids, and ours had no case for the necromancer's **Feeblemind (93)** or the wizard's
  **Disintegrate (111)**. Feeblemind: the commander's fight from save J looped over dice seeds (lab combat177/runj.sh,
  the seed set after the boot; the original draws no dice while it waits, so a seed replays draw for draw): **seed 404,
  draw 659** (f404a.log, f404b.log, f404.log, three runs alike): KELVAN (ranger 13, spell save 13) rolls 13 and fails
  (a ranger above 8 needs 2 more: magic.pas SpellFeeblemind); his record's Intelligence 13 -> 3 and Wisdom 14 -> 3 (the
  current bytes +0x13 / +0x15). Seed 101, draw 666: TOMAS (cleric) rolls a save. The message flashes too fast to film at
  this speed; its words are GAME.OVR's at 0x12E74 ("is made stupid", then "lost a spell"). **Ours before:** every
  target saved at its own value and a failure added raw 68, which ours runs as Pool's 0x44 (the member's hits paralyse).
  **Built:** CombatSpells.feeblemind (game.json feeblemind): the one target, the class shifts (fighters, thieves and
  monsters: IS UNAFFECTED, no save), IS MADE STUPID, Intelligence and Wisdom 3, no casting this round, a begun spell
  lost; Pool's 0x44 hit rule skipped for Silver Blades' 68 (kept raw: camp_fix.gd's Heal reads it). Ours (lab
  sb/oursf1, oursf2, keys_j): GARRET IS UNAFFECTED; KELVAN IS MADE STUPID. **Open:** Disintegrate (111: save vs spell
  or DISINTEGRATES, dead; the wizard is in the inner sanctum's fights, AB6E / ACCF / B009, not reached yet); the camp's
  Heal doesn't give Intelligence and Wisdom back in ours (main's camp_fix.gd; request on the board).
- **Main 265's fight items** (board 2026-12-17 02:15; lab combat177 sb/oursm*, sb/oursw*, wy*.log, cl*.log):
  - *The mine's fight* (SAVGAMG_mine): no difference. Ours' cells (`cells` key: distance 0, SPRITE_START 69,2 cut to 1
    open square then two SPRITE_ADVANCEs) put every figure where the original's frame m4 shows it; only the first mover
    differs, and that is the initiative dice: ours' seed 1 gives the original's view with GARRET boxed (cmpM4_seed1.png).
  - *The 1-HP wyrm*: the lab file, not a rule. main's mkdax.py wrote literal runs of 128 bytes (control 0x7F); the
    original's DAX decoder does nothing on 0x7F (Talonius' DecompressDax; seen: clist.py read the record one byte
    off, "NCIENT DRAGON", status 0, enabled 0, side 0, so no foe and the fight ended before round 1, no dice drawn).
    Rebuilt with runs of 127 (combat177/mkwyrm.py), the original fights: GARRET hits (d20 18, d12 1), the round plays
    out, CONTINUE BATTLE, then 10,814 XP each, as ours. Ours ending at once when every foe is dead is the QoL of
    2026-11-10 (Combat.outcome).
  - *KELVAN's AC 2 -> 4*: a Silver Blades rule. On QUICK the computer rates its weapons with the shield's hands still
    counted and rates 0 a weapon past 2 hands in all (GAME.OVR 0xE4C6 takes off only the readied weapon's hands from
    record +0x199; 0xE471 cmp ax,3 / jl); Pool and Curse take the shield off too and allow 3. Ours had readied KELVAN's
    Halberd +2 and put his Shield away. The original (DOSBox, wy3/wy4: KELVAN on QUICK) kept the Long Sword +1 and
    AC 2. **Built:** game.json ai_weapon_hands (limit 2, shield_counts) in Combat._rate / choose_weapon; ours now AC 2.
  - *RANDCOM.DAX*: Silver Blades has none; CombatArt.load_set looks before opening (no "cannot read" line).
- **Jeremy's desk items (Combat 177, 2026-12-17; lab combat177 cone*.log, ccw1.log, proj/cone92.gd, proj/ccw71.gd):**
  - *P223 Cone of Cold*: Silver's game.json had no `cone_spells`, so ours struck the aimed figure alone. The original
    (save J, the commander's fight; NESSA level 11, the spell poked into her memory, aimed at a trooper): one 11 + 11d4
    = 37 for 8 figures, a save each, half on a save, the party's own in the cone too. Its aim draws the target box
    and a line, no area. **Built:** cone_spells 92 as Curse's (Talonius' Silver magic.pas, read only: the same call).
    Fear (84) is a cone too, but its effect is Silver's 111, not Curse's 142: not added.
  - *P226 Cure Critical Wounds*: ours ran Pool's item power 71 (nothing healed). The original (save J in camp; ALWYN,
    71 poked in, on GARRET at 40): d8s 1, 7, 7, 40 -> 58. **Built:** camp_spells 58, 67, 71 and cure_serious_id as
    Curse's (camp and fight). Raise Dead (75) and Remove Curse (43, 89) not added: unchecked.
  - *P225 Stinking Cloud's picture*: ours laid Pool's cloud ground (38, RANDCOM.DAX's picture; Silver has no RANDCOM),
    drawn as nothing; Cloudkill (36) and a fallen member (39) the same. Silver's (gdconsts.pas terrainInfo: a cell's
    picture is its number less one; SpellStinkingCloud cell 29, SpellCloudkill 27, cbtmap.pas a fallen member 30;
    cells 26-30 walkable and seen through). The original's frame (save J, NESSA's cloud: op/stinkb_after1.png): the
    green 2 x 2 of picture 28. **Built:** game.json arena_pictures (cloud 28, killcloud 26, body 29, walkable 25-29).
    P224 (Fireball and red dragons) open.

## 8. Combat Chat 178 (2026-12-17): P224, Fireball and the red dragons; the difficulty cell

- **P224, does Fireball hurt Silver's red dragons? Yes, in the original and in ours: no change to the spell.** The
  RED HATCHLING (MON1 4; the RED DRAGON 5 and ANCIENT DRAGON 6 alike) carries 104 (breath), 24 and 73 (immune to
  breath), not 93 (the fire giant's fire immunity). Talonius' Silver magic.pas SpellFireball resolves with element 9
  (fire and magic); effhndlr.pas EffImmuneBreath cancels element 0x20 only (read only). DOSBox (lab combat178/fb.sh:
  main 263's SAVGAMC_hatch, save J's NESSA in save C's slot 5, Fireball 47 poked into her slots; combat177's olab on
  :87): run a, frame op/fba_t.png NESSA TAKES 16 POINTS OF DAMAGE FROM FIRE under SPELL:FIREBALL, op/fba_r1.png ALWYN
  TAKES 16 and the blast's hatchlings gone; fba_cl.log 14.49-16.75: five RED HATCHLINGs 11/11 -> 0/11, status 6
  (dead), between the party's own fire lines (the tracer had failed to start in that run, so its damage figures
  aren't the game's dice; the rule is). Ours (lab ours3, plan fb.plan): RED HATCHLING TAKES 32 POINTS OF DAMAGE FROM
  FIRE, IS KILLED, the party in the blast too.
- **The difficulty cell: every hostile Silver monster came in at half its hit points (main path).** Ours read the
  level at engine cell 0x4CF4 (game.json difficulty.cell), 0 in every save, so (0 + 2) div 4 halved them. 0x4CF4 is
  the game's own address (the scripts' and the rebuild's: its zone 0 is 0x4B00-0x4EFF, eclmenu.pas GbvmZone), the
  zone's word 0x1F4 (`difficulty`, byte 0x3E8); ours' engine numbers that bank from 0x4900 (content/silverblades/
  ecl.json banks: game 0x4B00 -> engine 0x4900), so the key wants engine 0x4AF4 (main 254's new_game already wrote
  0x4AF4 = 2). Saves C, C_hatch, E and J all
  hold 2 there and 0 at ours' 0x4CF4. DOSBox: save C's RED HATCHLINGs 11/11 (fba_cl.log) and save J's BC TROOPERs
  46/46 and BC LORD 78/78 (combat177 coned_cl.log): the records' own HP (level 2: x1); ours before 5 and 23.
  **Fixed:** difficulty.cell 0x4AF4; new_game no longer writes 0x4CF4. Ours now (ours2): the hatchlings HP 11. The
  camp's ALTER LEVEL reads the same key, so it now opens on the save's level.

## 9. Combat Chat 179 (2026-12-19): the desk's Silver screens; the queue's Silver keys

Lab combat179 (README); the original combat177/olab, frames in combat177/op/.

- **The camp's menus (main 266's request): Up / Down light the previous / next member, wrapping** (camp, MAGIC, ALTER,
  ORDER's SELECT; 8 / 2 the same; Left / Right and 4 / 6 move the menu's light; Enter takes the lit word; Home, End,
  PgUp, PgDn and the other extended keys light the first member; at ORDER's PLACE Up / Down move the member, wrapping,
  Home nothing). Talonius' Silver viewchar.pas SelectPrevNextChar, camp.pas (read only); DOSBox save J's camp, 26 keys
  (op/cv1-26) and ORDER (op/co1-11); ours the same member lit at every step. **Built:** game.json menus
  camp_member_arrows (camp_screen.gd). Pool and Curse keep Home / End.
- **P219, the shop's BUY list:** the original lists from row 1 with no SHOP title, the first item lit (inverse, the
  line 38 wide with the price at its end), all on one page, ITEMS: BUY EXIT; every BUY opens on the first; Esc from
  the list leaves the shared light; Left / Right move the light in the list and at the shop's menu, Up / Down there
  step the buyer, Home / End nothing (op/sp_*, sq_*, sr_*, ss1-9; shop.pas, read only). **Built:** game.json shop
  (first_row 1, rows 22, opens_at 0, width 38, esc_keeps_lit) and arrows at the shop under menus arrows_light
  (shop_screen.gd); ours every frame 0 px from the original's.
- **P227, the Banite priest's PLATE MAIL +1 plays as +0 in the original too** (SSI's data: MON1ITM 71 record 0, byte
  50 = 0). Jeremy's save B: CHOP MCHACK with the priest's AC -4 MOVEMENT 6 (op/pl6.png), the mayor's -5 and 9 (pl2,
  and pl8 after the swap back). Ours the same (0 px). The fix in play is main's (game_item.gd reads byte 50): Requests.
- **P228, PARTY CREATION's list takes no letters in the original** (op/pc_*: a, i, e, c, l did nothing; chargen.pas
  MenuVertical with only Select): a QoL question for Jeremy (board).
- **P232, the ruins on one stitched map** (Jeremy's (a)): the ruins fold onto GEO1 block 32, whose doors jump across
  the block while the place line moves one square (main 266's sweep), so a zone has no single offset. The automap keeps
  the ruins' walked squares by the place line's square (game.json automap_stitch; automap.gd, main.gd's read_cell hook):
  a step or a door's jump moves one square the way the party went; the cells, read while no script runs, set it. Ours
  (sb/map8): 43,36 .. through zone 10's door .. 47,35 drawn as one corridor. Squares walked in the ruins before this
  build don't show on the stitched map (they were kept by the map's square).
- **Silver has no clutter roll** (combatst.pas, read only: DecorateCell, no sprinkle; combat177/coned.log: 169 draws in
  the whole commander fight). **Built:** game.json clutter false. **Open:** curse_decorate (DecorateCell is Curse's
  routine by the reconstruction; the original's early draws d3, d7, d11 at GAME.OVR 34f79-3504f not yet placed).
- **The game-address scan:** no Silver game.json key holds a game address now (difficulty, vault, status cells and the
  camp's save counter are engine numbers; ecl.json divide_remainder 0x7F3F goes through to_engine).
- **Fear (84), read only:** Silver's SpellFear is Curse's (3 rays, 6 long; save vs spell; failed: effect 111 "flees in
  terror", flight, quick, 0xB3, target dropped; made: IS UNAFFECTED); effect 111's handler is Curse's 142 EffFear. For
  ours: cone_spells 84 [3, 6], fear_effect 111, the message's words. Not yet seen in DOSBox (two tries: the fight didn't
  start; NESSA struck to 35 before her turn with no CAST). Feeblemind's IS UNAFFECTED twice: still unseen (seed 101's
  rerun cast no Feeblemind).
- **Raise Dead (75) and Remove Curse (43, 89), read only (for the next run; neither in Silver's camp_spells yet):**
  Silver's SpellRaiseDead is Curse's without its first steps: it removes no animate-dead or poison effect and leaves the
  effect lock (dead or animated, CON above 0, not an elf: OKAY, enabled, CON - 1, HP 1, "IS RAISED"). Silver's
  SpellRemoveCurse takes Bestow Curse off as Curse's, but for the first cursed item it clears the item's curse byte
  where Curse's unreadies it (then the item's effect handler on removal and the six scores worked out again, "HAS AN
  ITEM UN-CURSED"). Each to be seen in DOSBox before the keys go in (camp_spells; Curse's handlers keyed apart).

## 10. Combat Chat 180 (2026-12-19): Fear, Raise Dead, Remove Curse, Disintegrate

Lab combat180 (README); the original combat177/olab, frames in combat177/op/c180*, logs combat177/c180*.log.

- **Why 179's Fear tries showed no CAST:** a member struck before its turn loses CAST for that round (cbtacts.pas: any
  damage clears the combat record's spellsAllowed; combat.pas CombatMenu offers CAST only with a memorized spell and
  that byte set). A cleric's list doesn't show a poked magic-user spell (ALWYN's list without FEAR, fear2_b.out).
- **Fear (84), seen and built:** save J's commander fight, 84 poked into NESSA's slots (combat180/fear3.sh, then by
  hand): cast at once, aimed at a BC TROOPER; seven figures in the cone, each a d20 save vs spells (c180fearc.log draws
  146-152), six "FLEES IN TERROR" (KELVAN, BC NECROMANCER, two BC TROOPERs, GARRET, BC VETERAN; the tracer's rows at
  106.82-108.97); no duration die (level x 1 = 11). **Built:** game.json cone_spells 84 [3, 6], fear_effect 623 (111
  held as Silver's own: Pool's 0x6F is a Hold and poison immunity; effects_own ids + 111), fear_words FLEES IN TERROR;
  the 84 handler reads both, and its line goes through _own_line (AddEffectWithMessage's PrintNameStringAnim with the
  effect flag, both games). Ours (proj/fear84.gd): the cone's figures, effect 623 for 11, FLEES IN TERROR.
- **Remove Curse: 179's reading corrected.** Silver's item record's curseFlag is byte 0x34, the same byte as equipped
  (types.pas variants 6 and 10), so SpellRemoveCurse unreadies the first cursed item exactly as Curse's. **Raise
  Dead** differs from Curse's only in what it takes off: poison alone (Silver's effect 32 is Dispel Evil's touch, not
  Animate Dead; no effect lock). Seen (save J in camp, ALWYN's own memorized spells; combat180/rpoke.py): GARRET poked
  dead (record 422 = 6, 423 = 0, HP 0): OKAY, enabled, CON 16 -> 15, HP 1 of 74 from 93 (record bytes; his sheet
  op/c180r18: STATUS OKAY, HIT POINTS 1/74, CON 15); KELVAN's Gauntlets of Ogre Power (effect 0x83) poked cursed
  (+0x36): +0x34 1 -> 0, +0x36 kept, Strength 18/00 -> 18/75 (his sheet op/c180r16 STR 18(75), items op/c180r17 NO).
  **Built:** camp_spells 75, 43, 89 and raise_dead_removes [55] (spell_caster.gd _curse_raise_dead; Curse's default
  [32, 55]). Ours (proj/rd75.gd): GARRET OKAY, CON 15, HP 1/74, 32 kept; KELVAN's Gauntlets unreadied, cursed, 18/75.
- **Disintegrate (111), seen and built:** the same fight, 111 poked into NESSA's slots (DISINTEGRATE (4) on the list's
  second page): NESSA BEGINS CASTING, her turn ends, and the aim comes when it goes off; a BC TROOPER's d20 8 fails
  (c180disa.log draw 120), "BC TROOPER / DISINTEGRATES", the creature list's status 6, enabled 0, HP 0. By the code
  (magic.pas SpellDisintegrate, fxengine.pas TriggerEffectsWithCondition 9 and CheckSpellResistance): magic
  resistance never stops it (the pending damage is set and the element mask lacks 8, so it leaves before its d100); a
  half-elf's 18 and an elf's 95 draw their d100 (they cancel only a Sleep or Charm being added: a stale effect id);
  Mirror Image (28) may take it; Minor Globe stops levels 1-3 only; a made save prints nothing. **Built:** game.json
  disintegrate_id 111, CombatSpells.disintegrate. Ours before: the spell table's effect, IS UNAFFECTED. Not seen: the
  inner sanctum's BC WIZARD casting it (main 265's fights AB6E / ACCF / B009).
- **Feeblemind's made save, seen; its two lines not told apart.** 93 poked into NESSA's slots: ALWYN (d20 4,
  c180fba.log draw 144) and KELVAN (a natural 1, draw 286, his spell save poked to 1) failed: INT and WIS 3 (record
  +0x13 / +0x15); a third run lost NESSA before her CAST; the fourth (KELVAN's spell save poked to 0, c180fbc.log draw
  120, d20 10) saved: "KELVAN / IS UNAFFECTED" (the tracer's row at 106.99, the necromancer's turn 0.26 s later), INT 13
  and WIS 14 kept. By the code the line comes twice (ResolveSpell's AddEffectWithMessage on a negating save, then
  SpellFeeblemind's own, as ours prints); two identical lines back to back can't be told apart by the 0.25 s tracer at
  this game speed (a slower ALTER SPEED would). A natural 1 always fails a save, a 20 always makes it (fxengine.pas
  RollSavingThrow; ours the same).
- **Silver's DecorateCell (curse_decorate), read only, not built:** the routine is Curse's line for line, but its cells
  26 and 27 are pictures 25 and 26 at movement cost 1 in Silver's terrain table (Curse's: 34 at cost 2 and 35), and
  off the map the event byte is 0 for ECL 0 or 80 (Curse's 0 or 10; view3d.pas GetMapEvent). Only GEO2 block 48 has
  squares with the 0x40 bit (six: 10,2 13,2 7,4 7,10 14,12 14,14; combat180/proj/geo40.gd), none in GEO1 or GEO3, so
  the first stretch never decorates: keys (curse_decorate, the two pictures, cost 1, the off-map ECL ids) wait for a
  save at block 48 to see it.
- **The Curse keys Silver lacks (72), first triage, read only (a helper's reading of Talonius' Silver Blades source,
  not yet checked line by line nor seen, but curse_dir checked; lab combat180/keys30.md):** of 30 fight keys, **as Curse** (each wants a
  DOSBox look before it goes in): curse_facing, zero_hit_shown, see_invisible_hits, no_blow_rounds 15, ai_last_pass,
  curse_effect_check, area_weigh_saves, aim_one_try, aim_no_area, missile_half_up, curse_lost_spell, single_volley,
  cloud_clock_effect 40, curse_bolt, poison_con_effect -1, item_spell_direct, aim_exit_casts, haste_reaches_dead,
  curse_blink, fled_removes_fallen. **Differ:** curse_dir (charhlp DirTowardTarget: the diagonal sectors strict, so a
  figure 1-2 squares along the row is due east / west; against Pool's wedges, which ours runs for Silver now, it differs at
  49 of 168 offsets within 6 squares, none adjacent: lab combat180/dircmp.py); struck_attacks_reset (RecalcAttacksLeft: a figure that has
  struck takes the new count only when lower); backstab_curse (Silver's own weapon types, and adjacent only);
  curse_magic_resistance (a record byte, rolled only with an effect id pending and the damage's magic bit; 91 and 82
  kept); curse_caster_level (no paladin clause in the no-levels test; the cleric list takes the full paladin level);
  add_replaces_timed (never a second record: a held timed effect's time raised to the longer, permanent ones untouched);
  after_fight_removed (11 ids: 3, 11, 21, 23, 27, 35, 40, 31, 51, 52, 53, Silver's numbers); curse_stink (Curse's
  shape, other spared ids); haste_ages_in_fight (the round as Curse's, but the cast's handler ages at once, as Pool's).
  turn_earlier_cleric: no Turn Undead in Silver. Also: SelectCombatTargets refuses the caster itself for multi-pick
  spells and 23, 49, 94 ("Cannot target yourself"). The other 42 keys (display, walking, the overland, chargen) not
  read yet.
- **Silver's facing, seen (the record byte), built for blows and missiles (game.json curse_dir "strict"):** the original keeps each figure's cell in a table at
  DS:0x7EE3 (4 bytes a creature in the list's order: x, y, slot; found by a one-step diff) and its facing in the combat
  record's byte 9 (the character record's +0x1A1 points there; lab combat180/face.py). Save J's commander fight: NESSA
  at 24,14 facing 4 threw a dart at the BC TROOPER at 26,11 (2 east, 3 north; HP poked to 42 to tell it apart): she
  turned to 1 (north-east), Silver's DirTowardTarget (Curse's slope sectors, strict diagonals); Pool's wedges, which ours
  runs for Silver, give 0. A cast turns the caster by another routine (pathing.pas IsDirToward, a wedge test from the
  neighbouring square): ALWYN's Hold Person at BC LORD 4 east 1 south left him facing 2, as both rules give there. Darts
  can't be thrown with a foe adjacent, reach 4 (Silver's range: the longer axis plus half the shorter), and a figure out
  of sight isn't offered. Second look with the tracer running (c180mwa.log draw 62): the same throw turned NESSA 4 -> 1
  and the trooper 6 -> 5 (Pool's wedges give 0 and 4). Built: combat.gd slope_dir's strict mode for face_dir; casts keep
  wedge_dir (combat_spells.gd). **Casts seen by the wedges** (c180cfa, the same fight, NESSA at 23,11 with Magic Missile
  poked into her slots): at the BC NECROMANCER at 31,15 (8 east, 4 south; HP poked to 29) she stayed at 2; on her next
  turn her facing byte poked to 0, at the BC VETERAN at 29,15 (6 east, 4 south; HP poked to 59, 59 -> 39) she turned
  0 -> 2 (frames lab combat180/frames_cf/pre2, post2): the wedges' E; the strict sectors give SE (3). Ours the same.

## 11. Combat Chat 181 (2026-12-19): the keys' "differ" lines, each seen and built

Lab combat181 (README); the original combat177/olab, logs combat177/c181*.log. Records poked in DOSBox memory
(combat181 apoke.py, fx.py, fxid.py, flank.py, foesdown.py; combat180 hpoke.py, rpoke.py).

- **struck_attacks_reset "lower"** (cbtacts.pas RecalcAttacksLeft): a figure that has struck takes the smaller of the
  new count and its attacks left (Curse: the new count when under twice them, else the raw half-attacks; Pool keeps the
  count). Seen: KELVAN (3/2), his combat record's madeAttack poked to 1, VIEW then EXIT: left 5 -> 1, 0 kept (a round
  of 1); left 4 -> 2, 1 kept (a round of 2); madeAttack 0: 0 -> 1.
- **curse_caster_level "silver"** (charhlp.pas GetCasterLevel): no paladin clause in the no-levels test, and the cleric
  list takes the paladin level whole. Seen by Protection from Evil's strength byte: ALWYN cleric 10 / paladin 15
  poked: 15 (44 of 45 rounds); cleric 0 / paladin 15: 6 (18 rounds). Pool's rule gave 10 and 7. A ranger 8 (KELVAN)
  passes the test, so his cleric-list level is 0.
- **add_replaces_timed "raise"** (fxengine.pas AddEffectWithMessage): a held effect is never added twice; a timed one's
  time is raised to the longer, its strength kept; a permanent one is left. Seen: KELVAN's [8, 17, strength 6] cast
  again at level 15: [8, 45, 6]; at level 6: [8, 44, 6], IS PROTECTED, one record. In camp: a second HASTE on the hasted
  party: one record each, nobody aged.
- **after_fight_removed, passes 2** (postcbt.pas DetermineCombatResults, gdconsts.pas animTable: 3, 11, 21, 23, 27, 35,
  40, 31, 51, 52, 53): records relabelled in memory, the foes poked down, CONTINUE BATTLE NO: 3, 11, 31, 53 taken off,
  8, 25, 26, 47, 56, 89, 97, 105 kept; two 21s, two 51s, two 3s on one member all gone; three 51s left one. **The
  original runs the list twice; the rebuild shows one pass** (one RemoveEffect per id; PostCombat calls it once). Read
  only for Curse: ours takes one record there (Combat 94's reading), and Curse's own evidence says once: check 794,
  AKABAR's two clouds left [40, 4, 5] in the original's save after the fight (a second pass would have taken it).
- **Backstab** (backstab_curse, backstab_weapons [3, 4, 17, 18, 19], backstab_adjacent; cbtacts.pas IsBackstab): any
  armour, Silver's own weapon types (dagger 4, long sword 18), no large figure, adjacent, the rear AC less 4. Seen: a BC
  TROOPER's facing poked away from DURGIN (plate mail, long sword) and its flank count to 2: "DURGIN / -BACKSTABS- /
  BC TROOPER / HITTING FOR 64" (c181g.log 77.05), again for 48 (140.28); thief 10: x4. **All games:** the word is
  "-BACKSTABS-" (the string "-Backstabs-" in Pool's, Curse's and Silver's GAME.OVR); ours had BACKSTABS.
- **Stinking Cloud** (curse_stink, stink_spared, stink_step_free; fxengine.pas ConsiderTerrainEffects, combatai.pas
  AiCanStep): no save at a round's end, only as the cloud is laid and on a step in; spared only by 31 (the sick), 99 or
  a record flag (0xF2; targetFlags 0x15E bit 3: MON1's IRON GOLEM, DREADLORD, NEO OTYUGH, OTYUGH); the coughing save
  again; the computer steps in freely with 30, 63, 57, 99 or fleeing, else a save vs paralysis. Seen (c181sca.log, NESSA
  at 23,11, the cloud on 26,11): four CHOKES AND GAGS at the cast (rows 98-110), then ten rounds (her clock, effect 40,
  11 -> 1) with GARRET, a trooper and a necromancer standing in it and no save; a BC TROOPER stepping through two
  squares STARTS TO COUGH twice (rows 1324, 1330).
- **Haste** (haste_ages_in_fight "round"): the round's start runs the handler for every creature (BeginRound, as
  Curse's) and the cast on its targets at once (HasteSlowLogic, as Pool's). Seen in save J's camp (48 poked into
  NESSA): all six aged by 1, records [39, 14, 27]. **Found on the way: ours cast Silver's whole-party camp spells at no
  one** (Silver numbers that target 3, Pool and Curse 4: magic.pas NoncombatCastTargetMenu): camp_party_target 3.
- **Not built: curse_magic_resistance.** Silver's is the record byte +0x1A5 (no effect handlers): rolled only with an
  effect pending and, with damage pending, only for damage with the magic bit (8); d100 <= byte + 5 x (11 - caster
  level) clears the damage and the effect (but 91 and 82). Only two of MON1's 70 monsters have it: DRIDER 15, LIZARD
  KING 20 (combat181/proj mr181.gd); ours gives Silver's monsters none. Wants the byte read from the game record, each
  spell's element mask from magic.pas, and a look with the byte poked on a trooper.
- **Enlarge** (curse_enlarge "silver", enlarge_words): Curse's ladder by caster level (18/00 to 18/100 at 1-6, 19 to 22
  at 7-11), but any other level gives 23 where Curse's gives 18/00, and the line is IS ENLARGED (Curse's and Pool's IS
  STRONGER). Seen: NESSA's mage level poked to 12 at save J's commander fight, her Enlarge on herself (c181scen.log
  row 148 NESSA IS ENLARGED; her record's effect [12, 120, 123]: 123 is 23 packed as Strength + 100); the second look
  is magic.pas SpellEnlarge's last case. Ours (combat181/proj en181.gd): level 11 STR 22, 12 STR 23 for 120 minutes.
  Before: Silver ran Pool's (18/xx, at most 18/100 from level 6) and IS STRONGER.
- **Read, not built: the Potion of Speed on a slowed figure** takes off Slow instead of hasting (magic.pas
  SpellPotionOfSpeed); ours skips a slowed drinker (combat_spells.gd case 57). Wants its line seen in DOSBox first.

## 12. Combat Chat 182 (2026-12-19): magic resistance

- **Magic resistance is the record's byte 0x1A5** (game.json magic_resistance_byte 421; special_affects.gd
  record_resistance; fxengine.pas CheckSpellResistance, read only). Silver's condition 6 and 9 lists hold no 105 or 106,
  so the Pool / Curse effects resist nothing there; the byte does: with it not 0, a d100 at or under the byte + 5 x
  (11 - the acting figure's caster level; 6 for no caster levels), in a byte (original-bugs S3), cancels a spell's
  damage (no line) or the effect being added (IS UNAFFECTED). It's drawn after the save and the damage dice, first
  among the damage handlers, as Curse's. MON1's bytes: the DRIDER 15, the LIZARD KING 20, every other 0 (181's
  mr181.gd). Seen (combat177/olab, save J's commander fight, spell.sh SP=15, every BC TROOPER's byte poked; strace
  c182scmm1.log): NESSA's Magic Missile at 50: six d4, then D260 d100 3 at 0x3602c, the trooper kept 10 HP; at 100:
  D412 d100 56, kept 10; Hold Monsters at 100 on two troopers: each failed its save, then D528 18 and D530 84, and
  both moved at their turns. A first cast at 100 drew no d100 and did no damage (D115-D120 then D121, the trooper
  kept 46): not explained (not a globe: the troopers' effect lists were empty); possibly the stale pending-effect
  global the routine tests first, which ours takes as always set. Ours (combat182/proj mr182.gd): the DRIDER resists
  at 15 or less against level 11, 40 or less against a monster (6); Slay Living's own check is left out (Silver's
  passes no magic bit). Before: none for Silver's monsters, and Pool's 105 / 106 rule on any figure holding them.
- **The Potion of Speed on a slowed drinker** takes off Slow and hastens no one, in all three games (Talonius' Pool v1.3
  PotionOfSpeedHandler, Curse's and Silver's magic.pas SpellPotionOfSpeed: RemoveEffectWithMessage first, read only);
  Pool's and Curse's remove prints IS CURED, Silver's nothing (game.json unslow_words ""). Seen in Silver (save J's
  commander fight; TOMAS's Bless node moved onto GARRET's empty list and relabelled 42 with combat182/movefx.py; GARRET
  READY, USE on his Potion): his effects [(42, 5, 10)] -> [], no dice, no line (c182pos.log 429.71-441.04); the second
  look is the routine. Ours (combat182/proj ps182.gd): [42] -> [], no line; unslowed: [39], IS HASTENED. Before: ours
  skipped a slowed drinker in every game, Slow kept. Pool's and Curse's IS CURED are read, not seen.
- **A fled party leaves its fallen** (fled_removes_fallen, as Curse's: postcbt.pas DetermineCombatResults is Curse's
  line for line): the members who ran come back OKAY, every other member is removed. Seen (save J's commander fight;
  combat182/fledpoke.py: GARRET, DURGIN, KELVAN, ALWYN poked RUNNING, TOMAS and NESSA unconscious, then KELVAN's GUARD):
  THE PARTY HAS FLED. / EACH CHARACTER RECEIVES 0 EXPERIENCE POINTS. (combat177/op/c182fl1.png), then the roster of
  four, GARRET -2 86, DURGIN 0 20, KELVAN -1 74, ALWYN -1 66 (c182fl2.png; the creature list the same, all OKAY).
  Before: Silver kept the fallen (Pool's).
- **Magic resistance's 91 and 82 kept** (CheckSpellResistance leaves those two effects on when it cancels): not built.
- **EXIT at a multi-pick aim casts at those picked** (aim_exit_casts, as Curse's: cbtacts.pas SelectCombatTargets'
  last case is Curse's). Seen (c182scmm1.log 423.81-447.57): NESSA's Hold Monsters, TARGET on two BC TROOPERs, then
  EXIT: a save for each (D527, D529), no third pick. Before: Pool's (the aim started over). **Read, not built:
  aim_one_try and aim_no_area** (SelectSpellTarget: one AcquireTarget, no area test, as Curse's): want a computer
  caster's look. Silver also refuses the caster itself for spells 23, 49 and 94 ("Cannot target yourself"; Curse
  refuses no one): not built.
- **A wound takes the spell in casting from the wounded** (curse_lost_spell, as Curse's; fxengine.pas
  InflictNonWeaponDamage and cbtacts.pas's blow: RemoveSpell(defender), read only). Seen (c182lm2.log 112.31; the
  delayed spells went off before any party turn, so staged): ALWYN's combat byte 0 (the spell in casting) poked to 1
  (Bless), NESSA's Magic Missile at him (D63-D68): his memorized spells lost their one 1, NESSA's only the missile cast
  (3 -> 2; she holds no Bless). Pool's bug #5 (ours for Silver in lab runs before) takes it from the figure whose turn it
  is. Not seen: the line (LOST A SPELL) and the blow's own pause.
- **A fall strips Silver's own 14 ids** (down_strips: 3, 11, 21, 23, 27, 30, 31, 51, 52, 53, 91, 106, 107, 111;
  fxengine.pas RemoveEffectsHp0, gdconsts.pas hpZeroEffects, read only). Seen (save J's commander fight; DURGIN's
  three permanent records relabelled 21, 7, 54 with combat181/fxid.py, his HP poked to 1, turns passed with
  combat182/downloop.sh): he went down (status 5) holding [7, 54]: 21 stripped, Pool's 7 and 54 kept. Before: Pool's
  list (7, 11, 30-32, 51-54, 58, 59, 74, 75, 95, 98, 137). As Curse's in ours: every copy of an id goes (the routine
  removes one), and only the hammer's end runs (Silver's 107 berserk and 111 fear ends are not run).

## 13. Combat Chat 183 (2026-12-19): Fire Shield

- **Fire Shield (85) as Curse's, with Silver's own zap id** (game.json fire_shield_id 85, zap_effect 112,
  zap_needs_damage, effects_own curse_ids [50, 54]; Talonius' Silver Blades magic.pas SpellFireShield, effhndlr.pas
  EffFireVulnerable, EffColdVulnerable, EffZapAttacker, read only). FLAME TYPE: HOT COLD; hot adds 50 (IS PROTECTED),
  cold 54 (no line), either one 112 (Curse's 143), all for 2 + the caster level, strength 0. 50 and 54 run Curse's rules
  (conditions 12 and 20) and 112 Curse's zap (condition 5, last), except that a doubled damage of 0 (a byte) zaps and
  prints nothing. Ours holds 50 and 54 as Curse's (0x100 + id) and 112 as 0x200 + 112: the low byte is the original's,
  so the save writes them back unchanged (original_save.gd untouched). Before: no Fire Shield in Silver, and a loaded 50
  ran Pool's disease (0x32), 112 Pool's fire immunity (0x70).
  Seen (combat177/olab, save J's commander fight, spell.sh SP=85; strace c183scf1.log): NESSA (magic-user 11) CAST FIRE
  SHIELD: BEGINS CASTING / CASTS A SPELL / FLAME TYPE: HOT COLD (88.41), H: NESSA / IS PROTECTED (93.01); her effects
  (50, 12, 0) and (112, 12, 0) (12: one minute gone in the fight, as Curse's 11 at level 10 in Combat 126 against its
  camp's 12). The two records moved onto KELVAN (112) and GARRET (50 relabelled 112) with movefx.py: a BC VETERAN's
  blow on GARRET, d8 7 (D363): BC VETERAN TAKES 14 POINTS OF DAMAGE FROM MAGIC (203.65); a trooper's 6 on KELVAN: BC
  TROOPER TAKES 12 POINTS OF DAMAGE FROM MAGIC (236.35), before its blow's line. The strace doesn't catch GETS ZAPPED
  (Curse's seen in Combat 117). Ours (combat183/proj fs183.gd): [0x136, 0x270] for 13; a blow of 7: GETS ZAPPED, 14; 0
  and 128: nothing; .SPC records 50, 112, 54 load as 0x132, 0x270, 0x136 and write back 50, 112, 54.
- **The caster can't pick itself** for Hold Person (23, 49), Hold Monsters (94) and every area-5 spell (Faerie Fire 79,
  Charm Monsters 81) (game.json aim_refuses_self; cbtacts.pas SelectCombatTargets, read only; Curse's takes it): CANNOT
  TARGET YOURSELF on row 24, no pick spent, the aim again (combat_screen.gd _refuses_self). Seen (save J's commander
  fight, NESSA's MANUAL aim on herself, TARGET): HOLD MONSTERS, c183hm.log 105.15 and 116.63; CHARM MONSTERS (poked
  with spell.sh SP=81), c183sccm.log 93.77 and 97.64; each time AIM:NEXT PREV MANUAL TARGET CENTER EXIT 0.2-0.3 s later
  (the lab's speed). A computer caster's own pick of itself (the arm that burns a pick) is not built.
- **A computer caster's aim as Curse's** (game.json aim_one_try, aim_no_area; cbtacts.pas SelectSpellTarget is Curse's
  line for line, read only): one AcquireTarget a pick and no area test. Seen (save J's commander fight): the BC
  NECROMANCER's Lightning Bolt, one aim draw at 0x18c1d and then its 10d6, three times (c183scf1.log D314 d6, c183ap.log
  D130 d5, c181a.log D95 d6); in c183scf1 the bolt took DURGIN and its own BC TROOPER (192.75, 193.14). Ours (combat183/
  proj ai183.gd): a team-1 caster's bolt at GARRET with its ally beside him: aimed. Before: Pool's twenty tries and
  area test. The weighing before the cast (Curse's area_weigh_saves) not compared.
- **Magic resistance's 91 and 82 kept** (CheckSpellResistance): nothing to build. 91 is the Cloudkill clock, which ours
  puts on the caster without a resistance check; 82 (dragon fear, EffDragonFear) isn't built for Silver.
- **approach_sectors** (the computer's step by DirTowardTarget, strict, as the facing of section 10): read, not seen,
  not built. Staged twice (combat183/stage.py pokes a creature's arena cell at DS:0x7EE3 and its combat record's target
  +0x0A): a BC TROOPER put at 21,11 for NESSA at 23,11 stepped to 22,12 (south-east: its east and north-east cells
  unknown); put at 22,12 for ALWYN at 24,12 with NESSA moved off, it didn't step at all. A poked cell doesn't make a
  real position (another record of where figures stand, likely). A natural look (combat183/apn.sh: the party on GUARD,
  posl.py logging every cell and target; c183apn_pos.log 164.52-165.81): the BC LORD at 28,12 for GARRET at 26,12 (W, W
  and SW cells taken) tried N first, then S. AiCanStep moves the figure to test a cell, so the log shows probes, not
  steps; N first fits the strict west base under three of ours' seven patterns and Curse's south-west under one:
  leaning strict, not decisive. Not built.
- **A missile's picture by Silver's item types** (game.json missile_pictures; cbtacts.pas AnimateMissile, read only):
  straight 66, 5, 7, 12, 30; spinning 2, 3, 6; the sling stone 28, 29; no flask; else the rock. Silver passes the
  missile itself (a bow's arrow) and a sling's own stone, as ours' arrow and launcher branches. NESSA's and TOMAS's darts
  are type 5: before, Pool's list threw them as the rock. Seen once (save J's commander fight, NESSA's darts at a BC
  TROOPER three squares east, D160-D162; ffmpeg x11grab of :87 at 30 fps, combat183/film dart.mkv frame 36): a
  straight horizontal missile by the trooper; a 60 fps take caught no flight frame; the second look is the routine.
- **The missile sounds by Silver's types** (keys42's speaker): not built; Silver's note table offset in START.EXE is
  unknown and wants a capture.
- **step_morale and step_dearer_refused as Curse's** (keys42's "as Curse" fight group; combatai.pas AiMoveStep,
  combat.pas, read only). Seen (save J's commander fight): a d100 at 0x0d906 before each foe's step (c183scf1.log D358
  before a BC VETERAN's MOVE LEFT = 6; c183dt.log D312-D315 before a trooper's 9 -> 5); NESSA's movement poked to 2
  (combat183/mvpoke.py, the combat record's +6), End (south-west, cost 3): she stayed at 23,11 with 2 (MOVE/ATTACK, MOVE
  LEFT = 1), turned 2 -> 5; PgDn on ALWYN asked ATTACK ALLY: YES NO. The line CAN'T GO THERE wasn't caught by the
  strace (the routine prints it, as Curse's). Before: Pool's (no step roll; the movement ended). Not built: Silver's
  magic-user with an active earlier class steps.
- **The camp's spell list keeps its light** (cast_keeps_light, as Curse's; camp.pas NoncombatCastMenu, menucore.pas
  MenuVertical, read only). Seen (save J's camp, ENCAMP, TOMAS, MAGIC, CAST): CURE LIGHT WOUNDS (5) cast from row 7:
  CURE LIGHT WOUNDS (4) still lit; the last RESIST FIRE cast from row 10 (the second level's last): HOLD PERSON (5) lit,
  the row above. **Both games:** a kept row that is now a level's heading moves the light up (wrapping to the page's
  bottom row), as the menu's opening step (Inc, then MoveLine up, SkipLabels); ours moved it down (DISPEL MAGIC).
  Curse's menu is the same code: read, not seen there.
- **Every defeated monster's item on the pile** (monster_items_all, as Curse's; postcbt.pas DetermineLootExp, read
  only). Seen (save J's commander fight, every foe poked dead with combat181/foesdown.py; c183mi.log): no draw between
  CONTINUE BATTLE (101.90) and VIEW TAKE POOL SHARE EXIT (107.82); TAKE ITEMS: 22 on the first page and NEXT. Before:
  Pool's d10 for each item and at most 8. Not built: Silver's coin loop skips copper and counts only figures in play.
- **The first Magic Missile at a byte of 100 explained** (section 12's unexplained D115-D120): it did land, on another
  trooper than the panel showed: c182scmm1_cl.log 155.63, a BC TROOPER 46 -> 33 (13, the six d4s' sum). No d100 was drawn
  because CheckSpellResistance runs only while the stale currentEffectId (the id of the last effect added anywhere, set
  by AddEffectWithMessage, cleared by a resisted effect and NullifyAttack) isn't 0, and nothing had been added yet
  (fxengine.pas, effhndlr.pas, read only). Ours tests every time: a difference, not built (it wants one session-wide
  "last effect added", kept across fights and camp, set by every effect added).

## 14. Combat Chat 184 (2026-12-20): USE on VIEW and the scroll's reader

- **USE on VIEW as Curse's** (game.json item_use: char_s 0.003, pause_s 0.1; viewchar.pas UseItem, read only). Seen
  (save J walking, GARRET's POTION readied; film use4 at 30 fps): GARRET / USES AN ITEM / POTION drawn whole at frame 66
  and held to 68, GARRET / IS .. at 69, IS HASTENED held 70-72, the item list at 73. Before: Pool's (the name typed too,
  10 ms a character and 225 ms, x game speed: over a second). An unreadied item: MUST BE READIED on row 24 (one frame).
- **Silver tells a scroll by its kind, not its slot** (39, 40 and the bundle's 73: magic.pas ItemReadable; Silver's
  ITEMS gives them slot 10). PartyMember.is_scroll had it (main 257); now the sheet's USE, item_spell, spend_use and the
  computer's item pick use it too. Before: ours took a Silver scroll for a wand (USES AN ITEM and byte 61's spell).
- **A scroll's page lists only what its reader could cast from a scroll** (scroll_class_list; magic.pas AddScrollSpells,
  ClassCanCastSpell with viaScroll, read only): spell by spell in the record's order, stopping at the first the reader
  couldn't cast (a magic-user spell: a magic-user level, a human not in body armour in a fight, a ranger over 8, a thief
  over 10; a cleric spell: a cleric level or a paladin over 8; a druid spell: a ranger over 6; Wisdom / Intelligence
  over 8). Nothing listed: USE does nothing. Seen twice: NESSA's MAGE SCROLL 3 SPELLS lists GLOBE OF INVULNERABILITY,
  DELAYED BLAST FIREBALL, CLOUD KILL for her; traded (unreadied first: MUST BE UNREADIED otherwise) and readied by
  DURGIN (fighter 8 / thief 10): USE changes nothing but its own light (film du3, frame 44; du2 the same with another
  scroll). A fighter can't ready a mage scroll (WRONG CLASS, film sc1 frame 58), as ours.
- **Read, not built:** the OOPS! path (a lister who is no cleric or magic-user: a thief over 9 casts on 1d100 <= 75,
  else OOPS!) can't be reached from save J (no paladin or ranger over 8, no thief over 10); oops_at_cast is set as
  Curse's. In a fight Silver's OOPS! also ends the turn and the scroll then loses the spell (UseItem's done after
  EndActions): not built. The cleric's own-scroll read test (slot 12) never holds in Silver (slot 10): its cleric
  scrolls must be read like any other; ours' scroll_read tests the same slot, so the same.
- **A combat-only item's USE outside a fight** (item_use uses_first, whole_box; viewchar.pas UseItem, magic.pas
  CastSpell, read only). Seen (save J, TOMAS's readied NECKLACE; film nk at 30 fps, frames 71-77): TOMAS / USES AN IT..
  typed (72), USES AN ITEM and NECKLACE held 73-75, then rows 17-22 cleared and THAT ITEM / IS A COMBAT-ONLY ITEM...
  green on rows 19-20, USE IT? YES NO with NO lit; NO and YES (film nky) both leave USE lit; the item box keeps its
  frame (no bar at row 16; GARRET's potion the same). Knock's item says IS ONLY USEFUL ON LOCKED DOORS. (read only).
  Before: ours asked first, in yellow on row 21, drew Pool's bar, and lit READY after YES. Curse's routines read the
  same (not seen there; Curse unchanged).
- **Silver's stale "current effect" gates magic resistance** (resistance_needs_effect; fxengine.pas CheckSpellResistance,
  AddEffectWithMessage, effhndlr.pas NullifyAttack, read only): ours keeps one byte for the session
  (SpecialAffects.last_effect), set by every effect a spell or handler adds (SpellCaster.add_affect / raise_affect, the
  spell path before the add's resistances, saved or not), cleared when the record's resistance cancels (unless 91 or
  82), when Mirror Image takes a hit, and by the Minor Globe; a damage test draws no d100 while it is 0. Seen
  (combat184/mmb.sh, the commander's fight from a fresh DOSBox, every BC TROOPER's byte poked to 100, NESSA's Magic
  Missile): after TOMAS's BLESS in camp, a d100 at 0x3602c and no damage, twice (c184bl.log D59 = 30; c184b2.log D97 =
  52); without the Bless, no d100 and the trooper 46 -> 29 (c184n2.log D55-D60). Ours headless (mm184.gd): the same.
  Before: a d100 for every damage spell. Not covered: the immunities' and globes' other cancels (they clear it too).

## 15. Combat Chat 186 (2026-12-20): P234, a caster in a Stinking Cloud

- **A figure standing in a Stinking Cloud as the round starts casts nothing that round** (game.json cloud_bars_cast;
  combat.gd start_round; Talonius' Silver Blades cbtacts.pas BeginRound: the cast byte is set from ProbeDirection's
  look at the figure's own cells, cell 29 the cloud; combatai.pas SelectSpellToCast and combat.pas ManualControl test
  it; read only). Coughing or not, saved or not: the cough's own bar (effect 30, this round only) is as Pool's. Pool
  and Curse set the byte at every round's start. Seen (DOSBox, save J's commander fight, lab combat186/arena.py: the
  arena at GDVars.arenaPtr, DS:0x86CE, cells at +7): ALWYN's cell 24,12 poked to 29 (no save, no effect on him, 66 HP
  unhurt): his next turn's menu MOVE VIEW AIM USE QUICK DONE (frame combat186/a_r2.png); the cell put back to 23: CAST
  again the round after; poked again: no CAST (a_r4.png). Ours headless (ca186.gd): ALWYN in the cloud no spells,
  NESSA beside it and Curse's run unchanged. Before: a computer caster that had coughed the round before cast from the
  cloud (P234: Lightning Bolt).
- **The scroll's OOPS! (tried, not reachable by a paladin or ranger).** Silver's UseItem (viewchar.pas, read only) casts
  from a scroll only for a member with a magic-user or cleric level (now or as the earlier class), or a thief over 9 on
  1d100 <= 75; anyone else who could list the spells gets "<NAME> / OOPS!"; in a fight EndActions then ends the turn
  and the scroll loses the spell (not built: ours' OOPS! is Curse's, outside a fight). But READY tests the record's
  class bits (+0x130) against the item's class mask first: DOSBox, Jeremy's save B (2026-12-20 07:34, put in olab's
  slot B for the run, restored): SIR KILLEMGOOD (PALADIN/FIGHTER, paladin 9) given SOOTHY Q's CLER SCROLL 3 SPELLS, sword
  and shield unreadied: READY shows WRONG CLASS for one frame (film combat186 r3.mkv, frame 69; save J's KELVAN, ranger
  8 poked to 9, the same on a mage scroll, no message caught: frames between polls). Ours the same (class_flags 72 &
  the cleric scroll's mask = 0: WRONG CLASS; lab rd186.gd). So the OOPS! is reached only by a thief 11+ (a mage scroll
  listed from 11, read on 75%), whose fight path stays unbuilt until a save has one.

## 16. Combat Chat 222 (2026-12-24): P247 Death Spell, P245 the umber hulk, P250 the pyro-hydra, P248, P249

- **Death Spell (110, P247).** Talonius' Silver Blades magic.pas SpellDeathSpell (read only): one budget of 4d20 x 2
  over the area's figures (area 9: the 3 x 3 round the aim) in the list's order; each costs by the record's highest
  level (+0xEE): 0 1, 1 2, 2-3 8, 4-5 16, 6 16 (max HP +0x70 up to 51) or 20, 7-8 20, 9 and up 162; a figure the
  budget covers and without targetFlags (+0x15E) bit 3 DROPS DEAD (KillCreature: no save, no resistance); any other is
  skipped and the budget goes on. DOSBox (combat177/olab, save J's commander fight, 110 poked into NESSA; combat177
  c222dsa.log): BEGINS CASTING, the aim at her later turn, D108-D111 3 + 4 + 3 + 8 = 36, one BC TROOPER / DROPS DEAD
  (97.30); the troopers' +0xEE is 8 (combat222 face2.py), cost 20: the 16 left covers none. Ours before: the table's
  effect, nothing (combat_spells.gd death_spell; game.json death_spell).
- **The umber hulk (MON1 46, its 70, P245).** effhndlr.pas's handler for 70 (named EffReflectSpell) runs in condition
  14, once at the computer's turn start (combatai.pas, fxengine.pas TriggerEffectsWithCondition 14: 58, 67, 70, 80,
  81, 83, 104, 107): spell 68's aim (range 0, so the figures beside it); beside it, GAZES..., the picture flies, a
  failed save vs spells STARES BLANKLY, confusion (35) for 1d10 + 2 rounds; the turn goes on. Built on ours' confusion
  (combat.gd _sb_confusing_gaze). DOSBox: the hulks (the troopers' block 67 made block 46 in olab's MON1CHA, put back
  after) walked up and struck with no gaze (combat177 c222hkb.log 15.80: they start their turns away); a longer run
  broke the original's creature list (c222hkc_cl.log 83.5: a made-up fight), so the gaze is code only.
  **Silver's confusion arms (not built):** EffConfusion is Curse's but runs away with 111 (built: game.json
  fear_effect) and goes berserk with 77 EffBerserk, whose add prints GOES BERSERK and whose handler prints it again,
  forbids spells, and on its end sets the side to 0 (Curse's 137 restores the old side). Ours runs Curse's 137.
- **The pyro-hydra (MON1 27, its 67, P250).** EffBreatheFireAdjacent, condition 14: from the second round while the
  record's attacks byte (+0x121: 24) is at least the rounds ended, at its own target beside it: BREATHES FIRE, the
  picture flies, a save vs breath, 8 fire through the damage routine (halved on the save). Ours before: 67 held, no
  breath (combat.gd _sb_fire_adjacent). Code only (no Silver save near the hydras).
- **The Fine Long Bow (P248, combat's half).** Silver's ITEMS: type 24 (Long Bow) flags 11 (0x0B), type 26 (the Fine)
  15 (0x0F): the 0x04 bit adds Strength to hit and damage, which ours' recalc already reads (party_member.gd
  FLAG_MELEE). No change; the DOSBox fight is the Player's.
- **SPELLS TO CHOOSE's row 24 (P249).** MenuVertical (menucore.pas, read only) offers NEXT while rows lie below the
  page (total - 18 > top) and PREV while the top is past the list's leading headings (top > 1): a 19-row list's second
  page starts at top 1 (the first spell, its heading above) with LEARN alone, in the original too. Ours' rule is the
  same (party_menu.gd _learn_menu). Not seen in DOSBox (no Silver save at a level-up with a long list).

## 17. Combat Chat 233 (2026-12-25): P254, the panel at a turn's start

- **Each figure's turn start clears the panel's lines** (game.json fight_menu turn_clears_panel, combat_screen.gd).
  Talonius' Silver Blades combat.pas (read only): every figure's turn, party or monster, sets panelDirty before
  CombatPrintCreatureInfo, which clears the box 23,1-38,21; condition-15 powers (the gazes) print after it. DOSBox,
  Combat 175's film (lab combat175/sb/filmp/q f032-f033): MEDUSA / IS TURNED TO STONE gone at the FIRE GIANT's turn.
  Ours had kept a saved gaze's GAZES... (held for its flight, section 4) into MISS BLESS's turn (P254). Not replayed in
  a DOSBox umber hulk fight (none in a save; Combat 222's made-up hulk fight was not evidence).

- **Delayed Blast Fireball (115, P256)** (game.json delayed_blast, effects_own 100; combat_spells.gd delayed_blast,
  blast_goes_off; combat_screen.gd the question). Talonius' Silver Blades magic.pas SpellDelayedBlastFireball,
  effhndlr.pas EffDelayedBlastFireball, money.pas InputNumberMax (read only): after TARGET a player's caster answers
  BLAST DELAY IN SEGMENTS (1-50)? (digits in white; past 50, 50; Esc 0), rounded to rounds, (segs + 5) / 10. None: the
  level + level d6 fire on the aim's figures at once, half on a save. Otherwise SETS A DELAYED BLAST FIREBALL., the blast
  kept with its cell and the caster's count of blasts already set, effect 100 on the caster for the rounds (strength level
  + count x 16; held as Silver's own: Pool's 0x64 is the troll's rising); when it runs out in the fight, DELAYED BLAST
  FIREBALL GOES OFF on row 24, then every figure within 3 of the cell takes the level + level d6 (one roll), half on a
  save vs spells. DOSBox (save J's commander fight, 115 poked into NESSA on a private display; lab combat233/dbf.sh,
  dbfturn.sh, f/db13 the question, db14 Enter: DURGIN TAKES 24 POINTS OF DAMAGE FROM FIRE; dc3-dc5 10 typed; de1-de3 the
  party's HP at the round's end: ALWYN 66 -> 7, NESSA 56 -> 5, the blast's own frames missed). Ours headless
  (combat233/proj/dbf_test.gd): 0 at once (11 + 11d6 = 50 on two umber hulks and GARRET), 10 at round 2, 25 at round 4.
  **Not built:** the blast's square picture (terrain 26) while it waits; a computer's caster goes off at once (the
  original asks whoever casts); the blast takes the casting level, the original the caster's magic-user level then.
  **Not run:** the question in ours' fight screen (no save with 115 in a memory; the engine's side run headless).
