# Curse's fights against the sealed checks

Combat Chat 135 (2026-12-08): every COMBAT in Curse's ECL1-6 (main's `all_curse.txt` disassembly, 0x9900-based addresses) against the sealed Curse checks that run it (each of the 292 sealed Curse checks played with `--coverage=`; lab combat135 `covrun.sh`, `cmap.py`). 199 COMBATs: 46 give a treasure only (CLEAR_MON, no monster); of the 153 fights, **36 are run by a check** and 117 are not. Below, the 117 by block: the address, the monsters (LOAD_MON's id, count) and the text before. Kind: *table* (monsters from memory: a random or level table), *choice* (after a question: met only on one answer), *set* (a fixed fight). Main path: set pieces first (the Lead's 16:48: one check each, Combat 131's method).

Since then: Combat Chat 136 (2026-12-08) checks the wyverns (5.51 B189, check 1003, which found the last-pass guard) and Mogion's altar (3.18 B05D and B14B in one run, check 1012), each with main 231's stronger party and the Player's tactics; and the stair guard (5.51 A390, check 1027, which found Curse's backstab rule: any armour, rear AC +4); Combat Chat 137 (2026-12-09) checks Dracandros in the courtyard (5.51 A882, check 1029, which found that a treasure-only COMBAT, A8D4, takes the fight's-end effects off again: a caster's second Stinking Cloud clock) and 6.64's stairs (DESPOILERS SHALL FIGHT DESPOILERS, the table COMBAT 9DB7 that check 972 runs too; check 1033, which found that an aimed blow whose target falls with attacks left stays in AIM); Combat Chat 138 (2026-12-09) checks 6.64's grave (the grave spiders and the rakshasa, A846, check 1052, which found that a shot spends the second attack kind first, with its own dice and no missile, and that a defeated figure's spent stack lies on the pile with what is left) and 6.66's TIRSHEYA path (the entrance guards, the table COMBAT 9EA4, then BEYRHA's dinner, A361, in one run: check 1063, held, which found that NPC_ADD joins at once, that a string written to the character window's start renames the member, and that an aimed power's forced pick never widens to figures out of sight; open from draw 3104, TIRSHEYA's lightning bolt); Combat Chat 140 (2026-12-09) checks 6.64's elf spirit and red web in one run (FLEE: the rakshasa, A029; ENTER IT: four giant spiders, A10C, then the rakshasa, A16D; check 1092, 0 differences; HACK IT: four giant spiders, A23C, check 1112) and 5.53's drow chain from main 208's city53a with [4C21] patched (the rear guard, A4CC, check 1093; the main force, A569, check 1095, which found that a Stinking Cloud's nausea reads the magic resistance of the figure Curse's shifted lookup finds: the cloud's caster, or the party's first member when the lookup misses), the black dragons both ways (save her: A639, check 1097; let her be devoured: A877, check 1100) and the dark pit's last story (AB9E, check 1104), and the owl bears (ADC4, check 1108, which found Curse's owl bear hug: a claw's d20 of 18 or more holds the target, its movement 0), all 0 differences; the Protector (AA8E) parts on C17's decoration d10s (known-differences); and the Pit level 2's mounds and slugs (3.18 9F0E, check 1123); Combat Chat 141 (2026-12-09) checks 6.69's pirates from check 959's start with [4A25] patched (PIRATES LEAP UPON YOU, A116, check 1136; the digging pirates, A1AB, check 1135), 5.51's four courtyard patrols after Dracandros from check 1029's end save (B45A 1137, B413 1138, B4A9 1139, and the efreet's, B3CE, check 1140, which found that Curse's effect 113 runs on a Fireball's whole damage before the save halves it), and Hap's caves from check 794's end save (the barracks A8DA 1141, the door patrol AA5D 1142, the patrols A08F 1143, A07B 1144, A0A9 1145, the mound A865 1146, the efreeti guard ADBC 1147, Crimdrac ACCC 1148) and from check 976's start (the patrol after Dracandros, A0F2, 1149); marked in the table. 83 left. Combat Chat 142 (2026-12-10) checks the salamander pools (5.50 9B83, check 1154: 7,2 facing N, the before-move entry; 0 differences), finds 2.2's kennels (9F9A) to be C17 again (not sealed), and plays the 165 sealed Curse checks made since Combat 135 with `--coverage=` (lab combat135 covrun.sh, cmap.py; combat142 cmap142.txt): **97 of the 153 fights are now run by a sealed check**; the 26 rows main's checks reached (made QUICK parties: 1.80 / 1.81's journeys, 2.x's guild, hideout and sewers) say so as *coverage, Combat 142*. Then Dagger Falls' manor from check 890's original end save (5,3): the walk to the medusa (3,7) meets wanderers (AC50 manticores, ACE0 fighters), the otyughs at 13,8 (ABD3) and the medusa (A3E3): check 1171, which found that a check going on past a fight whose last foe died mid-round needs the original's play-out of the round (the `playout` lab key): **101 of 153**. Combat Chat 143 (2026-12-10) checks 4.33's priests and their patrol (9F2F, A663: checks 1181, 1185), 4.34's ogres (A740, 1183) and 5.49's dark elf patrol (9C03, 1184): **105 of 153**; then 4.32's magistrate's office (B4A0, check 1191): **106 of 153**.

| Block | COMBAT | Kind | Monsters | Text before |
|---|---|---|---|---|
| 1.80 | 9E31 | table |  | , [6E7B], [6E7A]] |
| 1.80 | A357 | set: check 1226 (Combat 145: Dagger Falls' ale shop, DO YOU GO? NO) | 89, 6 | A FARMER STANDS UP AND TELLS THEM OF YOUR DEFEAT OF  / THE ETTINS. THEY QUIET DOWN AND BECOME FRIENDLY. |
| 1.80 | AB28 | set: check 1028 (coverage, Combat 142) | 80, 6 | HOWEVER, ALL IS NOT WELL.  / INDISTINCT SHAPES CIRCLE THE BUILDING. A BATTLE IS  / INEVITABLE IF YOU ARE GOING TO GET SOME SLEEP. |
| 1.80 | AC5F | set: check 1040 (coverage, Combat 142) | 81, 8 | THE MOUNTAINS RISE INTO AN IMPASSABLE WALL,  / BROKEN ONLY BY TILVER'S GAP. FLYING SHAPES SPIRAL  / DOWN FROM THE SNOWY PEAKS. |
| 1.80 | ACE4 | set: check 1042 (coverage, Combat 142) | 53, 3 | SAILING ACROSS THE SKY ARE GREAT BLACK SHAPES.  / SUDDENLY, THEY SWEEP DOWN, REVEALED AS FEARSOME BLACK  / DRAGONS. |
| 1.80 | ADA2 | set: check 1047 (coverage, Combat 142) | 60, 1 | OUT OF A COPSE OF TREES COMES A SKELETAL  / SHAPE. THE HAND OF FEAR GRIPS YOUR HEART AS YOU  / RECOGNIZE THE VOICE. 'YOU HAVE DEPRIVED ME OF MY TUTOR. |
| 1.80 | AEF9 | set: check 1031 (coverage, Combat 142) | 82, 6 |  |
| 1.80 | AFCF | set: check 1041 (coverage, Combat 142) | 83, 12; 8, 8 | LIZARDMEN RUSH FROM A SWAMPY SECTION OF THE RIVERBANK. |
| 1.80 | B1E3 | set: check 1043 (coverage, Combat 142) | 89, 6 | YOU ARE AMBUSHED BY FIRE KNIVES DISGUISED AS  / A PATROL. |
| 1.80 | B2E2 | set: seen (Combat 145, cen145a: COMBAT at the centaurs, won); no check yet: ours places the second six centaurs on another square (request to main) | 84, 12 | THEY ACCEPT YOUR REGRETS AND LEAVE. |
| 1.81 | A17A | choice: check 1045 (coverage, Combat 142) | 89, 6 | SOME RED PLUMES COME OVER AND SPILL YOUR DRINKS.  / THEY ORDER YOU TO CLEAN UP THE MESS. DO YOU? |
| 1.81 | A8B0 | set: check 1030 (coverage, Combat 142) | 89, 12 | PENALTY FOR SPYING IS DEATH. SLAY THEM.' / THE ARMY CONTINUES ON PAST YOU. |
| 1.81 | ABB0 | set: check 1049 (coverage, Combat 142) | 89, 4; 86, 10; 87, 10 | BUGBEARS AND WORGS COME TO THE RESCUE OF THE  / TROOPERS. |
| 1.81 | ABD6 | set: checks 1032, 1050 (coverage, Combat 142) | 86, 10; 87, 10 |  |
| 1.81 | ADDE | set: check 1034 (coverage, Combat 142) | 89, 12 | YOU SWEEP DOWN UPON THE ZHENTRIM FORCES AS THEY  / PREPARE TO MARCH ON DAGGER FALLS, AND A VAST MELEE  / ENSUES. |
| 1.81 | AF4F | set: checks 1035, 1046, 1048 (coverage, Combat 142) | 89, 12 | , ANOTHER CRAFT COMES ALONG SIDE AND FORCES YOU ASHORE.  / BOARD AND ATTACK. |
| 1.81 | B2A7 | set: check 1039 (coverage, Combat 142) | 89, 6 | THEY THROW OFF THEIR ROBES AND ATTACK. |
| 1.81 | B3A4 | set: check 1228 (Combat 145: the filth pile, INVESTIGATE? YES twice) | 80, 8 |  |
| 1.81 | B428 | set: check 1037 (coverage, Combat 142) | 89, 12 | ONE SNARLS, 'YOUR TATOO BETRAYS YOU AS A ZHENTRIM SPY.' |
| 1.81 | B4C5 | set: check 1044 (coverage, Combat 142) | 89, 6 | YOU ARE AMBUSHED BY FIRE KNIVES DISGUISED AS  / FIGHTERS. |
| 1.82 | 9B35 | set: **the title's demo**, not a new game (Combat 150: ECL1 block 82's init: NPC_ADD 85, 88, 90, the bonds' text, this fight, more text, PROGRAM 3; a new game goes to 2.1, check 1094). Ours runs no demo (curse-changes.md, PROGRAM 3 open): no check; the Lead (2026-12-12 04:30): leave it out, a line in known-differences | 53, 2 |  |
| 2.1 | A3C9 | set: checks 1109, 1111 (coverage, Combat 142) | 4, 10 | YOU GET INTO A BRAWL. |
| 2.2 | 9DBC | table: checks 1083, 1090 (coverage, Combat 142) |  |  |
| 2.2 | 9F9A | set: C17 (leftover arena memory, known-differences: main 235's held 1077; Combat 142's lab chk_dg again: mog_strong, 22222222, the original 32 decoration d10s, ours 37), not sealed | 1, 1; 5, 12 | YOUR ENTRY IS GREETED BY HUNGRY SNARLS.  A FIRE KNIFE  / RELEASES THE PACK. |
| 2.2 | A0CF | set: checks 1083, 1088 (coverage, Combat 142) | 1, 3; 2, 5 | A PARTY OF FIRE KNIVES SPOTS YOU. / THEY CHARGE. |
| 2.2 | A10D | set: check 1084 (coverage, Combat 142) | 1, 5; 3, 2 | ASSASSINS LEAP ON YOU. |
| 2.2 | A16C | set: check 1085 (coverage, Combat 142) | 1, 3; 5, 12 | YOU HEAR HOWLING FROM AHEAD. / THE FIRE KNIVES RELEASE THEIR DOGS. |
| 2.2 | A1DF | set: check 1086 (coverage, Combat 142) | 1, 2; 6, 12; 3, 2 | A STONE SHATTERS AGAINST THE WALL NEAR YOUR HEAD.  / MONKEYS AND FIRE KNIVES ATTACK. |
| 2.2 | A225 | set: check 1087 (coverage, Combat 142) | 1, 3; 5, 9; 6, 9 | YOU ARE ATTACKED BY A MENAGERIE. |
| 2.2 | A2DF | choice: check **1285** (Combat 149/150: the story chain's first wandering line, [4A2C] 0; DOSBox th149a, 22222222, from 1084's start with [4A2C] 0, won on QUICK with MAGIC off: the original's run sent no Alt-M, so its QUICK members cast nothing; the lab keys' `magicat=1` had made ours cast; without it all 2500 traced draws equal, 0 differences twice) | 2, 12 | YOU COME UPON SOME RUNNING THIEVES.  / WHAT DO YOU DO? / THE THIEVES LEAP INTO THE FRAY. |
| 2.3 | A785 | choice: **check 1290** (Combat 150: event 5 at 7,11, the pyramids' first visit, ATTACK; 1130's start with [4A0B] 0; DOSBox ot150a, 11111111, won) | 10, 8; 9, 12 | EMBELLISHMENTS. A GLINT OF METAL COMES FROM ONE PILE.  / WHAT DO YOU DO? |
| 2.3 | B2C4 | set: check 1134 (coverage, Combat 142) | 7, 3 | YOU DO? / THE PIECES EVENTUALLY COALESCE INTO THREE TROLLS.  |
| 2.4 | 9BB2 | choice: no check (Combat 148: lab combat148 chk_ck, the checkpoint at 4,12 from 1062's start; parts at the field's decoration, draw 16: the original reads the arena block's leftover byte 54 as floor; the Lead (a), 12-12: known difference, C17's family in known-differences; Combat 149: no seed avoids it, (9,13) is also an outer spot tested before any die) | 1, 7 | DO YOU SURRENDER? |
| 2.4 | 9C8E | set: no check (Combat 150: the Fire Knives' leader, room 15, ECL2.4 8308 (event 8, or after surrendering at a checkpoint, 82D1); held check 1051's fight: the field's decoration, C17's family in known-differences) | 1, 20; 3, 1 |  |
| 2.4 | A3CD | choice: check 1061 (coverage, Combat 142) | 1, 6 | THE ASSASSINS ARE ENGROSSED IN THEIR TASK AND  / SEEM UNAWARE OF YOU. WHAT DO YOU DO? |
| 2.4 | AEF1 | set: check 1066 (coverage, Combat 142) | 1, 6 | YOU ARE SPOTTED BY A FIRE KNIFE PATROL, WHO  / CHARGE IMMEDIATELY. |
| 3.16 | A61D | set: **check 1283** (Combat 149: event 26 at 1,2-1,3, LET THEM GO, PARLAY SLY; a made start: 1157's original end save with [4A41] 0, [4A42] 0, [4A05] 50; won, DOSBox rp149g) | 16, 10; 16, 1 | YOU ARE OBVIOUSLY LOOTERS.  MY FORCES SHALL  / DEAL WITH YOU ACCORDINGLY. / THE RED PLUMES ATTACK. |
| 3.16 | A8FD | table |  | , 20,19, 1, 19,21, [6E7A], 21]  A BAND OF ZHENTIL KEEP MARAUDERS JUMP YOU. |
| 3.17 | AA8E | table |  | , 17]  MOANDER FANATICS ATTACK! |
| 3.17 | ABDF | set | 17, 10; 28, 5; 25, 5 | YOU ARE ATTACKED BY A LARGE FORCE OF  / CULTISTS IN A LAST-DITCH EFFORT TO STOP YOU. / KAHEE-LEEEEE!!!!! |
| 3.18 | 9F0E | set: **check 1123** (Combat 140) | 25, 3; 30, 2 | SHAMBLING MOUNDS AND SLUGS ATTACK! |
| 3.18 | 9FFF | table: **check 1291** (Combat 151: the rest's interruption after Mogion's fight, [4C2D] 1; 1012's start patched, 12,4, REST, dice 22222222; DOSBox mf151b, won; found the Protection 10' aura, Rule changes; one draw parts on its die size, a cultist's "who to hit" d3 in the original, d1 in ours, same pick) |  | , 17]  MOANDER FANATICS ATTACK! |
| 3.18 | A548 | table (a one-shot set fight, 8BBD via [4C0D]: YOU ARE ATTACKED BY CULTISTS OF MOANDER; no check yet) |  | , 17,27, [6E7A], 27,28, [6E7B], 28] |
| 3.18 | B05D | set: **check 1012** (Combat 136); **1199** (Combat 144: Alias alive, a body cured) | 25, 5; 24, 1; 17, 6 |  |
| 3.18 | B14B | set: **check 1012** (Combat 136); **1199** (Combat 144: Alias alive, a body cured) | 26, 3 | THE THREE PSUEDOPODS OF MOANDER THAT HAD MADE  / IT ACROSS SUDDENLY SPROUT HUNDREDS OF MOUTHS, ALL  / SCREAMING, 'YOU HAVE KILLED ME!' / THE OOZING MO |
| 3.21 | 9E6D | table |  | , [6E7B], [6E7A],[6E7D], [6E7E], [6E7D]] |
| 3.21 | A00F | set: check 1254 (Combat 146: the ruins' second story roll, from 785's start with mog_strong) | 25, 3 | YOU HEAR A MOANED CHANT. 'MOANDER...MOANDER.' / SUDDENLY, THE PLANT LIFE WHIPS ABOUT IN A FRENZY  / AND FORMS INTO HIDEOUS SHAPES THAT REACH FOR YOU. |
| 3.21 | A16F | set: check 1255 (Combat 146: the third story roll; 785's start with [4C26] 2, [4C06] 0) | 26, 1 | HEAP. ONCE AGAIN, FLESH BEGINS TO CHANGE AND FLOW. THIS  / TIME, ONLY ONE PLANT THING IS FORMING, BUT IT IS VERY  / LARGE. |
| 3.21 | A25A | set: check 1256 (Combat 146: the Red Plumes' branch, first story roll, ATTACK; 788's start with [4C28] 0, [4C06] 0, mog_strong) | 16, 8 | ZHENTIL KEEP. |
| 3.21 | A2F6 | set: check 1256 (Combat 146: the second story roll, the Zhentrim, ATTACK) | 19, 1; 20, 4 |  |
| 3.21 | A369 | set: check 1257 (Combat 146: the third story roll; 788's start with [4C28] 2, [4C06] 0, mog_strong) | 16, 4; 17, 8 |  |
| 4.32 | A0FA | table |  | , 33,32, [6E7C], 32] |
| 4.32 | A270 | table |  | , 34,32, [6E7C], 32] |
| 4.32 | A689 | set | 32, 10 | THE REST OF THE GUARDS DRAW THEIR WEAPONS AND ATTACK. /  YOU DRAW YOUR WEAPONS AND WADE INTO THE FRAY. |
| 4.32 | B254 | set: check 1251 (Combat 146: the temple front, main 243's st_tmpl) | 32, 8; 34, 5 |  |
| 4.32 | B2EE | choice: check 1251 (Combat 146: DO YOU DO SO? NO) | 32, 13; 34, 8 | DO YOU DO SO? |
| 4.32 | B4A0 | set: **check 1191** (Combat 143; from check 1180's end, one step N into the magistrate's office, STAY; LEAVE at the second wave) | 32, 15 | HEY YOU! GET OUTA THE MAGISTRATES OFFICE! / THE GUARDS ATTACK! |
| 4.33 | 9F2F | table: **checks 1181, 1185** (Combat 143; from check 892's end, [4A0E] patched 0: event 2 at 2,11 on map 32, YOU ARE ATTACKED BY THE PRIESTS OF BANE) |  | , 34,32, [6E7A], 32,72, [6E7B], 72] |
| 4.33 | A663 | table: **check 1202** (Combat 144: PARLAY HAUGHTY, DO YOU ATTACK? NO, WAIT, REINFORCEMENTS ARRIVE); **check 1185** (Combat 143; seed 22222222: the patrol roll at 2,12, THE PRIESTS APPROACH CAUTIOUSLY, COMBAT; after 9F2F, SPOTTED BY A PATROL at 2,13; found that Curse's EXIT at a multi-pick aim with nobody picked asks ABORT SPELL? at once) |  | , 32,34, [6E7A], 34,72, 1, 72] |
| 4.34 | A538 | set | 41, 10; 39, 1; 40, 1 | THEY ATTACK! |
| 4.34 | A740 | table: **check 1183** (Combat 143; from check 979's end, event 8 at 9,5: OGRES ATTACK!, A37D) |  |  |
| 4.35 | 9CCD | table: no check (Combat 147-148: the arena after the capture parts at the decoration, 2 d10s more in the original; probably the same leftover bytes as 2.4 9BB2) |  | , [6E7C], [6E7A]]  YOU ARE BEING ATTACKED BY  |
| 4.37 | 9F2E | set: no check (Combat 146, mh146a: the party destroyed within seconds, mog_strong, from 1196's start by 1231's route) | 9, 7 | 'WELCOME, MY FRIENDS.  I AWAIT YOUR ARRIVAL.  / IN THE MEANWHILE, HAVE SOME FUN WITH MY PETS.' |
| 4.37 | A0CB | set: no check (Combat 146, mh146b: the party destroyed within seconds; 1196's start with the pets' flag set) | 32, 3; 9, 4; 72, 1 | BEFORE YOU IS A HIGH PRIEST OF BANE.  |
| 4.37 | A3E3 | set: **check 1171** (Combat 142, held until the `playout` key is pushed) | 39, 1; 37, 4; 35, 5 | A MEDUSA LOOKS UP FROM A GRISLY MEAL.  |
| 4.37 | A651 | set: **check 1173** (Combat 142; from 1171's end: 6,9 entered seven times, ATTACK) | 40, 1 |  |
| 4.37 | A726 | set: compared by hand (Combat 142, lab wf142b, from 1173's end, mog_strong, 22222222): the five "guards" are rakshasas, TOMAS turned on the party and killed GARRET last, THE MONSTERS REJOICE; all 3850 draws equal in ours, also a loss; no end save, so no check (11111111 lost too) | 67, 5 | THE GUARDS GET VERY STRANGE, WICKED  / SMILES ON THEIR SUDDENLY FURRY FACES. |
| 4.37 | A85C | set: **check 1174** (Combat 142; from 1173's end, ATTACK) | 43, 1 |  |
| 4.37 | A928 | set: no check (Combat 150: event 40 at 3,11, SEVERAL BEHOLDERS ... ATTACK, from 1174's original end save: DOSBox bh150b-d, seeds 11111111, 22222222, 33333333, the party destroyed each time) | 40, 3 |  |
| 4.37 | AAB5 | set: not tried (Combat 150: 43 monsters, ten of them high priests (72); one high priest with pets destroyed mog_strong, Combat 146) | 40, 15; 43, 10; 72, 10; 67, 8 |  |
| 4.37 | ABA2 | table: **check 1286** (Combat 150: 1171's start, dice 60329558, the ogres at 8,3; screened in ours, DOSBox og150a) |  | , 35]  OGRES! |
| 4.37 | ABD3 | table: **check 1171** (Combat 142, held until the `playout` key is pushed) |  | , 9]  OTYUGHS! |
| 4.37 | AC05 | table: **check 1289** (Combat 150: 1171's start, dice 86301838, the griffons at 12,3; DOSBox gr150b) |  | , 37]  GRIFFONS! |
| 4.37 | AC50 | table: **check 1171** (Combat 142, held until the `playout` key is pushed) |  | , 38]  MANTICORES! |
| 4.37 | ACE0 | table: **check 1171** (Combat 142, held until the `playout` key is pushed) |  | , 32]  A BAND OF FIGHTERS.! |
| 4.37 | AD43 | table: **check 1287** (Combat 150: 1171's start, dice 37578492, at 9,3; DOSBox fm150a) |  | , 32,33, [6E7A], 33]  FIGHTERS AND MAGES. |
| 4.37 | ADA7 | table: **check 1288** (Combat 150: 1171's start, dice 21849141, at 9,3, then MINOTAURS! at 10,3; `playout`: the original played out the round after the last minotaur fell; DOSBox fc150a) |  | , 32,34, [6E79], 34]  FIGHTERS AND CLERICS! |
| 5.49 | 9C03 | table: **check 1184** (Combat 143; from check 761's end, a camp rest: A DARK ELF PATROL ARRIVES, COMBAT) |  | , 49,50, [4A19], 50,51, [4A1A], 51] |
| 5.50 | 9B83 | set: **check 1154** (Combat 142) | 57, 15 | THE SALAMANDERS COME UP TO INVESTIGATE (7,2 facing N, a step forward: the before-move entry) |
| 5.50 | A07B | set: **check 1144** (Combat 141) | 49, 3; 50, 1; 51, 1 |  |
| 5.50 | A08F | set: **check 1143** (Combat 141) | 49, 3; 50, 1; 51, 1; 49, 4; 50, 1 |  |
| 5.50 | A0A9 | set: **check 1145** (Combat 141) | 49, 4; 50, 1; 49, 2; 57, 4 |  |
| 5.50 | A0F2 | set: **check 1149** (Combat 141) | 49, 3; 50, 1; 51, 1 | A PATROL SPOTS YOU AND ATTACKS. |
| 5.50 | A865 | set: **check 1146** (Combat 141) | 56, 5; 49, 2 | SOME DARK ELVES ARE HERE, ATOP A MOUND OF FRESHLY  / TURNED EARTH. 'YOU HAVE VIOLATED OUR PRECINCT. YOUR  / LIFE IS FORFEIT.' STRANGE SHAPES RISE UP B |
| 5.50 | A8DA | set: **check 1141** (Combat 141) | 49, 12 | YOU HAVE DISTURBED A BARRACKS FULL OF DARK ELVES  / WHO RISE UP IN ANGER. |
| 5.50 | A9F2 | choice: no check (Combat 149: event 8 at 8,4; [4E61] 0, so no question, the fight at once; DOSBox cl149a (11111111) and cl149b (22222222, a patrol first): the dark elf clerics destroyed mog_strong both times, from Combat 141's st_hc) | 51, 12 | SHOULD HAVE NO QUARREL.' DO YOU RETREAT? |
| 5.50 | AA5D | set: **check 1142** (Combat 141) | 57, 3; 49, 3; 51, 1 | THE DOOR IS GUARDED BY A SALAMANDER LED PATROL. |
| 5.50 | ABAB | choice: **check 1282** (Combat 149: event 11 at 12,11; [4E61] 0, the fight at once; DOSBox mg149a, 11111111, from Combat 141's st_hc, won with three down; found the bolt's void rule: a picture-0 cell turns a bolt, Rule changes) | 50, 12 | LEST WE BE FORCED TO RAISE OUR HANDS AGAINST YOU.' DO  / YOU RETREAT? |
| 5.50 | ACCC | set: **check 1148** (Combat 141) | 60, 1 | 'FOOLISSSHNESSS WASSS ALWAYSSS IN A MORTAL'SSS  / HEART. PERHAPSSS YOU WILL RECONSSSIDER LATER.' |
| 5.50 | ADBC | set: **check 1147** (Combat 141) | 52, 4; 49, 2 | THIS WAY IS GUARDED BY EFREETI AND DARK ELVES. |
| 5.51 | 9DFC | set: no check (ATTACK DRAGONS or FLEE at Dracandros' roof menu, 9D52: fourteen black dragons, a loss for mog_strong, so no end save to compare; 9DFD loads them again while [6DC7] > 128) | 53, 14 | 'YOU ARE RIGHT DRACANDROS. THEY CONDEMN THEMSELVES.' |
| 5.51 | A390 | set: **check 1027** (Combat 136) | 48, 1 | GUARDING THE STAIRS IS A BURLY DARK  / ELF IN PLATE AND SHIELD. HE RAISES HIS SHIELD AT YOUR  / APPROACH, REVEALING A SYMBOL OF PAIN. AS EVERYONE WRIT |
| 5.51 | A882 | set: **check 1029** (Combat 137) | 58, 1; 52, 6; 49, 4 | DRACANDROS IS DRAGGING A HEAVY BAG ACROSS  / THE COURTYARD. DROPPING THE BAG, HE SAYS, 'YOU HAVE DOGGED MY  / STEPS FOR TOO LONG. NOW YOU SHALL BE DES |
| 5.51 | B189 | set: **check 1003** (Combat 136) | 54, 6 | YOU ARE ASSAULTED BY A REPTILIAN STENCH. YOU SEE  / MASSIVE CHAINS ATTACHED TO THE WALLS WITH HUGE, BUT  / EMPTY COLLARS. ACROSS THE ROOM YOU HEAR A D |
| 5.51 | B3CE | set: **check 1140** (Combat 141) | 52, 1; 49, 4; 50, 1 | AN EFREET LEADS A BAND OF DARK ELVES AGAINST YOU. |
| 5.51 | B413 | set: **check 1138** (Combat 141) | 50, 1; 57, 3 | A SULFEROUS SMELL ASSAULTS YOU AS YOU MEET SALAMANDERS. |
| 5.51 | B45A | set: **check 1137** (Combat 141) | 51, 1; 49, 2 | A PARTY OF DARK ELVES APPROACHES. |
| 5.51 | B4A9 | set: **check 1139** (Combat 141) | 49, 3; 50, 1 | AN ARMORED CONTINGENT OF DARK ELVES CHARGES. |
| 5.53 | A277 | table |  | , [6E7B], [6E7A],[6E7D], [6E7E], [6E7D]] |
| 5.53 | A4CC | set: **check 1093** (Combat 140) | 49, 4; 50, 1; 51, 1 | THEY ATTACK. |
| 5.53 | A569 | set: **check 1095** (Combat 140) | 49, 6; 50, 1; 51, 1 | WHO ARE DRAGGING ALONG A YOUNG WOMAN. THEY ATTACK  / IMMEDIATELY. |
| 5.53 | A639 | choice: **check 1097** (Combat 140) | 53, 2 | A LOVELY MAIDEN IS BEING MENACED BY FIERCE BLACK  / DRAGONS. DO YOU WANT TO SAVE HER? |
| 5.53 | A877 | set: **check 1100** (Combat 140) | 53, 3 | THE WOMAN IS DEVOURED, THEN, THE DRAGONS TURN TO  / YOU. YOU FEEL THAT THE GODS WILL NOT FAVOR YOU IN THIS  / BATTLE. |
| 5.53 | AA8E | set: run (Combat 140, lab chk_dp3), not sealed: C17's decoration d10s (known-differences) | 60, 1 | A HIDEOUS SKELETAL FORM APPEARS BETWEEN YOU. FROM  / BEHIND YOU HEAR A SCREAM, 'THE PROTECTOR ARRIVES. SLAY THEM,  / SLAY, SLAY, SLAY!' THE MONSTERS S |
| 5.53 | AB9E | set: **check 1104** (Combat 140) | 57, 4; 52, 5 | THE CREATURES SEEM HOSTILE. |
| 5.53 | ADC4 | set: **check 1108** (Combat 140) | 55, 6; 50, 1 | YOUR APPROACH, THEY SHUFFLE TO A HALT AND STARE AT YOU.  / THE DROW INTONES, 'GATHER THE SACRIFICES, MY CHILDREN.' / THE OWL BEARS CHARGE. |
| 6.64 | A029 | set: **check 1092** (Combat 140) | 67, 1 | 'SO, YOU ARE SHEEP! THEN YOU SHALL FEED ME.'  / THE SPIRIT FADES. |
| 6.64 | A10C | set: **check 1092** (Combat 140) | 66, 4 | ? /  YOU FIND YOURSELF STUCK FAST. |
| 6.64 | A16D | set: **check 1092** (Combat 140) | 67, 1 | THE SPIRIT APPEARS LAUGHING. IT FADES, REVEALING  / A RAKSHASA. |
| 6.64 | A23C | set: **check 1112** (Combat 140) | 66, 4 | AS YOU STRIKE,  / IN THE DISTANCE YOU HEAR CURSING, THEN RUNNING FEET. /  SOME SPIDERS INVESTIGATE THE NOISE. |
| 6.64 | A846 | set: **check 1052** (Combat 138) | 65, 6; 73, 1 |  |
| 6.66 | 9EA4 | table: **check 1063** (Combat 138; 0 differences in Combat 139) |  | , 69,67, [4A02], 67] |
| 6.66 | A361 | set: **check 1063** (Combat 138; 0 differences in Combat 139) | 67, 1; 68, 6; 69, 6 |  |
| 6.67 | ACDB | set | 69, 28; 71, 1; 72, 8 | BUT IT IS FAR FROM ENOUGH TO DEFEAT ME. FOR MY GREATER  / GLORY, LET YOUR LIVES BE FORFEIT!' |
| 6.69 | 9E6A | table |  | , [6E7B], [6E7A],[6E7D], [6E7E], [6E7D]] |
| 6.69 | A116 | set: **check 1136** (Combat 141) | 89, 8 | PIRATES LEAP UPON YOU. |
| 6.69 | A1AB | set: **check 1135** (Combat 141) | 89, 8 | SOME PIRATES ARE BUSILY DIGGING HERE. SUDDENLY,  / ONE SHOUTS, 'HOLD IT MATES. WE BEEN SPOTTED. KEEL HAUL  / EM.' THE PIRATES RUSH FORWARD. |
