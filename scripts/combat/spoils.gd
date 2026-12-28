class_name Spoils
extends RefCounted
## What a won fight (or a treasure find) leaves: experience for the party and the treasure
## on the ground: coins, gems and jewellery (7 counts, as a character's money) and items.
##
## As the original does it (rules as documented by Pilgrim's reconstruction; checked in
## the lab on the Slums orcs, 3 orcs and their leader with 24 silver each and a +1 scroll):
## - The pile is the event's TREASURE (coins, gems, jewellery, an item list) plus every
##   defeated monster's money and items (unreadied). A monster's item worth nothing (price
##   0) makes the pile only on a d10 of 1-3, and only while fewer than 8 of the monsters'
##   items have made it; priced items always do; with ECL 0x6DE3 = 1 no monster's item does
##   (GAME.OVR 0x5600-0x579B; found roll for roll in the lab, the Slums goblin patrol).
## - Experience: each defeated monster's worth (per hit point x hit points rolled + value),
##   plus the pile's money in gold (coins at their copper value / 200, a gem 250, a piece of
##   jewellery 2200), plus 400 for each plus of the pile's magic items ahead of the last thrown weapon
##   that landed (below). The total is split evenly
##   among the party members still standing (rounded down): 60 + 4 + 400 = 464, so 77 each
##   with six standing and 116 each with four, as the original showed.
## - Each standing member adds the share with their class's bonus or split
##   (PartyMember.gain_experience); a fighter with STR 17 got 84 of the 77.

const GEM_GOLD := 250
const JEWELRY_GOLD := 2200
const ITEM_PLUS_XP := 400

var money := PackedInt32Array([0, 0, 0, 0, 0, 0, 0])
var items: Array[GameItem] = []
var experience := 0          # the whole fight's experience
var share := 0               # each standing member's share, before class adjustments
var fought := false          # monsters were defeated (otherwise a treasure find)


## `script_money`: the event's TREASURE coins (copper..platinum, gems, jewellery).
## `missiles`: how many of `script_items`' first items are thrown weapons that landed in the fight (main.gd puts
## them at the pile's head, the last thrown first).
static func gather(defeated: Array, script_money: Array, script_items: Array[GameItem],
		monster_items := true, missiles := 0) -> Spoils:
	var s := Spoils.new()
	for i in mini(script_money.size(), 7):
		s.money[i] += int(script_money[i])
	for it in script_items:
		var c := it.copy()
		c.name = it.name
		s.items.append(c)
	var worth := 0
	var kept := 0
	# GAME.OVR 0x571E: the fight's end puts each defeated figure's items on the pile (DS:0x6810) at its
	# head, one by one, so they come first and in reverse order, the last figure's last item at the top
	# (Combat Chat 16; DOSBox, the Player's p11t1: DIRTEN's items listed last to first after the fight).
	var theirs: Array[GameItem] = []
	var all_items: bool = GameData.game().get("monster_items_all", false)
	var join: bool = GameData.game().get("loot_join", false)
	# Pools leaves a defeated figure's items of some kinds off the pile, so their pluses don't count either (game.json
	# pile_skips_types; Talonius' Pools postcbt.pas DetermineLootExp, read only: kind 73). DOSBox, main 336's finale
	# (g336 fz3 k101): the balor's fight won with GOTHMENES dead, 18778 each and NO TREASURE; ours put his vorpal Long
	# Sword (kind 73, +3) on the pile, 18978 (Combat 263).
	var skips: Array[int] = []
	for k in GameData.game().get("pile_skips_types", []):
		skips.append(int(k))
	for m in defeated:
		var pm: PartyMember = m
		s.fought = true
		worth += pm.experience_worth()
		for i in 7:
			s.money[i] += pm.money[i]
		if not monster_items:
			continue
		if OS.has_environment("APDBG"):
			print("   spoils: %s status %d hp %d items %s" % [pm.name, pm.status, pm.hp, ", ".join(pm.items.map(func(x): return "%s/%d/n%d/r%d" % [x.name, x.price, x.count, 1 if x.readied else 0]))])
		for it in pm.items:
			if not skips.is_empty() and it.raw.size() > 46 and skips.has(int(it.raw[46])):
				continue
			# Curse puts every one on the pile, no d10 and no cap (game.json monster_items_all; Talonius' Curse postcbt.pas
			# DetermineLootExp, read only; Combat Chat 93, h5: the original drew nothing after the win, ours two d10s).
			if it.price == 0 and not all_items and (kept >= 8 or _d10() > 3):
				continue
			kept += 1
			var c := it.copy()
			c.name = it.name
			if c.count != it.count:
				# A stack spent in the fight goes on the pile with what is left (the record's byte 57 is stale: copy() reads
				# raw), its cached name's number with it. DOSBox, 6.64's grave (gs138d): the rakshasa's 20 Arrows +3, four
				# shot, lay as "16 Arrows (+3)"; ours put 20 on the pile.
				c.count = it.count
				var words := c.name.split(" ", false, 1)
				if c.count > 1 and words.size() == 2 and words[0].is_valid_int():
					c.name = "%d %s" % [c.count, words[1]]
			theirs.push_front(c)
			if join and c.count > 0:
				# The event's TREASURE items are on the same list, older (main 335; DOSBox, Dark Phlan's gown, ECL1.64
				# 0x8F05, gw1 and gw2 k13: the wizard's 8 ARROWS took the treasure's three stacks of 10 as 38 ARROWS).
				_join(theirs, c, s.items)
	# Only the items ahead of the last thrown weapon that landed count (both games keep it as they throw, and the
	# count stops there): with one thrown, just the defeated figures' items; the thrown ones and the event's TREASURE
	# don't (Talonius' Pool v1.3 and Curse postcbt.pas DetermineLootExp, cbtacts.pas, read only; DOSBox, check 920:
	# the Pit's slug door, 9218 not ours' 9618 with a thrown +1 weapon on the pile).
	var counted := theirs.size() if missiles > 0 else theirs.size() + s.items.size()
	theirs.append_array(s.items)
	s.items = theirs
	# Death Knights counts the pile's money too (Combat 234, DOSBox Cerberus' armory: 1000 steel are 2000, as Champions'
	# steel; Pools postcbt.pas DetermineLootExp, read only). The rug's sale gave none because its script sets the no-XP
	# cell first (game.json no_xp_cell; main.gd).
	worth += s.money_worth()
	for k in counted:
		if s.items[k].plus > 0:
			worth += s.items[k].plus * ITEM_PLUS_XP
	s.experience = worth
	# Silver Blades takes the items of some kinds off the pile once the experience is counted, before the summary and
	# the loot menu (game.json pile_drops_types; Talonius' Silver Blades postcbt.pas PurgeTreasureItems, read only: kinds
	# 55, 56, 57). DOSBox, Combat 259 (the Dungeon's fire giants, ECL2.65 0x90B3): their 6 BOULDERS (kind 57, +1) never
	# reach TAKE, while their +1 still counts in the 4351 each.
	var drops: Array[int] = []
	for k in GameData.game().get("pile_drops_types", []):
		drops.append(int(k))
	if not drops.is_empty():
		var kept_items: Array[GameItem] = []
		for it in s.items:
			if it.raw.size() <= 46 or not drops.has(int(it.raw[46])):
				kept_items.append(it)
		s.items = kept_items
	return s


## Pools joins a stack put on the pile with every older one of its kind (game.json loot_join; Talonius' Pools postcbt.pas
## CoalesceItem, read only): same name ids, kind, plus, save bonus, curse and weight, the older one with a count and
## fewer than 2 charges (its charges, effect and special are tested against themselves, so nothing else counts); the
## older one goes and its count joins the new one's, up to 255 (past it the new one keeps 255 and the older one the rest,
## and takes the join on). DOSBox, Combat 251 (H_p171c_tower_court's gate, every foe down): 6 DARTS where ours piled the
## two red mages' 3 DARTS apart, 16 ARROWS (o_tr3 k01); the plus experience counts each joined stack once (11560 each).
## `older`: the event's TREASURE items, after the pile in the original's list (main 335, DOSBox: Dark Phlan's gown, 10066
## each where ours counted the plus of the treasure's three ARROWS stacks apart, 10466).
static func _join(pile: Array[GameItem], it: GameItem, older: Array[GameItem] = []) -> void:
	var target := it
	var qty := it.count
	for p in pile.duplicate() + older.duplicate():
		if p == target or p.count <= 0 or p.raw.size() < GameItem.SIZE or p.raw[60] >= 2:
			continue
		var same: bool = p.raw[46] == target.raw[46] and p.raw[50] == target.raw[50] and p.raw[51] == target.raw[51] \
				and p.raw[54] == target.raw[54] and p.raw.decode_u16(55) == target.raw.decode_u16(55)
		for k in [47, 48, 49]:
			same = same and p.raw[k] == target.raw[k]
		if not same:
			continue
		if qty + p.count <= 255:
			qty += p.count
			pile.erase(p)
			older.erase(p)
		else:
			_set_count(target, 255)
			qty = p.count - (255 - qty)
			target = p
	_set_count(target, qty)


static func _set_count(it: GameItem, n: int) -> void:
	it.count = n
	it.raw[57] = n
	var words := it.name.split(" ", false, 1)
	if words.size() == 2 and words[0].is_valid_int():
		it.name = ("%d %s" % [n, words[1]]) if n > 1 else words[1]


static func _d10() -> int:
	return TpDice.random(10, "a monster's item in the pile?") + 1 if TpDice.on else randi_range(1, 10)


## The pile's money in gold, as the original counts it for experience: GAME.OVR 0x57B1-0x584B turns each coin
## kind into gold on its own, each rounded down (copper / 200, silver / 20, electrum / 2, gold, platinum x 5), so
## 288 copper and 18 silver are 1 gold, not 2 (main chat 96, DOSBox after Norris, check 327: 1250 each, not 1251).
## A game's own coins (game.json money) count against its fourth coin the same way: Champions' steel (50 silver) is 2
## platinum (25), so 8,000 steel are 16,000 (main chat 274, DOSBox at the Ogre Base's bedroom, 11,12: 2666 each of
## six, 3200 each of five; ours had counted steel as Pool's platinum, 6666 each).
## Pools (game.json loot_exp coins: the experience per coin of each kind; main 317's request, *seen* by main in pdlab at the
## Descent's coach ransom, 583 each against ours' 633; Talonius' Pools postcbt.pas DetermineLootExp, read only: a
## platinum counts 2, not its 5 gold).
func money_worth() -> int:
	var gold := 0
	var v := PartyMember.coin_values()
	var per: Array = GameData.game().get("loot_exp", {}).get("coins", [])
	for i in 5:
		gold += money[i] * int(per[i]) if per.size() == 5 else money[i] * int(v[i]) / int(v[3])
	return gold + money[5] * GEM_GOLD + money[6] * JEWELRY_GOLD


func has_treasure() -> bool:
	return has_money() or not items.is_empty()


func has_money() -> bool:
	for c in money:
		if c > 0:
			return true
	return false


## Gives each standing member their share. Returns the share (before class adjustments).
## `only`: a duel's fighter (CALL 0x8000 / 0x8001): the share is still the whole party's (the experience
## over every standing member), but only he gets it. GAME.OVR 0x58A0 divides by the party's count less
## the downed, 0x58D3 adds the share to each record that was in the fight (+0x10D); a duel's onlookers
## weren't (Player 18, p18a3, Podol's buccaneer: 981 over six, ARN +179 with his bonus, ours gave him 1079).
func award(standing: Array, only: PartyMember = null) -> int:
	if standing.is_empty():
		share = 0
		return 0
	share = experience / standing.size()
	for m in standing:
		if only == null or m == only:
			(m as PartyMember).gain_experience(share)
			LevelFlag.refresh(m)     # Death Knights: the can-level-up byte set again (Pools postcbt.pas)
	return share
