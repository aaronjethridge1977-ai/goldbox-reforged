class_name ItemPowers
extends RefCounted
## What a magic item does while it is readied, as the original does it. An item record's
## byte 62 with bit 7 set names a handler in the effect table (GAME.OVR DS:0x682C), which
## readying and unreadying call (0x22511: flag 0 ready, 1 unready); byte 61 is its
## parameter:
##   0x81, 0x85, 0x88, 0x8A  the bearer has effect <byte 61> while it is readied (0x11B35):
##                 Ring of Fire Resistance 0x3D, Cloak of Displacement 0x59, Two-Handed
##                 Sword +1 +3 vs Undead 0x03. Built here as an effect the item lends
##                 (PartyMember.has_affect looks at readied items).
##   0x83          Gauntlets of Ogre Power: STR 18/00 while readied (0x11BB2; Strength).
##   0x84          a sword for one alignment (byte 61: alignment in the low 4 bits, damage
##                 in the high 4): anyone else who readies it takes that much magic damage
##                 and it won't stay readied (0x11D00); its plus doesn't count for them
##                 (0xBF41). Long Sword +3 (0x52: alignment 2, 5 damage), Long Sword +2
##                 (0xF0: alignment 0, 15).
##   0x87          a Boulder: only STR 19 or more can ready it, "MUST HAVE GIANT STRENGTH"
##                 (0x11D8F).
##   0x89          Spiritual Hammer's hammer: unreadying it ends the spell (0x11DD5).
##
## Curse (game.json "curse_item_codes"; Combat Chat 105, from Talonius' Curse rebuild, read only: the ready
## routine, the item-effect toggle and the ability recalculation) reads the same two bytes with its own codes,
## byte 62 & 0x7F:
##   0   the bearer has effect <byte 61> while it is readied: readying adds a record (0 minutes, strength 255),
##       unreadying takes off the first of that id: Flame Tongue 6, Frost Brand 76, Dragon Slayer 75. The save's
##       records carry it, so no item lends from its slot.
##   4   the aligned sword, as Pool's 0x84.     9   the hammer, as Pool's 0x89.
##   2 (Gauntlets of Dexterity), 5 (Gauntlets of Ogre Power 0, a Girdle 1-6: STR 18/00, 19-24), 8 (an Ioun Stone:
##       ability <byte 61> + 1 under 18), 10 (DEX - 2), 12 (INT 7), 13 (STR 3, INT 3): readying or unreadying works
##       the ability out again from the record's permanent score, every readied item and the strength effects
##       (curse_recalc; Combat Chat 106). Seen in DOSBox (save B, MATHEW, paladin 18/00): READY a Girdle (byte 61 6),
##       the record's STR 18/18 -> 18/24, exceptional 100 -> 0, the sheet STR 24, THAC0 9, DAMAGE 1D8+13 with the
##       Flame Tongue; unready, back to 18/00.
##   1   the Ring of Wizardry: readying doubles the magic-user slots of levels 1-3 as they stand; unreadying works
##       the five levels out again from the magic-user level alone (one first-level slot, then the class table's gains
##       for levels 2 and up; an earlier magic-user class counts once active) and the memorized magic-user spells
##       past a level's new count go, counted from the record's first slot (curse_wizardry). Seen in DOSBox (save B,
##       PHILIPPE, magic-user 5): READY 4 2 1 -> 8 4 2; unready back to 4 2 1, five memorized Sleeps -> four (the
##       record's last slot cleared), five still being memorized all kept.
##   6 (CON + 1, CHA - 1) and 8 on CON (+ 1 under 18): the same recalculation, Constitution's with the hit points
##       (_curse_con; Combat Chat 107, seen in DOSBox). 11 (thief skills) and code 2 also work the thief skills
##       out again (_curse_thief; Combat Chat 107, seen in DOSBox). No Boulder test.
##
## Silver Blades (game.json "item_codes"; Combat 176, Talonius' Silver Blades viewchar.pas, fxengine.pas, read only)
## reads Curse's codes but READY runs only 0, 1, 3, 5, 9: 3 (Gauntlets of Ogre Power) works Strength out again with
## 18/00, 5 as Curse's; its effect 113 is STR 21; 1 (the Ring of Wizardry) is level 5's (curse_wizardry). Seen in
## DOSBox (save E: KELVAN, permanent 18/75, the Gauntlets off 18(75) THAC0 2 DAMAGE 1D8+7, on 18(00) 1 1D8+10).

const LENDS := [0x81, 0x85, 0x88, 0x8A]
const GAUNTLETS := 0x83
const ALIGNED := 0x84
const BOULDER := 0x87
const HAMMER := 0x89
const CURSE_EFFECT := 0x80
const CURSE_ABILITY := 0x100
const CURSE_WIZARDRY := 0x101


static func power(it: GameItem) -> int:
	return it.raw[62] if it.raw.size() > 62 and it.raw[62] >= 0x80 else 0


static func curse_codes() -> bool:
	return bool(GameData.game().get("curse_item_codes", false))


## The handler `it`'s readying runs: Pool's codes, or Curse's mapped onto them (code 0 to CURSE_EFFECT, 4 and 9
## to Pool's ALIGNED and HAMMER, the rest to none yet).
static func handler(it: GameItem) -> int:
	var p := power(it)
	if p == 0 or not curse_codes():
		return p
	var kinds: Array = _codes().get("kinds", [])
	if not kinds.is_empty() and not float(p & 0x7F) in kinds:
		return 0
	match p & 0x7F:
		0: return CURSE_EFFECT
		4: return ALIGNED
		9: return HAMMER
		1: return CURSE_WIZARDRY
		2, 5, 6, 8, 10, 11, 12, 13: return CURSE_ABILITY
		3: return CURSE_ABILITY if not kinds.is_empty() else 0    # Silver Blades' Gauntlets; Curse runs no 3
	return 0


## Silver Blades' item codes (game.json "item_codes"; Combat 176): the kinds READY runs and its own Strength and Ring
## of Wizardry rules. {} for Curse (its own rules).
static func _codes() -> Dictionary:
	return GameData.game().get("item_codes", {})


## Does readied `it` lend an effect from its slot (Pool's 0x81, 0x85, 0x88, 0x8A)?
static func lends(it: GameItem) -> bool:
	return it.readied and handler(it) in LENDS


## The effect types lent by `m`'s readied items.
static func lent(m: PartyMember) -> Array:
	var out: Array = []
	for it in m.items:
		if lends(it):
			out.append(it.raw[61])
	return out


## Before readying: a reason to refuse ("" if none).
static func refuse(m: PartyMember, it: GameItem) -> String:
	if handler(it) == BOULDER and m.stats[0] < 19:
		return "MUST HAVE GIANT STRENGTH"
	return ""


## After `it` was readied (`readying`) or unreadied. Returns the lines to show; may
## unready the item again (an aligned sword in the wrong hands).
static func changed(m: PartyMember, it: GameItem, readying: bool) -> PackedStringArray:
	var out := PackedStringArray()
	match handler(it):
		CURSE_EFFECT:
			var e := SpecialAffects.own_id(int(it.raw[61]))
			if readying:
				# Byte 4 (the end flag) 1: the grant adds it with its end to run (Talonius' Curse effhndlr.pas
				# EffGrantItemEffect, read only; check 706's original end save: DURGIN's Flame Tongue record 6/0/255 e1).
				m.affects.append({"effect": e, "spell": 0, "minutes": 0, "value": 255, "end": 1})
			else:
				for a in m.affects:
					if int(a.effect) == e:
						m.affects.erase(a)
						break
		CURSE_ABILITY:
			for k in _curse_abilities(it):
				curse_recalc(m, k)
			if power(it) & 0x7F in [2, 11]:
				_curse_thief(m)
		CURSE_WIZARDRY:
			curse_wizardry(m, readying)
		0x81, 0x85, 0x88, 0x8A:
			# 0x11B35: readying appends a record of the effect (0 minutes, power 12; 0x2BD3C), unreadying removes
			# the bearer's first record of that type (0x2AF10). So the .SPC carries it, and a computer-run member
			# who puts the item away in a fight loses it (Combat Chat 40, DOSBox: Player 37's p37i1, BRAM on QUICK
			# put his Two-Handed Sword +1 +3 vs Undead away and his effect 3 went).
			var t: int = it.raw[61]
			if readying:
				m.affects.append({"effect": t, "spell": 0, "minutes": 0, "value": 12})
			else:
				for a in m.affects:
					if int(a.effect) == t:
						m.affects.erase(a)
						break
		GAUNTLETS:
			if readying:
				if Strength.add(m, Strength.STRENGTH, 0, 18, 100, 0):
					out.append("%s IS STRONGER" % m.name)
			else:
				_drop_gauntlets(m)
		ALIGNED:
			if readying and not aligned(m, it):
				it.readied = false
				var dmg: int = it.raw[61] >> 4
				out.append(SpecialAffects.damage_words(m.name, dmg, SpecialAffects.MAGIC))
				# The damage goes through the general damage call (0x11D66 -> 0xB0:0x7F -> START.EXE 0xBA:0x2228):
				# short of the HP the excess decides (more than 9 dead, else dying), an ANIMATED member at 0 dies,
				# and one left in any status but OKAY or ANIMATED gets record +0x10D 0 (main chat 136, checks
				# 523, 524: ELWEN at 9 HP DYING, at 4 HP DEAD in the original's camp; ours had UNCONSCIOUS).
				m.take_damage(dmg)
		HAMMER:
			if not readying:
				for a in m.affects.duplicate():
					if int(a.effect) == 0x17:
						m.affects.erase(a)
	return out


## Does an aligned sword (0x84) answer to `m`?
static func aligned(m: PartyMember, it: GameItem) -> bool:
	if handler(it) != ALIGNED:
		return true
	var al: int = m.raw[0xA0] if m.raw.size() > 0xA0 else -1
	return (it.raw[61] & 0x0F) == al


## Unreadying the gauntlets: a strength effect goes (the first one if the bearer is at
## 18/00, otherwise the one that holds 18/00), and its end is run.
static func _drop_gauntlets(m: PartyMember) -> void:
	var at_max := Strength.current(m) == Vector2i(18, 100)
	for a in m.affects:
		if int(a.effect) != Strength.STRENGTH:
			continue
		var v := Strength.unpack(int(a.value))
		if at_max or v == Vector2i(18, 100):
			m.affects.erase(a)
			Strength.ended(m, a)
			return


## The abilities a Curse ability item's readying works out again (STR 0, INT 1, WIS 2, DEX 3, CHA 5; CON not built).
static func _curse_abilities(it: GameItem) -> Array:
	match power(it) & 0x7F:
		2, 10: return [3]
		3, 5: return [0]
		12: return [1]
		13: return [0, 1]
		6: return [4, 5]
		8:
			var k: int = it.raw[61]
			return [k] if k in [0, 1, 2, 3, 4, 5] else []
	return []


## Curse's ability recalculation (Talonius' Curse fxengine.pas RecalcAbility, read only; Combat Chat 106): ability `k`
## (STR 0, INT 1, WIS 2, DEX 3, CHA 5) from the game record's permanent score (byte 0x10 + 2k; exceptional STR 0x1D),
## the readied items with a code above 0 and the effects; the current score (and exceptional STR) set to it.
static func curse_recalc(m: PartyMember, k: int) -> void:
	_repair_permanent_strength(m)
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if rec.size() <= 0x118 or k < 0 or k > 5:
		return
	var val: int = rec[0x10 + 2 * k]
	var exc: int = rec[0x1D]
	var override := -1
	var b := 0
	var e := 0
	var str1800: Array = _codes().get("strength_1800", [])
	for it in m.items:
		if not it.readied or power(it) <= 0x80:
			continue
		var code := power(it) & 0x7F
		var par: int = it.raw[61]
		match k:
			0:
				if float(code) in str1800:
					b = 18
					e = 100
				elif code == 5 and par <= 6:
					b = 18 if par == 0 else 18 + par
					if par == 0:
						e = 100
				elif code == 8 and par == 0 and rec[0x10] < 18:
					b = rec[0x10] + 1
					e = 0
				elif code == 13:
					override = 3
				if b > val or (b == 18 and e > exc):
					val = b
					exc = e
			1:
				if code == 8 and par == 1 and rec[0x12] < 18:
					val += 1
				elif code == 12:
					override = 7
				elif code == 13:
					override = 3
			2:
				if code == 8 and par == 2 and rec[0x14] < 18:
					val += 1
			4:
				if code == 6 or (code == 8 and par == 4 and rec[0x18] < 18):
					val += 1
			3:
				if code == 2:
					var p0: int = rec[0x16]
					val += 4 if p0 <= 6 else (2 if p0 <= 13 else 1)
				elif code == 8 and par == 3 and rec[0x16] < 18:
					val += 1
				elif code == 10:
					val -= 2
			5:
				if code == 6:
					val -= 1
				elif code == 8 and par == 5 and rec[0x1A] < 18:
					val += 1
	match k:
		0:
			# The strength effects as Curse's records hold them (a save's .FX). Open: ours' own Curse casts of Strength,
			# Enlarge and Giant Strength still keep Pool's power byte (Strength.add), so a READY under one of them may
			# read it differently from the original (Combat Chat 106; not seen yet).
			# Silver Blades: its effect 113 is STR 21 where Curse's 146 is a strength effect (game.json item_codes).
			var e21 := int(_codes().get("strength_21_effect", -1))
			for t in [Strength.STRENGTH, 146 if e21 < 0 else e21, Strength.ENLARGE]:
				var a := _first_affect(m, t)
				if a.is_empty():
					continue
				var v := Vector2i(21, 0) if t == e21 else _curse_strength(int(a.value))
				b = v.x
				e = v.y
				if t == Strength.STRENGTH and val <= 18 and exc < 100:
					b = val + b
					if b > 18:
						var fighter := false
						for c in [2, 3, 4]:
							fighter = fighter or m.level_in(c) > 0 or CurseTraining.old_level(m, c) > 0
						if fighter:
							e = mini(m.strength_exceptional + (b - 18) * 10, 100)
						b = 18
				if b > val or (b == 18 and e > exc):
					val = b
					exc = e
			var v := Vector2i(override, 0) if override >= 0 else Vector2i(val, exc)
			Strength.set_to(m, v)
			# Curse keeps the percentage at any score (exStrCur: the Girdle's 24 with 0); it counts only at 18.
			m.strength_exceptional = v.y
			if m.raw.size() > 0x16:
				m.raw[0x16] = v.y
			return
		4:
			_curse_con(m, val)
		1, 2:
			if not _first_affect(m, 68).is_empty():
				override = 3
		5:
			var a := _first_affect(m, 14)
			if not a.is_empty():
				val += int(a.value)
	m.stats[k] = override if override >= 0 else val
	if m.raw.size() > 0x10 + k:
		m.raw[0x10 + k] = m.stats[k]
	if CharacterSheet.types != null:
		m.recalculate(CharacterSheet.types)


## P216 (Jeremy's (b), through the Lead 2026-12-16 20:21; docs/original-bugs.md C2): the Pool import writes the race's and
## sex's percentile cap (100 a male human, 50 a female) into the permanent Strength byte (+0x10) and keeps the real score
## in the current one (+0x11) and the real percentage in both percentage bytes (+0x1C, +0x1D) (Talonius' Curse saveload.pas,
## read only); the next Strength recalculation (a Strength item readied or put away, a Strength spell) then makes the
## member STR 100 or 50 for good (DOSBox, Combat 174: CHOP MCHACK, save E, 18/00 -> 100 on the Girdle's READY, still 100
## unreadied; lab combat174/p216). With ORIGINAL'S BUGS off ours gives the record its score back: a permanent byte above
## 25 (no score is) becomes 18 when the record holds a percentage (only an 18 has one), else the current byte when that is
## 18 or less (a slipped record not yet hit); a record already hit (the current byte above 25 too, CHOP's in Jeremy's
## save F) then has its current Strength worked out again from it. A slipped record with no percentage and its current byte
## above 18 is left (its score can't be known). Runs as a member's files load and before every recalculation.
static func repair_slipped_strength(m: PartyMember) -> void:
	if m == null or not curse_codes() or OriginalBugs.on():
		return
	if _repair_permanent_strength(m) and m.stats.size() > 0 and m.stats[0] > 25:
		curse_recalc(m, 0)


static func _repair_permanent_strength(m: PartyMember) -> bool:
	if not curse_codes() or OriginalBugs.on():
		return false
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if rec.size() <= 0x1D or rec[0x10] <= 25:
		return false
	var real := 18 if rec[0x1D] > 0 else (int(rec[0x11]) if rec[0x11] <= 18 else -1)
	if real < 3:
		return false
	rec[0x10] = real
	m.set_meta(PartyMember.GAME_RECORD_META, rec)
	return true


## Curse's Constitution (RecalcAbility's CON branch, Combat Chat 107): the maximum hit points are worked out again from the
## rolled ones and the score's bonus for each class's levels below its cap (the game's con_caps; the bonus per level
## the game's con_hp from 15 up, a fighter, paladin or ranger class with training's fighter_con; a ranger one level
## more when it has no earlier class or its earlier ranger levels are the level at the change), the old classes'
## levels and the new class's past the change, the sum shared over the current classes; the current hit points move
## by the change (not below 0), and effect 62 (60, strength 255) goes on at 20 or more (and stays below: see the end). Seen in DOSBox
## (save B, MATHEW, paladin 5, CON 17, rolled 34, 49 HP): a CON Ioun Stone 18 and 54, with a code-6 item 19 and 59
## (CHA 16), with two 20 and 59 (CHA 15; 30 HP -> 40; effect 62 60/255 e1); both off again 17 and 49.
static func _curse_con(m: PartyMember, val: int) -> void:
	var t := ClassTables.shared(GameData.find_game_path())
	var change := CurseTraining.level_at_change(m)
	var acc := 0
	var count := 0
	for c in 8:
		var old := CurseTraining.old_level(m, c)
		if old > 0:
			acc += _con_levels_bonus(m, t, c, old, val, change)
		var now := m.level_in(c)
		if now > 0:
			count += 1
		var capped := mini(now, int(t.con_caps[c]) if c < t.con_caps.size() else now)
		if capped > change:
			acc += _con_levels_bonus(m, t, c, capped - change, val, change)
	var before := m.hp_max
	m.hp_max = m.hp_rolled + (acc / count if count > 0 else 0)
	if m.hp_max > before:
		m.hp += m.hp_max - before
	elif m.hp_max < before:
		m.hp = m.hp - (before - m.hp_max) if m.hp > before - m.hp_max else 0
	m.stats[4] = val
	if m.raw.size() > 0x14:
		m.raw[0x14] = val
	var e62 := SpecialAffects.own_id(62)
	var on := _first_affect(m, e62)
	if val >= 20:
		if on.is_empty():
			m.affects.append({"effect": e62, "spell": 0, "minutes": 60, "value": 255, "end": 1})
	elif not on.is_empty():
		# Taking 62 off runs its handler (its end flag set), which ignores that it is being removed: it adds 62 again
		# (60 minutes, the old strength) and gives back 1 HP up to the maximum (Talonius' Curse fxengine.pas
		# RemoveEffect, effhndlr.pas EffConRegeneration, RestoreHitPoints; read only). So 62 stays once CON has been 20.
		# Seen in DOSBox (Combat Chat 108, from c107con4: MATHEW CON 20, HP 40/59): the Pale Blue Ioun Stone unready
		# alone, CON 19, HP 41, effect 62 (60, 255, end 1) still on; the Gauntlets alone (second look), CON 19, CHA 16,
		# HP 41, 62 on.
		m.affects.erase(on)
		if int(on.get("end", 0)) != 0:
			m.affects.append({"effect": e62, "spell": int(on.get("spell", 0)), "minutes": 60,
				"value": int(on.get("value", 255)), "end": 1})
			if m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_UNCONSCIOUS,
					PartyMember.STATUS_DYING] and m.hp < m.hp_max:
				m.hp = mini(m.hp + 1, m.hp_max)


static func _con_levels_bonus(m: PartyMember, t: ClassTables, c: int, levels: int, con: int, change: int) -> int:
	var cap := int(t.con_caps[c]) if c < t.con_caps.size() else 255
	if cap <= levels:
		levels = cap - 1
	if c == 4 and (change == 0 or CurseTraining.old_level(m, 4) == change):
		levels += 1
	var per := maxi(int(t.con_hp[clampi(con, 0, t.con_hp.size() - 1)]), 0)
	if c in [2, 3, 4] and con >= 15:
		per += PoolImport.range_value(CurseTraining.cfg().get("fighter_con", []), con)
	return per * levels


## Codes 2 and 11 work the thief skills out again (ToggleItemEffect's RecalcThiefSkills; Combat Chat 107): Curse's
## training recalculation (CurseTraining._thief: the first readied coded item, 2 adding 10 to each skill or raising a
## level under 4 to 4, 11 the first two skills at levels 5 and 7 at least), for a member with thief levels. Seen in
## DOSBox (save B, TRAVIS, fighter 4 / thief 5, DEX 17): the Gauntlets 62 69 62 52 43 27 87 27 -> DEX 18, 84 91 84 74
## 65 44 104 44; a code-11 item -> 60 72 55 45 36 20 80 20. The original also writes a non-thief's (not built).
static func _curse_thief(m: PartyMember) -> void:
	var act := CurseTraining.earlier(m)
	if m.level_in(6) > 0 or (act > 0 and CurseTraining.old_level(m, 6) > 0):
		# The bonus the original leaves unset without a code-11 item (its stack's leftover) is 14 on this path, not the
		# class change's 7 (game.json curse_ready_thief_unset; DOSBox: TRAVIS at DEX 17 and 13, every skill 7 above
		# the class change's value).
		CurseTraining._thief(m, act, GameData.find_game_path(), int(GameData.game().get("curse_ready_thief_unset", -1)))


static func _first_affect(m: PartyMember, t: int) -> Dictionary:
	for a in m.affects:
		if int(a.effect) == t:
			return a
	return {}


## A Curse strength effect's power byte as a strength (fxengine.pas StrengthEffectToStrength): 101 or less 18/(v - 1),
## else v - 100 with no percentage.
static func _curse_strength(v: int) -> Vector2i:
	v &= 0x7F
	return Vector2i(18, v - 1) if v <= 101 else Vector2i(v - 100, 0)


## Curse's Ring of Wizardry (Talonius' Curse viewchar.pas ToggleItemEffect, code 1, read only; Combat Chat 106): see
## the header. The slots live in the game record (magic-user list at 0x137, five levels) and the engine's first three.
##
## Silver Blades (game.json item_codes; Talonius' Silver Blades viewchar.pas ToggleItemEffect, read only; Combat 176):
## readying doubles level 5 only (wizardry_doubles); unreadying works level 5 alone out again (wizardry_recount: the
## class table's gains to the magic-user level) and drops the memorized level-5 spells past it, its count starting at
## 1 (wizardry_count_from: the rebuild leaves it unset). Seen in DOSBox (save E, NESSA, magic-user 14 with the ring, 8
## level-5 slots): off 4 (two memorized kept); on 8; eight memorized and off, three kept, twice (lab combat176/op r4,
## r5). Spells still being memorized stay (six pending with four slots all learnt on REST). Its magic-user slots are
## the record's fourth list of seven (game.json spell_slots).
static func curse_wizardry(m: PartyMember, readying: bool) -> void:
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var at := 0x137
	var levels := 5
	var ss: Dictionary = GameData.game().get("spell_slots", {})
	if not ss.is_empty():
		at = String(ss.at).hex_to_int() + int(ss.lists[1]) * int(ss.list_size)
		levels = int(ss.levels)
	if rec.size() <= at + levels - 1:
		return
	var codes := _codes()
	var doubles: Array = (codes.get("wizardry_doubles", [1, 2, 3]) as Array).map(func(v): return int(v))
	var recount: Array = (codes.get("wizardry_recount", [1, 2, 3, 4, 5]) as Array).map(func(v): return int(v))
	var mu := []
	for k in levels:
		mu.append(int(rec[at + k]))
	if readying:
		for l in doubles:
			mu[l - 1] += mu[l - 1]
	else:
		var lvl := CurseTraining.earlier(m) * CurseTraining.old_level(m, 5) + m.level_in(5)
		var t := ClassTables.shared(GameData.find_game_path())
		for l in recount:
			mu[l - 1] = 1 if l == 1 else 0
		for j in range(2, lvl + 1):
			if j < t.slot_gain[5].size():
				var row: Array = t.slot_gain[5][j]
				for l in recount:
					if l - 1 < row.size():
						mu[l - 1] += int(row[l - 1])
		var table := CharacterSheet.spells
		if table != null:
			# The record's order is `memorized` from the end (PartyMember.memorized_from_game). A spell still being
			# memorized isn't counted and stays (its byte carries 0x80; DOSBox: PHILIPPE's five pending Sleeps kept).
			var from := int(codes.get("wizardry_count_from", 0))
			var seen := []
			seen.resize(levels + 1)
			seen.fill(from)
			for i in range(m.memorized.size() - 1, -1, -1):
				if m.memorized[i] >= PartyMember.LEARNING:
					continue
				var id := m.memorized[i]
				if table.spell_class(id) != SpellTable.MAGE:
					continue
				var l := table.level(id)
				if not l in recount:
					continue
				seen[l] += 1
				if seen[l] > mu[l - 1]:
					m.memorized.remove_at(i)
	for k in levels:
		rec[at + k] = mu[k] & 0xFF
	m.set_meta(PartyMember.GAME_RECORD_META, rec)
	m.spell_slots[1] = mu.slice(0, 3)
	for k in 3:
		m.raw[0xB5 + k] = mu[k] & 0xFF

