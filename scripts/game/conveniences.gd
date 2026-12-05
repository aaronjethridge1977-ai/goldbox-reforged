class_name Conveniences
extends RefCounted
## The Conveniences (QoL; Jeremy, ideas Decisions 2026-12-05 07:47; built in main chat 201 to the recommendations in
## docs/conveniences.md, the Lead's 13:45 go): three switches a saved game keeps, every one off in a new game.
##   identify  AUTO IDENTIFY: an item taken from a treasure or bought shows its true name and bonus at once (record
##             byte 53 cleared, the name cached again, as the shop's paid ID does), cursed items too; free.
##   keep_xp   FULL EXPERIENCE KEPT: training doesn't cut the experience to one point short of the level after next,
##             and one TRAIN takes every level the experience reaches (1000 gp a level, as the hall's fee).
##   anywhere  LEVEL UP ANYWHERE: on the walking screen a member whose experience reaches a level trains at once by
##             the game's own rules (hit points, spells, a magic-user's pick), no hall, no fee. Independent of
##             keep_xp: with it off the cut is as the hall's.
## Kept in the save's companion (.GBR [qol] "conveniences") and in the quick save; a save without one, a new game and
## every lab run (checks, regress, key replays: OriginalBugs.lab_run) have them all off. GBR_CONVENIENCES (a comma
## list of the names above) sets them for a test run, lab or not.

const NAMES := ["identify", "keep_xp", "anywhere"]

static var _on := {}


static func reset() -> void:
	_on = {}


static func on(name: String) -> bool:
	var env := OS.get_environment("GBR_CONVENIENCES")
	if env != "":
		return name in env.split(",")
	if OriginalBugs.lab_run():
		return false
	return bool(_on.get(name, false))


static func set_on(name: String, value: bool) -> void:
	_on[name] = value


static func identify() -> bool:
	return on("identify")


static func keep_xp() -> bool:
	return on("keep_xp")


static func anywhere() -> bool:
	return on("anywhere")


## For the save's companion: the switches that are on.
static func to_save() -> Dictionary:
	var out := {}
	for n in NAMES:
		if bool(_on.get(n, false)):
			out[n] = true
	return out


static func from_save(d: Variant) -> void:
	_on = {}
	if d is Dictionary:
		for n in NAMES:
			if bool((d as Dictionary).get(n, false)):
				_on[n] = true


## An item entering a member's list (a treasure's TAKE, a shop's BUY): with AUTO IDENTIFY on, its hidden parts shown.
static func gained(it: GameItem) -> void:
	if identify() and it != null and it.raw.size() >= GameItem.SIZE and it.raw[53] != 0:
		CharacterSheet.reveal_name(it)


## Every class's bit: training anywhere teaches every class (as Curse's halls do).
static func all_classes() -> int:
	var k := 0
	for b in ClassTables.CLASS_MASKS:
		k |= b
	return k


## Whether LEVEL UP ANYWHERE would train `m` now (nothing changed).
static func ready(m: PartyMember, t: ClassTables) -> bool:
	return m != null and t != null and m.training_plan(t, all_classes(), false, true).has("classes")
