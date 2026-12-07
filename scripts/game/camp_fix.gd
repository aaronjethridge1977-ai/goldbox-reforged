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

const CURE_LIGHT := 3
const CURE_SERIOUS := 58
const CURE_CRITICAL := 71
const BUDGET_START := 14


static func on() -> bool:
	return String(GameData.game().get("camp_rest", {}).get("fix", "")) == "curse"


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
