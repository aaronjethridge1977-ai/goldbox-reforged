class_name KnightOrder
extends RefCounted
## KNIGHT CHANGE ORDER (Death Knights; game.json party_menu "knight_order"; Combat 225). Read in GAME.OVR 0x19EA8 (the
## petition) and 0x19DA5 (the change), and seen in DOSBox (lab combat225 f/b05-k20, Vingaard's hall from slot E with SIR
## LOIN's record poked in memory):
## - A member with no knight level, or a Knight of the Rose (order 3), gets nothing: straight back to the menu (combat224
##   f/k3: SIR LOIN, Rose 7).
## - Else a page: the name (column 19 - length / 2, row 3), IS PETITIONING TO BECOME A (7, 5), KNIGHT OF THE SWORD or
##   ROSE (10, 7), then on row 9 one of: <NAME> IS TOO INEXPERIENCE (the data's 20-character string, centred on 19 for a
##   Crown, 20 for a Sword, as if 21 long) while the knight level is under the step's or the experience under the next
##   order's total at that level (Sword: 3 and 12,000; Rose: 4 and 27,000); <NAME> DOES NOT QUALIFY. while an ability is
##   under the step's minimum (the first byte of each pair from 0x10; START.EXE's image: Sword 12 9 13 9 10 3, Rose 15 10 13 12 15 3, STR INT WIS DEX CON CHA);
##   else <NAME> MAY BECOME A and KNIGHT OF THE <ORDER> on row 11. All light green. Row 24 CHANGE EXIT, CHANGE lit.
## - CHANGE (the original checks nothing again: a member who doesn't qualify changes too, docs/original-bugs.md D1;
##   with ORIGINAL'S BUGS off he is offered EXIT alone): the order one up; when the experience is under the new order's
##   total for the knight's level, the level goes down one, the rolled hit points lose rolled / (old level + 1) (2 past
##   level 9) and the maximum that and the Constitution's bonus (none past 9), the hit points no more than the maximum,
##   THAC0, the saves and the highest level worked out for the new level (f/h02: SIR LOIN 7 at 150,000 XP to Sword 6,
##   rolled 66 to 58, maximum 94 to 82, THAC0 46 to 45, saves 10 11 12 12 13 to 11 12 13 13 14); the can-level-up byte
##   again. EXIT or Esc: nothing.
## Champions' KNIGHT CHANGE CLASSES (main chat 319; game.json knight_order with START.EXE's minimums at 0xC7DE / 0xC7E4)
## as this page but "IS TOO INEXPERIENCED." clipped at column 34 (clip_col) and, while the member doesn't qualify, EXIT
## alone (unqualified_exit_only); DOSBox, lab data/c269/krynn/eng/pet and data/c319/krynn/eng/pet/pet319 (both steps,
## DOES NOT QUALIFY, CHANGE's level lost and hit points, the Rose's nothing).

static func cfg() -> Dictionary:
	return GameData.game().get("party_menu", {}).get("knight_order", {})


static func active() -> bool:
	return not cfg().is_empty()


static func _order(m: PartyMember) -> int:
	var g := KrynnTraining._g(m)
	var at := String(cfg().get("order_byte", "0x22")).hex_to_int()
	return g[at] if at < g.size() else 0


## The step from the member's order: {} for none (no knight level, the Rose or no step).
static func _step(m: PartyMember) -> Dictionary:
	if m.level_in(int(cfg().get("class", 7))) <= 0:
		return {}
	return cfg().get("steps", {}).get(str(_order(m)), {})


## The petition page: {} for nothing, else {"lines": [[column, row, text], ...], "qualified": bool}.
static func page(m: PartyMember, game_path: String) -> Dictionary:
	var st := _step(m)
	if st.is_empty():
		return {}
	var name := m.name
	var word := "KNIGHT OF THE " + String(st.get("word", ""))
	var lines := [[19 - name.length() / 2, 3, name], [7, 5, "IS PETITIONING TO BECOME A"], [10, 7, word]]
	var level := m.level_in(int(cfg().get("class", 7)))
	var need := KrynnTraining.needed(int(st.get("row", 4)), int(st.get("level", 3)), game_path)
	var qualified := false
	if level < int(st.get("level", 3)) or m.experience < need:
		# Champions' line is the whole word and a full stop (game.json knight_order "inexperienced"), placed the same.
		lines.append([int(st.get("inexperienced_centre", 19)) - (name.length() + 21) / 2, 9,
				name + " " + String(cfg().get("inexperienced", "IS TOO INEXPERIENCE"))])
	else:
		var img := KrynnTraining._img(game_path)
		var at := String(st.get("minimums_at", "")).hex_to_int()
		# The first byte of each ability's pair in the record (GAME.OVR 0x1A051: 0x10 + 2k; ours' stats are the second).
		var g := KrynnTraining._g(m)
		var ab := String(cfg().get("abilities_at", "0x10")).hex_to_int()
		var ok := true
		for k in 6:
			var v: int = g[ab + 2 * k] if ab + 2 * k < g.size() else m.stats[k]
			if at >= 0 and at + k < img.size() and v < img[at + k]:
				ok = false
		if not ok:
			lines.append([19 - (name.length() + 18) / 2, 9, name + " DOES NOT QUALIFY."])
		else:
			qualified = true
			lines.append([19 - (name.length() + 13) / 2, 9, name + " MAY BECOME A"])
			lines.append([10, 11, word])
	# Champions clips the line at its window's last column (game.json knight_order "clip_col"; DOSBox, main chat 319:
	# the Rose's "SIR LOIN IS TOO INEXPERIENCED" from column 6 ends at 34 without its full stop, the Sword's from 5 with it).
	var clip := int(cfg().get("clip_col", -1))
	if clip >= 0:
		for ln in lines:
			ln[2] = String(ln[2]).left(maxi(clip - int(ln[0]) + 1, 0))
	return {"lines": lines, "qualified": qualified}


## CHANGE: the order one up, a level down when the experience is short of the new order's total for it.
static func apply(m: PartyMember, game_path: String) -> void:
	var st := _step(m)
	if st.is_empty():
		return
	var kc := int(cfg().get("class", 7))
	var level := m.level_in(kc)
	if KrynnTraining.needed(int(st.get("row", 4)), level, game_path) > m.experience:
		m.freeze_cache()
		var old_levels := []
		for c in ClassTables.CLASS_COUNT:
			old_levels.append(m.level_in(c))
		m.set_level(kc, level - 1)
		var lose := 2
		var con := 0
		if level <= 9:
			lose = m.hp_rolled / (level + 1)
			con = KrynnTraining.con_bonus(m, kc)
		m.hp_rolled = maxi(m.hp_rolled - lose, 0)
		m.hp_max = maxi(m.hp_max - lose - con, 0)
		m.hp = mini(m.hp, m.hp_max)
		m.raw[0x32] = m.hp_max & 0xFF
		m.raw[0xB1] = m.hp_rolled & 0xFF
		var top := 0
		for c in ClassTables.CLASS_COUNT:
			top = maxi(top, m.level_in(c))
		m.raw[0x73] = top
		KrynnTraining._thac0_saves(m, old_levels, game_path, false)
	var g := KrynnTraining._g(m).duplicate()
	var at := String(cfg().get("order_byte", "0x22")).hex_to_int()
	if at < g.size():
		g[at] = g[at] + 1
		m.set_meta(PartyMember.GAME_RECORD_META, g)
	LevelFlag.refresh(m)
