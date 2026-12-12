# Lookups: answers for the guide chats

The guide chats run in the cloud and can't read the PC's `.lab/books` or Talonius' rebuilds (`~/gbr/refs/talonius/`,
read only, copy nothing). They ask on the board as **"guide → Lead (lookup)"** with numbered questions; the Lead answers
here, newest first, naming the source file for each answer. Answers from the rebuilds are *code* (the rebuild, not yet
DOSBox) unless marked *seen*. Book text is paraphrased, never quoted at length.

## 2026-12-12 16:56: The imported VALA and Pools' own Vala; Durgin in Pools (the Curse guide, board; Jeremy)

Source: the Pools rebuild, *code*; VALA's byte read by the Lead from the Player's Silver Blades save.
1. **Silver Blades' VALA can't be imported.** Her NPC byte (record offset 0xFF) is 0xB2 in the save; Pools' import lists
   hide any file with it above 0x7F, and loading a whole Silver Blades game frees such members (saveload
   LoadCharlist, LoadGame). So **no collision:** Pools' own Vala joins in block 37 and is the one removed at the cave's
   end (FIND_NPC takes the first member named VALA *with* the NPC flag).
2. **Party limits:** at most **six player characters**; NPCs only while the party is under eight (chargen's add loop;
   AddCreatureToParty). No two-NPC limit. NPCs fight under computer control. Quirk: NPC_ADD with a full party of eight
   adds nobody but flags the current member as an NPC: never have eight when Vala joins.
3. **Durgin:** a dwarf fighter is capped at **9** in Pools (8 with Strength 17, 7 below; gdconsts raceCaps, charhlp
   CanLevelUp), so he never gains another fighter level; his thief side is uncapped. A two-class character gets **half
   of every award** (postcbt AwardExperience; the award command too), capped class or not. A new single-class character
   starts with **1,500,001 XP** (chargen), about fighter 14 by the tables.

## 2026-12-12 15:24: Damage stops a monster's cast in all four games (the Curse guide, board 15:30)

Read by the Lead in each rebuild (Pool at its v1.3 tag), *code*. **Yes in all four, for monsters and party alike:**
1. **Damage before its turn: no cast that round.** A weapon hit (cbtacts: Pool ~195, Curse ~394, Silver Blades ~324,
   Pools ~326) and spell or other damage (fxengine: Pool ~634, Curse ~1026, Silver Blades ~1117, Pools ~1078) set the
   victim's cast-allowed flag to 0; the AI's spell choice skips a creature with it at 0 (combatai: Pool ~220, Curse
   ~261, Silver Blades ~234, Pools ~221, where Pools also checks the finale's antiMagic).
2. **Damage after BEGINS CASTING loses the spell** ("lost a spell", in the same places), and it is removed from the
   caster's memory. No side test anywhere. Usually too late in practice when the spell's delay is short (Silver
   Blades film x5); hitting before the caster's turn is the sure way.
So the Dreadlord lesson (spread the damage on a crowd of casters) holds in every game: drop "pending" on all four cards.

## 2026-12-12 11:35: Silence's best carrier in Silver Blades and Pools (the Curse guide, board; Jeremy's point)

Source: the Silver Blades and Pools rebuilds, *code*; the save table checked by the Lead (Silver Blades gdconsts saveTbl).
1. **Save vs spell** (save type 4) in both games, **no modifier**; natural 1 fails, 20 saves; otherwise d20 + the
   target's save bonus must reach its save number (fxengine RollSavingThrow). A made save cancels it ("is
   unaffected"). Pools: a dancing creature (Otto's) always rolls 1, so **Otto's Dance then Silence never fails the save**.
2. **Monsters' saves are stored in their record**, not recomputed, and match the class tables. Silver Blades' last
   fight, vs spell (lower saves better): **Dreadlord 6** (fails 25%), **storm giant 7** (30%), **Banite priest 11
   (50%)**. A fighter 13 would be 8.
3. **Magic resistance** can stop it on the target even after a failed save (CheckSpellResistance when the effect is
   added); the **neighbours get neither a save nor a resistance roll** (TriggerEffect, EffSilence).
4. **Our engine differs from both games:** it treats Silence's save as Curse's (rolled, can't cancel) and silences only
   the carrier (no aura; the file header lists "Silence's own area and save" as not done). With Combat's request.
5. **Placement in the Dreadlord fight:** not in the script (no positioning; the text says giants and humans wait along
   each wall).

**So:** Jeremy's rule holds: pick the target likeliest to fail **among those standing beside their casters**. In the
Dreadlord's fight the priests themselves are the weakest savers (50%), so aim at **a priest touching other priests**; a
giant beside them is a worse target (30%). In general a low-level guard or minion beside the casters beats the caster.

## 2026-12-12 12:15: CORRECTION, Silence's save differs by game (the Lead)

The spell tables (the rebuilds' gdconsts): **Silver Blades and Pools: a made save CANCELS Silence** (Silver Blades'
saveEffect 1; Pools' saveResult 1). **Curse: the save can't stop it** (saveResult 3; lookups 10:20, item 1). The aura on
the neighbours (no save for them) is the same in all three. So **in Silver Blades and Pools don't cast it on our own
fighter** (he shrugs it off: why DURGIN never carried it in Player 159's g31/g32); aim it at a foe caster standing
beside other casters: if he fails, everyone within 1 square of him is silenced. In Curse, our own fighter is the sure
carrier, as written. Corrects the Silence lines of 10:20 and the Pools answers (item 2).

## 2026-12-12 11:20: Pool of Radiance's Prayer after its caster falls (the Curse guide, by message)

Source: Talonius' Pool rebuild at its v1.3 tag (before the expansions), *code*, read by the Lead. **Pool is the same as
Curse:** Prayer (effect 49) is one of the four auras (fxengine TriggerEffect: Silence 15', Protection from Evil/Good
10', Prayer; 6 squares for Prayer); the aura test never checks the carrier's status, and Prayer isn't in the effects
removed at 0 HP (gdconsts hpZeroEffects). A fallen figure keeps its cell but its icon size goes to 0 (fxengine
PutOutOfPlayWithStatus). So the code shows it outlasting the caster's fall; whether the reach still works from a size-0
figure is for DOSBox. Our `prayer()` notes cite GAME.OVR 0x2B04A for the aura but nothing for skipping a downed caster:
that skip looks like ours alone. Sent to Combat with the Curse request.

## 2026-12-12 10:50: Curse's spells, the lines cited only from our engine (the Curse guide's 4 questions, board 10:30)

Source: Talonius' Curse rebuild, *code*; the key line of each checked by the Lead. Our engine matches on all four.

1. **Bless** skips, in combat, every member with an enemy within 1 square; caster's side only (magic.pas CastOneSide:
   the spell-1 test with CountTargets at range 1; SpellBless). Its area is a radius-2 burst (spellProperties[1]).
   Outside combat there's no adjacency test.
2. **A Minor Globe blocks every spell of level 1-3 that reaches its carrier, from either side**: our own Bless, Haste
   and other buffs too ("is unaffected"; effhndlr EffMinorGlobe, no side test). Cure Light Wounds gets through (it
   restores HP directly, no effect added); the other cures not traced. So: buffs first, globe last.
3. **Fire Shield:** two forms, chosen at the cast. **Hot:** +2 on saves against cold, fire damage doubled on a failed
   save. **Cold:** +2 on saves against fire, cold damage doubled on a failed save. Neither halves the other element.
   Both: an attacker within 1 square takes **double the blow's damage back** as magic damage, no save (EffZapAttacker).
4. **Cones:** both pass through our own figures (only the caster is excluded). **Cone of Cold:** 2 rays, reach
   (level + 1) ÷ 2, at least 1; level + level d4 cold and magic damage, one roll for all, save for half. **Fear:**
   3 rays, 6 long; each target saves (+0) or turns and runs.

## 2026-12-12 10:20: Curse's spells (the Curse guide's 4 questions, board 10:05)

Source: Talonius' Curse rebuild (`curse-of-the-azure-bonds/src`), *code*; compared with our `combat_spells.gd`.

1. **Silence 15'** is the same as Silver Blades and Pools: the cast lands on one creature (or a radius-0 cell), and its
   save can't stop it (saveResult 3; AddEffectWithMessage). It then works as a **range-1 aura**: any creature of either
   side within 1 square, in line of sight, of the carrier is silenced at its turn start, with **no save** (fxengine
   TriggerEffect; EffSilence clears casting and item use). It ends when the carrier goes down (Silence is a death
   effect). Outside combat it is only checked at a combat turn start, so in practice it doesn't silence the party in
   camp. **Ours differs:** no Silence aura (only the carrier is silenced). Sent to Combat.
2. **Prayer** sits on the caster (area 0), 1 round a level, no save; a **6-square aura**, +1 to his side's attacks and
   saves, -1 to the other side's (EffPrayer; TriggerEffect). **The code shows it outlasting the caster's fall:**
   TriggerEffect doesn't check the carrier's status and Prayer (effect 49) isn't a death effect. Unsettled (the Lead's own
   reading): CreatureDowned keeps a fallen figure's cell but sets its icon size to 0; whether the 6-square reach still
   works from a size-0 figure is for Combat's DOSBox check.
   **Ours differs:** `prayer()` skips a downed carrier. Sent to Combat.
3. **Cloudkill:** a 3x3 cloud at the aimed cell, range 2, 1 round a caster level (SpellCloudkill). Level 0-4: poisoned
   and killed, no save; level 5: saves at -4; level 6: saves at +0; level 7 and up, and creatures already disabled:
   untouched (ConsiderTerrainEffects). Ours matches. **Flame Strike:** 6d8 fire, save for half, one target, range 6
   (SpellFlameStrike).
4. **Hold Person:** yes, a type and size test, in ApplyEffectToTargets (not SpellHold): type over 1 or size over 1 counts
   as saved, Hold Monster exempt; save modifiers -2 (Hold Person) or -3 for one target, -1 for two, 0 for three or four.
   **Ours matches exactly.**

## 2026-12-12: Pools of Darkness spell primer (the Curse guide's 7 questions)

1. **Prayer** sits on the **caster** (Silver Blades' spell table: area 0) and works as an **aura**: every figure within 6
   squares of him in combat gets it, ours +1 to attack and saves, theirs -1 (Pools effhndlr EffPrayer; fxengine
   TriggerEffect, both games). Pool's rule holds in Silver Blades and Pools too. Whether it ends when he falls: open.
2. **Silence 15'** is also an **aura** (fxengine TriggerEffect, both games: Silence, Protection from Evil/Good 10',
   Prayer). The spell lands on its target with a save; in combat any creature of **either side within 1 square** of the
   carrier can't cast or use items that round and loses a spell it is casting ("IS SILENCED"); **the neighbours get no
   save.** Outside combat any carrier silences the whole party. Tactic: cast it on our own front fighter beside their
   casters, with none of ours beside him; never in camp. (Player 159 confirming in DOSBox.)
3. **Hold Person:** no creature-type test in SpellHold (both games); target selection not fully traced: Combat to
   confirm.
4. **Death Spell** has no side filter (Pools SpellDeathSpell): it can kill our own inside the area at 8 HD or less;
   above 8 HD costs 162, more than the 160 maximum budget. Magic resistance and immunity bit 3 stop it in Pools.
5. **A duration of 0 is a permanent effect** in both engines (fxengine AddEffect). Mind Blank and the druid's Protection
   from Fire likely last until dispelled or used up. Protection from Fire: a ranger gets the druid's form, others Resist
   Fire's. Mind Blank cancels charm, confusion, hold, feeblemind and fear.
6. **Fire Touch, Iron Skin** (118, 119): a magic-user **created** in Pools with 5th-level slots knows them (chargen).
   Fire Touch: 2d6 magic fire to the carrier's target in combat, save half. Iron Skin: AC and rear AC 4 better. Whether
   an imported mage can learn them: open.
7. **The finale's area values** (ECL address = field offset + 1 in the area bank; types.pas TGbvmBank0):
   - **[0002] antiMagic**: blocks our CAST (combat.pas), the foes' casting (combatai.pas), **USE of any item** (scrolls,
     wands, potions; viewchar.pas UseItemMenu), and camp casting and FIX outside combat.
   - **[0001] monsterHitMod**: +8 or +6 to the foes' to-hit.
   - **[002F] partyHitMod**: 245/249 = **-11 or -7** to ours. Both reset after combat (postcbt).
   - **Buffs cast before survive** (nothing reads antiMagic to remove effects); worn magic items keep working.
   - Open: whether block 75 dispels anything by another opcode; which answer (YES/NO) gives which pair of numbers;
     DOSBox.
