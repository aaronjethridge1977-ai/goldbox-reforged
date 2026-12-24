# Defeat report: DQK fight 53 (the Tombs' centre, 18,9, event 74), Player 536, 2026-12-23
- Door save slot J = tombs535_53door (18,8 W). Logs: t53.log (try 1), t53b.log (try 2).
- Foes (dqf list): 4 VAMPIRE MAGE (50 HP, AC 1), 6 VAMPIRE CLERIC (50), 6 VAMPIRE (41), 5 SPECTRE (36), in four
  knots of 5-6 at range 4-10 round the party (W 20,12; NW 22,7; E 34,13; SE 33,18). Party in the middle: no fall-back.
- Buffs: camp Prayer (BOO) + Bless (BAND) on all seven (status ids 49, 1). No PfE: nobody has it memorized.
- Try 1: LUNA DBF at 34,13: a vampire and a spectre dead; the vampire mage at the aim took 0, clerics 14 (resistance).
  BOO TURN: nothing. Round 1's foe wave reached every member; VAMPIRE CLERIC #12 hit BAND for 5: GETS DRAINED. Loss 1.
- Try 2: AXEL GUARD, BOO TURN (nothing), MOONSHINE DBF at 20,13: 2 vampires + spectre dead (mage 0, cleric 14).
  VAMPIRE MAGE #9 (from 32,18) hit AXEL for 10: GETS DRAINED. Loss 2.
- What beats us: 21 drainers all in contact in round 1; fire kills vampires/spectres on a failed save but not the
  16 casters' kin (mages take nothing, clerics a quarter); TURN failed twice.
- Card 17: two losses = pass by save edit. Done bit (*code*, ECL.GLB index 27 = 'ECL 43', handler A15B:
  [00BF]=41, GOSUB AE11 tests var [0169]+41/8 = [016E], mask AE40[41%8] = 0x02): candidate edit
  `dqedit.py --var 016E=<old|2>`; NOT yet checked in DOSBox. The win branch after COMBAT (the Oracle's fifth piece
  "tossed to the floor", XP, treasure) is not decoded: the listing stops at A175 (unknown opcode). Next run decodes
  A176.. (the bytes are in ECL.GLB index 27), sets the bit, adds the XP and gives the piece by edit, then steps S.
