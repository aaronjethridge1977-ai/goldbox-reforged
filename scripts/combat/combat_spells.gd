class_name CombatSpells
extends RefCounted
## Spells in a fight: choosing them, aiming them, what they do, and their effects on the
## fight while they last.
##
## As the original does it (rules as documented by Pilgrim's reconstruction of the same
## engine; spell data from Pool of Radiance's own table, see SpellTable):
## - CAST lists the caster's memorized spells; camp-only ones are refused ("CAMP ONLY
##   SPELL"). Casting uses the caster's whole turn and removes the spell from memory.
##   "<NAME> CASTS A SPELL" / "SPELL: <SPELL>".
## - Aiming, by the spell's area code (table byte 6, low 4 bits): 0 = the caster; 8..14 =
##   a point within range, and everyone within (code & 7) squares of it with a clear line
##   from it is a target (Fireball 3 squares, 2 outdoors; Sleep and Stinking Cloud 1;
##   Bless, Curse, Haste and Slow 2); otherwise up to (code & 3) + 1 figures picked one by
##   one (Hold Person 3, the magic-user's Hold Person 4, most spells 1). Range: the
##   table's range + range per caster level; touch spells reach the next square.
## - Saving throws: d20 + bonuses against the target's own save number for the table's
##   save type (1 always fails, 20 always succeeds). On a save the spell does nothing (or
##   half damage, by the table). Large creatures and non-humanoids always resist Hold
##   Person and Charm Person.
## - Touch attacks (Cause Light Wounds, Shocking Grasp) need a hit roll.
## - Effects that matter in a fight: Bless and Prayer +1 to hit (Prayer also +1 to saves),
##   Curse -1; Protection from Evil/Good: evil/good attackers -2 to hit and +2 to saves;
##   Shield: AC no worse than 3, +1 to saves, stops Magic Missile; Invisibility: -4 to hit
##   it, ends when it attacks or casts; Mirror Image: each attack may hit an image instead;
##   Ray of Enfeeblement: its damage less a quarter; Haste doubles moves and attacks, Slow
##   halves them (each cancels the other first); Sleep, Hold Person and Stinking Cloud
##   leave a figure helpless: it can't act, and any attack slays it ("SLAYS HELPLESS ...
##   WITH ONE CRUEL BLOW"). Durations count down a round at a time.
## - The computer casts (monsters with spells): each turn it tries up to d7 priority levels
##   from 7 down, three random memorized spells at each; a spell qualifies if its
##   priority is high enough and, if it is meant for enemies, one is in range.
## - Item spells (ids 57-67, SpellTable.from_item), from their handlers in GAME.OVR's table
##   at DS:0x6B88: Speed (haste unless slowed, "IS SPEEDY"), Giant Strength (STR 21),
##   Javelin of Lightning (1d6+20 electricity, half on a save), Paralyzation (Hold, "IS
##   PARALYZED"), Healing (2d4+2, "IS HEALED"), Disappearance (effect 0x47: -4 to hit, as
##   Invisibility), Necklace of Missiles (Fireball's handler), Magic Missiles (2d4+2).
## - Element damage (handlers 0x0A, 0x14, 0x3D): Resist Cold halves cold and Resist Fire
##   fire, each +3 to the save; a Ring of Fire Resistance takes 2 off each die of fire
##   (never below 1 a die) and +4 to the save. Blindness (0x21) and Bestow Curse (0x24):
##   -4 to hit and -4 to saves; blindness also 4 worse AC. A silenced caster (0x15) loses
##   the spell ("IS SILENCED"). Protection from Normal Missiles (0x29): missiles without a
##   plus are avoided (SpecialAffects.weapon_damage). Haste ages its target a year, once
##   ("AGES", handler 0x27).
## Lightning Bolt walks the breath's bolt and bounces off walls (Combat Chat 36); Stinking Cloud's
## cloud (Combat Chat 34); Spiritual Hammer makes its hammer item (Combat Chat 38). Not yet: Charm Person lasting beyond the fight,
## Blink.

const EFFECT_BLESS := 1
const EFFECT_CURSE := 2
const EFFECT_PROT_EVIL := 8
const EFFECT_PROT_GOOD := 9
const EFFECT_SHIELD := 17
const EFFECT_SEE_INVISIBLE := 24
const EFFECT_INVISIBLE := 25
const EFFECT_MIRROR := 28
const EFFECT_ENFEEBLED := 29
const EFFECT_HELPLESS := 31
const EFFECT_HASTE := 39
const EFFECT_SLOW := 42
const EFFECT_PROT_EVIL_10 := 45
const EFFECT_PROT_GOOD_10 := 46
const EFFECT_PRAYER := 49
const EFFECT_SNAKE_CHARM := 51
const EFFECT_PARALYZE := 52
const EFFECT_SLEEP := 53
const EFFECT_CHARM := 0x0B
const HELD := [EFFECT_SNAKE_CHARM, EFFECT_PARALYZE, EFFECT_SLEEP, EFFECT_HELPLESS]

const EFFECT_RESIST_COLD := 0x0A
const EFFECT_RESIST_FIRE := 0x14
const EFFECT_SILENCED := 0x15
const EFFECT_BLIND := 0x21
const EFFECT_COUGH := 0x1E
const EFFECT_BESTOW_CURSE := 0x24
const EFFECT_PNM := 0x29
const EFFECT_DISAPPEAR := 0x47
const RING_FIRE := 0x3D
const NECKLACE := 64

## The words of a Curse spell whose effect is Curse's own (its handler's ResolveSpell message; Talonius' Curse magic.pas,
## read only; Combat Chat 94). 88 Minor Globe of Invulnerability.
const OWN_WORDS := {88: "IS PROTECTED"}

const MAGIC_MISSILE := 15
const LIGHTNING := 51
const FIREBALL := 47
const EVIL := [2, 5, 8]
const GOOD := [0, 3, 6]

var c: Combat
var table: SpellTable
var outdoors := false
## Lab (PlayBot): let the party's computer-run members cast as the monsters do, standing in
## for a player choosing spells. Off in normal play.
static var party_casts := false
## Lab (PlayBot): a player's own choice of spell for a party member, asked before the
## computer's random picks: planner(spells, i) returns {id, cell, picked}, {} for none
## (the member then fights), or {"random": true} to let the computer pick.
static var party_planner: Callable


var _body_ground := 39   # a fallen party member's ground picture (Pool's 0x1F; Battlefield.picture)


func _init(combat: Combat, spells: SpellTable) -> void:
	c = combat
	table = spells
	# The clouds' pictures by game (P225: Silver Blades' are DUNGCOM's; Battlefield.picture).
	CLOUD_GROUND = Battlefield.picture("cloud", 38)
	KILLCLOUD_GROUND = Battlefield.picture("killcloud", 36)
	_body_ground = Battlefield.picture("body", 39)


# --- Effects in the fight -------------------------------------------------------------------

static func held(m: PartyMember) -> bool:
	for e in HELD:
		if m.has_affect(e):
			return true
	return false


## Curse's Sticks to Snakes on figure j (Talonius' Curse effhndlr.pas EffSticksToSnakes and charhlp.pas EndActions,
## read only; Combat Chat 94): run as the spell lands and at each of the figure's turns (condition 7, CreatureAction):
## the effect's strength drops by the figure's attacks this round (both kinds), and goes when it would reach 0;
## "<NAME> IS FIGHTING WITH SNAKES"; its initiative, casting, guard and movement end.
func snakes(j: int) -> void:
	var f: Dictionary = c.combatants[j]
	var tm: PartyMember = f.who
	for a in tm.affects:
		if int(a.effect) == SpecialAffects.CURSE_SNAKES:
			var n := int(f.get("attacks", 0))
			if int(a.value) > n:
				a.value = int(a.value) - n
			else:
				tm.affects.erase(a)
				SpellCaster.ended(tm, a, PackedStringArray())
			break
	_own_line(j, "%s IS FIGHTING WITH SNAKES" % tm.name)
	f.init = 0
	f.pending = {}
	f.guarding = false
	f.moves = 0


func _affect(m: PartyMember, effect: int) -> Dictionary:
	for a in m.affects:
		if int(a.effect) == effect:
			return a
	return {}


static func _alignment(m: PartyMember) -> int:
	return m.raw[0xA0] if m.raw.size() > 0xA0 else 4


## To-hit adjustment for attacker am against target tm from spell effects.
func hit_bonus(am: PartyMember, tm: PartyMember) -> int:
	var b := 0
	if am.has_affect(EFFECT_BLESS):
		b += 1
	if am.has_affect(EFFECT_CURSE):
		b -= 1
	b += prayer(am)
	# Protection from Evil / Good (effects 8, 9, 0x2D, 0x2E; handler GAME.OVR 0xEFD2) takes 2 off
	# DS:0x6822 in category 0xB, which the attack (0x13D89) and a touch spell (0x279CA) run on
	# the target before the to-hit routine (0x2BBA1) writes a fresh d20 there: no effect on the
	# to-hit. Its +2 on a save (category 0xC, 0x2BC9A) stays (`save`). (Combat Chat 10, Player
	# 8's 2:20 0,14 seed 2468ace1: the ogre's d20 of 16 hits CEDRIC under it in the original.)
	if not OriginalBugs.on() and _protected_from(tm, am):
		b -= 2      # bug #13's fix (ORIGINAL'S BUGS off): evil (good) attackers -2 to hit
	if tm.has_affect(EFFECT_DISAPPEAR) or (tm.has_affect(EFFECT_INVISIBLE) and not _sees_invisible(am)):
		b -= 4
	if am.has_affect(EFFECT_BLIND):
		b -= 4
	if am.has_affect(EFFECT_BESTOW_CURSE):
		b -= 4
	return b


## Curse's Invisible handler (effect 25) takes the 4 off the roll only when the figure whose turn it is (the attacker,
## or the mover in a free attack) has no See Invisible (effect 24: Tyranthraxus, the black dragon, Dracandros, the
## rakshasas, the dark elf lords, the hell hounds, the Zhentrim cleric and mage); Pool's always takes it (Talonius'
## Curse and Pool v1.3 EffInvisible, read only; game.json see_invisible_hits). Seen: the finale traced in the original
## (Combat Chat 113, combat113 ty113a, draw 13169): Tyranthraxus' d20 of 3 hit the invisible NESSA (AC -1, his THAC0 1).
func _sees_invisible(am: PartyMember) -> bool:
	if not GameData.game().get("see_invisible_hits", false):
		return false
	var cur := am
	if c != null and c.active >= 0 and c.active < c.combatants.size():
		cur = c.combatants[c.active].who
	return cur.has_affect(EFFECT_SEE_INVISIBLE)


func _protected_from(tm: PartyMember, am: PartyMember) -> bool:
	var al := _alignment(am)
	if (tm.has_affect(EFFECT_PROT_EVIL) or _aura_10(tm, EFFECT_PROT_EVIL_10)) and al in EVIL:
		return true
	if (tm.has_affect(EFFECT_PROT_GOOD) or _aura_10(tm, EFFECT_PROT_GOOD_10)) and al in GOOD:
		return true
	return false


## Protection from Evil / Good 10' radius (45, 46) as the original's TriggerEffect runs it (both games: Talonius' Pool
## v1.3 and Curse fxengine.pas, read only): the figure's own, or in a fight any other figure's (either side) whose
## target list of range 1 from its cell reaches this one (as Prayer's, range 6: `prayer`). Seen: DOSBox mf151h (3.18's
## fanatics, the hold before draw 268): NESSA's save total DS:6FAC = 9 against Hold Person (d20 5, ring +3, two
## targets -1, +2 from DRAGONBAIT's effect 45 beside her; GAME.OVR 0x36313); ours had 7 and held her.
func _aura_10(tm: PartyMember, effect: int) -> bool:
	return tm.has_affect(effect) or _aura_from(tm, effect, 1) >= 0


## The first other figure, in combatant order, that carries `effect` and has `tm` within `reach` in sight (TriggerEffect's
## aura effects: Silence 21 and Protection 45/46 at 1, Prayer 49 at 6), or -1. A fallen or fled carrier reaches no one:
## going down takes its icon off the arena (size 0), and the range walk (BuildTargetList) starts from no cell for size 0
## (both games' TriggerEffect, PutOutOfPlayWithStatus, GetIconTileDelta: Talonius' Pool v1.3 and Curse, read only).
## Check 801 (3.16's mounds): ALWYN's Prayer after he fell gave NESSA +1 in ours (Combat Chat 152) and the end differed;
## skipping him again matches (Combat Chat 153).
func _aura_from(tm: PartyMember, effect: int, reach: int) -> int:
	if c == null:
		return -1
	var me := -1
	for j in c.combatants.size():
		if c.combatants[j].who == tm:
			me = j
	if me < 0:
		return -1
	var f: Dictionary = c.combatants[me]
	for j in c.combatants.size():
		var e: Dictionary = c.combatants[j]
		if j == me or e.down or e.get("fled", false) or not (e.who as PartyMember).has_affect(effect):
			continue
		if c.range_of(e, f) <= reach and c.clear_line(e, f).y == 1:
			return j
	return -1


## Whether a struck figure's Boots of Speed raise its AC (Silver Blades only: game.json speed_effect).
func speed_armour(tm: PartyMember) -> bool:
	var speed := int(GameData.game().get("speed_effect", -1))
	return speed >= 0 and tm.has_affect(SpecialAffects.own_id(speed))


## AC as spells leave it (Shield: no worse than 3).
func armour(tm: PartyMember, ac: int) -> int:
	if tm.has_affect(EFFECT_COUGH):
		# The cough's handler, last of the struck figure's category 11 (GAME.OVR 0x2B1E4), works the record out
		# again and makes its rear AC 2 worse (AC 10 at most, 0xF71D) and its AC the same (0xF744).
		ac = mini(tm.rear_ac + 2, 10)
	else:
		# Silver Blades' Boots of Speed (game.json speed_effect 74, its own id), a condition-11 handler: the struck figure's
		# record is worked out again, then both its ACs 2 better (Talonius' Silver Blades cbtacts.pas RollAttacks,
		# effhndlr.pas EffBootsOfSpeed, read only). Seen (Combat 177, DOSBox, Marcus' pets with save E's party, lab
		# combat177/m1.log): GARRET's record +0x1AB / +0x1AC 0x3F / 0x3D -> 0x41 / 0x3F before each roll at him; draw 176, a
		# MEDUSA's d20 of 16 (to-hit 47, 63 hits AC -3) AND MISSES.
		if speed_armour(tm):
			ac -= 2
		if tm.has_affect(EFFECT_BLIND):
			ac += 4
		if tm.has_affect(EFFECT_SHIELD):
			ac = mini(ac, 3)
		# Pools' dance 4 worse, Iron Skin 4 better (game.json ac_effects: own ids -> AC change; Talonius' Pools effhndlr.pas
		# EffDancing, EffIronSkin, in the defender's AC handlers after Blind, read only; Combat 248).
		var acfx: Dictionary = GameData.game().get("ac_effects", {})
		for k in acfx:
			if tm.has_affect(SpecialAffects.own_id(int(k))):
				ac += int(acfx[k])
	# Curse's Faerie Fire, last of condition 11 (Talonius' Curse effhndlr.pas EffFaerieFire, fxengine.pas, read only): the
	# stored AC (60 - AC) 2 higher, 60 at most, front and rear: the highlighted figure is harder to hit. Seen: Combat
	# Chat 116's pr116a, the original's draw 627 (TRAVIS's d20 of 13 at a highlighted ROYAL GUARD drew no damage; ours
	# hit, needing 13).
	if tm.has_affect(SpecialAffects.CURSE_FAERIE_FIRE):
		ac = ac - 2 if ac > 2 else 0
	return ac


## Silence at a figure's action start (both games' TriggerEffect for 21, first of the action-start handlers, before the
## cough: Talonius' Pool v1.3 and Curse fxengine.pas and effhndlr.pas EffSilence, read only): its own, or a figure's
## within 1 in sight (either side, no save: Silence 15' works as an aura round its carrier). "IS SILENCED" while it may
## still use an item this round, then no spell and no item for the rest of the round; a spell it is casting goes on.
## (Combat Chat 152, the Lead's lookups 2026-12-12 10:20: ours silenced the carrier alone, and only as it cast.)
func silence_turn(j: int) -> void:
	var cb: Dictionary = c.combatants[j]
	var m: PartyMember = cb.who
	if not m.has_affect(EFFECT_SILENCED) and _aura_from(m, EFFECT_SILENCED, 1) < 0:
		return
	if not cb.get("no_items", false):
		var was := c.fx_subject
		c.fx_subject = -1
		c.message.emit("%s IS SILENCED" % m.name)
		c.fx_subject = was
	cb.no_spells = true
	cb.no_items = true


## Effect 0x1E's handler (GAME.OVR 0xF6C0), run as Stinking Cloud's save is made (0x2AEEA) and at the
## coughing figure's turn start (category 15, 0x9AA3): "IS COUGHING" while it may still use an item this round
## (combat byte +2, set each round 0x127FB), then no spell (+1) and no item (+2) for the rest of the round; a
## spell it is casting goes on (+0 stays). Its AC part is in armour(). Read in the code (Combat Chat 33); the
## made save's "STARTS TO COUGH" and not helpless seen in the original (the spell lab, 27 saves vs kobolds).
func cough(j: int) -> void:
	var cb: Dictionary = c.combatants[j]
	if not cb.get("no_items", false):
		# No sparkles on this line, even straight after STARTS TO COUGH (the sparkles come with the add-effect
		# routine, START.EXE 0x2B8B, before the handler prints it; DOSBox sc_troll5, Combat Chat 53: the
		# troll's sparkles with STARTS TO COUGH, none while IS COUGHING shows; ours had them on both).
		var was := c.fx_subject
		c.fx_subject = -1
		c.message.emit("%s IS COUGHING" % cb.who.name)
		c.fx_subject = was
	cb.no_spells = true
	cb.no_items = true


func damage_after(am: PartyMember, dmg: int) -> int:
	if am.has_affect(EFFECT_ENFEEBLED):
		dmg -= dmg / 4
	return dmg


## A weapon's hit on a figure with mirror images (Combat Chat 6): the original's effect 0x1C
## handler (GAME.OVR 0xF61B) runs after the to-hit and damage dice and rolls d(images + 1), but
## only takes an image when a spell is being cast (DS:0x681B, the spell's id, above 0; 0x6820 0),
## so a blow always lands on the figure (2:9's MUs, `orig_A_mu29`: d20, d10, then the d5).
## Returns whether an image took the blow: never with ORIGINAL'S BUGS on (the original's bug #14,
## docs/original-bugs.md); off, a die above 1 strikes an image, which vanishes (AD&D 1e), as a spell's.
func image_die(tm: PartyMember) -> bool:
	var a := _affect(tm, EFFECT_MIRROR)
	if a.is_empty():
		return false
	var images: int = int(a.value)    # the power byte holds the count (0xF61B)
	var d := c.roll(1, images + 1, "%s's images" % tm.name)
	if OriginalBugs.on() or d <= 1:
		return false
	images -= 1
	SpecialAffects.attack_cancelled()    # EffMirrorImage's NullifyAttack (Silver's stale effect)
	c.message.emit("%s LOST AN IMAGE" % tm.name)
	if images <= 0:
		tm.affects.erase(a)
	else:
		a.value = images
	return true


## Spell handlers that mark their targets as an area's (DS:0x6820 = 1 first thing: GAME.OVR 0x28533
## Sleep, 0x28B29 Stinking Cloud, 0x29087 (36), 0x2939D (41, 46), 0x29683 Fireball and the Necklace's).
const AREA_HANDLERS := [21, 34, 36, 41, 46, 47, 64]


## Magic damage on a figure with mirror images (Combat Chat 21): effect 0x1C's handler (GAME.OVR 0xF61B)
## is the last of the magic damage list (category 6, dispatched by the damage routine 0x2C22E before a
## save halves it). It rolls d(images + 1) every time; above 1 an image takes the spell instead (LOST AN
## IMAGE, no damage, the last image ends the effect) only when the spell was aimed at picked figures:
## DS:0x6820 is 0 there and 1 for an area's aim (0x14A00, 0x14AC0) or the handlers above.
func image_takes_it(tm: PartyMember, id: int) -> bool:
	var a := _affect(tm, EFFECT_MIRROR)
	if a.is_empty():
		return false
	var images: int = int(a.value)    # the power byte holds the count (0xF61B)
	if c.roll(1, images + 1, "%s's images" % tm.name) <= 1:
		return false
	if aim_kind(id) == "area" or id in AREA_HANDLERS:
		return false
	images -= 1
	SpecialAffects.attack_cancelled()    # EffMirrorImage's NullifyAttack (Silver's stale effect)
	c.message.emit("%s LOST AN IMAGE" % tm.name)
	if images <= 0:
		tm.affects.erase(a)
	else:
		a.value = images
	return true


## A blow, a shot or a cast makes its maker visible: Invisibility (0x19) only. Disappearance (0x47, the Dust) stays
## (Pool v1.3 and Curse RemoveInvisibility, Talonius' rebuilds, read only; seen in Curse, Combat Chat 101: MARK and
## MATHEW, dusted, struck bar patrons three times and kept effect 71 in memory after each blow).
func reveal(m: PartyMember) -> void:
	var a := _affect(m, EFFECT_INVISIBLE)
	if not a.is_empty():
		m.affects.erase(a)


## Moves and attacks at the start of a round, after Haste and Slow.
func adjust_round(entry: Dictionary) -> void:
	var m: PartyMember = entry.who
	if m.has_affect(EFFECT_HASTE):
		entry.moves *= 2      # (attacks: Combat.speed_half, before the round's rounding)
		haste_mark(m)
	if m.has_affect(EFFECT_SLOW):
		entry.moves /= 2


## Haste's handler (GAME.OVR 0xF8A6) the first time it runs on a figure: bit 0x10 of the power, "AGES", a year on
## record +0x30.
func haste_mark(m: PartyMember) -> void:
	var h := _affect(m, EFFECT_HASTE)
	if not h.is_empty() and (int(h.value) & 0x10) == 0:
		h.value = int(h.value) + 0x10
		c.message.emit("%s AGES" % m.name)
		if m.raw.size() > 0x31:
			m.raw.encode_u16(0x30, m.raw.decode_u16(0x30) + 1)


## A round passes for every effect on the field.
func tick() -> void:
	var people: Array = []
	var berserk: Array[int] = []
	var feared: Array[int] = []
	var fear_id := int(GameData.game().get("fear_effect", -1))
	for k in c.combatants.size():
		if c.combatants[k].get("aside_body", false):
			continue     # its clock runs with the aside ones' (main.gd, after the fight)
		people.append(c.combatants[k].who)
		if (c.combatants[k].who as PartyMember).has_affect(SpecialAffects.CURSE_BERSERK):
			berserk.append(k)
		if fear_id > 0 and (c.combatants[k].who as PartyMember).has_affect(fear_id):
			feared.append(k)
	var ch_ends := c.ch_clocks()     # Champions' aurak's clocks with their end handlers
	# Silver Blades' delayed blasts: the effects (100) on their casters before the clock, to see which run out.
	var blast_fx := {}
	var blast_id := SpecialAffects.own_id(int((GameData.game().get("delayed_blast", {}) as Dictionary).get("effect", 100)))
	for k in c.combatants.size():
		if not (c.combatants[k].get("blasts", []) as Array).is_empty():
			blast_fx[k] = (c.combatants[k].who as PartyMember).affects.filter(func(a): return int(a.effect) == blast_id)
	SpellCaster.pass_time(people, 1)
	for k in blast_fx:
		for a in blast_fx[k]:
			if not (c.combatants[k].who as PartyMember).affects.has(a):
				blast_goes_off(k, int(a.value) >> 4)
	for k in feared:
		# Curse's effect 142 (Fear, a confusion's RUNS AWAY) ends (content game.json fear_effect; Talonius' Curse
		# effhndlr.pas EffFear, removed, read only): a control byte of 0xB3 back to 0 with quick fight off, and the
		# figure no longer forced to flee. (Combat Chat 152, 3.16 A8FD: FAELAR, run away and then confused, kept 0xB3
		# after 142 ended and picked a spell at draw 2949; the original drew the weighing's d7 and picked none.)
		var f: Dictionary = c.combatants[k]
		var fm: PartyMember = f.who
		if not fm.has_affect(fear_id):
			if fm.morale == 0xB3:
				SpellCaster.set_control(fm, 0)
				f.quick = false
			f.turned_undead = false
	for k in berserk:
		var f: Dictionary = c.combatants[k]
		var fm: PartyMember = f.who
		if not fm.has_affect(SpecialAffects.CURSE_BERSERK) and f.has("berserk_team"):
			# 137's end (EffConfusedBerserk, removed): the side back from its power; a 0xB3 control byte back to 0.
			f.team = int(f.berserk_team)
			f.erase("berserk_team")
			if fm.morale == 0xB3:
				SpellCaster.set_control(fm, 0)
	_cloud_time()
	_killcloud_time()
	c.acid_time()     # Champions' kapaks' pools whose clock (80 on the kapak) ran out
	c.ch_clocks_ended(ch_ends)


## A figure's line through the original's PrintNameStringAnim with its effect flag (both games: Talonius' Pool v1.3
## chardisp.pas and Curse charhlp.pas, effhndlr.pas Confusion and Sticks to Snakes, read only): the effect's sparkles on
## that figure and sound 4 (combat_screen.gd _effect_line), not a plain line.
func _own_line(j: int, text: String) -> void:
	var was := c.fx_subject
	c.fx_subject = j
	c.message.emit(text)
	c.fx_subject = was


## Curse's Confusion at figure i's turn (Talonius' Curse effhndlr.pas EffConfusion and EffConfusedBerserk, combat.pas
## CreatureAction's condition 21, read only; Combat Chat 94): a d100: 1-10 the confusion ends and the figure runs away
## (as Fear: turned, quick, a player character's control 0xB3, its target dropped; effect 142 for 10, "RUNS AWAY", the
## add's blocks may refuse it); 11-60 "IS CONFUSED" and its turn ends; 61-80 "GOES BERSERK": effect 137 for 1 with its
## side as power (refused or not, the handler runs): quick, control 0xB3 (0xB2 for an NPC), its target the nearest
## figure, its side that figure's enemy, till 137 ends (tick); 81-100 "IS ENRAGED" and it acts. Then a save vs spells
## at -2 ends the confusion. Returns true when the turn is over.
func confusion_turn(i: int) -> bool:
	var f: Dictionary = c.combatants[i]
	var tm: PartyMember = f.who
	var r := c.roll(1, 100, "%s's confusion" % tm.name)
	var over := false
	if r <= 10:
		_drop_affect(tm, SpecialAffects.CURSE_CONFUSED)
		f.turned_undead = true
		f.quick = true
		if tm.morale <= 0x7F:
			SpellCaster.set_control(tm, 0xB3)
		f.target = -1
		# The run's fear effect: Curse's 142, Silver Blades' own 111 (game.json fear_effect; Talonius' Silver Blades
		# effhndlr.pas EffConfusion, read only).
		var run_fx := int(GameData.game().get("fear_effect", 142))
		if resists(tm, run_fx):
			c.message.emit("%s IS UNAFFECTED" % tm.name)
		else:
			SpellCaster.add_affect(tm, run_fx, 82, 10, 0)
			_own_line(i, "%s RUNS AWAY" % tm.name)
	elif r <= 60:
		_own_line(i, "%s IS CONFUSED" % tm.name)
		f.init = 0
		f.pending = {}
		f.guarding = false
		f.moves = 0
		over = true
	elif r <= 80:
		if resists(tm, SpecialAffects.CURSE_BERSERK):
			c.message.emit("%s IS UNAFFECTED" % tm.name)
		else:
			SpellCaster.add_affect(tm, SpecialAffects.CURSE_BERSERK, 82, 1, int(f.team))
			f["berserk_team"] = int(f.team)
			_own_line(i, "%s GOES BERSERK" % tm.name)
		f.quick = true
		# The control byte is the record's +0x84: ours' morale holds it for a monster too (its npc stays 0), so a
		# monster's 0xFF becomes 0xB2 and keeps its step roll after the berserk ends (Combat Chat 131: DOSBox, the Pit's
		# giant slugs, seed 11111111, draw 691: the slug NESSA's Confusion had sent berserk rolled at OVR:0c4ba; ours,
		# reading npc, left it 0 and stepped without the roll).
		SpellCaster.set_control(tm, 0xB3 if tm.morale <= 0x7F or tm.morale == 0xB3 else 0xB2)
		var others: Array[int] = []
		for k in c.combatants.size():
			if k != i and not c.combatants[k].down:
				others.append(k)
		c._by_distance(f, others, true)
		if not others.is_empty():
			f.target = others[0]
			f.team = 1 - int(c.combatants[others[0]].team)
	else:
		_own_line(i, "%s IS ENRAGED" % tm.name)
	if save(tm, 4, -2, null):
		_drop_affect(tm, SpecialAffects.CURSE_CONFUSED)
	return over


func _drop_affect(m: PartyMember, effect: int) -> void:
	for a in m.affects:
		if int(a.effect) == effect:
			m.affects.erase(a)
			break


# --- Stinking Cloud's cloud ---------------------------------------------------------------
# (Combat Chat 34; GAME.OVR 0x28B29, read in the code, the area seen in the spell lab: the hand-cast Stinking
# Cloud on the Slums orcs, replayed in ours, took one save where ours took two, a HOLD dump at the save.)
# The spell lays a cloud on four cells: the aim point and the steps E, SE and S of it (DS:0x290E: directions
# 8, 2, 3, 4), each cell whose ground can be walked (DS:0x2744 cost under 0xFF); their ground becomes 0x1E
# (picture 38) and the old ground is kept. Its clock is an effect 0x28 on the caster lasting the caster's level
# in rounds (0x2BD3C); when it runs out the ground comes back. A figure standing in the cloud saves vs poison
# (0x2B9D1) when the cloud is laid (the four cells in that order), at each round's start (0xA0CE, figure by
# figure, after category 0x13) and after each step into it (0xA4ED, 0xB6E2), unless it already has effect 0x1E,
# 0x1F, 0x20, 0x6F or 0x7D: failed, nausea (0x1F) d4+1 rounds; made, effect 0x1E, the cough.
const CLOUD_STEPS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
static var CLOUD_GROUND := 38     # ground 0x1E's picture (Silver Blades: game.json arena_pictures, set in _init)
const CLOUD_SPARED := [0x1E, 0x1F, 0x20, 0x6F, 0x7D]
var clouds: Array = []            # {cells: Array[Vector2i], under: Array[int], rounds: int}


func _lay_cloud(i: int, cell: Vector2i, lvl: int) -> void:
	if c.curse_view():
		c.view_scroll(cell, 255)     # SpellStinkingCloud / SpellCloudkill centre on the aim (magic.pas)
	var cl := {"cells": [] as Array[Vector2i], "under": [], "rounds": maxi(lvl, 1), "ul": cell,
			"exists": [false, false, false, false], "by": c.combatants[i].who}
	var who: Array[int] = []
	for di in CLOUD_STEPS.size():
		var d: Vector2i = CLOUD_STEPS[di]
		var p: Vector2i = cell + d
		if c.field == null or not c.field.in_bounds(p.x, p.y):
			continue
		var t: int = c.field.tile(p.x, p.y)
		if t == CLOUD_GROUND:
			# Already under a cloud (0x28CDB): the ground kept is the older cloud's.
			for o in clouds:
				var k: int = (o.cells as Array).find(p)
				if k >= 0:
					t = int(o.under[k])
		elif not c.field.walkable(p.x, p.y) and t != _body_ground:
			continue
		cl.exists[di] = true
		cl.cells.append(p)
		cl.under.append(t)
		var j := c.occupant(p)
		if j >= 0 and not j in who:
			who.append(j)
	for p in cl.cells:
		c.field.cells[p.y * Battlefield.WIDTH + p.x] = CLOUD_GROUND
	# Curse (game.json cloud_clock_effect; Talonius' Curse magic.pas SpellStinkingCloud, read only; Combat Chat 117): the
	# cloud's clock is a record on the caster, effect 40, the caster's level in minutes, power the level + 16 x the
	# caster's clouds counted over the list but its newest node; the fight's end takes off only the first such record,
	# so a second cloud's stays (DOSBox, check 794: AKABAR's two clouds, 40/4/5 in the original's save after the fight).
	var clock := int(GameData.game().get("cloud_clock_effect", 0))
	if clock > 0:
		var who_cast: PartyMember = c.combatants[i].who
		var mine := 0
		for k in clouds.size() - 1:
			if clouds[k].get("caster") == who_cast:
				mine += 1
		who_cast.affects.append({"effect": clock, "spell": 0, "minutes": maxi(lvl, 1),
				"value": (maxi(lvl, 1) + 16 * mine) & 0xFF, "end": 1})
		cl["caster"] = who_cast
	if not (cl.cells as Array).is_empty():
		clouds.append(cl)
	# GAME.OVR 0x28ECF-0x28F09: with the four cells laid, "<caster> Creates a noxious cloud" on row 10 (0xBA:0x16EC;
	# the string at 0x28B11), the view centred on the aim (0x3E0:0x52 with margin 0xFF) and drawn again, the cloud now
	# in it, and the Delay; then the saves (DOSBox, Combat Chat 65: sc_orc1 at speed 6, BAKSHI / CREATES A / NOXIOUS
	# CLOUD on the field as it was, then the cloud with the view on the aimed orc; ours drew it before the flight).
	c.cloud_shows.append({"aim": cell, "cells": cl.cells.duplicate(), "under": cl.under.duplicate()})
	var was := c.fx_subject
	c.fx_subject = -1
	c.message.emit("%s CREATES A NOXIOUS CLOUD" % c.combatants[i].who.name)
	c.fx_subject = was
	for j in who:
		cloud_save(j, c.combatants[i].who)


## A figure in the cloud saves (GAME.OVR 0x2B9D1), unless already coughing or sick. `by`: the figure whose
## turn it is (Protection from Evil against an evil caster). `_stepping`: a step into the cloud (the figure's own turn).
func cloud_save(j: int, by: PartyMember = null, _stepping := false) -> void:
	var was := c.fx_subject
	c.fx_subject = j        # its lines are its own (the add-effect's sparkles go on it)
	if SpecialAffects.curse_magic_resistance():
		var m := _cloud_stand_in(c.combatants[j].cell)
		_cloud_level = level_of(m, _resolving) if _resolving > 0 else _no_spell_level(m)
	_cloud_save(j, by)
	_cloud_level = -2
	c.fx_subject = was


## Curse: the figure that stands in as the current character while a cloud's nausea or cough is added, whose caster
## level sets magic resistance's chance (Talonius' Curse fxengine.pas ConsiderTerrainEffects and FindCreatureAtCell,
## read only): the clouds oldest first, each tested with the direction table read one entry on (E, SE, S, then the
## cell itself: the next table's first byte) against the flags the spell wrote in its own order (the cell, E, SE, S);
## the first cloud matched gives its caster, none the party's first member. So a cloud with its S square on a wall
## never finds the figure on its aimed corner (SE wall: the S square's; E wall: the SE square's). DOSBox (Combat Chat
## 140): 5.53's main force of drow, dice 22222222, held at draw 170: NESSA's cloud at 27,14 (27,15 and 28,15 wall): the
## drow fighter at 28,14 resisted at 43 (NESSA, magic-user 11: 50), the cleric at 27,14 at 73 (ALWYN, a cleric:
## magic-user level 0, 105) and kept the spell it was casting.
const CLOUD_FIND_STEPS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0)]


func _cloud_stand_in(cell: Vector2i) -> PartyMember:
	for o in clouds:
		if not o.has("ul"):
			continue
		for k in 4:
			if o.exists[k] and (o.ul as Vector2i) + CLOUD_FIND_STEPS[k] == cell:
				return o.by
	return c.combatants[0].who


var _cloud_level := -2      # the stand-in's caster level while a cloud's effect is added (-2: none)


func _cloud_save(j: int, by: PartyMember) -> void:
	var e: Dictionary = c.combatants[j]
	if e.down:
		return
	var t: PartyMember = e.who
	var inside := false
	for p in c.cells(e):
		if c.field != null and c.field.tile(p.x, p.y) == CLOUD_GROUND:
			inside = true
	if not inside:
		return
	# Curse (game.json curse_stink; Talonius' Curse fxengine.pas ConsiderTerrainEffects, read only; Combat Chat 103)
	# spares the sick, the animated and 111/125 but not the coughing: a coughing figure that steps in saves again.
	var own_spared: Dictionary = GameData.game().get("stink_spared", {})
	if not own_spared.is_empty():
		# Silver Blades (game.json stink_spared; Talonius' Silver Blades fxengine.pas ConsiderTerrainEffects, read only):
		# the sick (31) and 99 only, and a record byte's flag (0xF2, or targetFlags 0x15E bit 3: the iron golem, the
		# dreadlord, the otyughs); the coughing save again (DOSBox, Combat Chat 181: a BC TROOPER stepping through two
		# cloud squares STARTS TO COUGH twice).
		for fx in own_spared.get("effects", []):
			if t.has_affect(SpecialAffects.own_id(int(fx))):
				return
		var g: PackedByteArray = t.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		for pair in own_spared.get("bytes", []):
			if int(pair[0]) < g.size() and (g[int(pair[0])] & int(pair[1])) != 0:
				return
	else:
		for fx in CLOUD_SPARED:
			if t.has_affect(fx) and not (fx == EFFECT_COUGH and GameData.game().get("curse_stink", false)):
				return
	# Either effect goes on through the add-effect routine (0x2C540: the resistances, an elf's or half-elf's d100;
	# Combat Chat 34, the spell lab's sco2: BAKSHI in his own cloud), then its handler runs at once (0x2AEEA).
	if save(t, 0, 0, by):
		# Champions (game.json cough_d4; GAME.OVR 0x34E5A): the cough's rounds are 1d4+1, drawn before the add.
		var cough_rounds := c.roll(1, 4, "cough") + 1 if GameData.game().get("cough_d4", false) else 1
		# A made save (GAME.OVR 0x2BAA1) adds effect 0x1E, "starts to cough", for a round: see cough() (Combat
		# Chat 33; the message seen in the original).
		# The add-effect routine tests the resistances first and prints "IS UNAFFECTED" instead of the effect's words when
		# they block it (both games' AddEffectWithMessage: Talonius' Pool v1.3 and Curse fxengine.pas, read only). P195
		# (Combat Chat 152): a drow mage resisted, ours still printed STARTS TO COUGH (the coughing then cast).
		if resists(t, -1, EFFECT_COUGH):
			c.message.emit("%s IS UNAFFECTED" % t.name)
			return
		c.message.emit("%s STARTS TO COUGH" % t.name)
		# Power 0xFF for both (GAME.OVR 0x2BAFD; seen in the spell matrix, Combat Chat 42): Dispel Magic passes them over.
		SpellCaster.add_affect(t, EFFECT_COUGH, 34, cough_rounds, 0xFF)
		cough(j)
		return
	var sick := c.roll(1, 4, "nausea") + 1
	if resists(t, -1, EFFECT_HELPLESS):
		c.message.emit("%s IS UNAFFECTED" % t.name)
		return
	c.message.emit("%s CHOKES AND GAGS FROM NAUSEA" % t.name)
	SpellCaster.add_affect(t, EFFECT_HELPLESS, 34, sick, 0xFF)
	# ... and runs the effect's handler at once (0x2BB30: 0x2AEEA with 0x1F), the held figure's turn end
	# (0xFF9A -> 0xBA:0x2637): guard and spell gone, and no turn left this round (Combat Chat 34: the Slums
	# orc made sick by the cloud was not picked again that round in the original; ours gave it its turn).
	# EndActions also empties its movement (Pool v1.3 and Curse charhlp.pas EndActions, read only; seen in Curse, DOSBox:
	# Player 123's p123b0, draws 11906-11909: a margoyle stepping in at 26,9 made sick drew its next step's d100 and
	# stepped no more; ours walked on to NESSA, Combat Chat 105).
	e.guarding = false
	e.pending = {}
	e.init = 0
	e.moves = 0


## Each round's start: every figure standing in a cloud saves (0xA0CE).
func cloud_round() -> void:
	if clouds.is_empty():
		return
	for j in c.combatants.size():
		cloud_save(j)


# --- Curse's Cloudkill (Combat Chat 102) ----------------------------------------------------
# (Talonius' Curse magic.pas SpellCloudkill, fxengine.pas ConsiderTerrainEffects, cbtmap.pas ProbeDirection, combat.pas
# EndOfRound, combatai.pas AiCanStep, effhndlr.pas EffClearCloudkill, read only.) The cloud covers the aim square and the
# eight round it (cloudkillDirections: 8, then 0-7: N, NE, E, SE, S, SW, W, NW), each square whose ground can be walked;
# their ground becomes terrain 28 (picture 36), the old ground kept. Its clock is effect 91 on the caster for the
# caster's level in rounds. A figure standing in it when it is laid (once for each of the nine squares it stands on), at
# each round's end (every figure, whatever Stinking Cloud's flag) and after each step: highest level (record 0x73) 0-4
# "IS POISONED" and "IS KILLED"; 5 the same unless it saves vs poison at -4; 6 unless it saves at +0; 7 and up nothing.
# The computer won't step into it below level 7 (AiCanStep: cost over the movement) unless it holds effect
# 129, 111, 133 or 125 or is turned. Not yet: Dispel Magic on a Cloudkill (magic.pas 1749).
const KILLCLOUD_STEPS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0),
		Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
static var KILLCLOUD_GROUND := 36  # terrain 28's picture (as CLOUD_GROUND)
var killclouds: Array = []        # {cells: Array[Vector2i], under: Array[int], rounds: int}


func _lay_killcloud(i: int, cell: Vector2i, lvl: int) -> void:
	if c.curse_view():
		c.view_scroll(cell, 255)     # SpellStinkingCloud / SpellCloudkill centre on the aim (magic.pas)
	var cl := {"cells": [] as Array[Vector2i], "under": [], "rounds": maxi(lvl, 1)}
	var who: Array[int] = []
	for d in KILLCLOUD_STEPS:
		var p: Vector2i = cell + d
		if c.field == null or not c.field.in_bounds(p.x, p.y):
			continue
		var j := c.occupant(p)
		if j >= 0:
			who.append(j)          # once for each square (a large figure is tried for each of its squares)
		var t: int = c.field.tile(p.x, p.y)
		if t == KILLCLOUD_GROUND or t == CLOUD_GROUND:
			for o in killclouds + clouds:
				var k: int = (o.cells as Array).find(p)
				if k >= 0 and int(o.under[k]) != KILLCLOUD_GROUND and int(o.under[k]) != CLOUD_GROUND:
					t = int(o.under[k])
					break
		elif not c.field.walkable(p.x, p.y):
			continue
		cl.cells.append(p)
		cl.under.append(t)
	for p in cl.cells:
		c.field.cells[p.y * Battlefield.WIDTH + p.x] = KILLCLOUD_GROUND
	if not (cl.cells as Array).is_empty():
		killclouds.append(cl)
	c.cloud_shows.append({"aim": cell, "cells": cl.cells.duplicate(), "under": cl.under.duplicate()})
	var was := c.fx_subject
	c.fx_subject = -1
	c.message.emit("%s CREATES A POISONOUS CLOUD" % c.combatants[i].who.name)
	c.fx_subject = was
	for j in who:
		killcloud_check(j)


## Pools' Blade Barrier (game.json blade_barrier; Combat 248; Talonius' Pools magic.pas SpellStinkingCloud's 101 and
## fxengine.pas ConsiderTerrainEffects / CountDownAreaEffects, combatai.pas, read only): four squares from the aim (the
## aim, then E, SE, S), each whose ground can be walked, for three times the caster's level in rounds. Whoever stands in
## it as it is laid saves vs spells, the save keeping it whole; at each round's end and after each step there is no save:
## spell resistance (the record's byte, as pools_kill's) turns the blades away, else IS CUT BY KNIVES and 8d8 FROM
## MAGIC. The computer won't step into it unless turned. Its ground keeps its own picture: the screen draws the
## barrier's sprite over it (combat_screen.gd). DOSBox (lab combat248, the Palace finale, ALWYN's on himself): the four
## rings at 26,12 27,12 27,13 26,13 (o_bb3 k01); at the next round's ends HALDOR 43 -> 0 (o_bb5) and ALWYN TAKES 36
## POINTS OF DAMAGE FROM MAGIC, IS KILLED (o_bb6 at 988.9 and 989.0; the lab's text speed left IS CUT BY KNIVES no
## frame).
const BARRIER_STEPS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
var barriers: Array = []         # {cells: Array[Vector2i], rounds: int, owner: int, lvl: int}


func _lay_barrier(i: int, cell: Vector2i, lvl: int, cfg: Dictionary) -> void:
	if c.curse_view():
		c.view_scroll(cell, 255)
	var b := {"cells": [] as Array[Vector2i], "rounds": maxi(lvl, 1) * int(cfg.get("rounds_per_level", 3)),
			"owner": i, "lvl": lvl, "id": int(cfg.get("id", 101))}
	var who: Array[int] = []
	for d in BARRIER_STEPS:
		var p: Vector2i = cell + d
		if c.field == null or not c.field.in_bounds(p.x, p.y):
			continue
		var j := c.occupant(p)
		if j >= 0 and not who.has(j):
			who.append(j)
		if c.field.walkable(p.x, p.y) or in_killcloud(p) or c.field.tile(p.x, p.y) == CLOUD_GROUND:
			b.cells.append(p)
	if not (b.cells as Array).is_empty():
		barriers.append(b)
	for j in who:
		barrier_check(j, true)


## Is cell `p` inside a Blade Barrier?
func in_barrier(p: Vector2i) -> bool:
	for b in barriers:
		if p in (b.cells as Array):
			return true
	return false


## ConsiderTerrainEffects' Blade Barrier half for figure j (its own square), `allow_save` only as the barrier is laid.
func barrier_check(j: int, allow_save: bool) -> void:
	if barriers.is_empty():
		return
	var e: Dictionary = c.combatants[j]
	if e.down:
		return
	var here: Dictionary = {}
	for b in barriers:
		if e.cell in (b.cells as Array):
			here = b
			break
	if here.is_empty():
		return
	var cfg: Dictionary = GameData.game().get("blade_barrier", {})
	var t: PartyMember = e.who
	var rec: PackedByteArray = t.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var ra := int(cfg.get("resist_at", -1))
	var resist: int = rec[ra] if ra >= 0 and rec.size() > ra else 0
	if resist > 0 and c.roll(1, 100, "%s resists" % t.name) <= ((resist + 5 * (11 - int(here.lvl))) & 0xFF):
		return
	if allow_save and save(t, 4, 0, null):
		return
	var was := c.fx_subject
	c.fx_subject = j
	c.message.emit("%s %s" % [t.name, String(cfg.get("words", "IS CUT BY KNIVES"))])
	c.fx_subject = was
	var owner := int(here.owner)
	if owner < 0 or owner >= c.combatants.size():
		owner = j
	_damage(owner, int(here.id), j, c.roll(8, 8, "blade barrier"), 8, false, true)


## The round's end (combat.pas EndOfRound): the barriers' clocks first (CountDownAreaEffects: one at 1 goes, "THE AIR
## CLEARS A LITTLE..."), then every figure in one, in list order.
func barrier_round() -> void:
	if barriers.is_empty():
		return
	var keep: Array = []
	for b in barriers:
		if int(b.rounds) <= 1:
			continue
		b.rounds = int(b.rounds) - 1
		keep.append(b)
	if keep.size() < barriers.size():
		barriers = keep
		c.message.emit("THE AIR CLEARS A LITTLE...")
	for j in c.combatants.size():
		barrier_check(j, false)


## Would the computer balk at a step onto `cells` (AiCanStep: the barrier's cost over the movement unless turned)?
func barrier_balks(cells: Array, turned: bool) -> bool:
	if barriers.is_empty() or turned:
		return false
	for p in cells:
		if in_barrier(p):
			return true
	return false


## Is cell `p` under a Cloudkill?
func in_killcloud(p: Vector2i) -> bool:
	for cl in killclouds:
		if p in (cl.cells as Array):
			return true
	return false


## ConsiderTerrainEffects' Cloudkill half for figure j (a figure on the field, not down).
func killcloud_check(j: int) -> void:
	if killclouds.is_empty():
		return
	var e: Dictionary = c.combatants[j]
	if e.down:
		return
	var inside := false
	for p in c.cells(e):
		if in_killcloud(p):
			inside = true
	if not inside:
		return
	var t: PartyMember = e.who
	var lvl: int = t.raw[0x73] if t.raw.size() > 0x73 else 0
	var dies := false
	if lvl <= 4:
		dies = true
	elif lvl == 5:
		dies = not save(t, 0, -4, null)
	elif lvl == 6:
		dies = not save(t, 0, 0, null)
	if not dies:
		return
	var was := c.fx_subject
	c.fx_subject = j
	c.message.emit("%s IS POISONED" % t.name)
	SpellCaster.add_affect(t, SpecialAffects.POISONED, 0, 0, 0xFF)
	c._ray_kill(j, PartyMember.STATUS_DEAD, "IS KILLED")
	c.fx_subject = was


## The round's end: every figure in a Cloudkill (combat.pas EndOfRound, the list in order).
func killcloud_round() -> void:
	if killclouds.is_empty():
		return
	for j in c.combatants.size():
		killcloud_check(j)


## Would the computer balk at a step onto `cells` (AiCanStep's terrain-28 test)?
func killcloud_balks(m: PartyMember, cells: Array, turned: bool) -> bool:
	if killclouds.is_empty() or turned:
		return false
	var near := false
	for p in cells:
		if in_killcloud(p):
			near = true
	if not near:
		return false
	var lvl: int = m.raw[0x73] if m.raw.size() > 0x73 else 0
	if lvl >= 7:
		return false
	for fx in [129, 111, 133, 125]:
		if m.has_affect(SpecialAffects.own_id(fx)):     # 129 and 133 are Curse's own (OWN + id)
			return false
	return true


## The Cloudkills' clocks (the caster's effect 91): one whose time is up gives its ground back ("THE AIR CLEARS A
## LITTLE..."); a square another cloud still covers stays cloud.
func _killcloud_time() -> void:
	var keep: Array = []
	var gone: Array = []
	for cl in killclouds:
		cl.rounds = int(cl.rounds) - 1
		if int(cl.rounds) > 0:
			keep.append(cl)
		else:
			gone.append(cl)
	killclouds = keep
	for cl in gone:
		c.message.emit("THE AIR CLEARS A LITTLE...")
		for k in (cl.cells as Array).size():
			var p: Vector2i = cl.cells[k]
			if not in_killcloud(p) and c.field.tile(p.x, p.y) == KILLCLOUD_GROUND:
				c.field.cells[p.y * Battlefield.WIDTH + p.x] = int(cl.under[k])


## The clouds' clocks (the caster's effect 0x28): a cloud whose time is up gives its ground back.
func _cloud_time() -> void:
	var keep: Array = []
	var gone: Array = []
	for cl in clouds:
		cl.rounds = int(cl.rounds) - 1
		if int(cl.rounds) > 0:
			keep.append(cl)
		else:
			gone.append(cl)
	clouds = keep
	for cl in gone:
		for k in (cl.cells as Array).size():
			var p: Vector2i = cl.cells[k]
			# A cell another cloud still covers stays cloud (Combat Chat 34, the spell lab's Stinking Cloud on 2:20's
			# trolls, cast three rounds running on the same squares: the original's ogre and troll saved again at
			# each round's start; ours gave the ground back when the first cloud ran out).
			var still := false
			for o in clouds:
				if p in (o.cells as Array):
					still = true
			if not still and c.field.tile(p.x, p.y) == CLOUD_GROUND:
				c.field.cells[p.y * Battlefield.WIDTH + p.x] = int(cl.under[k])


## Saving throw for `m` against save type `kind` (0..4), with `bonus`; `caster` for
## Protection from Evil/Good.
func save(m: PartyMember, kind: int, bonus: int, caster: PartyMember) -> bool:
	var made := _save_roll(m, kind, bonus, caster)
	c.note_save(m, kind, made)     # P202: the message log's line only
	return made


func _save_roll(m: PartyMember, kind: int, bonus: int, caster: PartyMember) -> bool:
	var d := c.roll(1, 20, "%s saves" % m.name)
	if d == 1 or dancing(m):
		return false
	if d == 20:
		return true
	# The readied items' save bonus (the record's saveBonus, both games: Talonius' Pool v1.3 and Curse RollSavingThrow,
	# read only; main chat 201's request: Curse's check 757, NESSA's Ring of Prot. +3 outside a fight).
	d += bonus + m.item_save
	if m.has_affect(EFFECT_SHIELD):
		d += 1
	d += prayer(m)
	d += luck_save(m)
	if caster != null and _protected_from(m, caster):
		d += 2
	d += racial_save_bonus(m, kind)
	if m.has_affect(EFFECT_BLIND) or m.has_affect(EFFECT_BESTOW_CURSE):
		d -= 4
	var need: int = m.saves[kind] if kind < m.saves.size() else 20
	# The total is a byte (both games): below 0 it wraps to 252-255 and the save is made (Combat Chat 112).
	return d < 0 or d >= need


## A save's condition-12 handlers outside a fight (an ECL DAMAGE's save), both games (Pool v1.3 and Curse
## RollSavingThrow, run only when the d20 is neither 1 nor 20; EffShield, EffBlind, EffBestowCurse; Talonius,
## read only): returns what they add to the roll (Shield +1, Blind -4, Bestow Curse -4) and leaves the record's AC
## as they do: Shield no worse than 3, then Blind 4 worse (front and rear). The AC stays so until the member's next
## recalculate (the original's RecalcStats: the treasure screen, VIEW, a shop...). Seen: check 741, the Cave's gas
## trap (DAMAGE 192,1,12,0,3): blind DURGIN's AC 8 on the damage page and the next, 4 on the treasure screen (main
## chat 199's frames a8, a9, a11). In a fight the original recomputes the defender before each attack, so ours
## keeps those AC changes in armour() there.
## Prayer (effect 49) is on the same list in both games (EffPrayer: +1 to a carrier on the prayer's side; outside a
## fight only the carrier's own effect runs, no aura). Combat Chat 155, DOSBox tt11111111 (6.66's doorway, DAMAGE
## 192,3,10,0,1, draws 7-12): blind ALWYN with Prayer rolled 12 against 9 and was not hurt (12 - 4 + 1); ours hurt him.
static func ecl_save_handlers(m: PartyMember) -> int:
	var d := 0
	if m.has_affect(EFFECT_SHIELD):
		m.ac = mini(m.ac, 3)
		d += 1
	if m.has_affect(EFFECT_BLIND):
		m.ac += 4
		m.rear_ac += 4
		d -= 4
	if m.has_affect(EFFECT_BESTOW_CURSE):
		d -= 4
	if m.has_affect(EFFECT_PRAYER):
		d += 1
	d += luck_save(m)
	return d


## Silver Blades' Stone of Good Luck (game.json luck_effect 78, its own id; EffSaveBonus, condition 12): +1 to a save's
## roll after the d20 (not on a 1 or 20), in a fight or out (Talonius' Silver Blades fxengine.pas RollSavingThrow,
## effhndlr.pas, read only). Seen (Combat 177, DOSBox, the commander's fight from save J with save E's DURGIN; the save
## total DS:0x87D2 after the condition-12 effects, lab combat177/j2.log): DURGIN 7 -> 8 and, under a -2 spell, 16 -> 15;
## the others the d20 plus the modifier; save J's own DURGIN (no Stone, j3.log) 10 -> 8, 13 -> 13.
static func luck_save(m: PartyMember) -> int:
	var luck := int(GameData.game().get("luck_effect", -1))
	return 1 if luck >= 0 and m.has_affect(SpecialAffects.own_id(luck)) else 0


## Save bonus from standing effects (SpecialAffects: racial CON bonuses, undead that
## always save against poison).
static func racial_save_bonus(m: PartyMember, kind: int) -> int:
	return SpecialAffects.save_bonus(m, kind)


## Prayer's +1 or -1 for `m`, to hit (category 0xA) and on saves (0xC): GAME.OVR's handler runner
## 0x2B04A (Combat Chat 31, the Player's p29d1, the finale guards). Prayer goes on its caster alone (area
## code 0: "self"); in a fight its effect (0x31, one of the set {0x15, 0x2D, 0x2E, 0x31} at cs:0x140) also
## reaches a figure without it from the first figure, in combatant order, that carries it and has the
## figure in its in-sight list within 6 (0x3045B); the handler (0xFF0D) gives +1 to the carrier's side
## (0xF861) and -1 to the other.
func prayer(m: PartyMember) -> int:
	if m.has_affect(EFFECT_PRAYER):
		return 1
	var j := _aura_from(m, EFFECT_PRAYER, 6)
	if j < 0:
		return 0
	var me := -1
	for k in c.combatants.size():
		if c.combatants[k].who == m:
			me = k
	return 1 if c.combatants[j].team == c.combatants[me].team else -1


## Lightning Bolt's hit on one square (GAME.OVR 0x298D4 with the spell's save, type 4): the figure there,
## the caster too, saves for half and takes the damage (0x2C22E, the spell being cast). True at a wall.
## The squares the last bolt walked, in order (the aim's first), for the screen's crackle (P86).
var bolt_path: Array[Vector2i] = []
## The figures the last bolt reached, in walk order, each once: the screen pairs the bolt's lines with them (P191, Combat
## Chat 152: a bolt aimed at an empty square has no aimed targets, and ours drew no crackle).
var bolt_hits: Array[int] = []
var _bolt_damage := false   # _damage called from a bolt's square: its line is paired by the walk (screen)


func _bolt_square(i: int, id: int, p: Vector2i, dmg: int, lvl: int) -> bool:
	bolt_path.append(p)
	var j := c.occupant(p)
	if j >= 0 and not bolt_hits.has(j):
		bolt_hits.append(j)
	if j >= 0:
		var t: PartyMember = c.combatants[j].who
		var hit := dmg
		var sv := save(t, table.field(id, 9), element_save_bonus(t, kind_of(id)), c.combatants[i].who)
		if sv:
			hit /= 2
		_bolt_damage = true
		_damage(i, id, j, hit, lvl, sv)
		_bolt_damage = false
	return c.field != null and c.field.tile(p.x, p.y) >= 0 and not c.field.walkable(p.x, p.y)


## Whether `t` throws off Sleep, Charm, Hold or poison (SpecialAffects.blocks). `eff`: the effect being added when
## `type` is -1 (for Curse's effect check below).
func resists(t: PartyMember, type: int, eff: int = 0) -> bool:
	if curse_effect_check():
		var e := type if type > 0 else eff
		effect_check = (e - SpecialAffects.OWN if e >= SpecialAffects.OWN else e) & 0xFF
	var caster := _resolving_caster if _cloud_level < -1 else _cloud_level
	var out := SpecialAffects.blocks(t, type, func(): return c.roll(1, 100, "%s resists" % t.name),
			table.level(_resolving) if _resolving > 0 else 0, caster)
	if out:
		effect_check = 0
	return out


## Curse's caster level with no spell being cast (GDVars.spellId 0 between spells): GetCasterLevel reads spell 0's class
## from before the spell table (castClass 0, the cleric list), for the current character (Talonius' Curse
## charhlp.pas GetCasterLevel, effhndlr.pas MagicResistance, read only): 6 with no cleric or magic-user levels (a
## paladin under 9, a ranger under 8), else the better of its cleric level and paladin level - 8, as a byte, so a
## monster's -1 (255) cleric level makes magic resistance's chance wrap to 110. Used for a cloud's save on a step or at
## a round's start, for the cloud's stand-in (_cloud_stand_in; Combat Chat 120 read it as the stepper). DOSBox: Combat
## Chat 120, 5.53's drow rear guard (dice 0A0B0C0D, draw 1332): a dark elf mage stepping in resisted at 94.
func _no_spell_level(m: PartyMember) -> int:
	var lv: Array[int] = []
	for k in 6:
		lv.append(m.level_in(k))
	if lv[0] == 0 and lv[5] == 0 and lv[3] < 9 and lv[4] < 8:
		return 6
	return maxi(lv[0], lv[3] - 8) & 0xFF


## Curse's effect check (content game.json "curse_effect_check"; Combat Chat 105: Talonius' Curse fxengine.pas
## AddEffectWithMessage and effhndlr.pas NullifyAttack, read only): every add-effect leaves the effect's id in a global
## (GDVars.effectCheck) that only an immunity cancelling it clears; it outlives the spell, the turn and the round. The
## immunities to one effect test it (EffImmuneParalysis: `== 52`), so a later Slay Living, which runs the target's
## condition-9 effects without setting it, is cancelled by an immunity to whatever was added last (seen in Curse, DOSBox:
## Player 123's p123b0, draw 5426: a priest's Slay Living on GARRET, effect 109, after a priest's Hold Person, drew no
## save; the original's state held there: GARRET's effects 73, 109, 39 only). Not carried between fights (0 at each start).
static func curse_effect_check() -> bool:
	return bool(GameData.game().get("curse_effect_check", false))


var effect_check := 0


## Curse's condition-9 effects on `t` for a spell that adds no effect (Slay Living): an elf's 90% or a half-elf's 30% d100
## (drawn whatever the check), then the immunities to Sleep and Charm (108, 125), paralysis (109, 111, 125) and poison
## (111, 125) against `effect_check`, Minor Globe below spell level 4, and 129 while the check isn't 0. Magic resistance
## (105, 106, first) is the caller's. True: cancelled ("IS UNAFFECTED"), and the check is 0.
func _cond9_cancels(t: PartyMember, spell_level: int) -> bool:
	var e := effect_check
	var mind := e == SpecialAffects.SLEEP or e == SpecialAffects.CHARM
	var out := false
	if t.has_affect(0x6B) and c.roll(1, 100, "%s resists" % t.name) <= 90 and mind:
		out = true
	if not out and (t.has_affect(0x6C) or t.has_affect(0x7D)) and mind:
		out = true
	if not out and e == SpecialAffects.PARALYZED and (t.has_affect(0x6D) or t.has_affect(0x6F) or t.has_affect(0x7D)):
		out = true
	if not out and e == SpecialAffects.POISONED and (t.has_affect(0x6F) or t.has_affect(0x7D)):
		out = true
	if t.has_affect(0x7C) and c.roll(1, 100, "%s resists" % t.name) <= 30 and mind:
		out = true
	if not out and spell_level > 0 and spell_level < 4 and SpecialAffects.minor_globe(t):
		out = true
	if not out and e != 0 and t.has_affect(SpecialAffects.CURSE_IMMUNE_MAGIC):
		out = true
	if out:
		effect_check = 0
	return out


var _resolving := 0     # the spell going off (the original's DS:0x681B), for magic resistance
var _resolving_caster := -1     # its caster's level (the original's bug #7's fix: the rule book's rule)


# --- Choosing and aiming ------------------------------------------------------------------

func castable(i: int) -> Array[int]:
	var out: Array[int] = []
	var m: PartyMember = c.combatants[i].who
	for id in m.ready_spells():
		if table.when(id) != SpellTable.WHEN_CAMP:
			out.append(id)
	return out


func area_code(id: int) -> int:
	return table.field(id, 6) & 0x0F


## "self", "area" (radius) or "pick" (several figures).
func aim_kind(id: int) -> String:
	var code := area_code(id)
	# Pool's Dust of Disappearance takes the caster's whole side with no aim; Curse's is picked figure by figure (see 63).
	if code == 0 or table.target(id) == SpellTable.TARGET_SELF or (id == 63 and SpellTable.named_count() <= 56):
		return "self"
	if code >= 8 and code <= 14:
		return "area"
	return "pick"


## The original's aim point (DS:0x6DB9 / 0x6DBA) once the aim is taken: the caster's own square for a spell with
## no aim (0x148E2 starts it there), the aim square for an area, the aimed figure's own square for a pick (the
## cursor on it, 0x1487B), the last one aimed for Hold Person (P108's film). The cast's spark flies to it
## (0xBA:0x1A29 at 0x27E4D) and the caster turns to it.
func aim_point(i: int, id: int, cell: Vector2i, targets: Array) -> Vector2i:
	match aim_kind(id):
		"self":
			return c.combatants[i].cell
		"pick":
			if targets.is_empty():
				return cell
			if id == 23 or id == 49 or weighted_pick(id):
				return c.combatants[targets[targets.size() - 1]].cell
			return c.combatants[targets[0]].cell
	return cell


## Pools' Delayed Blast Fireball (game.json delayed_blast_now; Combat 248; Talonius' Pools magic.pas SpellFireball, read
## only): Fireball's routine with the caster's level added to the level d6, at once (no delay asked, no blast kept).
## DOSBox (lab combat248, the Palace finale g320 H_ck76; NESSA's cast on the last minion, ALWYN beside it): o_n6 the aim
## straight after CAST (no BLAST DELAY prompt), b01_05 MINION OF BANE TAKES 52 POINTS OF DAMAGE FROM FIRE, GOES DOWN,
## b01_15 ALWYN TAKES 52 POINTS OF DAMAGE FROM FIRE (his record 96 -> 44). Ours before: the table's effect (nothing).
static func blast_now_id() -> int:
	return int(GameData.game().get("delayed_blast_now", -1))


func radius(id: int) -> int:
	# The wilderness field (no 3D view): 2 (Talonius' Pool v1.3 and Curse SpellFireball's BuildTargetList(2) when VIEW_3D
	# is 0, read only). Combat Chat 110: the flag was never set, so every Fireball took 3 (seen in Curse: check 706's
	# start, the original's 7 saves at draws 6039-6045, ours 9).
	if (id == FIREBALL or id == NECKLACE or id == blast_now_id()) and (outdoors or (c.field != null and c.field.outdoors)):
		return 2
	return area_code(id) & 7


## How many aims a "pick" spell takes (GAME.OVR 0x148BE): (code & 3) + 1 for codes 1-7 (0x14AD1); code 15 (Silence,
## 15' Radius's 0x1F) aims once, its target the aimed figure alone (0x14920-0x14972; main chat 139's check 541:
## GRISHNAK's SILENCE drew one target pick in the original, four in ours).
func max_picks(id: int) -> int:
	if area_code(id) == 15:
		return 1
	return (area_code(id) & 3) + 1


## Curse's area code 5 (Faerie Fire 79, Charm Monsters 81; Talonius' Curse cbtacts.pas SelectCombatTargets, read only;
## seen in DOSBox, Combat Chat 77, six casts in the tavern brawl): figures are picked one at a time against a budget
## (pick_budget), each adding its weight (pick_weight); the picking ends once two or more are picked and the weights
## pass the budget, or at EXIT or a failed pick (the spell is spent even with nobody picked). A computer's figure
## picked again costs the budget 1 (the picking ends at 0); the player's gets "Already been targeted".
func weighted_pick(id: int) -> bool:
	return area_code(id) == 5 and SpellTable.named_count() > 56


## The budget, drawn as the aim begins: Faerie Fire the caster's level (a ranger's less 7), any other 2d4.
func pick_budget(i: int, id: int) -> int:
	if id == 79:
		return level_of(c.combatants[i].who, id)
	return c.roll(2, 4, "pick budget")


## A pick's weight: Faerie Fire by icon size (1: 1, 2-3: 2, 4: 4), any other by highest level (record 0xE5, ours 0x73;
## 0-1: 1, 2: 2, 3: 4, more: 8).
func pick_weight(j: int, id: int) -> int:
	var t: PartyMember = c.combatants[j].who
	if id == 79:
		match t.size:
			1:
				return 1
			2, 3:
				return 2
			4:
				return 4
		return 0
	var hd: int = t.raw[0x73] if t.raw.size() > 0x73 else 0
	if hd <= 1:
		return 1
	if hd == 2:
		return 2
	if hd == 3:
		return 4
	return 8


func spell_range(i: int, id: int) -> int:
	var m: PartyMember = c.combatants[i].who
	return maxi(table.range_for(id, level_of(m, id)), 1)


## DS:0x6DBF: an item is in use (GAME.OVR 0x22B21 / 0x22BFC set it before the cast routine 0x27C38, the aim
## and the effect, and 0x22C1C clears it after). While it is set the caster's level is 6 for any cleric or
## magic-user spell (START.EXE 0xBA:0x26C2), the range's too (0x27741): a scroll, wand or potion casts at
## level 6 whoever uses it (main chat 79, checks 179/180 in camp: LIRA at magic-user 1 and 8, Protection
## from Good 12 minutes both times; ours took the reader's own level in a fight).
var item_in_use := false


## The level a spell is cast at (START.EXE 0xBA:0x26C2): the caster's, or 6 with an item in use. Curse's druid list
## too (Talonius' Curse charhlp.pas GetCasterLevel: 6 for any list but the special one while an item is in use, read
## only; Pool has no druid list): code only, no druid-list item seen.
var forced_level := -1      # a monster power's fixed level (Champions' SIR LEBAUM's 15d6 Fireball: Combat._lebaum_fireball)


func level_of(m: PartyMember, id: int) -> int:
	if forced_level >= 0:
		return forced_level
	if item_in_use and table.spell_class(id) in [SpellTable.CLERIC, SpellTable.MAGE, SpellTable.DRUID]:
		return 6
	return m.caster_level(table, id)


## Why combatant i can't aim spell `id` at `cell` ("" if it can): the MANUAL aim's square (GAME.OVR 0x155F5 with
## the aim's flag 0: TARGET when the line walk 0x3DB:0x39 from the caster to the square is clear, half its length
## within the spell's range, and the square's ground can be walked: DS:0x2744's cost not 0xFF, 0x1585B; outdoors
## the river and the low ground are seen through but not walked, so no TARGET there; Combat Chat 64).
func why_not(i: int, id: int, cell: Vector2i) -> String:
	if not c.field.in_bounds(cell.x, cell.y):
		return "OUT OF RANGE"
	if not c.field.walkable(cell.x, cell.y):
		return "CAN'T AIM THERE"
	var me: Dictionary = c.combatants[i]
	var best := 1 << 30
	var clear := false
	for p in c.cells(me):
		var l := c.line_steps(p, cell)
		best = mini(best, c.line_steps(p, cell, false).x / 2)
		clear = clear or l.y == 1
	if best > spell_range(i, id):
		return "OUT OF RANGE"
	if not clear:
		return "NO CLEAR SHOT"
	return ""


## Why combatant i can't aim spell `id` at figure j picked with NEXT / PREV ("" if it can). GAME.OVR 0x1529B with
## the aim's flag 0 (a spell): the range is 0xBA:0x255B's, from the in-sight list 0x3045B builds from the caster
## (the shortest clear line over every pair of the two figures' cells, halved), TARGET offered when it is within
## the spell's range; no "Range = n" line and no test of its own for a clear shot (NEXT walks only figures in sight,
## 0x15AE1). Ours took the line to the figure's top-left cell, which differs for a large figure (Combat Chat 64).
func why_not_figure(i: int, id: int, j: int) -> String:
	if j == i:
		return ""
	var line: Vector2i = c.clear_line(c.combatants[i], c.combatants[j])
	if line.y != 1:
		return "NO CLEAR SHOT"
	var steps := line.x
	# Pools of Darkness measures the line from the caster's square to the target's own square (its anchor), not to
	# the nearest of a large figure's squares (Talonius' Pools cbtacts.pas AimTargetMenu: WalkLine to the aim's cell,
	# half its length against the range; Pool's and Curse's CalcDistance take the nearest, read only; DOSBox Combat 279
	# pd o_sp3 k84-k88: ALWYN's CURE SERIOUS WOUNDS, range 1, no TARGET on the WALKING TREE whose lower square touches
	# him): game.json fight_menu "aim_range_to_cell".
	if GameData.game().get("fight_menu", {}).get("aim_range_to_cell", false):
		steps = c.line_steps(c.combatants[i].cell, c.combatants[j].cell, false).x
	if steps / 2 > spell_range(i, id):
		return "OUT OF RANGE"
	return ""


## The cells the screen's area preview (QoL) lights for a spell aimed at `cell`: area_cells, but Stinking Cloud's are
## the cloud itself, the four cells _lay_cloud covers (the aim point, E, SE and S, the walkable ones), not its radius
## (Jeremy's play, 2026-11-21: the cloud landed right of and below the radius-1 preview). The cast's target list
## (cast(): the caster's facing, the hit pictures) stays the original's area.
func preview_cells(i: int, id: int, cell: Vector2i) -> Array[Vector2i]:
	if id == 91 and SpellTable.named_count() > 56:
		var kc: Array[Vector2i] = []
		for d in KILLCLOUD_STEPS:
			var p: Vector2i = cell + d
			if c.field.in_bounds(p.x, p.y) and (c.field.walkable(p.x, p.y) or c.field.tile(p.x, p.y) in [CLOUD_GROUND, KILLCLOUD_GROUND]):
				kc.append(p)
		return kc
	var cone := cone_of(id)
	if cone.size() == 2:
		# P194 (QoL): a cone's preview is the cells its lines cross, as the cast walks them (both cones take our own
		# figures too).
		var cc: Array[Vector2i] = []
		var reach := int(cone[1]) if int(cone[1]) > 0 else maxi((level_of(c.combatants[i].who, id) + 1) >> 1, 1)
		cone_targets(i, aim_point(i, id, cell, []), int(cone[0]), reach, [], cc)
		return cc
	if id != 34:
		return area_cells(i, id, cell)
	var out: Array[Vector2i] = []
	for d in CLOUD_STEPS:
		var p: Vector2i = cell + d
		if c.field.in_bounds(p.x, p.y) and (c.field.walkable(p.x, p.y) or c.field.tile(p.x, p.y) in [CLOUD_GROUND, _body_ground]):
			out.append(p)
	return out


## Curse's Wand of Defoliation, spell 98 (Talonius' Curse magic.pas SpellConeBlast and CollectConeTargets with one
## ray of reach 3, read only; Combat Chat 91): the line from the user through the aim, 3 cells, cut short by a wall;
## each figure on it but the user, once, ours too: 6d6 drawn, then a plant (character type 18: a shambling mound, a bit
## of Moander) takes it with no save; any other counts as saved and the spell's save result (1) leaves it nothing.
func _defoliate(i: int, id: int) -> void:
	var hit := []
	for p in _defoliation_cells(i, _cast_cell):
		var j := c.occupant(p)
		if j >= 0 and j != i and not j in hit:
			hit.append(j)
	for j in hit:
		var t: PartyMember = c.combatants[j].who
		var dmg := c.roll(6, 6, "defoliation")
		if t.raw.size() > 0x9F and t.raw[0x9F] == 18:
			_damage(i, id, j, dmg, 6)


## Defoliation's line: 3 cells from the user through `cell`, stopped by a wall.
func _defoliation_cells(i: int, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from: Vector2i = c.combatants[i].cell
	if cell == from:
		return out
	var w: Dictionary = c._walker(from, from + (cell - from) * 50)
	for k in 3:
		if not c._walk_step(w):
			break
		var p: Vector2i = w.cur
		if not c.field.in_bounds(p.x, p.y) or not c.field.walkable(p.x, p.y):
			break
		out.append(p)
	return out


## Cells an area spell aimed at `cell` covers (its targets; the preview's through preview_cells).
func area_cells(i: int, id: int, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if id == LIGHTNING:
		return _bolt_cells(i, cell)
	if id == 98 and SpellTable.named_count() > 56:
		return _defoliation_cells(i, cell)
	var r := radius(id)
	for y in range(cell.y - r * 2 - 1, cell.y + r * 2 + 2):
		for x in range(cell.x - r * 2 - 1, cell.x + r * 2 + 2):
			var p := Vector2i(x, y)
			if c.field.in_bounds(x, y) and c.range_between(cell, p) <= r and c.line_steps(cell, p).y == 1:
				out.append(p)
	return out


## Lightning Bolt: a straight line from the caster through the aim point, as far as the
## spell's range takes it (it stops at walls).
func _bolt_cells(i: int, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from: Vector2i = c.combatants[i].cell
	var d := cell - from
	if d == Vector2i.ZERO:
		return out
	var far := from + d * 50
	var reach := spell_range(i, LIGHTNING) * 2
	var dx := absi(far.x - from.x)
	var dy := absi(far.y - from.y)
	var sx := signi(far.x - from.x)
	var sy := signi(far.y - from.y)
	var cur := from
	var err := 0
	var steps := 0
	while steps < reach:
		if dx >= dy:
			cur.x += sx
			err += dy * 2
			steps += 2
			if err >= dx:
				cur.y += sy
				err -= dx * 2
				steps += 1
		else:
			cur.y += sy
			err += dx * 2
			steps += 2
			if err >= dy:
				cur.x += sx
				err -= dy * 2
				steps += 1
		if not c.field.walkable(cur.x, cur.y):
			break
		out.append(cur)
	return out


func _people_in(cells: Array[Vector2i]) -> Array[int]:
	var out: Array[int] = []
	for j in c.combatants.size():
		var e: Dictionary = c.combatants[j]
		if e.down:
			continue
		for p in c.cells(e):
			if p in cells:
				out.append(j)
				break
	return out


# --- Curse's cone ---------------------------------------------------------------------------
# (Combat Chat 93; Talonius' Curse magic.pas CollectConeTargets and pathing.pas PathFind / NextPathStep / WalkLine,
# read only; h5's Fear at draw 815: the original rolled two saves, ours one.) The game's `cone_spells` maps a spell
# to [rays, reach]. The line from the caster through the aim point is stretched to the reach (the first line's own
# steps repeated, 2 a straight step and 3 a diagonal one, against the reach x 2; it stops at the arena's edge), cut
# at the first cell (the caster's own first) whose ground blocks the view, and walked: each figure on it once, in
# the order met. Two or three rays add a line to the cell beside the end on one side, then the other (the sides
# by the direction of the last step onto a figure on the first line; those lines are not cut by walls). The caster
# is left out. Original quirks kept: once a figure is met again on the first line (a large one's second cell),
# no new figure on that line is added (the "found" flag is never cleared); with no figure on the first line the
# side direction is the stack's leftover (ours: the last step's); the wall walk's distance cap reads an unset
# word (ours: no cap).
const CONE_DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1),
	Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
const CONE_SIDE_A: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, -1), Vector2i(1, 0),
	Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, 1), Vector2i(-1, 0)]
const CONE_SIDE_B: Array[Vector2i] = [Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, 1),
	Vector2i(-1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, -1)]


static func cone_of(id: int) -> Array:
	var cones: Dictionary = GameData.game().get("cone_spells", {})
	return cones.get(str(id), [])


## Curse's line walk (PathFind): x-major when |dx| >= |dy|, the error from 0.
static func _cline(a: Vector2i, b: Vector2i) -> Dictionary:
	return {"cur": a, "b": b, "adx": absi(b.x - a.x), "ady": absi(b.y - a.y), "sx": signi(b.x - a.x),
		"sy": signi(b.y - a.y), "err": 0, "dist": 0, "step": 8}


## One step (NextPathStep): false at the end; `step` the direction 0-7 (north first, clockwise).
static func _cline_step(w: Dictionary) -> bool:
	var cur: Vector2i = w.cur
	var b: Vector2i = w.b
	var adx: int = w.adx
	var ady: int = w.ady
	var d := Vector2i.ZERO
	var moved := false
	if adx >= ady:
		if cur.x != b.x:
			d.x = w.sx
			w.err = int(w.err) + 2 * ady
			w.dist = int(w.dist) + 2
			if int(w.err) >= adx:
				w.err = int(w.err) - 2 * adx
				d.y = w.sy
				w.dist = int(w.dist) + 1
			moved = true
	elif cur.y != b.y:
		d.y = w.sy
		w.err = int(w.err) + 2 * adx
		w.dist = int(w.dist) + 2
		if int(w.err) >= ady:
			w.err = int(w.err) - 2 * ady
			d.x = w.sx
			w.dist = int(w.dist) + 1
		moved = true
	w.cur = cur + d
	w.step = CONE_DIRS.find(d) if d != Vector2i.ZERO else 8
	return moved


## The figures in the cone from figure i's cell through `aim` (see above), in the original's order.
## `stale`: the side rays' two offsets [side A, side B] when no figure stands on the center line, where the original's
## direction (CollectConeTargets' centerDir, set only at a figure found) is a leftover stack byte and indexes past the
## side tables; empty: the center line's last step (unseen).
## `cells`, when given, gets every cell the cone's lines cross (the aim preview, P194).
## `cloud` (Champions' green dragon, its rays 0xFF; GAME.OVR 0x2F50E at 0x2F7E9): no side rays, and the figures are
## instead those within `cloud` of the line's end with a clear line from it (the near list 0x3F031: any side, nearest
## first by the line's length), the breather left out (code only).
func cone_targets(i: int, aim: Vector2i, rays: int, reach: int, stale: Array = [], cells = null,
		cloud := 0) -> Array[int]:
	var o: Vector2i = c.combatants[i].cell
	var t := aim
	var dirs: Array[int] = []
	var w := _cline(o, t)
	while _cline_step(w):
		dirs.append(int(w.step))
	var half := int(w.dist)
	var n := 0
	while half < reach * 2 and not dirs.is_empty():
		if t.x <= 0 or t.x >= 49 or t.y <= 0 or t.y >= 24:
			break
		half += 2 if dirs[n] % 2 == 0 else 3
		t += CONE_DIRS[dirs[n]]
		n = (n + 1) % dirs.size()
	t = Vector2i(clampi(t.x, 0, 49), clampi(t.y, 0, 24))
	if c.field != null:      # WalkLine: the first cell that blocks the view ends the line there
		var wl := _cline(o, t)
		while true:
			if not c.field.see_through(wl.cur.x, wl.cur.y):
				t = wl.cur
				break
			if not _cline_step(wl):
				break
	if cloud > 0:
		var near: Array = []      # [steps, index]
		for k in c.combatants.size():
			if k == i or c.combatants[k].down:
				continue
			var best := -1
			for q in c.cells(c.combatants[k]):
				var l: Vector2i = c.line_steps(t, q)
				if l.y == 1 and c.range_between(t, q) <= cloud and (best < 0 or l.x < best):
					best = l.x
			if best >= 0:
				near.append([best, k])
		near.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
		var out: Array[int] = []
		for e in near:
			out.append(int(e[1]))
		return out
	var list: Array[int] = []
	var found := false
	var center := 8
	w = _cline(o, t)
	while _cline_step(w):
		if cells != null and not w.cur in cells:
			cells.append(w.cur)
		var k := c.occupant(w.cur)
		if k < 0:
			continue
		for x in list:
			if x == k:
				found = true
		if list.is_empty():
			found = false
		if not found:
			list.append(k)
		center = int(w.step)
	var off_a := Vector2i.ZERO
	var off_b := Vector2i.ZERO
	if center == 8 and stale.size() == 2:
		off_a = stale[0]
		off_b = stale[1]
	else:
		if center == 8:
			center = dirs[dirs.size() - 1] if not dirs.is_empty() else 0
		off_a = CONE_SIDE_A[center]
		off_b = CONE_SIDE_B[center]
	if rays > 1:
		var side_a := t + off_a
		var side_b := t + off_b
		var ends := [side_b, side_a] if rays > 2 else [side_b]
		for e in ends:
			var s := _cline(o, Vector2i(clampi(e.x, 0, 49), clampi(e.y, 0, 24)))
			while _cline_step(s):
				if cells != null and not s.cur in cells:
					cells.append(s.cur)
				var k := c.occupant(s.cur)
				if k >= 0 and not k in list:
					list.append(k)
	list.erase(i)
	return list


# --- Casting ------------------------------------------------------------------------------

## Combatant i casts `id` at `cell` (area spells) or at the figures in `picked`.
## A spell going off (P16: the combat screen draws it): caster, spell id, aim cell, targets.
signal spell_cast(i: int, id: int, cell: Vector2i, targets: Array)
## Set by the fight screen: a player-run caster's Fire Shield waits for its FLAME TYPE menu (cast leaves flame_wait).
var flame_menu := false
signal spell_dropped(i: int, id: int, begun: bool)     # a computer's spell that finds nothing to aim at (resolve_pending, ai_cast)


## `announced`: the caster's "CASTS A SPELL" already shown before the aim (a player's aimed spell, CombatScreen:
## GAME.OVR 0x27D60 prints it once, then aims), so no line here.
## Curse's Fire Shield on figure i: the hot flames (50, IS PROTECTED) or the cold (54, no line), and either way the zap
## (143) (Talonius' Curse magic.pas SpellFireShield, read only). Both with strength 0, not the caster's level (Combat
## Chat 126, DOSBox, combat119's fs_save at 6.64's spiders, seed 22222222, NESSA's HOT: in memory mid-fight her effect
## 50 at 0x4D018, duration 11, strength 0, its next 143 at 0x551F0, duration 11, strength 0; the camp's save the same).
func fire_shield_flames(i: int, hot: bool, id: int, dur: int) -> void:
	var m: PartyMember = c.combatants[i].who
	_add_spell_effect(m, SpecialAffects.CURSE_HOT_SHIELD if hot else SpecialAffects.CURSE_COLD_SHIELD, id, dur, 0)
	if hot:
		c.message.emit("%s IS PROTECTED" % m.name)
	_add_spell_effect(m, SpecialAffects.zap_id(), id, dur, 0)


func cast(i: int, id: int, cell: Vector2i, picked: Array[int], item: GameItem = null, announced := false) -> void:
	var me: Dictionary = c.combatants[i]
	var m: PartyMember = me.who
	var d := 0 if item != null else table.field(id, 12) / 3
	if d > 0 and not me.get("resolving", false):
		# Casting time (GAME.OVR 0x14C0F): "BEGINS CASTING", the turn ends, and the spell goes
		# off at the caster's next turn (resolve_pending) unless a wound spoils it first.
		# (Spells from items: assumed instant; not yet checked.)
		var keep: Array[int] = picked.duplicate()
		me.pending = {"id": id, "cell": cell, "picked": keep}
		# The original only lowers the caster's initiative here; its attacks (+0x113) stay, so
		# a caster whose spell a wound spoils still strikes at its later turn (Combat Chat 7:
		# 6:1's DIRTEN). Kept aside until then (Combat.next_turn puts them back). Its movement
		# stays too (GAME.OVR 0x14CFE-0x14D69 ends no turn: Player 35's p35i6, draw 22202: ELWEN,
		# her Hold Person spoilt by a kobold, walked 3 squares at her later turn; ours guarded).
		me.kept_attacks = me.attacks
		me.kept_moves = me.moves
		me.moves = 0
		me.attacks = 0
		c.message.emit("%s BEGINS CASTING" % m.name)
		c.delay_cast(i, d)
		return
	if item != null:
		CharacterSheet.spend_use(m, item, id)
		# The fight's items page works the record out again after USE as after every item action (Talonius' Pool
		# v1.3 ItemsMenu: RecalcStats at its loop's end; main chat 168, check 623: LIRA's spent FIREBALL scroll left
		# her cached load 1879 in the original, ours kept the scroll's 50 until her next turn).
		m.refresh_load_word()
		item_in_use = true      # the effect at level 6 (0x22BFC); cleared at the end of cast()
	else:
		m.forget(id)
	reveal(m)
	me.moves = 0
	me.attacks = 0
	if m.has_affect(EFFECT_SILENCED) and item == null:
		c.message.emit("%s IS SILENCED" % m.name)
		item_in_use = false
		return
	if not announced and item != null:
		# The computer's item (AUTO or a monster) goes through the player's own routine (Talonius' Pool v1.3 magic.pas
		# UseItem -> UseItemSpell with no announce, combatai.pas SelectItemToUse, read only): "<NAME> USES AN ITEM",
		# ITEM:<the item's name> on row 23 (the screen's "ITEM: " line), a pause, no SPELL: line. DOSBox (Combat Chat
		# 195, Champions, the Player's p409 save o18_door_2_7_buffed, the draconians on AUTO: lab combat195/r2/kw_4.png
		# and kw_54.png, two of MOONSHINE's turns): MOONSHINE / USES AN ITEM, ITEM:WAND. Ours said MOONSHINE USES WAND,
		# SPELL: LIGHTNING BOLT.
		c.message.emit("%s USES AN ITEM" % m.name)
		c.message.emit("ITEM: %s" % item.name.to_upper())
	elif not announced:
		c.message.emit("%s CASTS A SPELL" % m.name)
		c.message.emit("SPELL: %s" % table.name_of(id))
	var targets: Array[int] = []
	match aim_kind(id):
		"self":
			targets = [i]
		"area":
			targets = _people_in(area_cells(i, id, cell))
			if id == LIGHTNING:
				targets.erase(i)
			else:
				c.by_distance_from(cell, targets)     # the area's list, nearest the aim point first (0x14A64)
		"pick":
			targets = picked.duplicate()
	var cone := cone_of(id)
	if cone.size() == 2:
		var aim := aim_point(i, id, cell, targets)
		# A reach under 1 (-1) is the caster's level + 1, halved, at least 1 (Curse's Cone of Cold, Combat Chat 94).
		var reach := int(cone[1]) if int(cone[1]) > 0 else maxi((level_of(me.who, id) + 1) >> 1, 1)
		targets = cone_targets(i, aim, int(cone[0]), reach)
		cell = aim
	# The caster turns to the aim (GAME.OVR 0x27DCA: the 0x300CD wedges from its own square to DS:0x6DB9 / 0x6DBA,
	# 0x3E0:0x57 -> 0x31232), in a fight for every spell: a spell with no aim (area code 0) leaves the aim on the
	# caster's own square (0x148E2), whose first wedge is 0, so the caster turns north.
	me.dir = Combat.wedge_dir(me.cell, cell if cone.size() == 2 else aim_point(i, id, cell, targets))
	if c.curse_view():
		# Curse's cast (magic.pas): the map shows, the caster turns (scrolls), the spell flies to the aim, the caster
		# is drawn again; Fireball then centres on its aim (SpellFireball), the clouds in their own (Combat Chat 104).
		c.map_visible = true
		c.view_face(me)
		c.view_flight(me.cell, cell if cone.size() == 2 else aim_point(i, id, cell, targets))
		if c.in_view(me):
			c.view_face(me)
		if id == FIREBALL:
			c.view_scroll(cell, 0)
	spell_cast.emit(i, id, cell, targets)
	_cast_cell = cell
	_resolve(i, id, targets)
	item_in_use = false      # 0x22C1C


var _cast_cell := Vector2i.ZERO      # the aim point of the spell being resolved
var last_spell := 0     # the last spell resolved in the fight (Champions' DS:0x6B33, kept after it: Combat.reflects)
## The last spell's (or item's) target list, kept after it (Champions' DS:0x6FEA count, DS:0x6FEB entries): a
## weapon's attack doesn't write it (DOSBox, combat194 r7/r8: the Fireball's 7 kept through the melee after it).
## Empty at the fight's start. SIR LEBAUM's 74 dispels on it (Combat._lebaum_dispel).
var cast_list: Array[int] = []


## Dispel Magic at caster level `lvl` on `targets` (GAME.OVR 0x2939D in Pool, 0x30E1A in Champions): once per
## figure in the list, each effect with a power below 255 (not the racial ones) goes on its own d100, at most 50,
## + 5 a caster level above the power's low four bits, - 2 a level below; an effect that goes runs its end; IS
## AFFECTED when one went. Both originals read the list's first entry (Pool DS:0x6C95, Champions DS:0x6FEB) on every
## pass: only the first figure is dispelled, once per figure caught (original bug #15, Combat Chat 38).
func dispel(targets: Array[int], lvl: int) -> void:
	for j in targets:
		var who: int = targets[0] if OriginalBugs.on() else j
		var t: PartyMember = c.combatants[who].who
		var gone := false
		for a in t.affects.duplicate():
			var p := int(a.value)
			if p >= 0xFF:
				continue
			p &= 0x0F
			var chance := 50
			if lvl > p:
				chance = 50 + 5 * (lvl - p)
			elif lvl < p:
				chance = 50 - 2 * (p - lvl)
			if c.roll(1, 100, "dispel %s's effect %d (needs %d)" % [t.name, int(a.effect), chance & 0xFF]) <= (chance & 0xFF):
				t.affects.erase(a)
				SpellCaster.ended(t, a, PackedStringArray())
				if int(a.effect) == EFFECT_CHARM:
					# The removal runs the charm's handler with its end flag (0xF05B): the side back from bit 6.
					c.combatants[who].team = (int(a.value) >> 6) & 1
				gone = true
		if gone:
			c.message.emit("%s IS AFFECTED" % t.name)


func _resolve(i: int, id: int, targets: Array[int]) -> void:
	_resolving = id
	last_spell = id
	cast_list = targets.duplicate()
	_resolving_caster = level_of(c.combatants[i].who as PartyMember, id)
	c.fx_subject = -2
	_resolve_spell(i, id, targets)
	c.fx_subject = -1
	_resolving = 0
	_resolving_caster = -1


func _resolve_spell(i: int, id: int, targets: Array[int]) -> void:
	var me: Dictionary = c.combatants[i]
	var m: PartyMember = me.who
	var lvl := level_of(m, id)
	# A wand of paralyzation's target saves before its 5d4 rounds are rolled, and they are
	# rolled saved or not (lab, Combat Chat 2: Yarash's wand in 7:23, d20 then 5d4, 13 times).
	var saved := {}
	if id == 61:
		for j in targets:
			saved[j] = table.field(id, 8) == 1 and save(c.combatants[j].who, table.field(id, 9), 0, m)
	# Cause Disease (40) goes to _effects, which rolls its 1d6 x 10 for each target after the save and the touch roll
	# (ResolveSpell's CalcSpellDuration: see ROLL_DURATION).
	var dur := ROLL_DURATION if id == 40 else \
			SpellTable.special_duration(id, func(n, d): return c.roll(n, d, "duration"), true)
	if dur < 0 and dur != ROLL_DURATION:
		dur = table.duration_for(id, lvl)
	# Curse's Cure Serious Wounds (game.json cure_serious_id 58; Pool's 58 is Keoghtom's Ointment) takes Cure Light
	# Wounds' branch with its own dice.
	var serious: bool = id == int(GameData.game().get("cure_serious_id", -1))
	# Curse's ids that are Pool's item powers (game.json camp_spells: 58, 67, 71; main chat 212's camp fix): in a fight
	# too, Neutralize Poison (67) and Cure Critical Wounds (71) are Curse's handlers (Talonius' Curse magic.pas
	# SpellNeutralizePoison, SpellCureCriticalWounds, read only), not Pool's Manual of Bodily Health and item power 71.
	var curse_kind: String = str(GameData.game().get("camp_spells", {}).get(str(id), ""))
	var critical := curse_kind == "cure_critical"
	serious = serious or critical
	if id == int((GameData.game().get("feeblemind", {}) as Dictionary).get("spell", -1)):
		feeblemind(i, id, targets, dur, lvl)
		return
	if id == int(GameData.game().get("monster_summoning_id", -1)):
		# Pools' Monster Summoning: the fight's reserve gates in on the caster's side (Combat.summon_reserve).
		c.summon_reserve(i)
		return
	if id == int(GameData.game().get("disintegrate_id", -1)):
		disintegrate(i, id, targets)
		return
	if id == int((GameData.game().get("death_spell", {}) as Dictionary).get("id", -1)):
		death_spell(targets)
		return
	var pk: Dictionary = GameData.game().get("pools_kills", {})
	if not pk.is_empty() and (id == int(pk.get("destruction", -1)) or id == int(pk.get("power_word_kill", -1))):
		pools_kill(i, id, targets, pk)
		return
	if id == int((GameData.game().get("meteor_swarm", {}) as Dictionary).get("id", -1)):
		meteor_swarm(i, id)
		return
	var pwb: Dictionary = GameData.game().get("power_word_blind", {})
	if not pwb.is_empty() and id == int(pwb.get("id", -1)):
		power_word_blind(id, targets, dur, lvl, pwb)
		return
	if id == int(GameData.game().get("mass_invisibility", -1)):
		# Pools' Mass Invisibility (Combat 248; Talonius' Pools magic.pas SpellMassInvisibility, charhlp.pas CountTargets,
		# read only): only the caster's side, and none with an enemy within 1 (in sight), then the spell resolved as any
		# effect spell (spell_words: IS INVISIBLE (SPELL)). DOSBox (lab combat248 o_r3, the Palace finale, poked into
		# NESSA's memory, aimed at herself): NESSA, HALDOR, ALWYN, KELVAN IS INVISIBLE (SPELL), in that order.
		var me_team := int(me.team)
		var kept: Array[int] = []
		for j in targets:
			var e: Dictionary = c.combatants[j]
			if int(e.team) != me_team:
				continue
			var near := false
			for k in c.combatants.size():
				var f: Dictionary = c.combatants[k]
				if not f.down and int(f.team) != int(e.team) and c.range_of(e, f) <= 1 and c.clear_line(e, f).y == 1:
					near = true
					break
			if not near:
				kept.append(j)
		targets = kept
	if id == int(GameData.game().get("energy_drain", -1)):
		# Pools' Energy Drain (Combat 248; Talonius' Pools magic.pas SpellEnergyDrain, effhndlr.pas EffDrainOne, read
		# only): the drain-one-level handler on the first target, straight, so no save, no resistance: GETS DRAINED
		# and one level (Combat.drain, Pools' drain_pools).
		if not targets.is_empty() and not c.combatants[targets[0]].down:
			c.drain(targets[0], 1)
		return
	var bb: Dictionary = GameData.game().get("blade_barrier", {})
	if not bb.is_empty() and id == int(bb.get("id", -1)):
		_lay_barrier(i, _cast_cell, lvl, bb)
		return
	var mc: Dictionary = GameData.game().get("mass_charm", {})
	if not mc.is_empty() and id == int(mc.get("id", -1)):
		pools_mass_charm(i, id, targets, dur, lvl, mc)
		return
	var dance: Dictionary = GameData.game().get("otto_dance", {})
	if not dance.is_empty() and id == int(dance.get("id", -1)):
		otto_dance(i, targets, lvl, dance)
		return
	if not pk.is_empty() and id == int(pk.get("flesh_to_stone", -1)):
		pools_flesh_to_stone(i, id, targets, pk)
		return
	if not pk.is_empty() and id == int(pk.get("slay_living", -1)):
		pools_slay_living(i, id, targets, pk)
		return
	if id == int((GameData.game().get("delayed_blast", {}) as Dictionary).get("id", -1)):
		# Silver Blades' Delayed Blast Fireball (P256): a player's caster answers the delay on row 24 (the fight screen
		# asks, then calls delayed_blast); a computer's goes off at once (the original asks whoever casts; code only).
		var w := {"id": id, "lvl": lvl, "targets": targets.duplicate(), "cell": _cast_cell}
		if me.team == 0 and not me.get("quick", false) and flame_menu and me.get("resolving", false):
			me.blast_wait = w
		else:
			delayed_blast(i, 0, w)
		return
	if id == int(GameData.game().get("fire_shield_id", -1)):
		# Curse's Fire Shield (game.json fire_shield_id; Talonius' Curse magic.pas SpellFireShield, read only; DOSBox:
		# Combat Chat 117's tr117a, Yulash's troops, draw 875: the ZHENTRIM MAGE's d10 at OVR:32C18 after its item
		# weighing, ours none): a computer-run caster rolls d10 for the flames, over 5 hot (50, IS PROTECTED), else cold
		# (54, no line); either way 143. A player's caster answers FLAME TYPE: HOT COLD (MenuHorizontal; any other
		# key asks ABORT SPELL? YES NO, and YES loses the spell): with flame_menu set (the fight screen) the cast stops
		# here and the screen asks, then calls fire_shield_flames (Combat Chat 118); without a screen, hot.
		if me.team == 1 or me.get("quick", false):
			fire_shield_flames(i, c.roll(1, 10, "%s flame type" % m.name) > 5, id, dur)
		elif flame_menu and me.get("resolving", false):
			me.flame_wait = {"id": id, "dur": dur}
		else:
			fire_shield_flames(i, true, id, dur)
		return
	if curse_kind == "heal":
		# Silver Blades' Heal (P244, Combat 216; SpellCaster.heal: Talonius' Silver Blades magic.pas SpellHeal, read
		# only): the cures, then the d4 and the target put at its maximum less it; a dying one stops dying, down still.
		for j in targets:
			var t: PartyMember = c.combatants[j].who
			var lines := PackedStringArray()
			SpellCaster.heal(t, c.roll(1, 4, "heal"), lines, true)
			if t.status == PartyMember.STATUS_UNCONSCIOUS:
				c.combatants[j].bleeding = 0
			for l in lines:
				c.message.emit(l)
		return
	if curse_kind == "remove_curse":
		# Curse's, Silver's and Pools' Remove Curse (43, 89) in a fight too: the camp's handler (SpellCaster, Talonius'
		# rebuilds' magic.pas SpellRemoveCurse, read only; Combat 248). Ours before: the table's effect, no line.
		if not targets.is_empty():
			var rl := PackedStringArray()
			SpellCaster._curse_remove_curse(c.combatants[targets[0]].who, rl)
			for l in rl:
				c.message.emit(l)
		return
	if curse_kind == "cure_light":
		id = 3     # Silver Blades' druid Cure Light Wounds (98): Cure Light Wounds' 1d8 (P244, Combat 216)
	# Silver Blades' and Pools' ids whose handler is another id's (game.json spell_as; Combat 246: their 98 is the druid's
	# Cure Light Wounds, Talonius' Silver Blades and Pools magic.pas SpellDruidCureLightWounds, read only; ours ran
	# Curse's Wand of Defoliation for it).
	var as_id := int((GameData.game().get("spell_as", {}) as Dictionary).get(str(id), id))
	match (3 if serious else (-1 if curse_kind == "neutralize_poison" else as_id)):
		-1:         # Curse's Neutralize Poison: a poisoned target (not an animated one) has its poison, its slowing and its
			# ticks lifted, 0 HP made 1, and is back in the fight (enabled, OKAY: no line of its own, no square test),
			# "IS UNPOISONED"; anyone else "IS UNAFFECTED" (Curse's PrintCreatureMessage: no sparkle, no sound).
			for j in targets:
				var e: Dictionary = c.combatants[j]
				var t: PartyMember = e.who
				if t.status == PartyMember.STATUS_ANIMATED:
					continue
				if not t.has_affect(SpellCaster.POISONED):
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				if t.hp <= 0:
					t.hp = 1
				for b in t.affects.duplicate():
					if int(b.effect) in [SpellCaster.POISONED, SpellCaster.SLOWED_POISON, SpellCaster.POISON_TICK]:
						t.affects.erase(b)
				c.message.emit("%s IS UNPOISONED" % t.name)
				t.status = PartyMember.STATUS_OKAY
				e.down = false
				e.bleeding = 0
		42:         # Prayer: on the caster alone, its reach is prayer()'s (GAME.OVR 0x2B04A)
			_effects(i, id, [i], dur, lvl)
		1:          # Bless: the caster's side, not those next to an enemy
			var side: Array[int] = []
			for j in targets:
				var e: Dictionary = c.combatants[j]
				if e.down or e.team != me.team:
					continue
				if id == 1 and c.enemy_adjacent(j):
					continue
				side.append(j)
			_effects(i, id, side, dur, lvl)
		2:          # Curse: the other side
			_effects(i, id, targets.filter(func(j): return c.combatants[j].team != me.team), dur, lvl)
		3:          # Cure Light Wounds 1d8; Curse's Cure Serious Wounds 2d8+1, Cure Critical Wounds 3d8+3 (Talonius' Curse
			# SpellCureSeriousWounds, SpellCureCriticalWounds, read
			# only; seen: check 706's start with NESSA all Stinking Cloud, TOMAS's begun cure, the original's 2d8 at draws
			# 6477-6478 (DOSBox held there: his spellCast 58); ours had no handler and drew nothing)
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var amount := (c.roll(3, 8, "cure") + 3 if critical else c.roll(2, 8, "cure") + 1) if serious \
						else c.roll(1, 8, "cure")
				if not SpecialAffects.diseased(t):
					t.hp = mini(t.hp + amount, t.hp_max)
					if c.combatants[j].down and t.status == PartyMember.STATUS_DYING:
						# A fallen figure stops dying but stays down this fight (lab: the orc
						# Bakshi healed rolled no initiative the next round; assumed: whether
						# the original shows it unconscious is not yet checked).
						t.status = PartyMember.STATUS_UNCONSCIOUS
						c.combatants[j].bleeding = 0
				c.message.emit("%s %s" % [t.name, "IS FULLY HEALED" if t.hp >= t.hp_max else "IS PARTIALLY HEALED"])
		4, 20:      # Cause Light Wounds, Shocking Grasp: touch attacks
			for j in targets:
				# The handler rolls the damage first and hands it to the effect routine 0x278DB, which then rolls the
				# touch (0x279EF: 0x2BBA1); a miss zeroes it (Combat Chat 57, the spell matrix, q4k and q20k: the
				# original's d8 at OVR:2bd30 before the d20 at 2bbbf; ours rolled the touch first).
				var dmg := c.roll(1, 8, "spell damage") + (lvl if id == 20 else 0)
				if not _touch_roll(i, j):
					# A miss zeroes the damage and the damage routine prints nothing for 0 (0x2C26A): no line (DOSBox at
					# speed 6, Combat Chat 67, q20k's first grasp: the aim, then the cast's end frame; ours printed
					# BAKSHI MISSES).
					continue
				_damage(i, id, j, dmg)
		9:          # Burning Hands: the caster's level in damage
			for j in targets:
				_damage(i, id, j, lvl)
		10:         # Charm Person
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var immune: bool = (t.raw[0x9F] if t.raw.size() > 0x9F else 0) > 1
				# The save's d20 (0x2BC5D), then the add-effect routine's resistances (a half-elf's d100, 0x11A4D),
				# saved or not, as Hold Person's (the spell matrix, chs1, Combat Chat 45: BAKSHI charming himself,
				# draws 1864-1865; ours drew the d100 first).
				var kept := false
				if not immune and not t.is_large():
					kept = save(t, table.field(id, 9), 0, m)
					immune = resists(t, SpecialAffects.CHARM)
				if t.is_large() or immune or kept:
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				# The spell adds effect 0x0B (power: the charmer's side in bit 7, low bits 1); its handler (GAME.OVR
				# 0xF05B) then keeps the figure's own side in bit 6, sets bit 5, moves it to bit 7's side (record
				# 0x10E), clears its target and makes it computer-run (0x10F); on removal bit 6 gives the side back.
				# Ours moves the side at once (the handler runs at the figure's next turn or round start in the
				# original) and stores the power as the handler leaves it (the spell matrix, chk1: 1, then 97).
				var own_team: int = c.combatants[j].team
				for a in t.affects:
					if int(a.effect) == EFFECT_CHARM:
						own_team = (int(a.value) >> 6) & 1    # charmed again: the side it came from
				# On a member too (the spell matrix, chs1, Combat Chat 45: BAKSHI charmed by his own spell kept 0x0B
				# power 33 to the fight's end): the handler also makes a player character's control byte +0x84 0xB3
				# (0xF0E4), so he is run as an NPC, in this fight and after it, until the charm is removed (0xF07E).
				SpellCaster.add_affect(t, EFFECT_CHARM, id, 0, (me.team << 7) | (own_team << 6) | 0x20 | 1)
				if t.morale <= 0x7F:
					SpellCaster.set_control(t, 0xB3)
				c.combatants[j].team = me.team
				c.combatants[j].quick = true
				c.combatants[j].target = -1
				c.combat_morale = 100    # the charm's handler, run by the spell (Curse's step roll reads it)
				c.message.emit("%s IS CHARMED" % t.name)
		79, 81 when weighted_pick(id):
			_weighted_effects(i, id, targets, dur, lvl)
		23, 49, 94: # Hold Person; Curse's Hold Monsters (94) too (Talonius' Curse magic.pas SpellHold and
			# ApplyEffectToTargets, read only; Combat Chat 93, h5's draw 1134: ours sent 94 through _effects, first to
			# last, so the same four d20s held other minotaurs): -3 on one target, and no figure is spared for its size
			# or kind.
			# The original's handler (GAME.OVR 0x28670) takes the targets last to first; each
			# saves (d20; -2 for the cleric's, -3 for the magic-user's on one target, -1 on two),
			# is unaffected anyway with record 0x9F or 0x6C over 1, and then the add-effect
			# routine (0x2C540) runs its resistances (d100s), saved or not. (Combat Chat 10,
			# Player 8's 4:2 3,11: LIRA's elven d100 came after her save.)
			var bonus: int = [0, -2 if id == 23 else -3, -1, 0, 0][mini(targets.size(), 4)]
			for n in range(targets.size() - 1, -1, -1):
				var j: int = targets[n]
				var t: PartyMember = c.combatants[j].who
				var kept := save(t, table.field(id, 9), bonus, m)
				if id != 94 and ((t.raw[0x9F] if t.raw.size() > 0x9F else 0) > 1 or t.size > 1):
					kept = true
				j = c.reflects(j)       # Champions' 71 (condition 9)
				t = c.combatants[j].who
				var blocked := resists(t, SpecialAffects.PARALYZED)
				if kept or blocked:
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				_add_spell_effect(t, EFFECT_PARALYZE, id, dur, lvl)
				c.message.emit("%s IS HELD" % t.name)
		15:         # Magic Missile: the original's handler (GAME.OVR 0x28451) rolls (level / 2)d4
			# + level / 2, not the rule book's (level + 1) / 2 missiles: at level 1 no damage
			# and no dice (lab 2026-11-14, a QUICK Bakshi's missile drew nothing).
			var n := lvl / 2
			# Curse's own handler has the fix (Talonius' Curse magic.pas SpellMagicMissile, read only: (level + 1) div 2;
			# Combat Chat 93, h5's draw 1051: FAELAR, magic-user 9, five d4 in the original, ours four).
			if not OriginalBugs.on() or GameData.game().get("missile_half_up", false):
				n = (lvl + 1) / 2     # bug #1's fix: one missile at levels 1-2, one more every two levels
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				if t.has_affect(EFFECT_SHIELD):
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				if n == 0:
					# At level 1 the original shows nothing after the missile's flight (main's
					# cold-open capture, chat 38: no "IS UNAFFECTED").
					continue
				_damage(i, id, j, n + c.roll(n, 4, "magic missile"))
		21:         # Sleep: 4d4 worth of hit dice, the weakest first in the order hit
			var power := c.roll(4, 4, "sleep")
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var cost := _sleep_cost(t)
				if t.has_affect(EFFECT_SLEEP) or power < cost:
					continue
				power -= cost
				if resists(t, SpecialAffects.SLEEP):
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				SpellCaster.add_affect(t, EFFECT_SLEEP, id, dur, lvl)
				c.message.emit("%s FALLS ASLEEP" % t.name)
		34:         # Stinking Cloud: the cloud on four cells from the aim point, not the targets' area (see _lay_cloud)
			_lay_cloud(i, _cast_cell, lvl)
		91:         # Curse's Cloudkill (see _lay_killcloud)
			if SpellTable.named_count() > 56:
				_lay_killcloud(i, _cast_cell, lvl)
		32:         # Mirror Image: d4 images
			# The d4 (0x28AB2) is the power, the count of images; the effect goes on through the add-effect
			# routine (0x278DB -> 0x2C540), so the caster's category 9 runs: a half-elf's d100 (0x11A3F), magic
			# resistance (the spell matrix, mik1, Combat Chat 43: BAKSHI's d100 at draw 1865).
			var images := c.roll(1, 4, "images")
			if resists(m, -1, EFFECT_MIRROR):
				c.message.emit("%s IS UNAFFECTED" % m.name)
			else:
				SpellCaster.add_affect(m, EFFECT_MIRROR, id, dur, images)
				c.message.emit("%s IS DUPLICATED" % m.name)
		47, 51, NECKLACE:   # Fireball, Lightning Bolt: the caster's level in d6, half on a save
			# The Necklace's missile: (d3 * 2 + 1) d6, whoever throws it (Talonius' Pool v1.3 and Curse SpellFireball, read
			# only; seen in Curse, check 706's start with NESSA all Stinking Cloud: the original's d3 at draw 6033, then 5d6).
			var dice := lvl
			if id == NECKLACE:
				dice = c.roll(1, 3, "necklace missile") * 2 + 1
			var dmg := c.roll(dice, 6, "%s damage" % (table.name_of(id).to_lower()))
			if id == blast_now_id():
				dmg += lvl
			if id == LIGHTNING:
				# Combat Chat 36 (GAME.OVR 0x29BCF; the spell lab's lb1, BAKSHI hit by his own bolt): the
				# breath's bolt routines, the aim square first (0x298D4), then the walk from it, 8 squares'
				# worth, bouncing off walls (0x29973 with the first-bounce flag).
				var hit_one := func(p: Vector2i) -> bool: return _bolt_square(i, id, p, dmg, lvl)
				bolt_path = []
				bolt_hits = []
				hit_one.call(_cast_cell)
				# Curse's walk is 7 squares' worth (Talonius' Curse magic.pas SpellLightningBolt: LightningPath(7, ...),
				# read only; Combat Chat 102).
				c._bolt(me.cell, _cast_cell, 7 if GameData.game().get("curse_bolt", false) else 8, dmg, hit_one, true)
				return
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var hit := dmg
				var sv := save(t, table.field(id, 9), element_save_bonus(t, kind_of(id)), m)
				# Curse's 113 (the efreeti) runs in condition 6 on the whole damage, before the save halves it
				# (Talonius' Curse fxengine.pas InflictNonWeaponDamage, effhndlr.pas EffFireDamageReduction, read only;
				# Combat Chat 141, 5.51's efreet patrol: FAELAR's 11d6 = 34, saved: 34 - 11 = 23, half 11; ours took 17).
				if t.has_affect(SpecialAffects.CURSE_FIRE_REDUCE) and (kind_of(id) & SpecialAffects.FIRE) != 0:
					hit = SpecialAffects.curse_fire_reduce(hit, dice)
				if sv:
					hit /= 2
				_damage(i, id, j, hit, lvl, sv)
		60:         # Javelin of Lightning
			# GAME.OVR 0x29F65 (Combat Chat 39, seen in DOSBox: fixture jav_kob, 24 then 20, 20): the aim square's
			# figure 1d6+20 (0x298D4, save 4), then the bolt's walk on from it (0x29973: reach 3, no first-bounce
			# flag), each figure there a flat 20; a save halves each (was: every area figure 1d6+20).
			var dmg := c.roll(1, 6, "javelin") + 20
			bolt_path = []
			bolt_hits = []
			_bolt_square(i, id, _cast_cell, dmg, lvl)
			c._bolt(me.cell, _cast_cell, 3, 20, func(p: Vector2i) -> bool: return _bolt_square(i, id, p, 20, lvl))
		87:         # Curse's Ice Storm (Talonius' Curse magic.pas SpellIceStorm -> ResolveSpell, read only; Combat Chat 91):
			# one 3d10 for every figure in the area, cold (element 10: cold and magic), no save (save result 0)
			var dmg := c.roll(3, 10, "ice storm")
			for j in targets:
				_damage(i, id, j, dmg, 3)
		68:         # Curse's Poison (Talonius' Curse magic.pas SpellPoison, effhndlr.pas EffPoisonAttack and PoisonTarget,
			# read only; Combat Chat 94; a priest of Bane's and a high priest's in Myth Drannor): the table's save
			# (save result 1, kind 0) is rolled and nothing follows from it (no effect, no damage); then the add's
			# blocks (condition 9 for effect 64: magic resistance's d100, immune to magic) and the poison's own save
			# (kind 0, no bonus): failed, "IS POISONED" (effect 55, power 255) and "IS KILLED".
			if not targets.is_empty() and not c.combatants[targets[0]].down:
				var j: int = targets[0]
				var tm: PartyMember = c.combatants[j].who
				save(tm, 0, 0, m)
				if not resists(tm, 64) and not save(tm, 0, 0, m):
					c.message.emit("%s IS POISONED" % tm.name)
					SpellCaster.add_affect(tm, SpecialAffects.POISONED, 0, 0, 0xFF)
					c._ray_kill(j, PartyMember.STATUS_DEAD, "IS KILLED")
		70:         # Curse's Sticks to Snakes (Talonius' Curse magic.pas SpellSticksToSnakes, effhndlr.pas EffSticksToSnakes,
			# read only; Combat Chat 94; a priest of Bane's and a high priest's): a first target whose highest level
			# (record 0xE5, ours 0x73) is under 6 gets effect 3 (no save; the add's blocks may refuse it: "IS
			# UNAFFECTED"), strength the caster's level, and fights the snakes at once (snakes(): its turn this round
			# is gone); 6 or more: "<NAME> SMASHES THEM FLAT".
			if not targets.is_empty():
				var j: int = targets[0]
				var tm: PartyMember = c.combatants[j].who
				if (tm.raw[0x73] if tm.raw.size() > 0x73 else 0) < 6:
					if resists(tm, SpecialAffects.CURSE_SNAKES):
						c.message.emit("%s IS UNAFFECTED" % tm.name)
					else:
						SpellCaster.add_affect(tm, SpecialAffects.CURSE_SNAKES, id, dur, lvl)
						snakes(j)
				else:
					c.message.emit("%s SMASHES THEM FLAT" % tm.name)
		82:         # Curse's Confusion (Talonius' Curse magic.pas SpellConfusion, read only; Combat Chat 94; NESSA's): 2d8
			# drawn first, the targets past that many dropped; each saves vs spells, then the add (its blocks drawn,
			# saved or not): saved or refused, "IS UNAFFECTED"; else effect 35 for the spell's time, "IS CONFUSED".
			# What it does at the figure's turns: confusion_turn.
			var most := c.roll(2, 8, "confusion's count")
			for n in mini(targets.size(), most):
				var j: int = targets[n]
				var tm: PartyMember = c.combatants[j].who
				var saved_it := save(tm, 4, 0, m)
				if resists(tm, SpecialAffects.CURSE_CONFUSED) or saved_it:
					c.message.emit("%s IS UNAFFECTED" % tm.name)
				else:
					# Curse's add (fxengine.pas AddEffectWithMessage) takes off a timed copy first, whatever the new
					# one's time (seen: PHILIPPE confused again, his 35 moved after his 137).
					_drop_affect(tm, SpecialAffects.CURSE_CONFUSED)
					SpellCaster.add_affect(tm, SpecialAffects.CURSE_CONFUSED, id, dur, 0)
					c.message.emit("%s IS CONFUSED" % tm.name)
		92:         # Curse's Cone of Cold (Talonius' Curse magic.pas SpellConeOfCold, read only; Combat Chat 94; NESSA's
			# scrolls for the temple): the cone (game.json cone_spells: 2 rays, reach (level + 1) / 2); one damage for
			# all, the level + level d4, cold and magic (element 10); each target saves vs spells for half.
			var dmg := lvl + c.roll(lvl, 4, "cone of cold")
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var hit := dmg
				var sv := save(t, table.field(id, 9), element_save_bonus(t, kind_of(id)), m)
				if sv:
					hit /= 2
				_damage(i, id, j, hit, lvl, sv)
		76:         # Curse's Slay Living (Talonius' Curse magic.pas SpellSlayLiving, read only; Combat Chat 92, h5's draw
			# 547, DOSBox held at 789: the hooded medusa's failed save (d20 6) and it was gone from the arena; ours
			# rolled the save and did nothing): the first target saves vs spells or is slain; a made save costs it
			# 2d8 + 1. (The target's condition-9 effects that cancel it are not read yet.)
			# Curse (Combat Chat 102): the condition-9 effects first: magic resistance (105, 106) draws its d100 and,
			# under its chance (caster level), "IS UNAFFECTED" (effhndlr.pas MagicResistance: drawn when the pending
			# effect, a global left by the last effect added, isn't 0: taken as always so here); a made save's 2d8 + 1
			# goes through the damage handlers (magic resistance again).
			if not targets.is_empty() and not c.combatants[targets[0]].down:
				var j: int = targets[0]
				var tm: PartyMember = c.combatants[j].who
				if SpecialAffects.curse_magic_resistance() and SpecialAffects.magic_resists(tm, table.level(id),
						func(): return c.roll(1, 100, "%s resists" % tm.name), _resolving_caster):
					c.message.emit("%s IS UNAFFECTED" % tm.name)
				elif curse_effect_check() and _cond9_cancels(tm, table.level(id)):
					c.message.emit("%s IS UNAFFECTED" % tm.name)
				elif not save(tm, 4, 0, m):
					c._ray_kill(j, PartyMember.STATUS_DEAD, "IS SLAIN")
				elif SpecialAffects.curse_magic_resistance() or SpecialAffects.record_resistance() >= 0:
					_damage(i, id, j, c.roll(2, 8, "slay living") + 1)
				else:
					c._hurt(j, c.roll(2, 8, "slay living") + 1, 0, true)
		84:         # Curse's Fear (Talonius' Curse magic.pas SpellFear and effhndlr.pas EffFear, read only; Combat Chat 93,
			# h5's draw 815): the cone's figures (cone_spells: 3 rays, 6 long) in order, each a save vs spells: failed,
			# the fear effect (game.json fear_effect: Curse's 142) for the spell's time, its words (fear_words: "RUNS IN
			# TERROR"), forced to flee (the turned flag), quick, a player character's control byte 0xB3 if under 0x80,
			# its target dropped; made, "IS UNAFFECTED". (EffFear's end: tick.) Silver Blades' SpellFear is the same
			# with effect 111 (held as its own) and "FLEES IN TERROR" (Talonius' Silver Blades magic.pas, read only;
			# Combat Chat 180).
			var fear_eff := int(GameData.game().get("fear_effect", 142))
			var fear_words := String(GameData.game().get("fear_words", "RUNS IN TERROR"))
			for j in targets:
				var tm: PartyMember = c.combatants[j].who
				if not save(tm, 4, 0, m):
					# The add's resistances (condition 9: an elf's d100, magic resistance, 129) may refuse the effect
					# ("IS UNAFFECTED"); the flight below is set either way, as SpellFear does.
					if resists(tm, fear_eff):
						c.message.emit("%s IS UNAFFECTED" % tm.name)
					else:
						_add_spell_effect(tm, fear_eff, id, dur, 0)
						# AddEffectWithMessage's line: PrintNameStringAnim with the effect flag (both games' fxengine.pas).
						_own_line(j, "%s %s" % [tm.name, fear_words])
					c.combatants[j].turned_undead = true
					c.combatants[j].quick = true
					if tm.morale <= 0x7F:
						SpellCaster.set_control(tm, 0xB3)
					c.combatants[j].target = -1
				else:
					c.message.emit("%s IS UNAFFECTED" % tm.name)
		98:         # Curse's Wand of Defoliation (Combat Chat 91)
			_defoliate(i, id)
		65:         # Wand of Magic Missiles: 2d4+2
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				if t.has_affect(EFFECT_SHIELD):
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				_damage(i, id, j, c.roll(2, 4, "magic missiles") + 2)
		12, 35, 59: # Enlarge, Strength, Giant Strength
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var v := Strength.enlarge_target(lvl) if id == 12 else Vector2i(21, 0)
				if id == 35:
					v = Strength.spell_target(t, func(n, d): return c.roll(n, d, "strength"))
				if id == 12:
					v = SpecialAffects.enlarge_target(lvl, v)
					if SpecialAffects.enlarge_refused(t, v):
						c.message.emit("%s IS UNAFFECTED" % t.name)
						continue
				# Curse's Strength and Giant Strength by the same test (Combat Chat 98; magic.pas SpellStrength: nothing
				# and no message; SpellGiantStrength: no IS STRONGER, its duration drawn above)
				elif SpecialAffects.enlarge_refused(t, v):
					if id == 59:
						SpecialAffects.giant_strength_refused(t)
					continue
				# Giant Strength's 1d4 x 10 + 40 minutes is the one roll above (GAME.OVR 0x2783D; Combat Chat 52, Player 48's
				# p45i5 draw 4307: BRAM's potion, one d4 in the original, ours rolled it again here).
				if Strength.add(t, table.effect(id), id, v.x, v.y, dur):
					c.message.emit("%s %s" % [t.name, SpecialAffects.enlarge_words(id)])
				if c.types != null:
					t.recalculate(c.types)
		57:         # Potion of Speed
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				if t.has_affect(EFFECT_SLOW):
					# A slowed drinker loses Slow instead of being hastened, in all three games (Talonius' Pool v1.3
					# PotionOfSpeedHandler, Curse's and Silver Blades' magic.pas SpellPotionOfSpeed, read only:
					# RemoveEffectWithMessage, then no ResolveSpell). Pool's and Curse's say IS CURED; Silver's prints
					# nothing (game.json unslow_words ""). DOSBox, Combat Chat 182 (Silver, save J's commander fight,
					# combat177 c182pos.log 429.71-441.04): GARRET slowed (effect 42, 5 minutes) drank his Potion: his
					# effects went to none, no Haste, no dice, no line. Before, ours left Slow on and did nothing.
					SpellCaster.remove_effect(t, EFFECT_SLOW)
					var words := String(GameData.game().get("unslow_words", "IS CURED"))
					if words != "":
						c.message.emit("%s %s" % [t.name, words])
					continue
				# Combat Chat 46 (the spell matrix, spd2: BAKSHI, a half-elf, drinks one at level 12): the 5d4 minutes are
				# the cast's duration (0x27826, drawn once; ours drew them again), the add (0x2C540) runs the resistances
				# (a half-elf's d100, 0x11A4D), and the effect is marked at once (power 12 -> 28 before the next draw),
				# as Haste's cast.
				if resists(t, EFFECT_HASTE):
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				SpellCaster.add_affect(t, EFFECT_HASTE, id, dur, lvl)
				# Silver Blades: "IS HASTENED" (game.json speed_words; DOSBox, Combat Chat 181: GARRET's Potion).
				c.message.emit("%s %s" % [t.name, String(GameData.game().get("speed_words", "IS SPEEDY"))])
				haste_mark(t)
		_ when id == int(GameData.game().get("youth_id", -1)):
			# Silver Blades' and Pools' Elixir of Youth (game.json youth_id 63; Talonius' Silver Blades and Pools magic.pas
			# SpellYouth, read only; code only, Combat 246): the caster's age less 1d4 + 1; under 18: 18, "<NAME> IS NOW
			# 18 YEARS OLD", else "<NAME> BECOMES YOUNGER". Ours ran Pool's Dust of Disappearance for it.
			var age := m.age - (c.roll(1, 4, "youth") + 1)
			m.age = maxi(age, 18)
			if m.raw.size() > 0x31:
				m.raw.encode_u16(0x30, m.age)     # the record keeps it (the saves write the record)
			c.message.emit(("%s IS NOW 18 YEARS OLD" if age < 18 else "%s BECOMES YOUNGER") % m.name)
		63:         # Dust of Disappearance: the caster's whole side (Pool). Curse (Combat Chat 102; Talonius' Curse cbtacts.pas
			# CastSpellCombat's last case, read only: target type 7, so (7 and 3) + 1 = 4 picks, Escape ends them; seen in
			# DOSBox, Combat 101: MATHEW's two TARGETs dusted MATHEW and MARK): the figures picked, a duration drawn for each (ResolveSpell).
			var side: Array[int] = []
			if SpellTable.named_count() > 56:
				side = targets.duplicate()
			else:
				for j in range(c.combatants.size()):
					if not c.combatants[j].down and c.combatants[j].team == me.team:
						side.append(j)
			for j in side:
				var t: PartyMember = c.combatants[j].who
				SpellCaster.add_affect(t, EFFECT_DISAPPEAR, id, c.roll(2, 10, "duration") * 10, lvl)
				c.message.emit("%s IS INVISIBLE" % t.name)
		62:         # Potion of Healing
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var amount := c.roll(2, 4, "healing") + 2
				if not SpecialAffects.diseased(t):
					t.hp = mini(t.hp + amount, t.hp_max)
					if c.combatants[j].down and t.status == PartyMember.STATUS_DYING:
						# A fallen figure stops dying but stays down this fight (lab: the orc
						# Bakshi healed rolled no initiative the next round; assumed: whether
						# the original shows it unconscious is not yet checked).
						t.status = PartyMember.STATUS_UNCONSCIOUS
						c.combatants[j].bleeding = 0
					c.message.emit("%s IS HEALED" % t.name)
		26:         # Slow Poison (GAME.OVR 0x28873, as outside fights: SpellCaster)
			# Lab, Combat Chat 4 (4:21's frogs, Bakshi poisoned dead, Brother Sean beside his body,
			# CAST, MANUAL onto the body, TARGET): "BAKSHI / IS AFFECTED", "BAKSHI / GETS BACK
			# UP", standing on his square at 1 HP; he acted again from the next round. Nothing on
			# a target that isn't poisoned (or is animated).
			for j in targets:
				var e: Dictionary = c.combatants[j]
				var t: PartyMember = e.who
				if t.status == PartyMember.STATUS_ANIMATED or not t.has_affect(SpellCaster.POISONED):
					continue
				if t.hp <= 0:
					t.hp = 1
				# Power 0xFF, not the level (GAME.OVR 0x288CA, the same handler as outside fights; DOSBox, Combat Chat 61,
				# sp_kob: BAKSHI's Slow Poison on himself in a fight: 16:60/255; main chat 133's request).
				# The effect goes on through the add-effect routine (0x278DB -> 0x2C540), so the target's category 9
				# runs: an elf's or half-elf's d100 (0x115ED, 0x11A3F; DOSBox, sp_kob: BAKSHI's d100 at draw 2046,
				# before the order's), magic resistance clearing the effect.
				if not resists(t, -1, SpellCaster.SLOWED_POISON):
					SpellCaster.add_affect(t, SpellCaster.SLOWED_POISON, id, table.duration_for(id, lvl), 0xFF)
				c.message.emit("%s IS AFFECTED" % t.name)
				if t.status != PartyMember.STATUS_OKAY:
					if e.down:
						c.stand_up(j, t.hp)     # "GETS BACK UP" (someone on the body: stays down, assumed)
					else:
						t.status = PartyMember.STATUS_OKAY
						c.message.emit("%s GETS BACK UP" % t.name)
				SpellCaster.add_affect(t, SpellCaster.POISON_TICK, id, 10, 0xFF)
		_ when id == int(GameData.game().get("harm_id", -1)):
			# Silver Blades' and Pools' Harm (game.json harm_id 56; Talonius' Silver Blades and Pools magic.pas SpellHarm,
			# read only; code only, Combat 246): on its one target, no save: the disease effect (34, Pool's own id kept;
			# no time), "<NAME> IS DISEASED", then damage from magic of its HP less 1d4 (none when that is 0 or less).
			# Ours ran Pool's Restoration (56) for it: nothing happened.
			if not targets.is_empty():
				var j: int = targets[0]
				var t: PartyMember = c.combatants[j].who
				SpellCaster.add_affect(t, int(GameData.game().get("harm_effect", 34)), id, 0, 0)
				c.message.emit("%s IS DISEASED" % t.name)
				var dmg := t.hp - c.roll(1, 4, "harm")
				if dmg > 0:
					_damage(i, id, j, dmg)
		_ when id == LevelDrain.restoration_id():
			# Restoration (GAME.OVR 0x29C5B): LevelDrain; nothing on the undrained. Its id by game (Pools 102; Silver
			# Blades has none, its 56 is Harm: Combat 246).
			var ct := ClassTables.shared(CharacterSheet.game_path) if CharacterSheet.game_path != "" else null
			for j in targets:
				if ct == null:
					break
				var said := LevelDrain.restore_any(c.combatants[j].who, ct, table)
				if said != "":
					c.message.emit(said)
		48, 55:     # Haste, Slow: up to the caster's level of figures, the other cancelled first
			var other := EFFECT_SLOW if id == 48 else EFFECT_HASTE
			var left := lvl
			for j in targets:
				var e: Dictionary = c.combatants[j]
				if (id == 48) != (e.team == me.team) or left <= 0:
					continue
				left -= 1
				var t: PartyMember = e.who
				var a := _affect(t, other)
				if not a.is_empty():
					t.affects.erase(a)
					continue
				# The add (0x278DB -> 0x2C540) runs the resistances as for any effect: a half-elf's or an elf's
				# d100 (Combat Chat 33, the spell lab's Haste on BAKSHI, a half-elf: GAME.OVR 0x11A4D).
				if resists(t, table.effect(id)):
					c.message.emit("%s IS UNAFFECTED" % t.name)
					continue
				SpellCaster.add_affect(t, table.effect(id), id, dur, lvl)
				c.message.emit("%s %s" % [t.name, "IS HASTED" if id == 48 else "IS SLOWED"])
				if id == 48:
					# Marked at once (Combat Chat 44, hak1: HOLD before the draw after the cast's d100 shows the
					# effect added and its power bit 0x10 already set, at both casts; ours waited for the round).
					haste_mark(t)
		41, 46:     # Dispel Magic (GAME.OVR 0x2939D, the camp's handler too; main chat 81, checks 202, 203)
			# Once per figure in the area: each effect with a power below 255 (not the racial ones) goes on
			# its own d100, at most 50, + 5 a caster level above the power's low four bits, - 2 a level below;
			# an effect that goes runs its end; IS AFFECTED when one went. The original reads the list's first
			# entry (DS:0x6C95) on every pass instead of entry n (0x6C91 + 4n, as 0x2794E does): only the first
			# figure is dispelled, once per figure caught (original bug #15, Combat Chat 38).
			dispel(targets, lvl)
		74 when SpellTable.named_count() > 56:
			# Curse's Flame Strike (Talonius' Curse magic.pas SpellFlameStrike and ResolveSpell, fxengine.pas
			# InflictNonWeaponDamage, read only; Combat Chat 152, P199): one 6d8 drawn before the targets, fire (element
			# 9); each target saves, then the damage routine's condition 6 (an efreet's 113: one off a die, 6 dice) on
			# the whole damage, then the save halves it. Ours did nothing for it (the generic effect path). Not filmed.
			var dmg := c.roll(6, 8, "flame strike damage")
			for j in targets:
				var t: PartyMember = c.combatants[j].who
				var hit := dmg
				var sv := table.field(id, 8) != 0 and save(t, table.field(id, 9), element_save_bonus(t, kind_of(id)), m)
				if t.has_affect(SpecialAffects.CURSE_FIRE_REDUCE):
					hit = SpecialAffects.curse_fire_reduce(hit, 6)
				if sv:
					hit = 0 if table.field(id, 8) == 1 else hit / 2
				_damage(i, id, j, hit, 6, sv)
		_:
			_effects(i, id, targets, dur, lvl, saved)


## Silver Blades' Feeblemind (game.json feeblemind; Talonius' Silver Blades magic.pas SpellFeeblemind, effhndlr.pas
## EffFeeblemind, read only): its one target's spell save is shifted by class while it rolls (the save value: clerics,
## cleric-fighters, cleric-thieves 1 easier; rangers 1 harder at level 8, 2 above; paladins 4 harder from 9; magic-users,
## fighter-mages, fighter-mage-thieves, mage-thieves 4 harder for a human, else 2; cleric-fighter-mages, cleric-rangers,
## cleric-mages 2 harder); every other class (fighters, thieves, the monsters') isn't touched: no save. Failing, the
## effect (68) is added and its handler makes Intelligence and Wisdom 3, "IS MADE STUPID", no casting this round and a
## begun spell lost; otherwise "IS UNAFFECTED". The cleric arm leaves the original's "applies" flag unset (stack
## garbage): taken as applying, as seen (seed 101, draw 666: TOMAS's save rolled). Seen: Combat 177, the commander's
## fight from save J at seed 404 (lab combat177/f404b.log, draw 659): KELVAN, ranger 13, spell save 13, d20 13 fails;
## his record's Intelligence 13 -> 3, Wisdom 14 -> 3. Ours before: any target saved at its own value, a failure added
## Pool's 0x44 (a hit that paralyses).
## Curse's (game.json feeblemind rules "curse"; Talonius' Curse magic.pas SpellFeeblemind, effhndlr.pas EffFeeblemind,
## read only): every class rolls, the save value 1 easier for a cleric (class 0), 4 harder for a magic-user (5), 2 harder
## for any other; failing, its own 68 makes Intelligence and Wisdom 7, "IS STUPID", no casting, a begun spell lost; no
## line when it saves. Ours before: a plain save and the effect alone.
## Silver Blades' Disintegrate (game.json disintegrate_id 111; Talonius' Silver Blades magic.pas SpellDisintegrate,
## fxengine.pas TriggerEffectsWithCondition 9 and CheckSpellResistance, effhndlr.pas, read only): its one target's
## condition-9 effects first, in the original's order: magic resistance never stops it (the pending damage is set and
## the element mask lacks 8, so CheckSpellResistance leaves before its d100); a half-elf's 18 and an elf's 95 draw their
## d100 (they cancel only a Sleep or Charm being added); Mirror Image (28) may take it ("LOST AN IMAGE"); Minor Globe
## stops levels 1-3 only. Then a save vs spells: failed, DEAD, "DISINTEGRATES"; made or cancelled, no line. DOSBox
## (Combat 180, save J's commander fight, 111 poked into NESSA's slots; lab combat177 c180disa.log draw 120): a BC
## TROOPER's d20 8 fails, BC TROOPER / DISINTEGRATES, its status 6, HP 0. Ours before: the spell table's effect, IS
## UNAFFECTED.
func disintegrate(i: int, id: int, targets: Array) -> void:
	if targets.is_empty() or c.combatants[targets[0]].down:
		return
	var j: int = targets[0]
	var tm: PartyMember = c.combatants[j].who
	if tm.has_affect(18):
		c.roll(1, 100, "%s resists" % tm.name)
	if image_takes_it(tm, id):
		return
	if tm.has_affect(95):
		c.roll(1, 100, "%s resists" % tm.name)
	if not save(tm, 4, 0, c.combatants[i].who):
		c._ray_kill(j, PartyMember.STATUS_DEAD, "DISINTEGRATES")


## Pools of Darkness' Destruction and Power Word Kill (game.json pools_kills; Combat 247; Talonius' Pools magic.pas
## SpellDestruction and SpellPowerWordKill, fxengine.pas CheckSpellResistance, read only). Neither saves. Destruction: its
## one target, unless its record's immunity bit (immune: [offset, mask], 0x1A5 bit 3) or the condition-9 effects stop it,
## IS DESTROYED (status 8, gone, no body); else IS UNAFFECTED. Power Word Kill: a first target of 11-60 maximum HP, else
## every target of 10 or less, IS SLAIN (dead) unless the condition-9 effects stop it (no line then). The condition-9
## effects ours reads: spell resistance, the record's byte (resist_at 0x1EB), a d100 at or under it + 5 x (11 - the
## caster's level) cancels, then a mirror image takes it. DOSBox (lab combat247, the Palace's finale, g320 H_ck76): o_sp5
## b01_02 NESSA's Power Word Kill, MINION OF BANE (45 HP) IS SLAIN, its figure gone; o_d13 b01_00 ALWYN's Destruction on
## himself (range 0: only the caster or a figure beside him), ALWYN IS DESTROYED, no body (b01_06), his status 8, HP 0.
## Ours before: the table's effect (nothing happened).
func pools_kill(i: int, id: int, targets: Array, cfg: Dictionary) -> void:
	var destruction := id == int(cfg.get("destruction", -1))
	var lvl := level_of(c.combatants[i].who, id)
	var picked: Array = []
	if destruction:
		picked = targets.slice(0, 1)
	elif not targets.is_empty():
		var hp0: int = (c.combatants[targets[0]].who as PartyMember).hp_max
		if hp0 > 10 and hp0 <= 60:
			picked = [targets[0]]
		else:
			for j in targets:
				if (c.combatants[j].who as PartyMember).hp_max <= 10:
					picked.append(j)
	for j in picked:
		if c.combatants[j].down:
			continue
		var tm: PartyMember = c.combatants[j].who
		var cancelled := _pools_cancelled(tm, lvl, id, cfg)
		var is_immune := _pools_immune(tm, cfg)
		if destruction:
			if cancelled or is_immune:
				c.message.emit("%s IS UNAFFECTED" % tm.name)
			else:
				c._ray_kill(j, LevelDrain.STATUS_GONE, "IS DESTROYED")
		elif not cancelled:
			c._ray_kill(j, PartyMember.STATUS_DEAD, "IS SLAIN")


## Pools' Meteor Swarm (game.json meteor_swarm; Combat 248; Talonius' Pools magic.pas SpellMeteorSwarm, pathing.pas
## WalkLine, read only). Four meteors, one for each diagonal of the aim point (up-left, up-right, down-left, down-right):
## each lands on the first of four cells with a clear line from the caster (the diagonal; the aim's column on the row
## left by the last try; the diagonal's column on the aim's row; the aim's column), a blocked line cutting its cell to
## the blocking one (kept for the next try, as the original's shared cell is). The figures on the line from the caster
## to it (the cone walk, one ray, the line's own length) take 10d4 of fire with no save, then those within 1 of it
## (nearest first, a clear line from it) 10d4, a save vs spells halving it; the caster's side too, a figure met twice
## hit twice; each figure's dice before its save. DOSBox (lab combat248 o_ms4, the Palace finale, NESSA at 27,11 aiming
## at the minion at 29,13 beside GARRET 28,12): GARRET TAKES 25 ... FROM FIRE (the first line), then the first blast's
## HALDOR 15, MINION OF BANE 15, NESSA 20 (and GARRET's 24 between frames: 62 -> 13 with the 25 and the last 19), the
## second blast's MINION OF BANE 29 / GOES DOWN, the third line's HALDOR 18, the fourth line's GARRET 19 / GOES DOWN, AND
## IS DYING; memory after: HALDOR 159 -> 126, NESSA 70 -> 50. Ours before: the table's effect (nothing).
func meteor_swarm(i: int, id: int) -> void:
	var o: Vector2i = c.combatants[i].cell
	var aim := _cast_cell
	var cell := aim
	for mode in 4:
		var dx := -1 if mode % 2 == 0 else 1
		var dy := -1 if mode < 2 else 1
		var reach := 0
		for dir in 4:
			match dir:
				0:
					cell = aim + Vector2i(dx, dy)
				1, 3:
					cell.x = aim.x
				2:
					cell = Vector2i(aim.x + dx, aim.y)
			var w := _meteor_walk(o, cell)
			cell = w[1]
			reach = int(w[2]) / 2
			if w[0]:
				break
		var hit: Array[int] = cone_targets(i, cell, 1, reach)
		var first := hit.size()
		var near: Array[int] = []
		for j in c.combatants.size():
			if c.combatants[j].down:
				continue
			for q in c.cells(c.combatants[j]):
				if c.range_between(cell, q) <= 1 and c.line_steps(cell, q).y == 1:
					near.append(j)
					break
		c.by_distance_from(cell, near)
		hit.append_array(near)
		for k in hit.size():
			var j: int = hit[k]
			if c.combatants[j].down:
				continue
			var dmg := c.roll(10, 4, "meteor swarm damage")
			if k < first:
				_damage(i, id, j, dmg)
			else:
				var sv := save(c.combatants[j].who, 4, 0, c.combatants[i].who)
				_damage(i, id, j, dmg / 2 if sv else dmg, 10, sv)


## WalkLine (Pools pathing.pas): [clear, end cell, length in half steps]; a cell whose ground blocks the view ends the
## line there.
func _meteor_walk(o: Vector2i, t: Vector2i) -> Array:
	var w := _cline(o, t)
	while true:
		var p: Vector2i = w.cur
		if c.field != null and (not c.field.in_bounds(p.x, p.y) or not c.field.see_through(p.x, p.y)):
			return [false, p, int(w.dist)]
		if not _cline_step(w):
			break
	return [true, w.cur, int(w.dist)]


## Pools' Power Word Blind (game.json power_word_blind; Combat 248; Talonius' Pools magic.pas SpellPowerWordBlind, read
## only): the aim's figures in order while their maximum HP stay within the budget (100): each one whose maximum HP fits
## what is left is blinded (the blind effect, 33, no save, the spell's own duration, "IS BLINDED"); one that doesn't fit
## is passed over. A d4 is drawn first for a duration ((d4 + 1), x 10 under 51 HP) that the original never uses.
## DOSBox (lab combat248 o_g9 b01_05, the Palace finale, two minions of 45 kept): NESSA's cast, MINION OF BANE IS
## BLINDED (the one in the aim's reach). Ours before: nothing.
func power_word_blind(id: int, targets: Array, dur: int, lvl: int, cfg: Dictionary) -> void:
	var budget := int(cfg.get("budget", 100))
	c.roll(1, 4, "power word blind duration (unused)")
	var effect := SpecialAffects.own_id(int(cfg.get("effect", 33)))
	var total := 0
	for j in targets:
		if total > budget:
			break
		var t: PartyMember = c.combatants[j].who
		if c.combatants[j].down or t.hp_max > budget or t.hp_max + total > budget:
			continue
		total += t.hp_max
		if resists(t, effect):
			c.message.emit("%s IS UNAFFECTED" % t.name)
			continue
		_add_spell_effect(t, effect, id, dur, lvl)
		c.message.emit("%s %s" % [t.name, String(cfg.get("words", "IS BLINDED"))])


## Pools' condition-9 check for a spell on `tm` (pools_kill, pools_slay_living): spell resistance, the record's byte
## (cfg resist_at, 0x1EB): a d100 at or under it + 5 x (11 - the caster's level) cancels; then a mirror image takes it.
func _pools_cancelled(tm: PartyMember, lvl: int, id: int, cfg: Dictionary) -> bool:
	var rec: PackedByteArray = tm.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var ra := int(cfg.get("resist_at", -1))
	var resist: int = rec[ra] if ra >= 0 and rec.size() > ra else 0
	if resist > 0:
		var chance := (resist + 5 * (11 - lvl)) & 0xFF
		if c.roll(1, 100, "%s resists" % tm.name) <= chance:
			return true
	return image_takes_it(tm, id)


## Pools' immunity bit (cfg immune: [offset, mask], the record's 0x1A5 bit 3).
static func _pools_immune(tm: PartyMember, cfg: Dictionary) -> bool:
	var rec: PackedByteArray = tm.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var immune: Array = cfg.get("immune", [0x1A5, 8])
	return rec.size() > int(immune[0]) and (rec[int(immune[0])] & int(immune[1])) != 0


## Pools' Otto's Irresistible Dance (game.json otto_dance; Combat 248; Talonius' Pools magic.pas SpellIrresistibleDance,
## effhndlr.pas EffDancing and EffClearGuard, fxengine.pas RollSavingThrow, read only): a to-hit roll at the first target;
## a hit adds the lose-turn effect (27: its turn ends as it starts, Combat.turn_lost) with no line, then the dance (its own
## 118: every save it rolls fails, its AC 4 worse) "BEGINS TO DANCE WILDLY", each for its own 1d4 + 1 rounds; a miss
## does nothing. DOSBox (lab combat248 o_q3 b01_03, the Palace finale, the spell poked into NESSA's memory, cast on
## herself): NESSA BEGINS TO DANCE WILDLY. Ours before: the table's effect, no line.
func otto_dance(i: int, targets: Array, lvl: int, cfg: Dictionary) -> void:
	if targets.is_empty() or c.combatants[targets[0]].down:
		return
	var j: int = targets[0]
	var t: PartyMember = c.combatants[j].who
	if not _touch_roll(i, j):
		return
	var id := int(cfg.get("id", 121))
	var lose := SpecialAffects.own_id(int(cfg.get("lose_turn_effect", 27)))
	SpecialAffects.note_effect(lose)
	if not resists(t, lose):
		_add_spell_effect(t, lose, id, c.roll(1, 4, "dance lost turns") + 1, lvl)
	var eff := SpecialAffects.own_id(int(cfg.get("effect", 118)))
	SpecialAffects.note_effect(eff)
	var d := c.roll(1, 4, "dance rounds") + 1
	if resists(t, eff):
		c.message.emit("%s IS UNAFFECTED" % t.name)
		return
	_add_spell_effect(t, eff, id, d, lvl)
	c.message.emit("%s %s" % [t.name, String(cfg.get("words", "BEGINS TO DANCE WILDLY"))])


## Pools' Mass Charm (game.json mass_charm; Combat 248; Talonius' Pools magic.pas SpellMassCharm, fxengine.pas
## AddEffectWithMessage, read only): hit dice up to twice the caster's level, the targets in order: one of the caster's
## side is passed over (DOSBox, lab combat248 o_s2, the Palace finale, the spell poked into NESSA's memory and aimed at
## herself: no line at all); one without the record's charmable bit (immune: [0x1A5, 2]) or larger than 1 IS UNAFFECTED
## and costs nothing; any other whose hit dice still fit costs them, saves vs spells at -2 (made: IS UNAFFECTED), then the
## condition-9 effects; taken, the charm (11, power the caster's side x 128 + its level) IS CHARMED, its handler moving
## the figure to the caster's side at once. The budget spent exactly ends the spell.
func pools_mass_charm(i: int, id: int, targets: Array, dur: int, lvl: int, cfg: Dictionary) -> void:
	var me: Dictionary = c.combatants[i]
	var limit := lvl * 2
	var total := 0
	var flag: Array = cfg.get("immune", [0x1A5, 2])
	for j in targets:
		if total == limit and limit > 0:
			break
		var e: Dictionary = c.combatants[j]
		var t: PartyMember = e.who
		if int(e.team) == int(me.team):
			continue
		var rec: PackedByteArray = t.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		var at := int(flag[0])
		var charmable := rec.size() > at and (rec[at] & int(flag[1])) != 0
		if not charmable or t.is_large():
			c.message.emit("%s IS UNAFFECTED" % t.name)
			continue
		var cost: int = t.raw[0x73] if t.raw.size() > 0x73 else 1
		if cost + total > limit:
			continue
		total += cost
		var kept := save(t, 4, -2, me.who)
		SpecialAffects.note_effect(EFFECT_CHARM)
		if kept or resists(t, EFFECT_CHARM):
			c.message.emit("%s IS UNAFFECTED" % t.name)
			continue
		_add_spell_effect(t, EFFECT_CHARM, id, dur, ((int(me.team) << 7) + lvl) & 0xFF)
		c.message.emit("%s IS CHARMED" % t.name)
		for a in t.affects:
			if int(a.effect) != EFFECT_CHARM:
				continue
			if (int(a.value) & 0x20) == 0:
				a.value = (int(a.value) + 0x20 + int(e.team) * 0x40) & 0xFF
				e.team = int(a.value) >> 7
				e.quick = true
				e.target = -1
				if t.morale <= 0x7F:
					SpellCaster.set_control(t, 0xB3)
			c.combat_morale = 100
			break


## Pools' dance (game.json otto_dance effect): every save its carrier rolls fails, the d20 still drawn.
static func dancing(m: PartyMember) -> bool:
	var cfg: Dictionary = GameData.game().get("otto_dance", {})
	return not cfg.is_empty() and m.has_affect(SpecialAffects.own_id(int(cfg.get("effect", 118))))


## Pools of Darkness' Flesh to Stone (game.json pools_kills flesh_to_stone; Combat 248; Talonius' Pools magic.pas
## SpellFleshToStone, read only): its first target, unless the condition-9 effects stop it, saves vs spells (type 4);
## failed, IS TURNED TO STONE (stoned, out of the fight); a made save or a resisted spell prints nothing. DOSBox (lab
## combat248 o_p14, the Palace finale, the spell poked into NESSA's memory, cast on herself): she saved, no line in 16
## frames, her status 0 after. Ours before: the table's effect.
func pools_flesh_to_stone(i: int, id: int, targets: Array, cfg: Dictionary) -> void:
	if targets.is_empty() or c.combatants[targets[0]].down:
		return
	var j: int = targets[0]
	var tm: PartyMember = c.combatants[j].who
	if _pools_cancelled(tm, level_of(c.combatants[i].who, id), id, cfg):
		return
	if not save(tm, 4, 0, c.combatants[i].who):
		c._ray_kill(j, SpecialAffects.STONED, "IS TURNED TO STONE")


## Pools of Darkness' Slay Living (game.json pools_kills slay_living; Combat 248; Talonius' Pools magic.pas SpellSlayLiving,
## read only): its first target, unless the condition-9 effects stop it (IS UNAFFECTED), saves vs spells (type 4); a
## failed save without the record's immunity bit (0x1A5 bit 3) IS SLAIN, else 2d8 + 1 of magic. Silver's form tests its
## immunity flag first and leaves an immune target UNAFFECTED. DOSBox (lab combat248, the Palace's finale, g320 H_ck76,
## every foe but one minion downed by pdfoes.py; ALWYN beside it): o_m5 b01_02, MINION OF BANE (0x1A5 = 0x58) TAKES 9
## POINTS OF DAMAGE FROM MAGIC, 45 -> 36 (its record's +0x1FC 36 after). Ours before: Curse's form (slain on a failed
## save whatever the bit).
func pools_slay_living(i: int, id: int, targets: Array, cfg: Dictionary) -> void:
	if targets.is_empty() or c.combatants[targets[0]].down:
		return
	var j: int = targets[0]
	var tm: PartyMember = c.combatants[j].who
	if _pools_cancelled(tm, level_of(c.combatants[i].who, id), id, cfg):
		c.message.emit("%s IS UNAFFECTED" % tm.name)
	elif not save(tm, 4, 0, c.combatants[i].who) and not _pools_immune(tm, cfg):
		c._ray_kill(j, PartyMember.STATUS_DEAD, "IS SLAIN")
	else:
		_damage(i, id, j, c.roll(2, 8, "slay living") + 1, 1, false, true)


## Silver Blades' Delayed Blast Fireball (game.json delayed_blast; P256, Combat 233; Talonius' Silver Blades magic.pas
## SpellDelayedBlastFireball and effhndlr.pas EffDelayedBlastFireball, read only). The delay answered in segments
## (BLAST DELAY IN SEGMENTS (1-50)?, Esc 0) is rounded to rounds, (segs + 5) / 10. None: the caster's level + that many
## d6 of fire on the aim's figures at once, half on a save. Otherwise SETS A DELAYED BLAST FIREBALL., the blast kept
## with its cell and the caster's count of blasts already set, and the effect (100, its own) on the caster for the
## rounds with strength level + count x 16; when the effect runs out in the fight, that blast goes off (blast_goes_off).
## DOSBox (Combat 233, save J's commander fight, 115 poked into NESSA; lab combat233 f/db13, db14, dc4): the prompt
## after TARGET; Enter (0): DURGIN TAKES 24 POINTS OF DAMAGE FROM FIRE that turn; 10: the blast at the round's end
## (ALWYN 66 -> 7, NESSA 56 -> 5). Ours before: nothing (the table's effect, none).
func delayed_blast(i: int, segs: int, w: Dictionary) -> void:
	var db: Dictionary = GameData.game().get("delayed_blast", {})
	var me: Dictionary = c.combatants[i]
	var m: PartyMember = me.who
	var lvl := int(w.lvl)
	var rounds := (segs + 5) / 10
	if rounds <= 0:
		var dmg := lvl + c.roll(lvl, 6, "delayed blast damage")
		_blast_damage(i, int(w.id), w.targets, dmg, lvl, table.field(int(w.id), 9))
		return
	var blasts: Array = me.get("blasts", [])
	var cnt := blasts.size()
	blasts.append({"cell": w.cell, "cnt": cnt, "lvl": lvl, "id": int(w.id)})
	me.blasts = blasts
	# Appended as Silver's AddEffect does (a second blast's effect beside the first; Pool's add_affect would end it).
	var eff := SpecialAffects.own_id(int(db.get("effect", 100)))
	SpecialAffects.note_effect(eff)
	m.affects.append({"effect": eff, "spell": int(w.id), "minutes": rounds, "value": (lvl + cnt * 16) & 0xFF})
	c.message.emit("%s %s" % [m.name, String(db.get("set_words", "SETS A DELAYED BLAST FIREBALL."))])


## A delayed blast whose effect ran out (strength / 16 its count): DELAYED BLAST FIREBALL GOES OFF on row 24, then every
## figure within 3 of its cell (line of sight from it) takes the level + level d6 of fire, one roll, half on a save vs
## spells. The original takes the caster's magic-user level then; ours the casting level kept with the blast.
func blast_goes_off(k: int, cnt: int) -> void:
	var db: Dictionary = GameData.game().get("delayed_blast", {})
	var blasts: Array = c.combatants[k].get("blasts", [])
	var b: Dictionary = {}
	for x in blasts:
		if int(x.cnt) == cnt:
			b = x
			break
	if b.is_empty():
		return
	blasts.erase(b)
	var at: Vector2i = b.cell
	var r := int(db.get("radius", 3))
	var cells: Array[Vector2i] = []
	for y in range(at.y - r * 2 - 1, at.y + r * 2 + 2):
		for x in range(at.x - r * 2 - 1, at.x + r * 2 + 2):
			var p := Vector2i(x, y)
			if c.field.in_bounds(x, y) and c.range_between(at, p) <= r and c.line_steps(at, p).y == 1:
				cells.append(p)
	var targets := _people_in(cells)
	c.by_distance_from(at, targets)
	c.message.emit(String(db.get("off_words", "DELAYED BLAST FIREBALL GOES OFF")))
	var lvl := int(b.lvl)
	var dmg := lvl + c.roll(lvl, 6, "delayed blast damage")
	_blast_damage(k, int(b.id), targets, dmg, lvl, 4)


func _blast_damage(i: int, id: int, targets: Array, dmg: int, lvl: int, save_kind: int) -> void:
	var m: PartyMember = c.combatants[i].who
	for j in targets:
		if c.combatants[j].down:
			continue
		var t: PartyMember = c.combatants[j].who
		var sv := save(t, save_kind, element_save_bonus(t, SpecialAffects.FIRE), m)
		_damage(i, id, j, dmg / 2 if sv else dmg, lvl, sv)


## Silver Blades' Death Spell (game.json death_spell; P247, Combat 222; Talonius' Silver Blades magic.pas
## SpellDeathSpell, read only): one budget of 4d20 x 2 is spent on the area's figures in the list's order (the 3 x 3
## round the aim, area 9), each costing by its record's highest level (death_spell level_at, 0xEE): 0 1, 1 2, 2-3 8,
## 4-5 16, 6 16 up to 51 maximum hit points (hp_at, 0x70) else 20, 7-8 20, above 162. A figure the budget still covers
## and whose record lacks the immunity bit (immune: [offset, mask], targetFlags 0x15E bit 3) DROPS DEAD (KillCreature:
## no save, no magic resistance); any other is skipped and the budget goes on to the next. Ours before: the table's
## effect (none), nothing happened (Jeremy's drider fight).
func death_spell(targets: Array) -> void:
	var ds: Dictionary = GameData.game().get("death_spell", {})
	var budget := c.roll(4, 20, "death spell") * 2
	var immune: Array = ds.get("immune", [350, 8])
	for j in targets:
		var t: PartyMember = c.combatants[j].who
		var g: PackedByteArray = t.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		var at := int(ds.get("level_at", 0xEE))
		var top := 0
		if g.size() > at:
			top = g[at] - 256 if g[at] > 127 else g[at]
		else:
			for k in 8:
				top = maxi(top, t.level_in(k))
		var hp_at := int(ds.get("hp_at", 0x70))
		var hp_max: int = g[hp_at] if g.size() > hp_at else t.hp_max
		var cost := 162
		if top <= 0:
			cost = 1
		elif top == 1:
			cost = 2
		elif top <= 3:
			cost = 8
		elif top <= 5:
			cost = 16
		elif top == 6:
			cost = 16 if hp_max <= 51 else 20
		elif top <= 8:
			cost = 20
		var off := int(immune[0])
		var is_immune := g.size() > off and (g[off] & int(immune[1])) != 0
		if not is_immune and budget >= cost:
			budget -= cost
			c._ray_kill(j, PartyMember.STATUS_DEAD, "DROPS DEAD")


const FEEBLE_CLERIC := [0, 8, 12]
const FEEBLE_MAGE := [5, 13, 15, 16]
const FEEBLE_PLUS2 := [9, 10, 11]
func feeblemind(i: int, id: int, targets: Array, dur: int, lvl: int) -> void:
	if targets.is_empty():
		return
	var j: int = targets[0]
	var t: PartyMember = c.combatants[j].who
	var top := 0
	for k in 8:
		top = maxi(top, t.level_in(k))
	var fm: Dictionary = GameData.game().get("feeblemind", {})
	var curse := str(fm.get("rules", "silver")) == "curse"
	var shift := 0
	var hit := true
	if curse:
		shift = -1 if t.class_id == 0 else (4 if t.class_id == 5 else 2)
	elif t.class_id in FEEBLE_CLERIC:
		shift = -1
	elif t.class_id == 4:
		shift = 1 if top == 8 else (2 if top >= 9 else 0)
	elif t.class_id == 3:
		shift = 4 if top >= 9 else 0
	elif t.class_id in FEEBLE_MAGE:
		shift = 4 if t.race_id == int(GameData.game().get("human_race", 6)) else 2
	elif t.class_id in FEEBLE_PLUS2:
		shift = 2
	else:
		hit = false
	var effect: int = int(fm.get("effect", SpecialAffects.own_id(table.effect(id))))
	if hit:
		# Both handlers resolve the spell as any other (ResolveSpell: the save, the duration rolled saved or not,
		# "IS UNAFFECTED" on a save) with the save value shifted meanwhile (_effects; Combat 177: check 909, NESSA's
		# Feeblemind on QUICK, lost the original's dice when ours skipped the duration roll on a save).
		var kind: int = table.field(id, 9)
		var was: int = t.saves[kind] if kind < t.saves.size() else 20
		if kind < t.saves.size():
			t.saves[kind] = was + shift
		_effects(i, id, [j], dur, lvl)
		if kind < t.saves.size():
			t.saves[kind] = was
	if not t.has_affect(effect):
		if not curse:
			c.message.emit("%s IS UNAFFECTED" % t.name)
		return
	var score := int(fm.get("score", 3))
	if t.stats.size() > 2:
		t.stats[1] = score
		t.stats[2] = score
	c.message.emit("%s %s" % [t.name, str(fm.get("words", "IS MADE STUPID"))])
	var tc: Dictionary = c.combatants[j]
	tc.no_spells = true
	if not tc.get("pending", {}).is_empty():
		c.message.emit("%s LOST A SPELL" % t.name)
		t.forget(int(tc.pending.id))
		tc.pending = {}


## A `dur` that says roll it for each target: ResolveSpell (both games: Talonius' Pool v1.3 and Curse magic.pas, read
## only) rolls the save, then a touch spell's to-hit, then CalcSpellDuration as it adds the effect, for every target,
## saved or not. Seen: DOSBox mz151b (3.16's marauders, draws 2273-2275): a ZHENTRIM CLERIC's Cause Disease on GARRET,
## the d20 at OVR:36328 (the save), the d20 at OVR:36285 (the touch), the d6 at OVR:2EE5F; ours rolled the d6 first.
const ROLL_DURATION := -2


## `saved`: saves already rolled (figure -> saved), else each target rolls its save here.
func _effects(i: int, id: int, targets: Array, dur: int, lvl: int, saved: Dictionary = {}) -> void:
	var m: PartyMember = c.combatants[i].who
	var effect := SpecialAffects.own_id(table.effect(id))    # Curse's own ids (game.json effects_own; Combat Chat 94)
	var words: String = OWN_WORDS.get(id, "") if effect >= SpecialAffects.OWN else SpellCaster.WORDS.get(id, "")
	# A game's own words for its new spells (game.json spell_words; Pools: Combat 248, Talonius' Pools magic.pas, read
	# only: SpellGlobeOfInvulnerability, SpellProtection for Mind Blank, SpellIronSkin "is protected", SpellFireTouch "is
	# covered in flame"; DOSBox lab combat248 o_g2 b01_06 NESSA IS PROTECTED (Globe), o_g6 b01_03 (Mind Blank), o_p4 b01_05 (Iron
	# Skin), o_p7 b01_03 IS COVERED IN FLAME (Fire Touch); the last two poked into her memory).
	words = String((GameData.game().get("spell_words", {}) as Dictionary).get(str(id), words))
	for j in targets:
		var t: PartyMember = c.combatants[j].who
		# The effect routine (GAME.OVR 0x278DB) rolls the save for any save kind but 0 (0x2797F); the add (0x2C540) lets
		# it stop the effect only for kind 1: kind 3 (Silence, 15' Radius) rolls it and goes on (main chat 139's check
		# 541: the original's d20 at OVR:2BC5D after GRISHNAK's pick, DORN silenced; ours rolled none).
		var save_kind := table.field(id, 8)
		var was_saved: bool = saved.get(j, false) if saved.has(j) else \
				(save_kind != 0 and save(t, table.field(id, 9), 0, m) and save_kind == 1)
		# A touch spell (range 255: Cause Blindness, Cause Disease, Bestow Curse here) then rolls the
		# caster's to-hit against the target's AC, saved or not (GAME.OVR 0x279AD: the save first, then
		# 0x2BBA1); a miss and it does nothing (Combat Chat 8: LIRA's ring of Cause Blindness at 5:4's
		# patrol, draw 1416).
		if table.field(id, 2) == 255 and not _touch_roll(i, j):
			was_saved = true
		var d := dur
		if dur == ROLL_DURATION and effect > 0:
			d = SpellTable.special_duration(id, func(n, s): return c.roll(n, s, "duration"), true)
		# The add-effect routine's resistances run saved or not (GAME.OVR 0x2C540).
		if effect > 0:
			SpecialAffects.note_effect(effect)     # Silver's stale effect: set before the add's resistances
			j = c.reflects(j)       # Champions' 71, first in the add's condition 9 (GAME.OVR 0x360CA), saved or not
			t = c.combatants[j].who
		var blocked := effect > 0 and resists(t, effect)
		if was_saved or blocked:
			c.message.emit("%s IS UNAFFECTED" % t.name)
			continue
		if effect > 0:
			_add_spell_effect(t, effect, id, d, lvl)
			if effect == SpellCaster.SPIRITUAL_HAMMER and SpellCaster._hammer_on(t):
				# its handler (GAME.OVR 0xF420) makes the hammer item (main chat 81) and says so: "<name>" / "GAINS AN
				# ITEM" (main 296's request: Talonius' Pool v1.3, Curse and Silver EffSpiritualHammer, read only; seen
				# in camp in DOSBox, main 296 st296/op/t16, h2, i1). Combat 220.
				c.message.emit("%s GAINS AN ITEM" % t.name)
		if words != "":
			c.message.emit("%s %s" % [t.name, words])


## Faerie Fire and Charm Monsters (Talonius' Curse magic.pas ApplyEffectToTargets, SpellFaerieFire, SpellCharmMonsters,
## effhndlr.pas EffCharm, read only; seen in DOSBox, Combat Chat 77): the picks last to first, the spell flying to each
## but the last; the last pick saves without a roll (so a lone target never takes), the others roll; a creature type or
## an icon over 1 saves anyway; then the add's resistances. Charm Monsters' power is the caster's level, and its handler
## puts the figure on the side the power's bit 7 gives once bit 5 and its own side are added: the party's (0) at any
## level under 32, whoever casts it (seen: a patron's side byte 1 -> 0).
func _weighted_effects(i: int, id: int, targets: Array[int], dur: int, lvl: int) -> void:
	var me: Dictionary = c.combatants[i]
	var m: PartyMember = me.who
	var effect := SpecialAffects.own_id(table.effect(id))
	for n in range(targets.size() - 1, -1, -1):
		var j: int = targets[n]
		var t: PartyMember = c.combatants[j].who
		if n < targets.size() - 1 and c.curse_view():
			c.view_flight(me.cell, c.combatants[j].cell)
		var kept := true
		if n < targets.size() - 1:
			kept = save(t, table.field(id, 9), 0, m) and table.field(id, 8) == 1
		if (t.raw[0x9F] if t.raw.size() > 0x9F else 0) > 1 or t.size > 1:
			kept = true
		if effect > 0:
			SpecialAffects.note_effect(effect)
			j = c.reflects(j)       # Champions' 71 (condition 9)
			t = c.combatants[j].who
		var blocked := effect > 0 and resists(t, effect)
		if kept or blocked:
			c.message.emit("%s IS UNAFFECTED" % t.name)
			continue
		if id == 79:
			_add_spell_effect(t, effect, id, dur, lvl)
			c.message.emit("%s IS HIGHLIGHTED" % t.name)
			continue
		_add_spell_effect(t, EFFECT_CHARM, id, dur, lvl & 0xFF)
		c.message.emit("%s IS CHARMED" % t.name)
	if id != 81:
		return
	# Then the charm's handler for each target holding the charm, on its first charm effect (HasEffect): only a fresh one
	# (bit 5 clear) moves the figure.
	for j in targets:
		var t: PartyMember = c.combatants[j].who
		for a in t.affects:
			if int(a.effect) != EFFECT_CHARM:
				continue
			if (int(a.value) & 0x20) == 0:
				a.value = (int(a.value) + 0x20 + c.combatants[j].team * 0x40) & 0xFF
				c.combatants[j].team = int(a.value) >> 7
				c.combatants[j].quick = true
				c.combatants[j].target = -1
				if t.morale <= 0x7F:
					SpellCaster.set_control(t, 0xB3)
			c.combat_morale = 100    # the handler's every call (Talonius' Curse EffCharm, read only): see _end_round
			break


## A spell's effect added (Curse: content game.json "add_replaces_timed"; Combat Chat 95: Talonius' Curse fxengine.pas
## AddEffectWithMessage, read only, the generic spell path, Hold Person's and Fear's): the first copy of the effect
## already held goes first when it is timed, whatever the new time (a permanent one stays); Pool's add_affect keeps a
## timed copy that the new time doesn't outlast. Seen in Combat Chat 94: a second Confusion moved PHILIPPE's 35 after
## his 137.
func _add_spell_effect(t: PartyMember, effect: int, id: int, dur: int, lvl: int) -> void:
	if str(GameData.game().get("add_replaces_timed", false)) == "raise":
		SpellCaster.raise_affect(t, effect, id, dur, lvl)
		return
	if not GameData.game().get("add_replaces_timed", false):
		SpellCaster.add_affect(t, effect, id, dur, lvl)
		return
	for a in t.affects:
		if int(a.effect) == effect:
			if int(a.minutes) > 0:
				t.affects.erase(a)
				SpellCaster.ended(t, a, PackedStringArray())
			break
	t.affects.append({"effect": effect, "spell": id, "minutes": dur, "value": lvl})


## The touch roll of an effect spell (0x2BBA1 from 0x279EF: drawn whatever the target's state; the
## target's to-hit handlers, Tyranthraxus's free miss among them, run on it).
func _touch_roll(i: int, j: int) -> bool:
	var a: PartyMember = c.combatants[i].who
	var t: PartyMember = c.combatants[j].who
	# As a blow's: the attacker's to-hit categories (0xA), the target's (0x10) and the side's fight modifier (0x2BBA1:
	# [0x49D6]+0x6E2 / +0x6E0, the script's: ours' script_hit_mod) (Combat Chat 57, the spell matrix q4k, draw 5107:
	# BAKSHI's 12 missed a kobold in the kobolds' cave, where the script gives the party -2; ours hit without it).
	var need: int = a.thac0 - armour(t, t.ac) - hit_bonus(a, t) - SpecialAffects.hit_bonus(a, t) - c.script_hit_mod(a)
	var d := c.roll(1, 20, "%s touches %s (needs %d)" % [a.name, t.name, need])
	var free_miss: bool = c._free_miss(c.combatants[j], d)
	return d != 1 and (d == 20 or d >= need) and not free_miss


## `saved`: the target saved (its damage already cut): Curse's Fire Shield doubles only damage not saved against.
## `from_magic`: the line ends FROM MAGIC whatever the spell (a handler that sets the element mask to 8 itself: Pools'
## Slay Living, pools_slay_living).
func _damage(i: int, id: int, j: int, dmg: int, dice: int = 1, saved := false, from_magic := false) -> void:
	if c.combatants[j].down:
		return
	j = c.reflects(j)       # Champions' 71, first in the damage routine's condition 6 (GAME.OVR 0x35D78)
	var t: PartyMember = c.combatants[j].who
	if c.combatants[j].down:
		return
	var kind := kind_of(id)
	# Silver's record byte runs as Curse's here: first, for every spell's damage (special_affects.gd record_resistance)
	var curse_mr := SpecialAffects.curse_magic_resistance() or SpecialAffects.record_resistance() >= 0
	if curse_mr and SpecialAffects.magic_resists(t, table.level(id),
			func(): return c.roll(1, 100, "%s resists" % t.name), _resolving_caster, 0):
		dmg = 0                 # Curse: drawn first and always (special_affects.gd curse_magic_resistance)
	dmg = SpecialAffects.element_damage(t, kind, dmg)
	# Curse's 82 and 84, last in condition 6 (Talonius' Curse fxengine.pas InflictNonWeaponDamage, effhndlr.pas, read
	# only; Combat Chat 91): 82's save is drawn for any fire or cold, the damage already 0 (immune to fire) too.
	if t.has_affect(SpecialAffects.CURSE_FIRE_COLD) and (kind & (SpecialAffects.FIRE | SpecialAffects.COLD)) != 0:
		if c._save(t, 4, 0) and table.field(id, 8) != 0:
			dmg = 0
		else:
			dmg >>= 1
	if t.has_affect(SpecialAffects.CURSE_ABSORB_ELECTRIC) and (kind & SpecialAffects.ELECTRIC) != 0:
		c.roll(1, 8, "%s absorbs (dropped)" % t.name)
		t.hp += 8
		dmg = 0
	# Curse's Fire Shield (condition 20, damage not saved against: fxengine.pas InflictNonWeaponDamage): hot flames
	# double fire, cold flames double cold
	if not saved and (((kind & SpecialAffects.FIRE) and t.has_affect(SpecialAffects.CURSE_HOT_SHIELD))
			or ((kind & SpecialAffects.COLD) and t.has_affect(SpecialAffects.CURSE_COLD_SHIELD))):
		dmg = (dmg << 1) & 0xFF
	dmg = resisted(t, kind, dmg, dice)
	dmg = SpecialAffects.efreeti_fire(t, kind, dmg, dice)
	if (id == 15 or id == 65) and t.has_affect(0x5B):
		dmg = 0                 # juju zombies ignore Magic Missile
	# Magic resistance against magic damage (DS:0x6819 bit 8; category 6, after the elements). A lightning bolt's
	# squares are electricity and magic (GAME.OVR 0x29936: 0x6819 = 0x0C), so it is tried there too (Combat Chat 52,
	# Player 48's p45i5 draw 6028: TYRANITHRAXUS's d100 after his save against GENHEERIS's bolt; ours drew none).
	var magic_kind := (kind & SpecialAffects.MAGIC) != 0 or id in [20, 51, 60]
	if dmg > 0 and magic_kind and not curse_mr and SpecialAffects.magic_resists(t, table.level(id),
			func(): return c.roll(1, 100, "%s resists" % t.name), _resolving_caster, 0):
		dmg = 0
	if t.has_affect(SpecialAffects.CURSE_IMMUNE_MAGIC) or t.has_affect(SpecialAffects.CH_OWN + 59):
		return                  # Champions' aurak's 59 (0x12479, condition 6: the damage 0, no line); Curse's 129 (special_affects.gd): no damage, no line (FAELAR's missile on the beholder)
	if image_takes_it(t, id):
		return                  # the damage routine prints nothing for 0 damage (0x2C26A)
	if SpecialAffects.minor_globe(t) and table.level(id) > 0 and table.level(id) < 4:
		SpecialAffects.attack_cancelled()
		return                  # Curse's 63, last in condition 6 (EffMinorGlobe: NullifyAttack, as 129's: no line)
	# A spell's own damage line goes with its figure exactly (P192, Combat Chat 152: Ice Storm on Hap's dark elves, one
	# whose magic resistance left it no line; the screen, pairing the lines by name, drew the next DARK ELF's burst on
	# that one and the fall on the wrong elf). A bolt's lines stay with its walk (the screen's own order).
	var was := c.fx_subject
	if was == -2 and not _bolt_damage:
		c.fx_subject = j
	if dmg <= 0:
		# Curse and Silver Blades print nothing for no damage (their InflictNonWeaponDamage returns first; Talonius' rebuilds,
		# read only; DOSBox, Combat 175: NESSA's Fireball on a fire giant, its 93, no line, lab combat175/sb/s2.log).
		if not curse_mr and not bool(GameData.game().get("damage_none_silent", false)):
			c.message.emit("%s IS UNAFFECTED" % t.name)
		c.fx_subject = was
		return
	if id == 4 or id == 20:
		# A touch spell's damage is the damage routine's line, its words and its burst (START.EXE 0x2B8B from 0x2C3C7):
		# DOSBox at speed 6, Combat Chat 67, q4k: KOBOLD TAKES 5 POINTS OF DAMAGE FROM MAGIC with the explosion (ours
		# had no FROM MAGIC and the spell's sparkles).
		c._routine_line(j, SpecialAffects.damage_words(t.name, dmg, kind))
	else:
		if c.curse_view():
			c.view_line(c.combatants[j])     # the damage line (fxengine.pas: PrintNameStringAnim)
		var words := kind if kind != SpecialAffects.MAGIC or id == 15 or id == 65 or from_magic else 0
		c.message.emit(SpecialAffects.damage_words(t.name, dmg, words))
	c.fx_subject = was
	c.hurt(j, dmg, kind)


## Save bonus against an element (Resist Fire / Cold +3, a Ring of Fire Resistance +4).
static func element_save_bonus(t: PartyMember, kind: int) -> int:
	var b := 0
	if (kind & SpecialAffects.COLD) and t.has_affect(EFFECT_RESIST_COLD):
		b += 3
	if (kind & SpecialAffects.FIRE) and t.has_affect(EFFECT_RESIST_FIRE):
		b += 3
	if (kind & SpecialAffects.FIRE) and t.has_affect(RING_FIRE):
		b += 4
	# Curse's Fire Shield (condition 12 in the save): hot flames +2 against cold, cold flames +2 against fire
	if (kind & SpecialAffects.COLD) and t.has_affect(SpecialAffects.CURSE_HOT_SHIELD):
		b += 2
	if (kind & SpecialAffects.FIRE) and t.has_affect(SpecialAffects.CURSE_COLD_SHIELD):
		b += 2
	return b


## Element damage after Resist Fire / Cold and a Ring of Fire Resistance (`dice`: how many
## dice the damage was rolled with).
static func resisted(t: PartyMember, kind: int, dmg: int, dice: int) -> int:
	if (kind & SpecialAffects.COLD) and t.has_affect(EFFECT_RESIST_COLD):
		dmg /= 2
	if (kind & SpecialAffects.FIRE) and t.has_affect(EFFECT_RESIST_FIRE):
		dmg /= 2
	if (kind & SpecialAffects.FIRE) and t.has_affect(RING_FIRE):
		for k in dice:
			dmg -= 2
			dmg = maxi(dmg, dice)
	return dmg


static func kind_of(id: int) -> int:
	match id:
		9, 47, NECKLACE:
			return SpecialAffects.FIRE
		74 when SpellTable.named_count() > 56:
			return SpecialAffects.FIRE      # Curse's Flame Strike (element 9)
		115 when SpellTable.named_count() > 112:
			return SpecialAffects.FIRE      # Silver Blades' Delayed Blast Fireball (element 9)
		124 when SpellTable.named_count() > 123:
			return SpecialAffects.FIRE      # Pools' Meteor Swarm (element 9)
		20, 51, 60:
			return SpecialAffects.ELECTRIC
		87, 92:     # Curse's Ice Storm, Cone of Cold (element 10)
			return SpecialAffects.COLD | SpecialAffects.MAGIC
	return SpecialAffects.MAGIC


func _sleep_cost(t: PartyMember) -> int:
	var hd: int = t.raw[0x73] if t.raw.size() > 0x73 else 1
	match hd:
		0, 1:
			return 1
		2:
			return 2
		3:
			return 4
		4:
			return 6
		5:
			return 10 if t.race_id == 0 else 20
	return 20


# --- The computer's spells ------------------------------------------------------------------

## Tries to cast a spell for computer-run combatant i. Returns true if it did.
## A player begins a spell with a casting time (GAME.OVR 0x14C0F: CAST, the spell picked, its delay / 3
## above 0): "BEGINS CASTING" and the turn ends, with no aim yet: the aim comes at the turn it goes off
## (the original's 0x96:0x39, "CASTS A SPELL" then AIM; Combat Chat 22, DOSBox, save E's Brother Sean:
## CURE LIGHT WOUNDS: BEGINS CASTING, at once his next turn: CASTS A SPELL, row 24 empty, then AIM).
## True if begun (false: no casting time, cast it now).
func begin_cast(i: int, id: int) -> bool:
	var d := table.field(id, 12) / 3
	if d <= 0:
		return false
	var me: Dictionary = c.combatants[i]
	me.pending = {"id": id, "cell": me.cell, "picked": [] as Array[int], "aim_later": true}
	me.kept_attacks = me.attacks
	me.kept_moves = me.moves      # as cast(): the original keeps both (0x14CFE)
	me.moves = 0
	me.attacks = 0
	c.message.emit("%s BEGINS CASTING" % (me.who as PartyMember).name)
	c.delay_cast(i, d)
	return true


## The player's spell to aim now (begin_cast's), taken off the caster; {} if none. A member gone QUICK
## since leaves it to resolve_pending (the computer aims it).
func take_pending_aim(i: int) -> Dictionary:
	var me: Dictionary = c.combatants[i]
	var p: Dictionary = me.get("pending", {})
	if p.is_empty() or not p.get("aim_later", false) or me.get("quick", false) or me.team == 1:
		return {}
	me.pending = {}
	return p


## The spell combatant i began casting goes off (its turn then ends). The computer aims it
## now (the original's 0x96:0x39 at that turn, GAME.OVR 0xACEE); a player's is aimed then by the player
## (take_pending_aim, CombatScreen). False if none.
func resolve_pending(i: int) -> bool:
	var me: Dictionary = c.combatants[i]
	var p: Dictionary = me.get("pending", {})
	if p.is_empty():
		return false
	me.pending = {}
	var id: int = p.id
	var cell: Vector2i = p.cell
	var picked: Array[int] = p.picked
	var smart_kept: bool = SmartQuick.smart(c, i) and (picked.is_empty() or not c.combatants[picked[0]].down)
	if (me.get("quick", false) or me.team == 1) and not smart_kept:
		var plan := _ai_plan(i, id, true)
		if plan.is_empty():
			# Nothing to aim it at any more: the spell is spent (assumed). The cast is still announced, as any computer
			# cast's (CASTS A SPELL and SPELL:<name>, the screen showing only SPELL:<name> on row 23), then nothing: DOSBox,
			# Combat Chat 71, check 526's fight (o70a f472-f473): CEDRIC's begun HOLD PERSON with every kobold held or
			# down: his box, SPELL:HOLD PERSON on row 23 for ~0.46 s, no pose, no spark, no line.
			(me.who as PartyMember).forget(id)
			c.message.emit("%s CASTS A SPELL" % (me.who as PartyMember).name)
			c.message.emit("SPELL: %s" % table.name_of(id))
			spell_dropped.emit(i, id, true)
			return true
		cell = plan.cell
		picked = plan.picked
		# The computer's turn casts the begun spell with it still marked as being cast (only a player's turn clears the
		# mark first; the turn's end does it here), so a caster its own spell wounds "LOST A SPELL" and forgets another
		# copy (Pool v1.3 and Curse combatai.pas, combat.pas, fxengine.pas, read only). DOSBox, check 923 (the Pit level
		# 2's shambling mounds): FAELAR's begun Fireball caught him; his next spell list one shorter (d10, ours d11).
		me.pending = p
	me.resolving = true
	cast(i, id, cell, picked)
	me.resolving = false
	me.pending = {}
	return true


## `tries` is the d7 already drawn in TP mode (-1: draw it here).
func ai_cast(i: int, tries: int = -1) -> bool:
	var me: Dictionary = c.combatants[i]
	var m: PartyMember = me.who
	# GAME.OVR 0xB17F: a figure whose record +0x84 is over 0x7F (a monster, an NPC, a charmed member) weighs its
	# spells whatever MAGIC says; a player character only with MAGIC on (the spell matrix, chs1, Combat Chat 45:
	# BAKSHI, charmed by his own Charm Person, cast it on the kobolds with MAGIC off).
	if me.team == 0 and m.npc < 128 and not (party_casts or c.magic_on):
		return false
	# The original lists every memorized spell, camp spells too, and leaves them to the
	# priority test (GAME.OVR 0xB105, 0xAEAB), so its d-list range counts them; it reads the
	# record's slots from 0x17 up, the reverse of ours's `memorized`. (All play since
	# 2026-11-14, Jeremy's A1; before, only with the lab dice.)
	var list: Array[int] = m.ready_spells()
	list.reverse()
	if me.get("no_spells", false):
		list.clear()
	# With every enemy down the original picks no spell, but a goblin that surrendered still
	# counts: the turns that play out the round pick spells then (lab 2026-11-14, Slums orcs
	# and goblin patrol); only the plans find nothing to aim at.
	if list.is_empty() or not _enemy_left(i):
		return false
	if me.team == 0 and party_planner.is_valid():
		var p: Dictionary = party_planner.call(self, i)
		if not p.has("random"):
			if p.is_empty():
				return false
			cast(i, p.id, p.cell, p.picked)
			return true
	if tries < 0:
		tries = c.roll(1, 7, "%s thinks of spells" % m.name)
	var priority := 7
	for k in tries:
		for n in 3:
			var id: int = list[c.roll(1, list.size(), "%s picks a spell" % m.name) - 1]
			if table.field(id, 13) < priority:
				continue
			var plan := _ai_plan(i, id)
			if plan.is_empty():
				continue
			if plan.get("weighed", false) and table.field(id, 12) / 3 == 0:
				# An instant attack spell is aimed now.
				plan = _ai_plan(i, id, true)
				if plan.is_empty():
					# Spent, and announced as any computer cast (the screen: SPELL:<name> on row 23 for ~0.04 s, then the
					# turn ends): DOSBox, Combat Chat 71, check 526's fight (o70a f1449-f1451): LIRA's SLEEP.
					m.forget(id)
					c.message.emit("%s CASTS A SPELL" % m.name)
					c.message.emit("SPELL: %s" % table.name_of(id))
					spell_dropped.emit(i, id, false)
					return true
			cast(i, id, plan.cell, plan.picked)
			return true
		priority -= 1
	return false


## A computer-run figure weighs its items (GAME.OVR 0xAFA4), with the d7 `tries` already
## drawn: on each try (priority 7 counting down) it goes through its items in order and
## takes the first that is readied, not a scroll (item class 11-13, 0x2A255), byte 62 below
## 0x80 and with a spell in byte 61 (over 56 less 23) that passes the spell weighing
## (0xAEAB: the spell table's priority, then the same plan test as a memorized spell). No
## MAGIC ON test, unlike spells (0xB105): QUICK party members use their wands either way.
## Charges are not looked at here (the use spends one, 0x22AC4). A silenced or coughing
## figure uses none (0xF36A, 0xF6C0 clear record +0x108's byte 2, set each round 0x127FB).
## Used (0x22AC4 -> 0x27C38): "USES <item>" and its spell goes off at once. True: used.
func ai_use_item(i: int, tries: int) -> bool:
	var me: Dictionary = c.combatants[i]
	var m: PartyMember = me.who
	if m.has_affect(EFFECT_SILENCED) or me.get("no_items", false) or c.anti_magic or not _enemy_left(i) \
			or CharacterSheet.types == null:
		return false
	var chosen: GameItem = null
	var chosen_id := 0
	var priority := 7
	for k in tries:
		for it in m.items:
			if it.raw.size() < GameItem.SIZE or not it.readied:
				continue
			if PartyMember.is_scroll(it) or it.raw[62] >= 0x80 or it.raw[61] == 0:
				continue
			# The weighing takes the byte less 23 over 56 in both games (Talonius' Curse combatai.pas, read only); the
			# use casts the item's own spell (SpellTable.from_item: Curse's byte as it is; Combat Chat 91).
			var b: int = it.raw[61]
			var id := b - 23 if b > 56 else b
			if table.field(id, 13) < priority or _ai_plan(i, id).is_empty():
				continue
			chosen = it
			chosen_id = SpellTable.from_item(b)
			break
		if chosen != null:
			break
		priority -= 1
	if chosen == null:
		return false
	if OS.get_environment("APDBG") != "":
		print("APDBG %s uses item %s spell %d" % [m.name, chosen.name, chosen_id])
	item_in_use = true       # the aim with the item in use (0x22BFC): its range at level 6
	var plan := _ai_plan(i, chosen_id, true)
	item_in_use = false
	if plan.is_empty():
		# The use is spent all the same: the original's UseItem ends the turn (EndActions, always True) for a spell
		# usable in a fight, then spends a charge, a piece of a stack or the scroll's spell whenever the turn is done
		# (Talonius' Pool v1.3 and Curse viewchar.pas UseItem, read only). Seen in check 706 (Combat Chat 108): NESSA's
		# Wand of Defoliation, weighed as 75 and aimed as 98 with no one found twice, 77 charges to 75 in the
		# original; ours kept 77.
		CharacterSheet.spend_use(m, chosen, chosen_id)
		m.refresh_load_word()
		me.moves = 0
		me.attacks = 0
		return true
	cast(i, chosen_id, plan.cell, plan.picked, chosen)
	return true


## An enemy of i still standing, or one that surrendered.
## The original's count of the other side's figures in the fight (DS:0x6814 + team, START.EXE
## 0xBA:0x23DB over record +0x10D), which the computer's spells and items look at (GAME.OVR 0xB194,
## 0xAFE8). It is counted again as a round starts and ends and when a figure falls (0x2C804,
## 0x15256, 0x13B2E, 0xF107), not when one gets away: a figure that got away still counts until
## then (Combat Chat 7, 2:9: Bakshi picks spells after the last ettin ran off the field that round).
## One that surrendered likewise: counted the rest of that round (lab 2026-11-14, the Slums goblin), not
## after a recount (Combat Chat 31, Player 23's p22c4 draw 16333: kobolds that surrendered in round 6, the
## last leader felled in round 9: the original's ELWEN picks no spell, ours drew six d2s).
func _enemy_left(i: int) -> bool:
	var me: Dictionary = c.combatants[i]
	var fallen := c.fallen_count()
	for e in c.combatants:
		# By the side counted as the round began: Curse's berserk (effect 137) moves a figure to the other side at once,
		# but the side's count stays till the round ends (Talonius' Curse charhlp.pas CountTeams, effhndlr.pas
		# EffConfusedBerserk, combatai.pas SelectSpellToCast, read only). DOSBox, check 930 (the Pit level 2's
		# vegepygmies), draw 3211: NESSA berserk on the vegepygmies' side, all of them down: ALWYN weighed no spell.
		if int(e.get("round_team", e.team)) == me.team:
			continue
		if not e.down:
			return true
		if e.get("surrendered", false) and int(e.get("surrender_round", -1)) == c.round_no:
			return true
		if e.get("fled", false) and int(e.get("away_round", -1)) == c.round_no and int(e.get("away_fallen", -1)) == fallen:
			return true
	return false


## How many standing enemies of i are within `reach` squares (GAME.OVR 0xBA:0x2433, with
## the spell's range from 0x27741: range + per level x level, at least 1 for a touch).
func _enemies_within(i: int, reach: int) -> int:
	var me: Dictionary = c.combatants[i]
	var n := 0
	for e in c.combatants:
		if not e.down and e.team != me.team and c.range_of(me, e) <= reach:
			n += 1
	return n


## Whom the computer heals with Cure Light Wounds (GAME.OVR 0x143F3): looking at the eight
## cells round the caster (up first, clockwise) and then its own, the standing figure of its
## side with the fewest hit points below its maximum (the caster too); a party member
## lying there unconscious or dying instead, but only when nobody standing has fewer than 8
## hit points. -1: nobody. The fallen ones are the original's list at DS:0x66D6, which has no
## side check but takes only party members: a figure goes in as it falls only if its fight
## record's +0x13 is 0 (GAME.OVR 0x3168C), and +0x13 is 1 for every figure past the party
## (0xD926), monsters of either side (lab, Combat Chat 1: in the kobold net trap Brother Sean
## healed Bakshi twice where ours healed a fallen kobold, the list empty in the original with
## nine kobolds down; side chat 3's note "Bakshi healed a fallen orc" was wrong).
func cure_target(i: int) -> int:
	var me: Dictionary = c.combatants[i]
	var best := -1
	var low := 0xFF
	var body := -1
	for k in 9:
		var cell: Vector2i = me.cell + (Combat.DIRS[k] if k < 8 else Vector2i.ZERO)
		var j := c.occupant(cell, -1)
		if j >= 0 and not c.combatants[j].down:
			var e: Dictionary = c.combatants[j]
			var w: PartyMember = e.who
			# (0x144A2: the fewest hit points so far wins; the caster itself also wins a tie
			# or worse while below half, which the original checks only then.)
			if e.team == me.team and w.hp < w.hp_max and (w.hp < low or (j == i and w.hp < w.hp_max / 2)):
				best = j
				low = w.hp
			continue
		# (the fallen list: the bodies of the fight's start first, Combat.aside_body_at; one not yet a figure is kept as
		# -2 - its aside index and becomes one only if chosen)
		for n in c.aside_cells.size():
			if c.aside_cells[n] == cell and not c.aside_claimed.has(n) and (c.aside_members[n] as PartyMember).status in [
					PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
				body = -2 - n
		for d in c.combatants.size():
			var e: Dictionary = c.combatants[d]
			if e.down and e.cell == cell and not e.who.is_monster and e.who.status in [
					PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
				body = d
	if OS.has_environment("APDBG"):       # lab: whom the computer would heal
		print("   @%d cure_target %d best %d low %d body %d %s" % [TpDice.calls, i, best, low, body,
				"" if body < 0 else "%s status %d hp %d surrendered %s" % [c.combatants[body].cell,
				c.combatants[body].who.status, c.combatants[body].who.hp, c.combatants[body].get("surrendered", false)]])
	if low < 8 or body == -1:
		return best
	return c.claim_aside_body(-2 - body) if body < -1 else body


## Where the computer would aim `id`: {cell, picked}, or {} if there is no use for it.
## `aiming`: the spell is going off now (not just being weighed).
func _ai_plan(i: int, id: int, aiming: bool = false) -> Dictionary:
	var me: Dictionary = c.combatants[i]
	var offensive := table.field(id, 14) != 0
	if not offensive:
		if id == 3:
			var j := cure_target(i)
			if j < 0:
				# Nobody to heal: the original's check (GAME.OVR 0xAEEA) then falls through to
				# the general one, an enemy within the spell's reach, and takes the spell
				# (lab: Brother Sean began a Cure Light Wounds with no one wounded by him).
				# Going off with nobody to heal, it is spent for nothing (lab: no healing
				# roll in the original).
				if aiming or _enemies_within(i, spell_range(i, id)) == 0:
					return {}
				j = i
			var one: Array[int] = [j]
			return {"cell": c.combatants[j].cell, "picked": one}
		var mine: Array[int] = [i]
		return {"cell": me.cell, "picked": mine}
	if not aiming:
		# Weighing an attack spell (GAME.OVR 0xAF05): some enemy within the spell's range,
		# and for an area spell (table byte 15 = its reach) none of those enemies so placed
		# that the area round it would catch a figure of the caster's side, the caster
		# included (0xAE15). No dice (lab: Bakshi passed over Sleep with Thrender next to
		# the orcs).
		var reach := spell_range(i, id)
		var kind := table.field(id, 15)
		var any := false
		var in_reach: Array[int] = []
		for j in c.combatants.size():
			var t: Dictionary = c.combatants[j]
			# Only figures in sight count (0xBA:0x2433 counts the in-sight list 0x3DB:0x3E
			# builds; Combat Chat 5: the graveyard's turned spectre, out of sight at range 16).
			if t.down or t.team == me.team or c.range_of(me, t) > reach or c.clear_line(me, t).y != 1:
				continue
			any = true
			in_reach.append(j)
		if _weigh_saves() and kind > 0:
			c._by_distance(me, in_reach)        # CountTargets' list, nearest first: the first veto ends the weighing
		for j in in_reach:
			if kind > 0 and _area_catches_own(i, c.combatants[j], kind, id, _weigh_saves()):
				return {}
		if not any:
			return {}
		var none: Array[int] = []
		return {"cell": me.cell, "picked": none, "weighed": true}
	# Aiming it (GAME.OVR 0x148BE): a spell that picks figures (area code 1-7) aims (code & 3)
	# + 1 times, an area spell once; each aim (0x14611) is up to 20 tries of the target pick
	# (0x15FDF -> 0x160DB: a random enemy in range with a clear shot, from the list nearest
	# first, the same pick as a target for a blow; it becomes the caster's target: lab
	# 2026-11-14, a QUICK Bakshi's Magic Missile, then its next blow drew no new pick). A try
	# is thrown away and the pick drawn again when the spell's effect is one of the holding
	# ones (DS:0x286C: snake charm, paralysis, sleep, helpless) and the figure already has
	# one of them (START.EXE 0xBA:0x0B73), or for an area spell (byte 15) when the area round
	# the figure would catch one of the caster's side. A figure picked twice counts once
	# (0x14B3C; the player gets "Already been targeted"); an aim with 20 failed tries adds
	# nobody. (Combat Chat 10, Player 8's 4:2 3,11: GRISHNAK's Hold Person draws three aims.)
	# The list is the blow's: range and a clear line between the figures' cells (Combat Chat 31, Player 20's
	# p20a3 draw 1434: LIRA's Sleep, the original's d3; a gnoll at range 7 seen from LIRA's cell to one of its
	# cells but not to its anchor, which `why_not`, the player's aim at a square, looks at).
	# Each aim calls 0x15FDF with its flag 1 (0x1470A), which drops the caster's target before the pick (0x16007 ->
	# 0x16046): with nobody in range the caster is left with none, and its next turn picks a new one (main chat
	# 136's check 526, DOSBox held at draws 5177-5179: CEDRIC's begun HOLD PERSON going off with no kobold in reach
	# cleared his target; at his next turn the original drew a pick at 0x160DB, ours walked to the old target).
	me.target = -1
	var reach := spell_range(i, id)
	var near: Array[int] = []
	for j in c.combatants.size():
		var e: Dictionary = c.combatants[j]
		if not e.down and e.team != me.team and c.range_of(me, e) <= reach and c.clear_line(me, e).y == 1:
			near.append(j)
	if near.is_empty():
		return {}
	c._by_distance(me, near)
	var holds := table.field(id, 10) in HELD
	var kind := table.field(id, 15)
	var aims := max_picks(id) if aim_kind(id) == "pick" else 1
	var picked: Array[int] = []
	# Curse (game.json aim_one_try): SelectSpellTarget makes one AcquireTarget (tries := 1) and a pick it can't take (none
	# found, or a held figure for a holding spell) ends the aiming (SelectCombatTargets' menuCnt := 0): Talonius' Curse
	# cbtacts.pas, read only; Combat Chat 99, Player 123's p123b0 draws 1021-1028.
	var one_try: bool = GameData.game().get("aim_one_try", false)
	# Curse (game.json aim_no_area; Combat Chat 110): SelectSpellTarget has no area test, so an area spell may be aimed at
	# an enemy beside the caster's own side (the weighing's saves above are the only check). Seen: check 706's start with
	# NESSA all Stinking Cloud, the original's draws 6032-6045: ALWYN's Necklace aimed (d4), then its d3, 5d6 and 7 saves.
	if GameData.game().get("aim_no_area", false):
		kind = 0
	if weighted_pick(id):
		# Area code 5 (SelectCombatTargets, read only; weighted_pick): one try a pick; a figure picked again costs the
		# budget 1 (a byte) and the picking ends at 0; a failed pick ends it, the spell spent on whoever was picked.
		var budget := pick_budget(i, id)
		var vote := 0
		while true:
			var t := _acquire(i, near)
			if t < 0 or (holds and held(c.combatants[t].who)):
				break
			if t in picked:
				budget = (budget - 1) & 0xFF
			else:
				picked.append(t)
				vote += pick_weight(t, id)
				if picked.size() > 1 and vote > budget:
					break
			if budget == 0:
				break
		var none: Array[int] = []
		if picked.is_empty():
			return {"cell": me.cell, "picked": none}
		return {"cell": c.combatants[picked[picked.size() - 1]].cell, "picked": picked}
	for a in aims:
		var stop := false
		for k in (1 if one_try else 20):
			var t := _acquire(i, near)
			if t < 0:
				stop = one_try
				continue
			if holds and held(c.combatants[t].who):
				stop = one_try
				continue
			if kind > 0 and _area_catches_own(i, c.combatants[t], kind, id):
				continue
			if not t in picked:
				picked.append(t)
			break
		if stop:
			break
	if picked.is_empty():
		return {}
	return {"cell": c.combatants[picked[0]].cell, "picked": picked}


## One target pick for a computer's spell (Pool v1.3's and Curse's AcquireTarget with forceNew, read only; Pool GAME.OVR
## 0x15FDF -> 0x160DB): two passes over the list in range, nearest first (`near`), each up to 20 draws of d(list size);
## a figure the caster can't target (Combat.targetable: Invisibility, Disappearance, a repelled vampire) is struck off
## the list and the draws go on until none is left. Returns the figure, the caster's new target, or -1 (no target).
## (Combat Chat 99, Player 123's p123b0 held at draws 1021-1028: the High Priest's begun Hold Person, ALWYN and GARRET
## both invisible: 8 draws, two passes, nobody; ours had held ALWYN.)
func _acquire(i: int, near: Array[int]) -> int:
	var me: Dictionary = c.combatants[i]
	for _p in 2:
		var slots := near.duplicate()
		var cnt := slots.size()
		var tries := 20
		while tries > 0 and cnt > 0:
			tries -= 1
			var k: int = c.roll(1, cnt, "%s aims" % me.who.name) - 1
			if slots[k] < 0:
				continue
			if c.targetable(i, slots[k]):
				me.target = slots[k]
				return slots[k]
			slots[k] = -1
			if slots.max() < 0:
				cnt = 0
	return -1


## Would an area of reach `kind` round enemy figure `t` (its own square) catch a standing
## figure of i's side, the caster included (GAME.OVR 0xAE15 weighing, 0x14740 aiming)?
## `saves`: Curse's weighing (_area_save_fails). The aim (in _ai_plan) uses this diceless test in Pool only; Curse's
## SelectSpellTarget has no area test (game.json aim_no_area; Talonius' Curse, read only; seen: Combat Chat 110).
func _area_catches_own(i: int, t: Dictionary, kind: int, id: int, saves := false) -> bool:
	var me: Dictionary = c.combatants[i]
	if saves:
		return _area_save_fails(i, t, kind, id)
	for e in c.combatants:
		# The area is built round the enemy's own square (GAME.OVR 0xAF63: its position
		# 0x5F27/0x5F28, a large figure's first cell), not its nearest cell (Combat Chat
		# 7, the troll fight: Thrender at 27,13 beside an ogre on 26,11-27,12 is 2 away).
		var near_e := 1 << 30
		for q in c.cells(e):
			near_e = mini(near_e, c.range_between(t.cell, q))
		if not e.down and e.team == me.team and near_e <= kind:
			if OS.has_environment("APDBG"):
				print("   @%d area %s spell %d: %s at %s within %d of enemy %s at %s (range %d)" % [TpDice.calls,
					me.who.name, id, e.who.name, e.cell, kind, t.who.name, t.cell, near_e])
			return true
	return false


## Curse (content game.json "area_weigh_saves"; Combat Chat 108): weighing an area spell, the figures within its AI
## reach (table byte 15) of the enemy's own square along a clear line, nearest first, are gone through, and each of the
## caster's side, the caster too, rolls a save against the spell's save type (byte 9; -2 for a party caster, +8 for a
## monster's) unless a save would negate it (byte 8 = 1); one that fails keeps the spell back. Every such figure rolls,
## the first failure doesn't stop the rest. (Talonius' Curse combatai.pas DecideCastSpell's AreaHitsNonEnemy with
## FxEngine.RollSavingThrow, read only; Pool v1.3's has no save: any figure of the caster's side vetoes.) Seen in
## check 706's original trace: ALWYN's Necklace of Missiles (Fireball) weighed at draws 6290-6291, two d20s at a
## routine (OVR:36328) none of the 6289 draws before had used, between the item d7 and the spell d7.
func _area_save_fails(i: int, t: Dictionary, kind: int, id: int) -> bool:
	var me: Dictionary = c.combatants[i]
	var inside: Array[int] = []
	for j in c.combatants.size():
		var e: Dictionary = c.combatants[j]
		if e.down:
			continue
		for q in c.cells(e):
			if c.range_between(t.cell, q) <= kind and c.line_steps(t.cell, q).y == 1:
				inside.append(j)
				break
	c.by_distance_from(t.cell, inside)
	var fails := false
	for j in inside:
		var e: Dictionary = c.combatants[j]
		if e.team != me.team or table.field(id, 8) == 1:
			continue
		if not save(e.who, table.field(id, 9), -2 if me.team == 0 else 8, me.who):
			fails = true
	return fails


func _weigh_saves() -> bool:
	return bool(GameData.game().get("area_weigh_saves", false))
