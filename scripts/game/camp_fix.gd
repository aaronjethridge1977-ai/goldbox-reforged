class_name CampFix
extends RefCounted
## Curse of the Azure Bonds' camp FIX (game.json "camp_rest".fix = "curse"; main chat 216, from Talonius' Curse camp.pas
## CampFixMenu, read only; DOSBox: main chats 173-174's eight rests at Tilverton, and check 841).
##
## - Each cure an OKAY member has memorized is rolled into a pool (Cure Light 1d8, Serious 2d8+1, Critical 3d8+3); the
##   spells stay memorized.
## - The rest: per member, 240 minutes with first-level cleric slots, 360 with fourth- or fifth-level ones, plus 15 / 60 /
##   75 a slot of those levels; the longest member's. A member who isn't OKAY repeats the previous member's slot times
##   (the original never clears them) but adds no slots. A heal budget of 14 (the original's counter is never set: 14
##   seen in DOSBox) + 27 a member with first-level slots + 78 with fifth-level (else 34 with fourth-level) shortens the
##   rest by budget div missing HP (a byte) when the party misses fewer HP than the budget.
## - The rest is REST's (5-minute steps, memorizing, the interruption roll) with no rest display and no key stopping it.
## - Uninterrupted: one more roll for each of those slots, and the pool heals the hurt in party order, each to its maximum.
##   Interrupted: nobody is healed.
##
## Silver Blades' (game.json "camp_rest".fix = "silverblades"; main chat 256, from Talonius' Silver Blades camp.pas
## CampFixMenu and fxengine.pas RestoreHitPoints, read only; DOSBox: save E's FIX at New Verdigris 14,7, 1,305 minutes,
## everyone healed and TOMAS woken): as Curse's, and
## - the pool also rolls a memorized druid Cure Light (98) 1d8 and Heal (36) 4d8+5, and counts the memorized status
##   cures (Heal, Neutralize Poison, Raise Dead, Remove Curse 43 / 89, Stone to Flesh, Cure Blindness, Cure Disease);
## - the slots are read from the game record (four lists of seven) and only of an OKAY member with Wisdom over 3: druid
##   2nd-level slots as Cure Lights (30 minutes each, base 240, budget 27), cleric 6th-level as Heals (90 minutes
##   each, base 480, budget 90), the slot times still never cleared between members;
## - after an uninterrupted rest the slots' rolls (a Heal slot 4d8+3), then the status cures, then the hit points;
##   the status cures needed are counted again with the slots added (second_minutes) for a second rest, after which
##   the status cures run once more (cure_after: the camp screen's second rest);
## - the heal wakes an unconscious or dying member outside a fight (Curse's keeps it UNCONSCIOUS) and doesn't skip
##   the diseased.

const CURE_LIGHT := 3
const CURE_SERIOUS := 58
const CURE_CRITICAL := 71
const BUDGET_START := 14


static func on() -> bool:
	return String(GameData.game().get("camp_rest", {}).get("fix", "")) in ["curse", "silverblades"]


static func silver() -> bool:
	return String(GameData.game().get("camp_rest", {}).get("fix", "")) == "silverblades"


static func _roll(count: int, sides: int, rng: RandomNumberGenerator) -> int:
	var t := 0
	for i in count:
		t += TpDice.between(1, sides, "camp fix") if TpDice.on else rng.randi_range(1, sides)
	return t


static func missing(party: Array) -> int:
	var n := 0
	for m in party:
		n += maxi(m.hp_max - m.hp, 0)
	return n


## The cures the OKAY members have memorized, rolled (in party order, each member's spells in order).
static func roll_memorized(party: Array, rng: RandomNumberGenerator) -> int:
	if silver():
		return _sb_roll_memorized(party, rng)
	var pool := 0
	for m in party:
		if m.status != PartyMember.STATUS_OKAY:
			continue
		for s in m.memorized:
			match s:
				CURE_LIGHT: pool += _roll(1, 8, rng)
				CURE_SERIOUS: pool += _roll(2, 8, rng) + 1
				CURE_CRITICAL: pool += _roll(3, 8, rng) + 3
	return pool


## The rest in minutes and the slots to roll after it: {minutes, light, serious, critical}.
static func plan(party: Array) -> Dictionary:
	if silver():
		return _sb_plan(party)
	var a := 0
	var b := 0
	var c := 0
	var p := {"minutes": 0, "light": 0, "serious": 0, "critical": 0}
	var budget := BUDGET_START
	for m in party:
		var base := 0
		if m.status == PartyMember.STATUS_OKAY:
			var s1: int = m.slots(0, 1)
			var s4: int = m.slots(0, 4)
			var s5: int = m.slots(0, 5)
			p.light += s1
			p.serious += s4
			p.critical += s5
			a = s1 * 15
			b = s4 * 60
			c = s5 * 75
		if a > 0:
			base = 240
			budget += 27
		if b + c > 0:
			base = 360
			budget += 78 if c > 0 else 34
		base += a + b + c
		p.minutes = maxi(p.minutes, base)
	var lost := missing(party)
	if lost > 0 and lost < budget:
		var ratio := (budget / lost) & 0xFF
		p.minutes = p.minutes / ratio if ratio > 0 else p.minutes
	return p


## After an uninterrupted rest: the slots' rolls added to the pool, which heals the hurt in party order.
static func heal(party: Array, pool: int, p: Dictionary, rng: RandomNumberGenerator) -> void:
	if silver():
		_sb_heal(party, pool, p, rng)
		return
	pool += _roll(int(p.light), 8, rng)
	for i in int(p.serious):
		pool += _roll(2, 8, rng) + 1
	for i in int(p.critical):
		pool += _roll(3, 8, rng) + 3
	for m in party:
		if m.hp_max <= m.hp:
			continue
		var want := mini(m.hp_max - m.hp, pool)
		if want <= 0:
			continue
		# RestoreHitPoints takes a byte; the pool loses the whole want. The original's heal doesn't skip the diseased
		# (ours' SpellCaster._heal does, as Pool's: an edge not seen).
		if _restore(m, want & 0xFF):
			pool -= want


## The original's heal (Talonius' Curse fxengine.pas RestoreHitPoints, read only) wakes a member only when its fight
## flag is clear, which a loaded member's isn't: an unconscious member is healed and stays UNCONSCIOUS (check 843:
## GARRET 0 -> 90 of 90, status 4). docs/original-bugs.md C15: as the original with ORIGINAL'S BUGS on; off, woken as
## a cure wakes (P82).
static func _restore(m: PartyMember, hp: int) -> bool:
	if not OriginalBugs.on():
		return SpellCaster._heal(m, hp)
	if not m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_UNCONSCIOUS,
			PartyMember.STATUS_DYING]:
		return false
	m.hp = mini(m.hp + hp, m.hp_max)
	return true


# --- Silver Blades (see the header) ---------------------------------------------------------------------------------

const SB_CURE_LIGHT_DRUID := 98
const SB_HEAL := 36
const SB_NEUTRALIZE := 67
const SB_RAISE := 75
const SB_REMOVE_CURSE := [43, 89]
const SB_STONE := 113
const SB_BLINDNESS := 37
const SB_DISEASE := 39
## Silver Blades' effect numbers (its own, as the save holds them).
const SB_FX_SLOW_POISON_HIT := 15
const SB_FX_SLOW_POISON_END := 22
const SB_FX_BLIND := 33
const SB_FX_DISEASED := 34
const SB_FX_CURSE := 36
const SB_FX_POISONED := 55
const SB_FX_FEEBLEMINDED := 68
const SB_FX_DISEASES := [31, 34, 43, 44]
const SB_STONED := 7
const SB_ELF := 1
const SB_HALF_ELF := 2
const SB_COUNTS := ["heal", "neutralize", "raise", "curse", "stone", "blindness", "disease"]


## A member's spell slots of `list` (0 cleric, 1 druid, 3 magic-user) at `level` from the game record.
static func _sb_slots(m: PartyMember, list: int, level: int) -> int:
	# Death Knights keeps the slots in the member's .WIZ (game.json spells_file slots_at, slots_stride: four lists of
	# eight from 0xBC; Combat 216, DOSBox: BAND AIDA's cleric 5 5 4 3 there, and FIX's 615 minutes at Kalaman's 6,11,
	# 14:49 to 01:04, are 360 + 5 x 15 + 3 x 60).
	var sf: Dictionary = GameData.game().get("spells_file", {})
	if sf.has("slots_at"):
		var w: PackedByteArray = m.get_meta("spells_file", PackedByteArray())
		var wat := String(sf.slots_at).hex_to_int() + list * int(sf.get("slots_stride", 8)) + level - 1
		return w[wat] if wat < w.size() else 0
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var at := String(GameData.game().get("class_rules", {}).get("spell_slots_at", "0x132")).hex_to_int() + list * 7 + level - 1
	return g[at] if at < g.size() else 0


static func _sb_race(m: PartyMember) -> int:
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var at := String(GameData.game().get("class_rules", {}).get("race_at", "0x6B")).hex_to_int()
	return g[at] if at < g.size() else -1


## The memorized cures rolled (in party order, each member's spells in order) and the status cures counted: the counts
## wait in a static until plan() takes them (the original's locals, counted here before the plan as there).
static var _sb_memorized := {}


static func _sb_roll_memorized(party: Array, rng: RandomNumberGenerator) -> int:
	var pool := 0
	var n := {}
	for k in SB_COUNTS:
		n[k] = 0
	for m in party:
		if m.status != PartyMember.STATUS_OKAY:
			continue
		for s in m.memorized:
			match int(s):
				CURE_LIGHT, SB_CURE_LIGHT_DRUID: pool += _roll(1, 8, rng)
				CURE_SERIOUS: pool += _roll(2, 8, rng) + 1
				CURE_CRITICAL: pool += _roll(3, 8, rng) + 3
				SB_HEAL:
					pool += _roll(4, 8, rng) + 5
					n.heal += 1
				SB_NEUTRALIZE: n.neutralize += 1
				SB_RAISE: n.raise += 1
				SB_STONE: n.stone += 1
				SB_BLINDNESS: n.blindness += 1
				SB_DISEASE: n.disease += 1
				_:
					if int(s) in SB_REMOVE_CURSE:
						n.curse += 1
	_sb_memorized = n
	return pool


static func _sb_plan(party: Array) -> Dictionary:
	var p := {"minutes": 0, "light": 0, "serious": 0, "critical": 0, "heals": 0, "lines": []}
	for k in SB_COUNTS:
		p[k] = int(_sb_memorized.get(k, 0))
	_sb_memorized = {}
	var a := 0
	var b := 0
	var c := 0
	var d := 0
	var e := 0
	var budget := BUDGET_START
	for m in party:
		var base := 0
		if m.status == PartyMember.STATUS_OKAY and m.stats[2] > 3:
			var s := _sb_slots(m, 0, 1)
			p.light += s
			a = s * 15
			s = _sb_slots(m, 1, 2)
			p.light += s
			b = s * 30
			s = _sb_slots(m, 0, 4)
			p.serious += s
			c = s * 60
			s = _sb_slots(m, 0, 5)
			p.critical += s
			d = s * 75
			s = _sb_slots(m, 0, 6)
			p.heals += s
			e = s * 90
		if a > 0:
			base = 240
			budget += 27
		if b > 0:
			base = 240
			budget += 27
		if c + d > 0:
			base = 360
			budget += 78 if d > 0 else 34
		if e > 0:
			base = 480
			budget += 90
		base += a + b + c + d + e
		p.minutes = maxi(p.minutes, base)
	var lost := missing(party)
	if lost > 0 and lost < budget:
		var ratio := (budget / lost) & 0xFF
		p.minutes = p.minutes / ratio if ratio > 0 else p.minutes
	return p


## After the first uninterrupted rest: the slots' rolls, the status cures, the hit points; then the second rest's
## minutes (p.second) from the cures needed with the slots added.
static func _sb_heal(party: Array, pool: int, p: Dictionary, rng: RandomNumberGenerator) -> void:
	pool += _roll(int(p.light), 8, rng)
	for i in int(p.serious):
		pool += _roll(2, 8, rng) + 1
	for i in int(p.critical):
		pool += _roll(3, 8, rng) + 3
	for i in int(p.heals):
		pool += _roll(4, 8, rng) + 3
	_sb_cure(party, p)
	for m in party:
		if m.hp_max <= m.hp:
			continue
		var want := mini(m.hp_max - m.hp, pool)
		if want <= 0:
			continue
		if _sb_restore(m, want & 0xFF):
			pool -= want
	p.second = second_minutes(party, p)


## The second rest (Silver Blades): the status cures the party needs, each kind the smaller of the cures and the members
## needing them, at 90 (Heal for the feebleminded, Stone to Flesh), 75 (Raise Dead), 60 (Neutralize Poison) or 45
## minutes (Cure Disease, Cure Blindness, Remove Curse); the OKAY members' slots added to the counts first.
static func second_minutes(party: Array, p: Dictionary) -> int:
	var need := {"dead": 0, "stone": 0, "curse": 0, "poison": 0, "feeble": 0, "blind": 0, "disease": 0}
	for m in party:
		if m.status == PartyMember.STATUS_DEAD and not _sb_race(m) in [SB_ELF, SB_HALF_ELF]:
			need.dead += 1
		if m.status == SB_STONED:
			need.stone += 1
		if m.has_affect(SB_FX_CURSE):
			need.curse += 1
		if m.has_affect(SB_FX_POISONED):
			need.poison += 1
		if m.has_affect(SB_FX_FEEBLEMINDED):
			need.feeble += 1
		else:
			if m.has_affect(SB_FX_BLIND):
				need.blind += 1
			if m.has_affect(SB_FX_DISEASED):
				need.disease += 1
	for m in party:
		if m.status != PartyMember.STATUS_OKAY:
			continue
		p.heal += _sb_slots(m, 0, 6)
		p.stone += _sb_slots(m, 3, 6)
		p.raise += _sb_slots(m, 0, 5)
		p.neutralize += _sb_slots(m, 0, 4)
		p.curse += _sb_slots(m, 3, 4) + _sb_slots(m, 0, 3)
		p.blindness += _sb_slots(m, 0, 3)
		p.disease += _sb_slots(m, 0, 3)
	return (mini(p.heal, need.feeble) * 90 + mini(p.stone, need.stone) * 90 + mini(p.raise, need.dead) * 75
			+ mini(p.neutralize, need.poison) * 60 + mini(p.disease, need.disease) * 45
			+ mini(p.blindness, need.blind) * 45 + mini(p.curse, need.curse) * 45)


## After the second uninterrupted rest: the status cures once more.
static func cure_after(party: Array, p: Dictionary, selected := 0) -> void:
	p.selected = selected
	_sb_cure(party, p)


## The status cures in party order (the original's CureStatusEffects): each spends one of its count. Lines for the
## camp's text go to p.lines.
static func _sb_cure(party: Array, p: Dictionary) -> void:
	var lines: Array = p.lines
	for m in party:
		var healed := false
		if p.heal > 0 and m.has_affect(SB_FX_FEEBLEMINDED):
			SpellCaster.remove_effect(m, SB_FX_FEEBLEMINDED)
			SpellCaster.remove_effect(m, SB_FX_BLIND)
			for x in SB_FX_DISEASES:
				SpellCaster.remove_effect(m, x)
			healed = true
			lines.append("%s IS HEALED" % m.name)
			p.heal -= 1
		if p.stone > 0 and m.status == SB_STONED:
			m.status = PartyMember.STATUS_OKAY
			_sb_enable(m)
			m.hp = 1
			lines.append("%s IS CHANGED BACK TO FLESH" % m.name)
			p.stone -= 1
		if p.neutralize > 0 and m.has_affect(SB_FX_POISONED):
			if m.hp == 0:
				m.hp = 1
			SpellCaster.remove_effect(m, SB_FX_POISONED)
			SpellCaster.remove_effect(m, SB_FX_SLOW_POISON_END)
			SpellCaster.remove_effect(m, SB_FX_SLOW_POISON_HIT)
			_sb_enable(m)
			m.status = PartyMember.STATUS_OKAY
			lines.append("%s IS DETOXIFIED" % m.name)
			p.neutralize -= 1
		if p.raise > 0 and m.status == PartyMember.STATUS_DEAD and not _sb_race(m) in [SB_ELF, SB_HALF_ELF]:
			_sb_raise(m)
			lines.append("%s HAS BEEN RAISED FROM THE DEAD" % m.name)
			p.raise -= 1
		if p.curse > 0 and m.has_affect(SB_FX_CURSE):
			SpellCaster._curse_remove_curse(m, PackedStringArray())
			lines.append("%s IS RELIEVED OF A CURSE" % m.name)
			p.curse -= 1
		if not healed and p.disease > 0:
			for x in SB_FX_DISEASES:
				if m.has_affect(x):
					SpellCaster.remove_effect(m, x)
					healed = true
			if healed:
				lines.append("%s IS CURED OF DISEASE" % m.name)
		if not healed and p.blindness > 0 and m.has_affect(SB_FX_BLIND):
			# The original takes the blindness off the current character (camp's selected member) and names it, and
			# spends no cure (docs/original-bugs.md); with ORIGINAL'S BUGS off, off the member examined.
			var who: PartyMember = m
			if OriginalBugs.on():
				who = party[clampi(int(p.get("selected", 0)), 0, party.size() - 1)]
			SpellCaster.remove_effect(who, SB_FX_BLIND)
			lines.append("%s REGAINS SIGHT" % who.name)


static func _sb_enable(m: PartyMember) -> void:
	if m.raw.size() > 0x10D:
		m.raw[0x10D] = 1


## Raise Dead in the FIX (the original's own lines, not the spell's): 1 HP, OKAY, Constitution down one, and at
## Constitution 14 or more the hit points' Constitution share taken off again (the original's divisor: per class,
## a fighter-type's (Con - 14) x level, another's level, or twice it over Con 15).
static func _sb_raise(m: PartyMember) -> void:
	SpellCaster.remove_effect(m, SB_FX_POISONED)
	m.hp = 1
	m.status = PartyMember.STATUS_OKAY
	_sb_enable(m)
	if m.stats[4] > 0:
		m.stats[4] -= 1
	var bonus := (m.hp_max - m.hp_rolled) & 0xFF if m.hp_max > m.hp_rolled else 0
	var con: int = m.stats[4]
	if con >= 14:
		var div := 0
		for c in 7:
			var lv := m.level_in(c)
			if lv <= 0:
				continue
			if c in [2, 3, 4]:
				div += (con - 14) * lv
			elif con > 15:
				div += lv * 2
			else:
				div += lv
		div &= 0xFF
		if div > 0:
			bonus /= div
		if con < 17 or m.level_in(2) > 0:
			m.hp_max -= bonus


## Silver Blades' RestoreHitPoints (flag 0): OKAY, ANIMATED, UNCONSCIOUS or DYING take the hit points (a byte sum, then
## capped); out of play, a dying member becomes unconscious and an unconscious one OKAY (outside a fight).
static func _sb_restore(m: PartyMember, hp: int) -> bool:
	if not m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_UNCONSCIOUS,
			PartyMember.STATUS_DYING]:
		return false
	m.hp = mini((m.hp + hp) & 0xFF, m.hp_max)
	if m.status == PartyMember.STATUS_DYING:
		m.status = PartyMember.STATUS_UNCONSCIOUS
	if m.status == PartyMember.STATUS_UNCONSCIOUS:
		m.status = PartyMember.STATUS_OKAY
		_sb_enable(m)
	return true
