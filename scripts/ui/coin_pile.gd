class_name CoinPile
## The money pile the treasure screen and the shops share with the party, as the original keeps it
## (Combat Chat 13, from GAME.OVR; Player 12's shop POOL request). One pile, seven counts (copper,
## silver, electrum, gold, platinum, gems, jewellery: DS:0x67F4, 7 dwords), emptied as a shop opens
## (0x7230).
##   POOL (0x25191): every player character's coins, all seven kinds, go on the pile; an NPC
##     (control byte 128 and over) keeps his, unless his control is 0xB3.
##   SHARE (0x252C3): each kind is split by the number of player characters (control 0 or 0xB3);
##     each player character in party order (an NPC, 0x80 and over, gets nothing) takes his part
##     from jewellery down to copper, then the remainder as share() says (Combat Chat 16: the
##     overloaded member's word arithmetic and the second pass over the remainder).
##   A pile's or a purse's worth in gold (0x24D31, 0x238F8): its five coin kinds in copper, + 100,
##     / 200 (rounded, a word); setting a worth (0x24E0E, 0x24DB9) empties the five coin kinds and
##     leaves worth / 5 platinum and worth % 5 gold (gems and jewellery untouched).

const COIN_VALUE := [1, 10, 100, 200, 1000]


## Whether `m`'s coins go on the pile at POOL and he counts at SHARE.
static func pools(m: PartyMember) -> bool:
	return m.npc == 0 or m.npc == 0xB3


static func has_money(pile: PackedInt32Array) -> bool:
	# Not zero: the original's pile counts are double words, so APPRAISE's SELL with a wrapped room (the
	# original's bug #10 family, ShopScreen.appraisal_pay) leaves a huge count, here negative (main chat 74's tapp).
	for c in pile:
		if c != 0:
			return true
	return false


## POOL: returns the new pile.
static func pool(party: Array[PartyMember], pile: PackedInt32Array) -> PackedInt32Array:
	var out := pile.duplicate()
	for m in party:
		if not pools(m):
			continue
		for c in 7:
			out[c] += m.money[c]
			m.lower_load(m.money[c])     # 0x25231: the cached load lowered kind by kind
			m.money[c] = 0
		# Bug #10's fix (ORIGINAL'S BUGS off): _share_fixed works each member out again, so POOL does too, or the
		# movement cached at SHARE's load stays after POOL lowers it (P251, Jeremy's save B: MISS BLESS's 6 at
		# load 665 after a shop's SHARE at 1626 and POOL; lab data/c300/p251, his session replayed to the byte).
		if not OriginalBugs.on():
			m.refresh_load_word()
	return out


## SHARE: returns what stays on the pile. As GAME.OVR 0x252C3 does it, word for word (Combat Chat 16,
## Player 11's p11t1: the original's save after the fight has LIRA's jewellery at 63644, ARN's at 1290,
## BRAM's at 602, and ARN's load at its ceiling, 4500):
##   each player character in party order (an NPC, control 0x80 and over, skipped) takes his part of each
##   kind, jewellery down to copper. One whose cached load (record +0x102, load_word: Combat Chat 29; it
##   goes stale after payments, 0x24CC3 raising it by every coin given) would pass his
##   ceiling (0x24CDD) takes the ceiling less his load instead, as a word: nothing at the ceiling, and from
##   an overloaded one the excess is taken away (his count wraps below 0); what he didn't take goes to the
##   remainder. One whose part fit takes one more coin of the remainder if the whole remainder would fit (Curse:
##   if one coin would; spare_test).
##   Then (0x25517) each kind's remainder goes, in party order and to anyone (NPCs too), as far as each
##   one's room (the ceiling less his load, a word: an overloaded one's room is huge) holds it; what is
##   left after everyone stays on the pile.
## The weight a member whose part fit must have room for to take one more coin of the remainder: Pool's whole
## remainder (Talonius' Pool v1.3 money.pas ShareMoney: CheckOverload(p, rem[i]), read only), Curse's one coin
## (content/curse/game.json share_spare_one: Talonius' Curse money.pas ShareMoney, CheckOverload(p, 1), read only).
## DOSBox, Combat Chat 128 (Dagger Falls' medusae, check 890): 300 of coin 3 among six, NESSA full at 25, then
## FAELAR (load 2491 of 2500, 24 left over) took the 51st coin and ALWYN 23 in the second pass; ours gave FAELAR
## none and ALWYN 24.
static func spare_test(rest: int) -> int:
	return 1 if GameData.game().get("share_spare_one", false) else rest


static func share(party: Array[PartyMember], pile: PackedInt32Array) -> PackedInt32Array:
	var n := 0
	for m in party:
		if pools(m):
			n += 1
	if n == 0:
		return pile.duplicate()
	if not OriginalBugs.on():
		return _share_fixed(party, pile, n)
	var each := []
	var rest := []
	# Death Knights (game.json share_clamps; Combat 233, DOSBox Cerberus' rug, 1000 steel SHARED: BAND AIDA, carrying
	# 2606 over her ceiling, kept her 3 jewelry, f/V20 against f/W3; Talonius' Pools money.pas CheckOverload, read only:
	# takable 0 once over): a member over the ceiling takes nothing, and the second pass gives nothing to one either.
	# Pool's wrap (bug #9) had given her (top - load) & 0xFFFF jewelry, 64783.
	var clamp := bool(GameData.game().get("share_clamps", false))
	for c in 7:
		each.append((pile[c] / n) & 0xFFFF)
		rest.append((pile[c] % n) & 0xFFFF)
	for m in party:
		if m.npc >= 0x80:
			continue
		for c in range(6, -1, -1):
			var top := m.max_load() & 0xFFFF
			if ((m.load_word + int(each[c])) & 0xFFFF) > top:
				var fit := (top - m.load_word) & 0xFFFF
				if clamp and m.load_word > top:
					fit = 0
				m.money[c] = (m.money[c] + fit) & 0xFFFF
				m.raise_load(fit)
				rest[c] = (int(rest[c]) + int(each[c]) - fit) & 0xFFFF
			else:
				m.money[c] = (m.money[c] + int(each[c])) & 0xFFFF
				m.raise_load(int(each[c]))
				if rest[c] > 0 and ((m.load_word + spare_test(int(rest[c]))) & 0xFFFF) <= top:
					m.money[c] = (m.money[c] + 1) & 0xFFFF
					m.raise_load(1)
					rest[c] -= 1
	for c in range(6, -1, -1):
		if rest[c] == 0:
			continue
		for m in party:
			var room := ((m.max_load() & 0xFFFF) - m.load_word) & 0xFFFF
			if clamp and m.load_word > (m.max_load() & 0xFFFF):
				room = 0
			if room == 0:
				continue
			var give := mini(int(rest[c]), room)
			m.money[c] = (m.money[c] + give) & 0xFFFF
			m.raise_load(give)
			rest[c] -= give
	var out := PackedInt32Array()
	for c in 7:
		out.append(rest[c])
	return out


## SHARE with ORIGINAL'S BUGS off (the original's bugs #9 and #10 fixed): the same order and remainder rules,
## each member's room worked out from the load he carries (not the cached word) and never wrapping: one
## at or over his ceiling takes nothing more and keeps what he has.
static func _share_fixed(party: Array[PartyMember], pile: PackedInt32Array, n: int) -> PackedInt32Array:
	var each := []
	var rest := []
	for c in 7:
		each.append(pile[c] / n)
		rest.append(pile[c] % n)
	for m in party:
		if m.npc >= 0x80:
			continue
		for c in range(6, -1, -1):
			var fit := mini(int(each[c]), maxi(m.max_load() - m.encumbrance(), 0))
			m.money[c] += fit
			rest[c] = int(rest[c]) + int(each[c]) - fit
			if fit == int(each[c]) and rest[c] > 0 and m.encumbrance() + spare_test(int(rest[c])) <= m.max_load():
				m.money[c] += 1
				rest[c] -= 1
		m.refresh_load_word()
	for c in range(6, -1, -1):
		for m in party:
			if rest[c] <= 0:
				break
			var give := mini(int(rest[c]), maxi(m.max_load() - m.encumbrance(), 0))
			m.money[c] += give
			rest[c] -= give
			m.refresh_load_word()
	var out := PackedInt32Array()
	for c in 7:
		out.append(rest[c])
	return out


## The worth in gold of seven counts (a purse or the pile), as the original rounds it.
static func gold_of(money: PackedInt32Array) -> int:
	var copper := 0
	var v := PartyMember.coin_values()      # a game's own coins (Champions' steel; main chat 269)
	for c in 5:
		copper += money[c] * int(v[c])
	var unit := int(v[PartyMember.price_coin()])
	return ((copper + unit / 2) / unit) & 0xFFFF


## Sets seven counts to a worth in gold: platinum and gold, the other coins gone.
static func set_gold(money: PackedInt32Array, gold: int) -> PackedInt32Array:
	var out := money.duplicate()
	gold &= 0xFFFF
	for c in 5:
		out[c] = 0
	var v := PartyMember.coin_values()
	var pc := PartyMember.price_coin()
	var per := int(v[4]) / int(v[pc])     # Pool: 5 gold a platinum; Champions: steel is the largest (main chat 269)
	out[4] = gold / per
	if pc != 4:
		out[pc] = gold % per
	return out


## ROB's coins (GAME.OVR 0x2AF7 -> 0x9196, Combat Chat 35): each count times (100 - taken) / 100 in
## Turbo Pascal's 6-byte Real, then Trunc. The keep factor comes from RDiv (START.EXE 0xAF8:0x118C,
## rounded to its 40-bit mantissa: 0.8 is a hair over); the count, an integer, has a 16-bit mantissa,
## so RMul takes its short path (0xBEEA), which drops the low byte's partial product before rounding
## at bit 7: 610 x 0.8 gives 487, 150 x 0.8 gives 120 (Player 34's p22c8, 8:13's pit, ROB 0, 20, 20).
static func real48_keep(count: int, keep_pct: int) -> int:
	if count <= 0 or keep_pct <= 0:
		return 0
	if keep_pct >= 100:
		return count
	count &= 0xFFFF
	# The factor: m40 in [2^39, 2^40), its value m40 x 2^(kexp - 40).
	var kexp := 0
	while (keep_pct << (40 - kexp)) / 100 < (1 << 39):
		kexp -= 1
	var m40: int = (((keep_pct << (48 - kexp)) / 100) + 0x80) >> 8
	if m40 >= (1 << 40):
		m40 >>= 1
		kexp += 1
	# The count: its top word (hidden bit included), the value bp x 2^(b - 16).
	var b := 0
	while (count >> b) > 0:
		b += 1
	var bp := count << (16 - b)
	var di := m40 >> 24
	var si := (m40 >> 8) & 0xFFFF
	var ch := m40 & 0xFF
	var bx := ((bp >> 8) * ch) & 0xFFFF
	var p := bp * si
	var t := bx + (p & 0xFFFF)
	bx = t & 0xFFFF
	var cx := (p >> 16) + (t >> 16)
	p = bp * di
	var ax := (p & 0xFFFF) + cx
	var dx := (p >> 16) + (ax >> 16)
	ax &= 0xFFFF
	var v := (dx << 32) | (ax << 16) | bx       # 48 bits: high, middle, low
	var shift := 0
	if (dx & 0x8000) == 0:
		v = (v << 1) & 0xFFFFFFFFFFFF
		shift = 1
	v += 0x80
	if v >> 48:
		v = ((v & 0xFFFFFFFFFFFF) >> 1) | (1 << 47)
		shift -= 1
	var r40 := v >> 8
	var e := b + kexp - shift
	return (r40 << e) >> 40 if e >= 0 else 0
