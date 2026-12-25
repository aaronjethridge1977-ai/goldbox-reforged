# Jeremy's fight card (read in full before every set fight; one page, kept short)

Every Player run reads this page before a set fight and writes the fight's plan as a checklist against it (each
line: applies / doesn't, and how). A new rule from Jeremy goes here the day it is given (the Lead keeps it); the
long reasons stay in doctrine.md and the playbook. If this card and a lane's guess disagree, the card wins.

## How a round works (Gold Box engine facts)
1. **Nobody acts first as a side.** Initiative interleaves ours and theirs every round. Never plan or report "their
   spells land before ours".
2. **Fireball, Hold Person and most spells are delayed casts:** begun on the caster's turn, they go off later in
   the round. **A caster hit before his turn loses CAST that round; a hit while casting loses the spell.** True for
   them and for us.
3. **Area spells:** Fireball reaches **3 squares from the centre indoors, 2 outdoors**; Stinking Cloud is the 2x2
   from the aim (the aim, right, below, below-right), range about 3; Sleep 3x3. **Don't lose a fight casting on your own party** (Jeremy 2026-12-24 08:08; replaces "No ally inside, ever"): an ally inside is allowed when the gain is worth it and they survive it (a resist up, HP to spare); never when it could drop them or hand the foes the fight:
   means work out the blast's squares (Fireball: every square with dx²+dy² ≤ 10 from the aim) and find the aim square,
   often an empty one, that catches the foes and misses ours; not "no Fireball when foes are near" (Jeremy, 2026-12-18).
4. **Hold Person (cleric) takes up to 3 persons** (save -2 on one, -1 on two, 0 on three); persons of one square
   only (no undead, giants, large). A held or helpless foe dies to one blow.

## How spells work (any Gold Box game; the game's spell primer has the numbers)
- **Casting time:** most magic-user 1st-2nd-level spells go off at once; cleric spells and bigger magic-user spells
  BEGIN CASTING and go off later in the round. Cast those from a square no foe can reach this round.
- **Saves:** area damage spells (Fireball, Lightning, Cone) do half on a save; Hold, Charm, Sleep, Stinking Cloud do
  nothing or less on a save. The fewer targets a Hold takes, the harder each one's save.
- **Who a spell can't touch:** Hold Person and Charm Person: persons only (no undead, giants, large monsters: Hold
  and Charm Monster for those). Sleep: low-level foes only. Stinking Cloud: nothing that doesn't breathe (undead).
  Magic resistance can stop any spell outright: read it in the records.
- **Dispel Magic strips spell effects, a foe's as well as ours:** each effect on each target goes on a roll of 50%,
  +5% for every level the caster has over the effect's caster (-2% a level under); it also clears Stinking Cloud and Cloudkill
  beside the aim, **but not Blade Barrier** (*code*, the Pools rebuild: blades do 8d8 a step, save allowed; go round them). Use it on a foe's shield or protection before striking him (a Fire Shield hurts
  whoever hits him); an effect a monster is born with may not be dispellable: read its record first, then try.
- **Charm turns a foe into an ally for the fight;** a charmed caster's spells then hit his own side.
- **Buffs:** Bless skips members a foe is touching (cast before contact); Prayer lives on its caster (keep him up);
  short buffs cast in camp run out before a fight that is many steps away (count the steps, SEARCH off).
- **Touch spells** (cures) need the caster beside the target. A held or helpless member dies to one blow too.
- **Range and sight:** the aim list shows only targets in range; every spell needs a clear line (walls block, not
  figures). AIM before casting.

## A veteran's habits (before the door)
- **Save before every set fight,** in its own slot.
- **Read the start before round 1.** In sight of several enemy casters, or between two knots: change the start
  (fall back, card 9), or protect the casters before the door. Retrying the same start is not a plan.
- **Doorstep buffs against casters:** Minor Globe of Invulnerability on each magic-user (self; blocks 1st-3rd-level
  spells: Lightning Bolt, Fireball, Hold Person), Prayer and Bless, Protection from Evil; resist spells against
  breath. Cast last thing before the trigger (count the steps).
- **Silence 15'** on a knot of enemy casters stops their spells (they save; aim at the one likeliest to fail).
- **Round 1 favours what goes off at once** (Magic Missile, Stinking Cloud, wands, the Necklace) over delayed casts
  when enemy casters can act before ours.

## Jeremy's rules
5. **Interrupt the casters.** Enemy casters are round 1's first target: Stinking Cloud, Magic Missiles, arrows,
   from members out of reach, as early as possible, to break their spells.
6. **Holds focus on the deadliest foes until they are held:** every Hold uses all 3 targets and includes each
   deadliest foe still free (two free: both + 1 other; one free: it + 2 others); then mop up.
7. **Stinking Cloud:** check the range with AIM first and move in if needed. A foe that saves still coughs (its AC
   worse); a second cloud makes it save again; a failed save leaves it helpless (one hit kills). Not on undead.
8. **Check line of sight with AIM before every area spell;** move the caster until it has it.
9. **Use the ground.** A start in a pocket or corner, under casters who can see us: fall back out of sight (S8).
   The front line DELAYs until the back line is out; after the fall-back the magic-users DELAY until the front is
   clear of the blast, then Fireball what follows through the gap. Spread out, never bunched. The fight tool
   doesn't move the party: plan this by hand.
10. **Spend the spells:** with a rest before the next hard fight, every caster empties attack spells from round 1.
11. **Gear:** identify finds and ready the best before a set fight; keep charged items (wands, necklaces) for fights
    the card's spells can't win (Jeremy: Geildarr needed none).
12. **Every set fight gets a written plan from a fresh planner** (`docs/strategy/fight-plan.md`): name the strategy
    (doctrine.md section S) and its round-1 condition; missed, restart.
13. **Haste only when stuck,** as a named change (it ages). No Lightning Bolt where it can bounce onto us.
14. **No deaths kept** (reload); **except** a poison death cured in the fight by Neutralize or Slow Poison: it costs no CON, the fight goes on and the win stands (Jeremy 2026-12-14 19:35). **We don't stay stuck:** a minor fight that beats the plan twice is passed by save
    edit (done flag set, **its XP added by edit** (card 17), bytes recorded); a major one goes to the Lead with the field, the
    foes' records and the plan tried, and Jeremy may play it.
15. **Investigate before retrying:** after a loss, record what actually hit us (each enemy turn's text) before the
    next try. Don't guess the cause.
16. **Read the foes' records at the fight's start** (class, level, HP, AC, attacks, spells: the lab's memory dump),
    and name the deadliest by them before round 1.
17. **Two losses, stop and report** (**a loss** is a try lost, or a try won with a member dead that you reload: Lead 2026-12-22, after four Naulidis tries 'won' with poison deaths; **petrified or at 0 HP is not dead**: a win with nobody dead is a win, keep it, save, and restore the stoned by Stone to Flesh or else by save edit of the status (Jeremy 2026-12-23)) (Jeremy, 2026-12-17: "avoid getting stuck on something so minor again"): after
    the 2nd loss of any fight, no 3rd try of the same plan. Write the defeat report (`docs/strategy/defeat-report.md`)
    and post it to the Lead, who answers at once.
    **Skip unless skipping hurts** (Jeremy, 2026-12-19, after five tries at Treasures' beholder: "we need to consider
    skipping more quickly"; the only reason not to skip is if skipping could cause real problems): once the defeat
    report is written, the stuck fight is **passed by save edit** (its done flags set, foes gone, **and the XP the win
    gives each member added by edit**: Jeremy, 2026-12-21 21:52, "Replace the XP lost by a skip"; missed treasure
    likewise by edit; **Dark Queen, enchanted draconians: a fight rated under PR 1.0 gets one loss, then the edit** (Lead 2026-12-25, Strategist 11, as the beholders; **against magic-resistant foes read the weapons-only PR**, since `dqrace.py pr` lets spells hurt them in full: Lead 2026-12-25, Player 617's f31); **where the fight's script goes on after COMBAT (rewards, questions, GIVE_EXP), pass it by a live edit instead: mark the foes dead in RAM in round 1 and let the game's own end of combat and script run** (Lead 2026-12-24, Player 581's G7)) and play goes on; the door save goes to `.lab\for-jeremy\` so Jeremy can play it himself. Keep trying **only if
    skipping would cause real problems later** (a unique item or story flag the edit can't give, XP the party will need):
    say which on the board; the Lead decides.
    **No third tries** (Jeremy 2026-12-23 13:56): two losses = pass by edit at once; the Lead grants no third try. **One loss is enough** for a fight we know this party can't win yet: beholders in the way, and save-or-die foes in contact at the start (Jeremy 2026-12-23 13:56). **Never stop mid-fight**: at the CONTEXT line finish the fight in progress, then save and wrap; start a set fight only in a run's first half (else save at the door for the next run).
    **Too many skips in a row: warn and wait** (Jeremy, 2026-12-19): if **two stuck fights in a row** are passed by save
    edit (no set fight won between them, the progress log's `edit` lines show it), stop before the next set fight and post
    to the Lead: the two fights, their defeat reports, and what may be wrong underneath (the party's level, gear,
    spells, the method), then **press on** (Jeremy 2026-12-23 13:11: no waiting; skip if need be). Skipping is for a bad fight, not a weak party.
18. **Avoid random fights when possible** (Jeremy 2026-12-23 21:27, after the Tombs camps). Before camping in an area, read the
    cluebook's **Resting** and **Wandering Monsters** lines for it and camp only where it says rest is safe (the Tombs:
    only the main hall). **An interrupted rest: don't camp there again**; go to the safe square, the inn or the
    area's safe hall, then rest (playbook: "When a rest is interrupted, go to the inn instead of camping again", Player
    14; Player 58's two wipes). SEARCH on only for the step that needs it, off at once (10-minute steps draw wanderers).
    **Where no square is safe** (Jeremy 2026-12-03 16:20, the Pit and the Cave of the Beholder): rest on the safest
    square, **save first, reload if the interruption is lost**.
    Don't linger: walk the plan's route, no wandering. Log each wandering fight (`progress.sh <game> wander <area>`).
19. **Random fights: fewer, and fought quickly** (Jeremy 2026-12-23 21:29). A wandering fight can't be saved before, so **save
    before every rest or FIX and after every won wandering fight**; that's the reload point. Fight it on **QUICK**
    (or a full-auto loop: fighters on the nearest foe, mages Magic Missile / Fireball by default); step in by hand
    only if a member drops low; a death = reload from that save. **Set fights stay by hand** (never QUICK there). The
    DQK doctrine's "Never QUICK" means set fights.
20. **Standing rules found missing by the rules audit** (Coach 41, `docs/strategy/rules-audit.md`; Lead 2026-12-23 23:33):
    - **PR under the game's line: raise it first** (Jeremy 2026-12-23 17:26): levels, better gear, buffs that cancel a
      weakness, before the try (`dqrace.py pr`, `docs/strategy/darkqueen-pr.md`).
    - **Reorder the party** (fighters front, casters behind) before a fight that opens in contact (Jeremy 2026-12-03).
    - **An unavoidable fight: start it at once** (the party starts at range; Jeremy 2026-12-06).
    - **Reroll by reload** is allowed when an encounter's size is bad (Jeremy 2026-12-06).
    - **The 15-round no-blow ending is never a tactic or a win** (Jeremy 2026-12-04).
    - **A member down ends the trip:** heal at once (camp heal, the inn) before walking on (Jeremy 2026-11-29).
    - **NPCs:** keep story NPCs alive when practical; no long replays for one; scripted deaths aren't reloaded; take
      the story choice that saves allies (Jeremy 2026-12-21).
    - **Every magic-user learns every spell** where possible (scribe into both books, buy twice); the loadout still
      follows the fight (Jeremy 2026-12-16).
    - **By edit:** loot left behind when packs are full (2026-12-12); XP wasted over the training cap by our mistake
      (2026-12-14); a skip's XP (card 17).
