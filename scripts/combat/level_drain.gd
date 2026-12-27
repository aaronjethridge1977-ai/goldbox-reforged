class_name LevelDrain
extends RefCounted
## Level drain and Restoration, as GAME.OVR does them (Combat Chat 5, read from the code and
## checked in the lab with Restoration scrolls in camp).
##
## The character record keeps what a drain took, for Restoration to give back:
##   0x74  levels drained (one more per level lost)
##   0x75  hit points drained (one more per point taken off the maximum)
## Both are in the saved record (the original's saves: back to 0 once restored).
##
## Drain (0x10D7D, a hit by effects 0x55 / 0x56): "<NAME> IS DRAINED A LEVEL" (" 2 LEVELS");
## an animated character (status 1) "IS DEAD FOREVER" at once. For each level: 0x74 + 1; the
## loss is the maximum HP / the sum of all class levels, taken one point at a time off the
## maximum, rolled and current HP (none below 0), 0x75 + 1 for each point; then, if the
## highest level (0x73) is under 2, "IS DEAD FOREVER" (status 8, maximum HP 0; on a 2-level
## drain the drained class's level is zeroed); otherwise the class picked by 0x10C5D loses a
## level and, at 0 current HP, "IS KILLED" (status 6), and the level recount runs. Either
## way 0x73 becomes the picked class's level and the experience that level's minimum.
##   The pick (0x10C5D): over classes 0-7, the highest level; on equal levels, the one whose
##   level's experience total is the same or more (a later class wins a tie).
##
## Restoration (spell 56, cast handler 0x29C5B): nothing on a record with 0x74 = 0 (no
## message; the spell is spent). Otherwise HP back = 0x75 / 0x74, added to the current,
## maximum and rolled HP; 0x75 less that, 0x74 - 1. Then the class whose next level costs
## the least experience gains a level (over classes 0-7 with a level of 1 or more, the level
## not above the best so far, the next level's total above 0 and below the best so far, not
## at its race's cap: 0x3AF7), and the experience rises to that total if below it. The level
## recount, then "<NAME> IS RESTORED". Lab (camp, a lab party): a dwarf fighter 3 drained
## once (4 HP) back to fighter 4, HP 20 -> 24, experience 8001; a half-elf cleric/fighter/
## magic-user 1/1/1 back to cleric 2 (1501, the cheapest), HP + 2; an elf fighter/magic-user
## 3/2 drained twice (6 HP) to magic-user 3 (5001 < 8001), HP + 3, one level still drained.
##
## The level recount (0x2AA87): THAC0 the best of the classes', 0x73 raised to the highest
## level, a fighter above level 6 attacks 3 times in 2 rounds (everyone else: 2), the cleric's
## spells per day (with wisdom) and spell book only above level 1, the magic-user's spells
## per day only above level 1, the saving throws.

const DRAINED_LEVELS := 0x74
const DRAINED_HP := 0x75
const HIGHEST := 0x73
const STATUS_GONE := 8
const DRAINED_META := &"drained_classes"     # ours only: the classes drained, newest last (bug #8's fix)


## The race level caps (START.EXE 0x3AF7): true when this class can't go up from its level.
## Races: 1 dwarf, 2 elf, 3 gnome, 4 half-elf, 5 halfling; classes 0 cleric, 2 fighter;
## strength is record byte 0x10.
static func race_capped(m: PartyMember, c: int) -> bool:
	var lv := m.level_in(c)
	if lv <= 0:
		return false
	var st: int = m.stats[0] if m.stats.size() > 0 else 0
	match m.race_id:
		1:
			return c == 2 and ((lv == 8 and st == 17) or (lv == 7 and st < 17))
		2:
			return c == 2 and (lv == 7 or (lv == 6 and st == 17) or (lv == 5 and st < 17))
		3:
			return c == 2 and (lv == 6 or (lv == 5 and st < 18))
		4:
			if c == 0:
				return lv == 5
			return c == 2 and (lv == 8 or (lv == 7 and st == 17) or (lv == 6 and st < 17))
		5:
			return c == 2 and (lv == 6 or (lv == 5 and st == 17) or (lv == 4 and st < 17))
	return false


## 0x10C5D: the class a drain takes a level from, and that class's level's experience total.
static func _drain_pick(m: PartyMember, t: ClassTables) -> Array:
	var best := 0
	var best_lv := 0
	var best_exp := 0
	for c in 8:
		var lv := m.level_in(c)
		var e := t.needed(c, lv) if lv > 1 else 0
		if lv < best_lv:
			continue
		if e >= best_exp or e == -1:
			best_exp = e
			best = c
			best_lv = lv
	return [best, best_exp]


## A hit that drains `levels` (1 or 2). Returns the messages, in order.
static func drain(m: PartyMember, levels: int, t: ClassTables, spells: SpellTable) -> PackedStringArray:
	var out := PackedStringArray()
	out.append("%s IS DRAINED %s" % [m.name, "A LEVEL" if levels == 1 else "%d LEVELS" % levels])
	if m.status == PartyMember.STATUS_ANIMATED:
		m.status = STATUS_GONE
		out.append("%s IS DEAD FOREVER" % m.name)
		m.hp = 0
		m.hp_max = 0
		m.raw[0x32] = 0
		return out
	for k in levels:
		if m.status == STATUS_GONE:
			break
		m.raw[DRAINED_LEVELS] = (m.raw[DRAINED_LEVELS] + 1) & 255
		var total := 0
		for c in 8:
			total += m.level_in(c)
		var per := m.hp_max / total if total > 0 else 0
		for i in per:
			m.hp_max = maxi(m.hp_max - 1, 0)
			m.hp_rolled = maxi(m.hp_rolled - 1, 0)
			m.hp = maxi(m.hp - 1, 0)
			m.raw[DRAINED_HP] = (m.raw[DRAINED_HP] + 1) & 255
		m.raw[0x32] = m.hp_max
		m.raw[0xB1] = m.hp_rolled
		if m.raw[HIGHEST] < 2:
			# The kill routine (GAME.OVR 0xECB3) shows its words, then leaves a member already dead, stoned or gone
			# (status 6, 7, 8) as he is (main chat 139, check 536: ARN killed at 0 HP by a two-level drain's first
			# level stays dead, 6, after its second).
			if not m.status in [PartyMember.STATUS_DEAD, 7, STATUS_GONE]:
				m.status = STATUS_GONE
			out.append("%s IS DEAD FOREVER" % m.name)
			m.hp = 0     # main chat 133 (DOSBox, check 504: RHIANNON, fighter/thief 1/1, drained: HP 0, not 13)
			m.hp_max = 0
			m.raw[0x32] = 0
			var p := _drain_pick(m, t)
			if m.level_in(p[0]) > 0 and levels == 2:
				m.set_level(p[0], 0)
		else:
			var p := _drain_pick(m, t)
			m.set_level(p[0], m.level_in(p[0]) - 1)
			var taken: Array = m.get_meta(DRAINED_META, [])
			taken.append(int(p[0]))
			m.set_meta(DRAINED_META, taken)
			if m.hp == 0 and m.status != PartyMember.STATUS_DEAD:
				m.status = PartyMember.STATUS_DEAD
				out.append("%s IS KILLED" % m.name)
			recount(m, t, spells)
		var q := _drain_pick(m, t)
		m.raw[HIGHEST] = m.level_in(q[0])
		m.experience = maxi(int(q[1]), 0)
	return out


## Restoration on `m`. Returns its message, or "" when nothing was drained.
static func restore(m: PartyMember, t: ClassTables, spells: SpellTable) -> String:
	if m.raw.size() <= DRAINED_HP or m.raw[DRAINED_LEVELS] == 0:
		return ""
	var back: int = m.raw[DRAINED_HP] / m.raw[DRAINED_LEVELS]
	m.hp = (m.hp + back) & 255
	m.hp_max = (m.hp_max + back) & 255
	m.hp_rolled = (m.hp_rolled + back) & 255
	m.raw[0x32] = m.hp_max
	m.raw[0xB1] = m.hp_rolled
	m.raw[DRAINED_HP] = (m.raw[DRAINED_HP] - back) & 255
	m.raw[DRAINED_LEVELS] -= 1
	var best_lv := 13
	var least := 10000000
	var chosen := -1
	for c in 8:
		var lv := m.level_in(c)
		if lv <= 0 or lv > best_lv:
			continue
		var need := t.needed(c, lv + 1)
		if need > 0 and need < least and not race_capped(m, c):
			best_lv = lv
			least = need
			chosen = c
	# With no class able to go up the original raises an unset class index and the
	# experience to 10,000,000; not reachable in Pool (cleric 6, fighter 8...): left out.
	if not OriginalBugs.on():
		var fixed := _restored_class(m, t)
		if fixed >= 0:
			chosen = fixed
			least = t.needed(chosen, m.level_in(chosen) + 1)
	if chosen >= 0:
		m.set_level(chosen, m.level_in(chosen) + 1)
		if m.experience < least:
			m.experience = least
	recount(m, t, spells)
	return "%s IS RESTORED" % m.name


## The original's bug #8 (docs/original-bugs.md), fixed with ORIGINAL'S BUGS off (Combat Chat 36):
## Restoration gives the level back to the class the last drain took it from. Ours keeps the classes
## drained (DRAINED_META, newest last; in ours' quick saves, not in the original's record); without it
## (a slot save loaded since), the class a drain would take from again once raised (undoing the last
## drain), the cheapest next level among several (a guess when several would). -1: none (the original's
## pick stands).
static func _restored_class(m: PartyMember, t: ClassTables) -> int:
	var taken: Array = m.get_meta(DRAINED_META, [])
	while not taken.is_empty():
		var c: int = taken.pop_back()
		m.set_meta(DRAINED_META, taken)
		if m.level_in(c) >= 1 and not race_capped(m, c):
			return c
	var chosen := -1
	var least := 10000000
	for c in 8:
		var lv := m.level_in(c)
		if lv <= 0 or race_capped(m, c):
			continue
		var need := t.needed(c, lv + 1)
		if need <= 0 or need >= least:
			continue
		m.set_level(c, lv + 1)
		var undoes: bool = int(_drain_pick(m, t)[0]) == c
		m.set_level(c, lv)
		if undoes:
			chosen = c
			least = need
	return chosen


## The level recount (GAME.OVR 0x2AA87), from ours' class tables.
static func recount(m: PartyMember, t: ClassTables, spells: SpellTable) -> void:
	var old_slots: Array = m.spell_slots.duplicate(true)
	m.apply_class_tables(t, spells)
	# The original rewrites spells per day only for a cleric / magic-user above level 1.
	if old_slots.size() == 2:
		if m.level_in(0) <= 1:
			m.spell_slots[0] = old_slots[0]
			for k in 3:
				m.raw[0xB2 + k] = old_slots[0][k]
		if m.level_in(5) <= 1:
			m.spell_slots[1] = old_slots[1]
			for k in 3:
				m.raw[0xB5 + k] = old_slots[1][k]
	m.half_attacks = 3 if m.level_in(2) > 6 else 2
	m.raw[0xA1] = m.half_attacks
	var top := 0
	for c in 8:
		top = maxi(top, m.level_in(c))
	m.raw[HIGHEST] = maxi(m.raw[HIGHEST], top)
	if CharacterSheet.types != null:
		m.recalculate(CharacterSheet.types)      # THAC0 and the rest from the new levels


## Pools of Darkness' drain (game.json drain_pools; Combat 246; Talonius' Pools effhndlr.pas DrainLevels, viewchar.pas
## AdjustLevelHitPoints and HitPointCap, classcal.pas XpForLevel, read only). "<NAME> GETS DRAINED", then for each
## level: the class with the highest level (on equal levels the one whose level's experience total is lower; a later
## class only when lower); the record keeps its peak level (peak_at), the old experience (old_exp_at) and the old
## maximum HP (old_hp_max_at), each raised, never lowered; the experience becomes the middle of the totals for the
## level below and the level (level 2: 0 and the level-2 total; level 1: 0); the class loses a level; at or above the
## class change's level (dual_at) the HP come off: for each class held of the drained class's bits (class_bits_at:
## the cleric's take the druid's too) below its fixed-HP level (fixed_level_at) the better of two rolls of its die
## (die_sides_at; first_dice_at dice at level 1) plus its Constitution bonus (temple.repair_con_hp's warrior / other)
## a die, from that level on 3 a level (fighter, paladin), 2 (cleric, ranger, thief), 1 (magic-user); divided by
## the classes held, at least 1 off the rolled and maximum HP, more if the maximum stays above the levels' cap
## (_pools_hp_cap); the damage taken stays. No class left or no maximum HP: "<NAME> DIES FROM DRAINNING" (status 8);
## at 0 HP: "<NAME> COLLAPSES FROM DRAINNING" (unconscious). DOSBox (Combat 246, lab combat246 o_sm, drec.py, the
## library's gaunt shades from main 319's H_an): HALDOR, fighter 27, drained twice to 25: experience 5,052,908 (kept
## as the old) to 4,375,001 = (4,250,001 + 4,500,001) / 2, maximum HP 159 (kept) to 153, rolled 123 to 117, peak 27;
## ALWYN, cleric 29, to 27: 4,387,501 = (4,275,001 + 4,500,001) / 2, maximum HP 104 to 100. After each
## level the stats' recount (_pools_recount) and the memorized spells over the spells per day forgotten (_pools_prune).
static func drain_pools(m: PartyMember, levels: int, roll: Callable) -> PackedStringArray:
	var cfg: Dictionary = GameData.game().get("drain_pools", {})
	var out := PackedStringArray()
	out.append("%s GETS DRAINED" % m.name)
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var img := LevelFlag._img()
	var hx := func(k: String) -> int: return String(cfg.get(k, "0")).hex_to_int()
	var peak_at: int = hx.call("peak_at")
	var oexp_at: int = hx.call("old_exp_at")
	var ohp_at: int = hx.call("old_hp_max_at")
	if g.size() < 0x180 or img.size() < hx.call("die_sides_at") + 7:
		return out
	var dual: int = g[hx.call("dual_at")]
	for n in levels:
		var active := 0
		var top := 0
		var sel := -1
		for i in 7:
			var lv := m.level_in(i)
			if lv > 0 or g[peak_at + i] > 0:
				active += 1
			if lv > top:
				top = lv
				sel = i
			elif lv == top and top != 0 and LevelFlag.pools_xp(sel, lv) > LevelFlag.pools_xp(i, top):
				sel = i
		if sel < 0:
			break
		if g[peak_at + sel] <= m.level_in(sel):
			g[peak_at + sel] = m.level_in(sel)
		if g.decode_s32(oexp_at) <= m.experience:
			g.encode_s32(oexp_at, m.experience)
		if g[ohp_at] <= m.hp_max:
			g[ohp_at] = m.hp_max
		var lo := 0
		var hi := 0
		if top == 2:
			hi = LevelFlag.pools_xp(sel, 2)
		elif top > 2:
			lo = LevelFlag.pools_xp(sel, top - 1)
			hi = LevelFlag.pools_xp(sel, top)
		m.experience = lo + (hi - lo) / 2
		if m.level_in(sel) > 0:
			m.set_level(sel, m.level_in(sel) - 1)
		if m.level_in(sel) >= dual:
			_pools_hp_down(m, g, img, cfg, img[hx.call("class_bits_at") + sel], active, dual, roll)
		g = _pools_recount(m, g, img, cfg)
		_pools_prune(m)
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	var any := false
	for i in 7:
		any = any or m.level_in(i) > 0
	if not any or m.hp_max <= 0:
		m.status = STATUS_GONE
		out.append("%s DIES FROM DRAINNING" % m.name)
	elif m.hp <= 0:
		m.status = PartyMember.STATUS_UNCONSCIOUS
		out.append("%s COLLAPSES FROM DRAINNING" % m.name)
	return out


const _POOLS_FIXED_HP := [2, 0, 3, 3, 2, 1, 2]    # a level from the fixed-HP level on: cleric, druid (none), fighter...
const _POOLS_WARRIORS := [2, 3, 4]                # fighter, paladin, ranger


## The HP a drain takes off (AdjustLevelHitPoints with nothing added): see drain_pools.
static func _pools_hp_down(m: PartyMember, g: PackedByteArray, img: PackedByteArray, cfg: Dictionary, bits: int,
		active: int, dual: int, roll: Callable) -> void:
	var hx := func(k: String) -> int: return String(cfg.get(k, "0")).hex_to_int()
	var rc: Dictionary = GameData.game().get("temple", {}).get("repair_con_hp", {})
	var con: int = m.raw[0x14]
	var slot := 0
	var weighted := 0
	for i in 7:
		var lv := m.level_in(i)
		if lv <= 0 or (img[hx.call("class_bits_at") + i] & bits) == 0:
			continue
		if lv < img[hx.call("fixed_level_at") + i]:
			var dice: int = 1 if lv > 1 else img[hx.call("first_dice_at") + i]
			var sides: int = img[hx.call("die_sides_at") + i]
			var a: int = roll.call(dice, sides)
			var b: int = roll.call(dice, sides)
			slot = (slot + maxi(a, b)) & 0xFF
			var bonus: Array = rc.get("warrior" if i in _POOLS_WARRIORS else "other", [])
			weighted = (weighted + (int(bonus[con]) if con < bonus.size() else 0) * dice) & 0xFF
		elif _POOLS_FIXED_HP[i] > 0:
			slot = _POOLS_FIXED_HP[i]
	if active <= 0:
		m.hp = 0
		m.hp_rolled = 0
		m.hp_max = 0
	else:
		slot = maxi(slot / active, 1)
		weighted = weighted / active
		var spent := m.hp_max - m.hp
		m.hp_rolled = m.hp_rolled - slot if m.hp_rolled > slot else 0
		var cost := slot + weighted
		var cap := _pools_hp_cap(m, g, img, cfg, dual, con)
		if m.hp_max - cost > cap:
			cost = m.hp_max - cap
		m.hp_max = 0 if cost > m.hp_max else m.hp_max - cost
		m.hp = 0 if spent > m.hp_max else m.hp_max - spent
	m.raw[0x32] = m.hp_max
	m.raw[0xB1] = m.hp_rolled


## The most HP the levels allow (HitPointCap): for each class held above the class change's level, or held before it
## (old_levels_at), its die plus its Constitution adjustment a level below the fixed-HP level, then 3 / 2 / 1 a level;
## averaged over the classes held now. The adjustment: Constitution 3 -2, 4-6 -1, 15 +1, 16 +2, 17-19 +2 (fighter,
## paladin and ranger: Constitution - 14); the original sets none above 19 (ours 0).
static func _pools_hp_cap(m: PartyMember, g: PackedByteArray, img: PackedByteArray, cfg: Dictionary, dual: int,
		con: int) -> int:
	var hx := func(k: String) -> int: return String(cfg.get(k, "0")).hex_to_int()
	var old_at: int = hx.call("old_levels_at")
	var total := 0
	var count := 0
	for i in 7:
		var lv := m.level_in(i)
		var old: int = g[old_at + i]
		if not ((lv > 0 and lv > dual) or old > 0):
			continue
		var adj := 0
		if con == 3:
			adj = -2
		elif con >= 4 and con <= 6:
			adj = -1
		elif con == 15:
			adj = 1
		elif con == 16:
			adj = 2
		elif con >= 17 and con <= 19:
			adj = con - 14 if i in _POOLS_WARRIORS else 2
		var at := 0
		var flag := false
		if old > 0:
			at = old
			flag = true
		else:
			count += 1
			at = lv
			flag = dual == 0
		var fixed: int = img[hx.call("fixed_level_at") + i]
		var die: int = img[hx.call("die_sides_at") + i] + adj
		if fixed > at:
			if not flag and at > dual:
				at -= dual
				flag = true
			elif i == 4:
				at += 1
			if flag:
				total += die * at
		else:
			var ta := 0
			var tb := 0
			if not flag and at > dual:
				flag = true
				if dual >= fixed - 1:
					ta = at - dual
				else:
					tb = (fixed - dual - 1) * die
					ta = at - fixed + 1
			else:
				ta = at - fixed + 1
				tb = (fixed - 1) * die
			if i == 4:
				tb += die
			if flag and _POOLS_FIXED_HP[i] > 0:
				total += (tb & 0xFF) + (ta & 0xFF) * _POOLS_FIXED_HP[i]
		total &= 0xFFFF
	if count > 0:
		total /= count
	elif dual == 0:
		total = 0
	return total & 0xFF


## Restoration's id in this game (game.json restoration_id): Pool's and Curse's 56; Silver Blades has none (its 56 is
## Harm: -1), Pools 102 (Talonius' Silver Blades and Pools magic.pas spell tables, read only; Combat 246).
static func restoration_id() -> int:
	return int(GameData.game().get("restoration_id", 56))


## Restoration as the game does it: Pools' own (drain_pools) or Pool's (restore).
static func restore_any(m: PartyMember, t: ClassTables, spells: SpellTable) -> String:
	if not (GameData.game().get("drain_pools", {}) as Dictionary).is_empty():
		return restore_pools(m)
	return restore(m, t, spells)


## Pools' Restoration (spell 102; Talonius' Pools magic.pas SpellRestoration, read only; code only, Combat 246): with
## any class under its peak level (drain_pools peak_at), the one whose next level's experience total is least (a later
## class on equal totals) gains a level; if the maximum HP is under the old maximum (old_hp_max_at), the difference over
## the levels still drained comes back to the current and maximum HP, and to the rolled HP less, below the class's
## fixed-HP level, its Constitution adjustment over the classes ever held; the experience becomes the old (one level
## drained and the old above it) or that total. No words of its own; the stats' recount after (_pools_recount).
static func restore_pools(m: PartyMember) -> String:
	var cfg: Dictionary = GameData.game().get("drain_pools", {})
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var img := LevelFlag._img()
	var hx := func(k: String) -> int: return String(cfg.get(k, "0")).hex_to_int()
	var peak_at: int = hx.call("peak_at")
	if g.size() < 0x180 or img.size() < hx.call("die_sides_at") + 7:
		return ""
	var count := 0
	var lost := 0
	var cls := -1
	var least := 0x7FFFFFFF
	for i in 7:
		if g[peak_at + i] > 0:
			count += 1
	for i in 7:
		var lv := m.level_in(i)
		if lv < g[peak_at + i]:
			lost += g[peak_at + i] - lv
			var need := LevelFlag.pools_xp(i, lv + 1)
			if need <= least:
				least = need
				cls = i
	if cls < 0:
		return ""
	var old_hp: int = g[hx.call("old_hp_max_at")]
	if m.hp_max < old_hp:
		var gain := (old_hp - m.hp_max) / lost
		var bonus := 0
		if m.level_in(cls) + 1 < img[hx.call("fixed_level_at") + cls] and count > 0:
			var con: int = m.raw[0x14]
			var adj := 0
			if con == 3:
				adj = -2
			elif con >= 4 and con <= 6:
				adj = -1
			elif con == 15:
				adj = 1
			elif con == 16:
				adj = 2
			elif con >= 17 and con <= 19:
				adj = con - 14 if cls in _POOLS_WARRIORS else 2
			bonus = (adj / count) & 0xFF
		m.hp = (m.hp + gain) & 0xFF
		m.hp_rolled = (m.hp_rolled + gain - bonus) & 0xFF
		m.hp_max = (m.hp_max + gain) & 0xFF
		m.raw[0x32] = m.hp_max
		m.raw[0xB1] = m.hp_rolled
	m.set_level(cls, m.level_in(cls) + 1)
	g = _pools_recount(m, g, img, cfg)
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	var old_exp := g.decode_s32(hx.call("old_exp_at"))
	m.experience = old_exp if lost == 1 and m.experience < old_exp else least
	LevelFlag.refresh(m)
	return ""


## Pools' recount after a drain or Restoration (RecalcClassStats; Talonius' Pools classcal.pas RecalcClassStats,
## RecalcSpellSlots, RecalcClericSlots, TrimHighSpellSlots, RecalcSaves, read only; Combat 246): the class levels
## (a human's earlier class's when its current class has passed the change's level, dual_at / old_levels_at) give:
## THAC0 base, the best of every class's row at the level, at most 21 (thac0_at: 7 rows of 22 from level 0; a class
## not held reads its level-0 entry too); attacks (fighter, paladin 3 above 6, 4 above 12; ranger 3 above 7, 4 above
## 14; otherwise kept); spells per day from the class rows (level_up_table class_xp_at, after the 40 bytes of
## experience: 29 levels of 9; at most level 29): the cleric's levels 1-7 with Wisdom's extras (13, 14 a 1st; 15,
## 16 a 2nd; 17 a 3rd; 18 a 4th, where the class has one) and none at 6 under 17 or 7 under 18; the paladin's 1-4
## above 8 and the ranger's 1-3 (druid) and 5-6 (as magic-user 1-2) above 7 added; the magic-user's 1-9 with none
## at 6-9 under Intelligence 12, 14, 16, 18; the saves, 20 or the best of the classes held at the level (saves_at:
## 7 classes of 21 levels of 5, at most 21), save 0 worse by 1-4 for Constitution 19 and over, once per class held.
## Seen: ALWYN, cleric 29 drained to 27 (Wisdom 18): 11 11 10 10 9 9 5, his THAC0 and saves as before (lab combat246
## o_sm). Combat 250 (code; the same routines, read only): a readied item of special 0x81 doubles the magic-user's 5th
## level; any readied item of special 0x86 adds the Constitution's item bonus to save 0 (4-6 1, 7-10 2, 11-13 3, 14-17 4,
## 18 5) once per class held; the earlier class, once active, sets the attacks again by its own level; the hit dice rise
## to the highest effective level; the thief's skills (_pools_thief), the class mask and its unreadied items
## (_pools_class_mask), the known spells a cleric's, paladin's or ranger's slots open (_pools_learn).
static func _pools_recount(m: PartyMember, g: PackedByteArray, img: PackedByteArray, cfg: Dictionary) -> PackedByteArray:
	var hx := func(k: String) -> int: return String(cfg.get(k, "0")).hex_to_int()
	var lt: Dictionary = LevelFlag.cfg()
	var rows := String(lt.get("class_xp_at", "0")).hex_to_int()
	var stride := int(lt.get("class_xp_stride", 301))
	var th: int = hx.call("thac0_at")
	var sv: int = hx.call("saves_at")
	if rows <= 0 or th <= 0 or sv <= 0 or sv + 735 > img.size():
		return g
	var old_at: int = hx.call("old_levels_at")
	var dual: int = g[hx.call("dual_at")]
	var human: bool = g[0xAD] == int(GameData.game().get("temple", {}).get("repair_con_hp", {}).get("human", 5))
	var current := 0
	if human:
		for i in 7:
			current = m.level_in(i)
			if current > 0 or i == 6:
				break
	var eff := func(i: int) -> int:
		var prev: int = g[old_at + i] if human and current > dual else 0
		return maxi(m.level_in(i), prev)
	var best := 0
	for i in 7:
		var lv: int = eff.call(i)
		best = maxi(best, img[th + i * 22 + mini(lv, 21)])
		if i in [2, 3]:
			if lv > 12:
				m.half_attacks = 4
			elif lv > 6:
				m.half_attacks = 3
		elif i == 4:
			if lv > 14:
				m.half_attacks = 4
			elif lv > 7:
				m.half_attacks = 3
	# The earlier class, once active, sets the attacks again by its own level alone (fighter, paladin 3 from 7, 4
	# from 13; ranger 3 from 8, 4 from 15): a later class's 4 can drop to the earlier class's 3.
	var earlier: bool = human and current > dual
	if earlier:
		for i in [2, 3, 4]:
			var ol: int = g[old_at + i]
			var at3 := 8 if i == 4 else 7
			var at4 := 15 if i == 4 else 13
			if ol >= at4:
				m.half_attacks = 4
			elif ol >= at3:
				m.half_attacks = 3
	# The hit dice (the record's highest level): raised to the highest effective level, never lowered.
	var hd := 0
	for i in 7:
		hd = maxi(hd, eff.call(i))
	if m.raw[0x73] < hd:
		m.raw[0x73] = hd
	m.base_thac0_60 = best
	m.raw[0x2D] = best
	m.raw[0xA1] = m.half_attacks
	# Spells per day: three lists of nine (cleric, druid, magic-user).
	var s := []
	for k in 27:
		s.append(0)
	var row := func(c: int, lv: int, j: int) -> int: return img[rows + c * stride + 40 + (mini(lv, 29) - 1) * 9 + j - 1]
	var wis: int = m.raw[0x12]
	var intl: int = m.raw[0x11]
	for i in 7:
		var lv: int = eff.call(i)
		if lv <= 0:
			continue
		match i:
			0:
				for j in range(1, 8):
					s[j - 1] = row.call(0, lv, j)
				for e in [[13, 1], [14, 1], [15, 2], [16, 2], [17, 3], [18, 4]]:
					if wis >= int(e[0]) and s[int(e[1]) - 1] > 0:
						s[int(e[1]) - 1] += 1
				if wis < 17:
					s[5] = 0
				if wis < 18:
					s[6] = 0
				_pools_learn(m, g, s, [0], cfg)
			3:
				if lv > 8:
					for j in range(1, 5):
						s[j - 1] += row.call(3, lv, j)
					_pools_learn(m, g, s, [0], cfg)
			4:
				if lv > 7:
					for j in range(1, 4):
						s[9 + j - 1] += row.call(4, lv, j)
					for j in range(5, 7):
						s[18 + j - 5] += row.call(4, lv, j)
					_pools_learn(m, g, s, [1, 2], cfg)
			5:
				for j in range(1, 10):
					s[18 + j - 1] += row.call(5, lv, j)
				for e in [[12, 6], [14, 7], [16, 8], [18, 9]]:
					if intl < int(e[0]):
						s[18 + int(e[1]) - 1] = 0
	# A readied item of special 0x81 doubles the magic-user's 5th-level spells (a byte).
	for it in m.items:
		if it.readied and it.raw.size() > 62 and it.raw[62] == 0x81:
			s[22] = (s[22] * 2) & 0xFF
	var ss: Dictionary = GameData.game().get("spell_slots", {})
	var slots_at := String(ss.get("at", "0x17D")).hex_to_int()
	for k in 27:
		g[slots_at + k] = s[k] & 0xFF
	for l in 3:
		m.spell_slots[0][l] = s[l]
		m.spell_slots[1][l] = s[18 + l]
		m.raw[0xB2 + l] = s[l]
		m.raw[0xB5 + l] = s[18 + l]
	# Saves.
	var con: int = m.raw[0x14]
	var item6 := false
	for it in m.items:
		if it.readied and it.raw.size() > 62 and it.raw[62] > 0x80 and (it.raw[62] & 0x7F) == 6:
			item6 = true
	var item_bonus := 0
	for e in [[4, 6, 1], [7, 10, 2], [11, 13, 3], [14, 17, 4], [18, 18, 5]]:
		if item6 and con >= int(e[0]) and con <= int(e[1]):
			item_bonus = int(e[2])
	var saves := PackedInt32Array([20, 20, 20, 20, 20])
	for k in 5:
		for i in 7:
			var lv: int = eff.call(i)
			if lv <= 0:
				continue
			saves[k] = mini(saves[k], img[sv + (i * 21 + mini(lv, 21) - 1) * 5 + k])
			if k == 0:
				saves[k] += item_bonus
				if con == 19 or con == 20:
					saves[k] += 1
				elif con == 21 or con == 22:
					saves[k] += 2
				elif con == 23 or con == 24:
					saves[k] += 3
				elif con == 25:
					saves[k] += 4
	m.saves = saves
	for k in 5:
		m.raw[0x6D + k] = saves[k]
	if m.level_in(6) > 0 or (earlier and g[old_at + 6] > 0):
		_pools_thief(m, g, img, cfg, mini(eff.call(6), 18))
	_pools_class_mask(m, g, img, cfg, old_at)
	m.raise_highest()
	return g


## Pools' thief skills (RecalcThiefSkills; Talonius' Pools classcal.pas, read only; Combat 250): GAME.EXE's tables from
## thief_at: 18 levels of 8, then 6 races of 8 (Pools' race byte, elf 0 to human 5; the human row holds the half-orc's
## figures, as the original's), then Dexterity 9-19 of 5 (read where the score falls, as the original's array is): the
## level's figure plus the race's, 0 where a negative race figure is above the level's, the first five plus Dexterity's.
static func _pools_thief(m: PartyMember, g: PackedByteArray, img: PackedByteArray, cfg: Dictionary, lv: int) -> void:
	var ts := String(cfg.get("thief_at", "0")).hex_to_int()
	if ts <= 0 or lv < 1 or ts + 18 * 8 + 6 * 8 + 11 * 5 > img.size():
		return
	var race: int = g[0xAD]
	var dex: int = m.raw[0x13]
	for k in 8:
		var b: int = img[ts + (lv - 1) * 8 + k]
		var ra: int = img[ts + 18 * 8 + race * 8 + k]
		ra = ra - 256 if ra > 127 else ra
		var v := 0
		if not (ra < 0 and b < absi(ra)):
			v = b + ra
			if k < 5:
				var p := ts + 18 * 8 + 6 * 8 + (dex - 9) * 5 + k
				var d: int = img[p] if p >= 0 and p < img.size() else 0
				v += d - 256 if d > 127 else d
		m.raw[0x77 + k] = v & 0xFF
		g[0x13B + k] = v & 0xFF


## Pools' class mask after the recount (Talonius' Pools classcal.pas RecalcClassStats, read only; Combat 250): the bits
## (class_mask_bits_at) of every class held, and of an earlier class whose level is under the hit dice; then a readied,
## uncursed item no class of the mask may use (ITEMS' class flags) is unreadied.
static func _pools_class_mask(m: PartyMember, g: PackedByteArray, img: PackedByteArray, cfg: Dictionary,
		old_at: int) -> void:
	var at := String(cfg.get("class_mask_bits_at", "0")).hex_to_int()
	if at <= 0 or at + 7 > img.size():
		return
	var hd: int = m.raw[0x73]
	var mask := 0
	for i in 7:
		var ol: int = g[old_at + i]
		if m.level_in(i) > 0 or (ol > 0 and ol < hd):
			mask += img[at + i]
	mask &= 0xFF
	m.class_flags = mask
	m.raw[0xB0] = mask
	g[0x17B] = mask
	var types := ItemTypes.load_file(CharacterSheet.game_path) if CharacterSheet.game_path != "" else null
	if types == null:
		return
	for it in m.items:
		if it.readied and not it.cursed and (types.class_flags(it.type) & mask) == 0:
			it.readied = false


## Pools' known spells after a recount (RecalcSpellSlots; Combat 250): a cleric, a paladin above 8 and a ranger above 7
## know every spell of their lists (`lists`: the original's 0 cleric, 1 druid, 2 magic-user) at a level the slots
## counted so far hold (the ranger's magic-user ones before the magic-user class adds its own), as known bytes from
## spells_known at (126 of them, the 126th on the byte after the list, as the original's) and the engine's book for 1-56.
static func _pools_learn(m: PartyMember, g: PackedByteArray, s: Array, lists: Array, _cfg: Dictionary) -> void:
	var table := SpellTable.shared(CharacterSheet.game_path) if CharacterSheet.game_path != "" else null
	if table == null:
		return
	var sk: Dictionary = GameData.game().get("spells_known", {})
	var at := String(sk.get("at", "0xB3")).hex_to_int()
	for id in range(1, int(sk.get("count", 126)) + 1):
		var c := table.field(id, 0)
		var l := table.level(id)
		if not c in lists or l < 1 or l > 9 or s[c * 9 + l - 1] <= 0:
			continue
		if at + id - 1 < g.size():
			g[at + id - 1] = 1
		if id <= m.spell_book.size():
			m.spell_book[id - 1] = 1


## Pools' drain forgets what no longer fits (PruneSpells): in the record's order the ready spells take their class's
## spells per day at their level first, then those still being memorized; the rest go.
static func _pools_prune(m: PartyMember) -> void:
	var table := SpellTable.shared(CharacterSheet.game_path) if CharacterSheet.game_path != "" else null
	if table == null:
		return
	var counts := {}
	var drop := {}
	for learning in [false, true]:
		for k in range(m.memorized.size() - 1, -1, -1):
			var v: int = m.memorized[k]
			if (v >= PartyMember.LEARNING) != learning:
				continue
			var id := v - PartyMember.LEARNING if learning else v
			var key := Vector2i(table.spell_class(id), table.level(id))
			var have: int = counts.get(key, 0)
			if have >= m.slots(key.x, key.y):
				drop[k] = true
			else:
				counts[key] = have + 1
	var keep: Array[int] = []
	for k in m.memorized.size():
		if not drop.has(k):
			keep.append(m.memorized[k])
	m.memorized = keep
