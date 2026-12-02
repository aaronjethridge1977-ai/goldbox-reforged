# Lost hard fights, for Jeremy's review

Every lost hard fight of the Player's runs in the original, newest first (the Lead's 09:32, Jeremy 08:57: "to figure
out what we need to teach the player or how we need to change the tools"). One entry per fight (a run's losses at one
fight together): the date and the fight; the film (a replay of the run's keys in DOSBox, under `.lab/stuck/<fight>/`
on D:, not committed); the plan; `grade.py`'s lines at the door; the logs; one line on the round it turned. The
write-ups behind each are in `stuck-fights.md`; the Player lane keeps this file.

## 2026-12-02, the kobold king's throne room (8:13 4,3), party B: 1 loss, then won (Player 86)

- **p86a2** (`p85_01_throne.plan` from `p2start/p84n1_k84door2`, key turns every round): **lost in the ballista
  wave**. Turned in the horde's round 3: FAELAR's Stinking Cloud, ordered at 25,11 (out of the game's range: a diagonal
  costs 1.5), got no TARGET and the tool's fallback aimed at figure 15 (29,12), whose 2x2 took TOMAS (29,13): helpless,
  then 0 HP; a member inside a cloud can't be given a cure (no TARGET on his cell), and a cured unconscious member
  stays out until the next wave: the volley then left TOMAS and FAELAR dying; stopped (P6). Fixed in the tool: the
  core measures range as the game does; an area spell's fallback never takes one of ours. Logs `logs/p86a2.*`.
- **p86a1** (the same): the horde won in round 8, the ballista wave won (two boars fighting on killed by blows: no
  crash), the envoys' wave all but won (both envoys held, a troll killed, the last troll at 4 HP) when the tool looped
  on ALWYN's shield (20 READYs, 1429.5 s): a tool stop, not a loss (fixed).
- **p86a3 won all three waves** (horde in 3 rounds: NESSA's Fireball on 24,10 dropped 31 including a troll by fire,
  which got no return timer; between waves GARRET's potion and five cures, the ballista wave met at 252 of 274: FAELAR's
  Fireball on the boars, NESSA's cloud; the envoys' wave: TOMAS's then ALWYN's Hold Person on the envoys, boar d killed
  while fighting on; NESSA down to the envoys' spells, unconscious): `p2start/p86a3_k84throne`.

## 2026-12-01, the kobold king's throne room again (8:13 4,3), party B: 1 loss and 3 crashes of the original (Player 85)

- **p85c1, p85d1** (`p85_01_throne.plan` from `p2start/p84n1_k84door2`, the precheck, key turns every round from the
  field and the doctrine's lines): **the horde won both times with nobody down** (rounds 6 and 5: two clouds and Prayer
  in round 1, a Fireball in round 2, casters onto the fallen trolls' corners); in the ballista wave **the original
  crashed** ("Runtime error 204 at 00B0:013A", frames `logs/p85c1_stop.png` 684.5 s, `p85d1_stop.png` 632.9 s) while the
  party was winning (d1: four boars dead, TOMAS dying from the volley and cured): not losses.
- **p85e1** (`p85_01b_rules.plan`, no key turns: the doctrine as the rules): the horde and the ballista wave won; **lost
  in the envoys' wave** (2 trolls, 2 boars, 2 envoys, kobolds): it began at 106 HP because the CONTINUE rounds cured only
  members below half; four down by its round 4; then the same crash (`logs/p85e1_stop.png`, 675.4 s).
- **The round it turned:** the waves after the horde, both times on HP: the volley lands on a party placed back in its
  start formation; the core's cure bar (below half) is too low before a known wave.
- Turn reports: `~/gbr/player_lab/logs/p85{c,d,e}1.log.turns.txt` (round by round, the scorecard at the end).

## 2026-12-01, the kobold king's throne room (8:13 4,3, event 9: the horde, the ballista wave, the envoys), party B: 10 losses (5, the Lead's (a), 5 more), stopped by Jeremy's decision (Player 84)

- **The way there:** the LARGE cave lands east of the rubble slope (8:13 10,15; ECL8 block 27 0x9DAF), so the wyvern is
  the first fight there (the slope wakes it either way, ECL8 block 13 0xA998, 0xA952): won on trip 1 by key turns
  (p84b1; p84a1 lost FAELAR to its sting), the nest taken (0x4A8E = 2). After it no rest inside until the throne room's
  first fight (0xB435): every try walked in from town or from a rest outside (8:27 6,16, the Lead 18:40).
- **p84e1, p84e2** (`p84_02_throne.plan` from p84d1's k84door, the rules, no key turns): wiped in the horde (4 trolls,
  35 kobolds, 11 leaders). The walk in had spent every attack spell (the tool's QUICK after nine idle turns cast NESSA's
  Haste and Fireball; the rules' spells on the walk's kobold bands).
- **p84i1** (from the rest outside, key turns, Jeremy's way): the horde won with nobody down; the ballista wave's volley
  (DAMAGE 7,2,6: 2-21 each) then five boars at the line: DURGIN at 0, no Cure Light Wounds left (the walk's cures after
  each band, the CONTINUE rounds' cures). Stopped.
- **p84l1** (the cures kept: `nocast`, `spare CURE LIGHT WOUNDS`, tactics.py fixed): troll c hit NESSA before her turn
  (0 HP, no CAST); the trolls fell, but twenty rounds of mopping up sleeping kobolds let a fallen troll rise at full
  HP (26 -> 36) and drop four members: **fallen trolls get up again while the fight lasts** (*seen*: p84l1.log 920.6 s, figure 10 TROLL fallen then standing at 26 HP; second look p84m1 field f02_r04, figure 8 TROLL fallen then 36/36).
- **p84m1** (from the door save, the Lead 19:28): the horde won (all four trolls down together ends it); the ballista
  wave from GARRET 19, FAELAR 10, PRINCESS FATIMA 9 and no cures left (the CONTINUE rounds between the risen trolls
  spent them): stopped in its round 5 (GARRET 9, NESSA 4, 50 kobolds standing).
- **The round it turned, every try:** the ballista wave starts from whatever the horde left, with no camp; ten Cure
  Light Wounds don't cover the horde, the volley and the boars. Unused all along: ALWYN's 3 Potions of Healing and
  Potion of Extra Healing, DURGIN's 2 Potions of Extra Healing, NESSA's Potion of Speed, the clerical scrolls (7 with
  ALWYN, 5 with DURGIN, 5 with NESSA; unread). Gear the door's grade flagged: ALWYN's Hammer +3 not readied, PRINCESS
  FATIMA unarmed, NESSA movement 3.
- **The Lead's (a), five more from the door save** (`p2start/p84n1_k84door2`: ALWYN's Hammer +3 readied, NESSA's
  spares dropped; the spell gate on; every member ordered every round): **p84p1** FAELAR sent at a troll, dying (my
  order); **p84q1** GARRET at 5 under trolls a and b (the clerics two squares off; the Wand of Magic Missiles' USE
  failed: the tool's item page); **p84r1** the horde won with the trolls held, then the ballista volley (FAELAR hit three
  times, 21) on a party the CONTINUE rounds hadn't cured (GARRET 13: no key turn there, fixed); **p84s1** DURGIN dying
  among the kobolds on his way to troll b, and my MOVE orders onto fallen trolls routed round them (a fallen troll in
  a Stinking Cloud can't be stepped on: the tool's walk counts clouds as taken); **p84t1** TOMAS's `rules` turn cast
  Hold Person on a kobold instead of the hold-down walk, DURGIN at 3 between trolls b and d. **Jeremy (the Lead
  20:23): "We are going to have to teach the player to play"**: no more tries; Player 85 writes the doctrine and
  rebuilds the tactics core.
- **The cures, by run** (log counts of "begins CURE LIGHT WOUNDS" before / inside the throne room): p84i1 10 / 0 (all
  on the walk in); p84l1 0 / 2; p84m1 0 / 10; p84r1 0 / 8 (inside fight 1, the rules' turns and mine, not on GARRET
  when he needed them).
- Logs `~/gbr/player_lab/logs/p84{e,i,l,m,p,q,r,s,t}1.*`, key-turn fields `logs/p84*1.field/`; door saves
  `p2start/p84l1_k84door`, `p2start/p84n1_k84door2` (spells and cures whole); reload list `p84/reload.txt`.

## 2026-12-01, the Zhentil outpost's dwarf and commandant (6:28, M12a), party B: 5 losses in a row, stopped for the Lead (Player 83)

- **Jeremy's way** (`p83_01_outpost.plan`: RELAX, the dinner, the night's two fights, then walk 5,0 <-> 6,0 for the
  patrols, 0x4A17 1-6, ECL6 block 28 0x99CE): **p83g1** (from `p83f3_z83rested`): the five patrols spent every Hold
  Person and the cures; the dwarf's group (1 + 10 + 12 + 25, 0xA215) boxed the party in the corridor at 25-28,11-13
  with FAELAR at 9: stopped by hand in round 3 (lost). **p83h1** (from `p83g1_z83night`, `spare FIREBALL,HOLD
  PERSON,SLEEP` on the patrols): the dwarf's group won by key turns (NESSA's Fireball on 32,16, ALWYN's Hold Person on
  the dwarf; 15 down in round 1), then the commandant's (Al-Hyam, the commandant, 24 + 20, 0xA28A) at once: ALWYN,
  FAELAR, NESSA at 0 in round 1 (log 1658-1700).
- **The guards' way** (`p83_01b_outpost.plan`, the script's other door to the same fights: WALK AROUND, ATTACK the four
  guards at 4,0 (0x9F2B), SURRENDER OR DIE: ATTACK, two waves of 16 + 4, then 4,1 (0xA1BD); no patrols): the guards'
  three fights cost little (party near full at `z83guards`). **p83i1**: FAELAR (AC 3 on his bow) swarmed on the west
  edge (25,11) of the same corridor, 0 in round 7 of the dwarf's fight. **p83j1**: the same, round 7. **p83m1**
  (`p83_01c`: FAELAR on Short Sword +2 and Shield +1, Prayer from the camp): the dwarf's group won (round 1: both
  Fireballs, 30 down; ALWYN's and TOMAS's Hold Person on the dwarf and the west aides), FAELAR 7/30 at its end; the
  commandant's group in round 1: FAELAR and NESSA 0, GARRET 18, DURGIN 8 (log 339-380).
- **Not losses:** p83k1, p83l1 (NESSA's Haste for the camp at 4,0 spent in the waves by QUICK: the tool hands a member
  idle nine turns to the computer, which cast it); p83a1-f2 the way in (bands at the wilderness rest on 6:25 3,31: e1
  GARRET killed by a spotted band fought by default, f1 thri-kreen; then WAIT for a spotted or surprised band).
- **Where it turns:** the two groups come back to back with no camp (0xA232-0xA2A6), each placed in contact on round 1
  around a party standing in a corridor; casters hit before their turn lose CAST in the original (TOMAS i1 r2-r3, j1
  r2, ALWYN m1 r7: "the order cast isn't on his menu": the round's orders fall to the rules), so the commandant's round
  1 gets the clerics' Hold Person late or not at all, and the 46 reach FAELAR and NESSA first. The party (F7, F6/T6,
  C6, C6, F6/MU5, MU6) has three Fireballs between both groups; Jeremy's own run used Sleep x2 and Hold Person on the
  dwarf and Hold Person + two Fireballs on the commandant (poolrad.md 629).
- **Grade at the door:** not run (no `grade.py` line this run). **Logs:** `.lab\stuck\zhentil_outpost\p83\` (g1, h1,
  i1, j1, m1 logs and field reads; reload.txt). No film.
- **Saves:** `p2start/p83g1_z83prep` (6:25 3,31, rested, the clerics' cures in memory, before the riders),
  `p2start/p83k1_z83haste` (the same with NESSA's Haste and FAELAR's sword and shield), `p2start/p83l1_z83guards`
  (inside, after the guards' fights: FAELAR and NESSA one Fireball each, ALWYN Hold Person x4, TOMAS x2).

## 2026-12-01, Sorcerer's Island (7:26's west bank and 7:23's pumping room), party B: 3 losses, the pyramid won on the 4th trip (Player 82)

- **p82w1** (`p82_05_pyramid.plan` from `p2start/p82v1_c82inn`): stirges surprised the party at 7:26 5,18 and downed
  NESSA (0, cured to 6/29 in the fight); the trip went on into the pyramid because the walk's down rule looked only
  after the fight (fixed: tactics notes who fell to 0, plans.py counts them). **p82x1**: 11 lizard men at 7:26 4,14
  (spotted, WAIT, they came) while `spare` kept every Magic Missile, cloud and Fireball: NESSA 0, ALWYN 8 (now `spare
  FIREBALL` only on a walk with bands). **p82E1**: the pumping room's slaves (7:23 5,4) offered COMBAT WAIT FLEE
  ADVANCE (no PARLAY at a distance); the plan's PARLAY didn't apply, the tool's default COMBAT enraged them, and their
  barrels killed GARRET (log 62.5-63.6, key #113): ADVANCE, then PARLAY NICE freed them (p82G1); the tool now stops
  on an area encounter menu the plan doesn't answer (the Lead's 12:28).
- **p82G1 won**: Yarash by key turns in round 2 (FAELAR's Fireball on his square from 15 squares, NESSA's and FAELAR's
  missiles: 27 -> 5 -> dead), the mutants after. No film (the lab's logs `logs/p82w1.*`, `p82x1.*`, `p82E1.*`, `p82G1.*`).

## 2026-12-01, the nomads' kobold waves (7:17, the friendly way: STAY AND FIGHT, campday), party B: 2 losses (Player 82)

- **p82e1** (`p82_03_nomads.plan` from `p2start/p82d1_n82camp~w32f7`, the hut; `advance GARRET,DURGIN`): wave 1 (44
  kobolds) won, but DURGIN (38 HP) walked into the swarm and fell to 0; three Cure Light Wounds brought him to ~12, not
  over half (the down rule): stopped by hand as wave 2 began (log 557-597). **p82h1** (the same, `focus KOBOLD`): wave
  1 won, wave 2 downed DURGIN again (0/38, log 1123): stopped. Not losses: p82f1 (stopped by hand on a misread: the
  game asked ATTACK ALLY and the tool said NO), p82g1 (waves 1-2 won, then the tool's stall guard, 1,500 keys in one
  `campday` goal). No film (the lab's logs `logs/p82e1.*`, `p82h1.*`).
- **Where it turned:** the kobolds hang back at range (x 12-20 against the party's 27-31); the two advancing fighters
  stand alone among them and the 38-HP one falls. The casters open with Sleep (the horde order), not Fireball: the
  bunches start 11-15 squares off, out of reach, and the tool doesn't walk the magic-users up into range (Jeremy's
  07:15 rule: a tool gap, my lane).
- **Next:** `advance GARRET` alone (p82i1); the magic-users' walk into Fireball range is the tool's next item.

## 2026-12-01, Valhingen Graveyard's vampire: the lair (14,0) 1 lost, won on the 2nd; the coffin (12,4) 1 lost, won on the 2nd (Player 81)

- **The lair** (event 28: the vampire, 43 HP, and three wolves; the party starts ALWYN 27,12 beside him at 26,12):
  **p81e1** (`p81_04_g12.plan` from `p2start/p81d1_g11home`; the approach's kobolds at 7:26 11,27 took every Magic
  Missile under the rules; key turns: TOMAS Prayer, FAELAR's cloud on the wolves, GARRET walked to 27,11 to strike:
  the vampire drained him 64 -> 44 max in that round, field f02_r05; stopped by hand, a reload). **p81f1 won**
  (`p81_05_g13.plan`: `spare` kept the missiles, Fireballs and clouds out of the walk's bands; the 15,1 checkpoint
  with them memorized; Bless and Prayer in camp; round 1 NESSA's and FAELAR's Magic Missiles and ALWYN's blows,
  TOMAS on 27,11: 43 -> 18; round 2 the same: down, "TURNS INTO A VAPOR CLOUD"; no drain).
- **The coffin** (event 25, sanctified: the weakened vampire, 15 HP, alone): **p81k1** (`p81_07_g14.plan` from the
  12,3 checkpoint x14; he struck first and drained GARRET 64 -> 44 before our first menu, field f01_r01; a reload).
  **p81k2 won** in round 1 (NESSA's and FAELAR's missiles, the line's blows): 0x4A41 = 255, no HP lost.
- **What it shows:** two casters' Magic Missiles (MU6 three, MU5 three) put the vampire down in one or two rounds;
  a band on the walk must not have them (`spare`), and the checkpoint before his square makes a drain one short
  reload. The fighter who steps beside him for a blow is the one he drains: let the missiles do it.

## 2026-11-30, Valhingen Graveyard's spectres on the Lead's 19:11 answer (two Fireballs, ALWYN in front, TURN first): 4 lost, won on the 5th (Player 80); and the gateway's ghoul packs: 2 lost

- **The gateway's rest (4:10 0,4, `restbands 23 1`, p80_01; to cast Invisibility 10' Radius off in a band's round 1):**
  **p80b1** (26 ghouls at once; GARRET 63 -> dying in round 1, paralysed; stopped by hand, field f01_r02), **p80b2**
  (the same pack: TURNed, won; then `prepare`'s rest on the same square drew a second pack of 24 with key turns off:
  the party destroyed, log 751.3). The gateway is no place to rest; the slot was freed in the inn's camp instead (p80a7).
- **The spectres** (`p80_02_g10.plan` from `p2start/p80h1_s10`, the checkpoint on 10,1; NESSA Fireball x2 and the
  memorized missiles; ALWYN in front): **p80h1** (Fireball, missiles, DURGIN on b: b killed; DURGIN drained 35 -> 29
  max in round 2, field f01_r03), **p80i2** (a killed, b at 8/38; DURGIN drained in round 3, the tool's stop: levels 10
  -> 8), **p80i3** (both TURNed in round 1: they fled to 7,6 / 8,6 and stayed (turned is for the whole fight:
  bc-pool cbtacts.pas TurnUndead); Fireball from 23,9 and missiles from 31,14 found no target and their slots went; a
  missile from 19,8 hit; stopped by hand, a stalemate, no drain), **p80i4** (TURNed; NESSA walked to 19,8 and her
  Fireball hit both, 38 -> 23; `use SCROLL` opened the 2-spell scroll (Slow, Hold Person) and the tool stopped: no
  rule), **p80i5 won** (NESSA first: Fireball, a 6/38 and b 18/38; the TURNs failed and both flew past the line;
  missiles and DURGIN's and TOMAS's blows: both dead in round 3, no drain).
- **What it shows:** fire first, then missiles and blows on the one in contact, wins when no drain lands before them;
  a successful TURN sends them to the far corner (7,6) for good, where only a caster walking to about 12 squares
  (19,8) reaches them. **For the Lead:** every p80 try began with the whole party invisible (fx25 on all six in each
  f01_r01; Player 79's p79j1 had none): NESSA's camp cast of Invisibility 10' Radius at the inn (to free its slot) is
  a lasting party effect (bc-pool gamedefs: spell 50, effect 25), so the tries ran with option (c) in effect. Board 20:32.

## 2026-11-30, Valhingen Graveyard's spectres again (4:10 9,1, event 23), on Jeremy's ruling (the Lead 18:35: a spectre's drain is always a reload; kill them at range with fire): 5 losses in a row, stopped for the Lead (Player 79)

- **p79b1** (the old plan, `p79_01_g10.plan`; loss 5 of Player 78's run: GARRET drained 64 -> 44 before NESSA's
  Fireball, field f01_r02) and, on the ruling's kit (`p79_02_g10.plan`: NESSA Magic Missile x4, Fireball, GARRET's
  Fireball scroll readied; FAELAR Magic Missile x3, the wand; fighters hold, nobody closes or chases), from
  `p2start/p79g1_gin10` (4:10 0,4): **g1** (DURGIN first: Fireball and a missile left them at 2/38 and 6/38, but
  DURGIN was drained 35 -> 29 as they reached the line; f01_r02), **h1** (DURGIN drained before any menu; f01_r01),
  **i1** (NESSA first, Fireball: 30/38, 15/38; one flew past the line and drained NESSA 29 -> 20; f01_r02), **j1**
  (TOMAS first: Prayer, Fireball, missiles, GARRET and DURGIN in melee: **won in 3 rounds**, but GARRET drained 6 -> 4
  in round 3: the tool's reload rule, log 179.7), **k1** (NESSA drained before any menu; f01_r01). Lab logs
  `logs/p79b1`, `g1`-`k1` and their `.field/` reads; no film. Each drain is a field read's max-HP drop of two levels'
  HP (as Player 78's); j1's is the tool's level byte.
- **What it shows:** the spectres start 7-8 squares off and reach the line (or fly past it to NESSA) in round 1 in
  every try (10 of 10 over both runs); 4 of 10 drained someone before any of our menus. Fire does its share (g1: both
  near dead after round 1; j1 won), but they get two to six swings before they fall, at about half a hit each against
  AC 0-4: a try without a drain is perhaps one in five or worse.
- **Not tried on the ruling:** Invisibility 10' Radius in round 1 (Jeremy's ruling dropped it; it stays memorized: the
  camp can't free its slot, p79c1, so NESSA had one Fireball, not two); the wand's bolt (FAELAR's row through the
  spectres always had DURGIN on it in round 1); ALWYN (AC -1, displacement) in front (no party-order command).
- **Next (to the Lead, board 18:57):** options in the request.

## 2026-11-30, Valhingen Graveyard's spectres at the brass doors (4:10 9,1, event 23: two spectres, 38 HP, two levels a hit), party B at F6/F5-T5/C6/C6/F5-MU4/MU6: 4 losses, stopped for the Lead (Player 78)

- **p78s1, t1, u1, w1** (key turns every round; plans `p78_12_g10.plan` / `p78_13` / `p78_15` from `p2start/p78p1_gin10`,
  4:10 0,4; the lab's `logs/p78s1.*`, `p78t1.*`, `p78u1.*`, `p78w1.*` and their `.field/` reads; no film). Under the
  Lead's 16:12 ruling (a one-level drain is restored, a bigger drain reloads) every spectre hit is a reload.
  s1: Fireball on both (38 -> 27, 23), ALWYN's TURN sent one off; the other killed by GARRET and DURGIN; DURGIN then
  chased the turned one alone and was drained 10 -> 4, GARRET 6 -> 4 (the rule's own line, 622.7 s). t1: a spectre
  struck DURGIN before any menu (field f01_r01: max 35 -> 29). u1: NESSA first, Fireball on both at 7-8 squares; both
  reached the line in round 1 and drained GARRET (64 -> 44) and DURGIN (35 -> 29) (field f01_r02). w1: NESSA drained
  before any menu (29 -> 20, f01_r01). t1, u1 and w1 were stopped by hand at that read (the drop is two levels' HP
  each: the reload rule would have stopped them at the fight's end).
- **What was tried:** Haste and Bless cast in camp on 10,1 (s1: neither showed in the fight); the Fireball scroll
  (GARRET's) readied by NESSA (`scrolls NESSA FIREBALL`); Slow from the paladin's scroll (w1: no turn came);
  Invisibility 10' Radius scribed by NESSA (Talonius' bc-pool EffInvisible: a figure without See Invisible, effect 24,
  can't target an invisible one; the spectres' effects are 86, 108-111, 117, 119) but **the camp's CAST list holds no
  combat-only spell** (p78z1: SLEEP, STINKING CLOUD, FIREBALL only), so it can only be cast in round 1. TURN at C6
  moved one spectre in s1 and u1, none in w1.
- **The way:** the tomb (8,2) lies only through 9,1 (`route.py`: no route avoiding event 23; poolrad.md says so).
- **Next (to the Lead, board 18:20):** options in the request.

## 2026-11-30, Valhingen Graveyard's wights (4:10 9,5, event 20, and the tower ground's undead, event 9), party B at F6/F5-T5/C6/C6/F5-MU4/MU5: 5 losses in a row, stopped for the Lead (Player 77)

- **p77D1-D5** (rules, `tactics on`, `advance GARRET,DURGIN`, both clerics TURN once in round 1; plan
  `p77_16_g7.plan` from `p2start/p77D1_gin7`, 4:10 0,4; the lab's `logs/p77D1.*`-`p77D5.*`; no film): D1 GARRET 6 -> 3,
  ALWYN 6 -> 2, NESSA 5 -> 4 drained (~3.5 min); D2 GARRET dead; D3 DURGIN drained one level in a random undead band
  ("YOU FIND SOME UNDEAD") on the tower's ground at 8,8, before 9,5; D4 GARRET and DURGIN dead; D5 GARRET 6 -> 4, DURGIN
  10 -> 9 drained. The fight: four wights (MON4: AC 5, THAC0 15, 1d4 and a level a hit; magic weapons only), zombies and
  juju zombies. What the rules did: the fighters walked into the wights (GARRET AC 3 with the two-hander, DURGIN AC 1);
  NESSA guarded with Fireball in memory (no point clear of members by 3 once they closed), the Wand of Lightning Bolt
  unused (no `uses` line); each cleric one TURN.
- **The way:** 9,7 (the third summoner, a marker pile) is reached only through 9,5 (`route.py`: no other route), and
  9,5 only across the mystic man's square (8,9: no event in p77C1) and the tower ground (event 9). Party A lost here 17
  times until BRAM readied the two-hander (+3 vs undead) and CEDRIC the Mace +2 (Player 32), as party B has now.
- **Next (to the Lead, board 15:41):** key turns (the troll room's method): round 1 Fireball and the wand on the wights
  before contact, the fighters held back (`advance none`), TURN by both clerics, Prayer; and a one-level drain covered
  at once by a Restoration scroll (`OP_RESTORER`, the reload rule's exception) rather than a reload.

## 2026-11-30, the Slums' troll room (2:20 0,14, event 20: 2 ogres, 4 trolls), party B at F5/C5/MU5: 2 losses, won by key turns (Player 76)

- **p76m1, p76m2 (rules, `focus TROLL`, `advance GARRET,DURGIN,ALWYN`; the lab's `logs/p76m1.*`, `p76m2.*`; no film):**
  the party destroyed both times, ~8 minutes each. The rules never laid NESSA's Fireball (the trolls in contact: no
  member may be within 3 of the point), three fighters spent turns walking to the same fallen troll's square, and the
  three back trolls rose at 36 HP. Before them p76l1 stalled (every troll down, FAELAR's bow turn DELAYed back to him
  for ever: tactics.py now QUITs a second DELAY in a row).
- **p76n1 won by key turns** (`p76_08_trolls_kt.plan`, field reads `logs/p76n1.field/`): round 1 NESSA's Fireball at
  23,9 (4 squares from the nearest member: the back trolls and an ogre burned; the burned contact troll died for good),
  the ogres slept and killed, then each fallen troll's corner cell held (GARRET, then NESSA on 27,11, DURGIN on 26,11)
  while GARRET and TOMAS killed the last troll out at 20,6. ALWYN and FAELAR unconscious, no death; the pile (0x4AD9
  255) and City Hall (0x4ABB 255). The clouds held nothing (four casts).

## 2026-11-30, the Temple of Bane (1:24, GEO1 block 24), party B: 1 loss, won at the next prepared try (Player 76)

- **The big fight (MACE, 5 orc leaders, 20 + 30 orcs: ECL1 block 24 0xAB99), p76f2 (992 s; the lab's `logs/p76f2.*`, no film: a plan fault):** the
  party destroyed. A plan fault, not a hard fight: band fights on the walk in (SEARCH on: ~15% a step until the temple
  is cleansed, ECL 0xAD6A) spent the Sleeps, Bless, Prayer and cures, more inside the temple; the plan's `homeif` at
  13,7 then walked out over the door (2,7: event 4 with 0x4A0F = 2 starts the fight, 0xA402 -> 0xAA67) with the
  scrolls unreadied and no `focus`. **Fixed** (p76_04_door2): every spell but the cures spared from the start, SEARCH
  off on the walk (the area's finds taken), and the fight started on purpose at the door (onto 3,7, back onto 2,7) with
  Bless, both Fireball scrolls and Hold Person on MACE first: **p76h1 won at once, 3 HP lost.**

## 2026-11-29, Kuto's Well's entry (8:29 13-15,4), party B: 3 losses and reloads, 4 trips ended by the down rule, none five in a row (Player 71)

- **The entry's bands (lizard men, kobolds, gnolls, at 13-15,4, met on almost every entry):** p71c4 a reload at 3
  down (the rests after each won fight drew 9 bands in a row: cures only in the well since), p71c5 a wipe on the leg
  home (DURGIN down, every band fought by the default COMBAT: avoiding bands are let go since, Jeremy's band rule),
  p71c7 a reload (`allup`: ALWYN down from a fight on the plan's `step W`, which the down rule didn't see: fixed).
  Trips home by the down rule: p71c1, c3, c8, g3 (DURGIN down each time but one: second in the order, so in the front
  row, 13 HP; the rug's Bracers took him from AC 7 to 4). p71c2 a stalemate (NESSA on QUICK: the original's turn
  drew dice for 600 s with no key wanted). No films (band fights). Won through at p71c9 (the rug) and p71g4 (Norris,
  at the first try).

## 2026-11-29, the Slums at level 1-3 (2:20), party B: 17 losses and reloads, none five in a row at one fight (Player 70)

- **The walk out of the treasure room (0,0) to 15,4, p70b7-b11 (5, all street bands):** party B at level 1, no hireling,
  DURGIN at 0 HP and every spell spent; each try met a band within a few steps (SEARCH on: a band 5 steps in 14, ECL2
  9B3A) and lost (3 wipes, 2 reloads at 3+ down). **A plan fault, not a hard fight:** no rest before the walk; fixed by
  a rest in the room's dead end (p70b12-b14 home). No films (band fights; nothing for Jeremy to see).
- **Event 6 (7,0: a kobold leader, 15 kobolds), p70j1-j2:** 3 down twice after three Sleeps; won at j3.
- **Event 9 (3,3: 24 orcs), p70m1:** a wipe after two Sleeps and six Hold Persons; won at m2.
- **Event 13 (0,7: 34 orcs), p70m2-m3:** m2 won, then lost to a tool fault (`allup` refused the inn's square with NESSA
  down: fixed); m3 a stalemate (26 orcs and 2 leaders out of reach of members on QUICK, 601 s); won at m4.
- The rest: band fights reloaded at 3+ down (OP_DOWNRELOAD) or stopped by the down rule's first form. Party B's
  record in `tools/original_player/README.md` "Player 70".

## 2026-11-29, Cadorna's box room (the Textile House 4:2, event 21, 12,14): 7 losses (Player 69)

- **The fight:** an ogre (21 HP, 2x2) and 22 hobgoblins (6 HP): 153 HP, opening at range; party A at CORVIN F3,
  BROK F1/T2, ISOLDE C3, BERIC C3, ELANDOR F1/MU1, MIRA MU2-MU3, the hired WARRIOR F2 (84-90 HP).
- **Tries:** p69c1, d1 (the spells spent before: event 20; a band on the way), d2 (full, MU2), j1 (a tool fault:
  the door rest left the slots empty), m1, m2, m3 (full, MU3: two Sleeps, Stinking Cloud). Enemy HP left at the wipe:
  d2 84, m1 118, m2 76, **m3 13** (3 hobgoblins, 3 of ours up).
- **Film:** `D:\ai_projects\goldbox-reforged\.lab\stuck\textile_box\p69\p69m3_video_dosbox.mkv` (m3, ~27 min at speed
  9; 779 keys, 0 drifts), with `p69m3_video.replay.txt`.
- **Plan:** `tools/original_player/plans/p69_09b_box.plan` (m1-m3; c1-d2 `p69_03_trip3.plan`, `p69_03b_trip3b.plan`).
- **Grade at the door** (`p69m1_b1door`): HP under the average for BROK 7, ISOLDE 13, MIRA 10 (the rolls); BROK's
  Long Sword +1 sheathed (he shoots); the WARRIOR's spare Chain Mail +1 (a hired NPC); the Blink and Fireball scrolls
  (level 3, no slot); CORVIN's clerical scroll, BERIC's Potion and the two MU scrolls with no plan line.
- **Logs:** `.lab\stuck\textile_box\p69\` (p69c1, d1, d2, j1, m1-m3 logs; reload.txt; grade.log).
- **Where it turned (m3, 457-474 s):** four of ours down; the three standing guarded 9 turns with the last three
  hobgoblins (13 HP) out of reach, because the plan had no `advance` line; then QUICK, and the computer lost it in
  19 s. Before that (d2, m1): the first Sleep spent on the ogre (fixed: tactics.py's Sleep aim, the expected hit dice).
- **Next** (the Lead's 09:32 (a)): the Fireball scroll on the bunched hobgoblins in round 1, `advance CORVIN,BERIC,ISOLDE`,
  BERIC's Potion as a plan line; up to five tries (`p69_09c_box.plan`).
