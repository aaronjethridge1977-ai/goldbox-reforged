class_name SpellCaster
extends RefCounted
## What a spell does when it is cast. Out of combat (CAST from the camp's MAGIC menu or the
## adventure menu) only spells aimed at the caster or the party can be cast; one meant
## for combat asks "<SPELL> CAN'T BE CAST HERE... LOSE IT?".
##
## As the original does it (rules as documented by Pilgrim's reconstruction; spell data
## from Pool of Radiance's own table, see SpellTable):
## - The caster says "<NAME> CASTS <SPELL>"; the spell leaves its memory.
## - A spell for one party member asks "CAST SPELL ON WHOM"; one for the party covers
##   everyone; one for the caster covers the caster.
## - A spell with a lasting effect puts it on each target for its duration (fixed + per
##   caster level, in rounds of a minute) with the spell's own words ("IS BLESSED",
##   "IS PROTECTED"...). The camp's DISPLAY lists those effects by spell name.
## - Cure Light Wounds heals 1d8 ("IS FULLY HEALED" / "IS PARTIALLY HEALED"), waking the
##   unconscious and stopping the dying from bleeding.
## - Enlarge, Strength and Giant Strength raise STR (Strength); Potion of Healing heals 2d4+2
##   ("IS HEALED", 0x29FE8); Potion of Speed hastes unless slowed ("IS SPEEDY"); Dust of
##   Disappearance makes the party invisible; the Manual of Bodily Health: "IS READING"
##   for a day, then "STARTS TO TRAIN" for 30 days, then CON + 1 ("IS HARDIER", 0xEDDA,
##   0xEE8E; the hit point recount for CON 15+ is not built).
## Not yet: Knock and Find Traps outside doors. Remove Curse: chat 81. Dispel Magic outside fights: chat 81 (0x293A0).

const CURE_LIGHT := 3
const CURE_BLINDNESS := 37
const CURE_DISEASE := 39
const REMOVE_CURSE := 43
const KNOCK := 31
const SLOW_POISON := 26
const POISONED := 0x37        # a failed save against poison: dead, until slowed or neutralized
const SLOWED_POISON := 0x16   # Slow Poison's effect (table effect 22)
const POISON_TICK := 0x0F     # while slowed: 1 HP every 10 minutes, never below 1

## Words for each spell that leaves an effect on its target.
const WORDS := {1: "IS BLESSED", 2: "IS CURSED", 5: "IS AFFECTED", 6: "IS PROTECTED",
	7: "IS PROTECTED", 8: "IS COLD-RESISTANT", 10: "IS CHARMED", 11: "IS AFFECTED",
	12: "IS STRONGER", 14: "IS FRIENDLY", 16: "IS PROTECTED", 17: "IS PROTECTED",
	18: "IS AFFECTED", 19: "IS SHIELDED", 21: "FALLS ASLEEP", 22: "IS AFFECTED",
	23: "IS HELD", 24: "IS FIRE RESISTANT", 25: "IS SILENCED", 26: "IS AFFECTED",
	29: "IS AFFECTED", 30: "IS INVISIBLE", 31: "KNOCK-KNOCK", 32: "IS DUPLICATED",
	33: "IS WEAKENED", 35: "IS STRONGER", 38: "IS BLIND", 40: "IS DISEASED",
	42: "IS PRAYING", 44: "IS CURSED", 48: "IS HASTED", 49: "IS HELD", 50: "IS INVISIBLE",
	52: "IS PROTECTED", 53: "IS PROTECTED", 54: "IS PROTECTED", 55: "IS SLOWED",
	61: "IS PARALYZED", 63: "IS INVISIBLE"}


## Does this spell need a party member chosen as its target (out of combat)?
static func needs_member(table: SpellTable, id: int) -> bool:
	return table.target(id) == SpellTable.TARGET_MEMBER


## Can it be cast outside a fight at all?
static func castable_outside(table: SpellTable, id: int) -> bool:
	return table.target(id) != SpellTable.TARGET_COMBAT


## Casts `id` outside combat. `target` is the chosen member for one-member spells.
## Returns the lines to show.
static func cast_outside(table: SpellTable, caster: PartyMember, id: int, party: Array,
		target: PartyMember, rng: RandomNumberGenerator, from_item: bool = false) -> PackedStringArray:
	var out := PackedStringArray()
	if from_item:
		out.append("%s USES AN ITEM" % caster.name)
	else:
		caster.forget(id)
		out.append("%s CASTS %s" % [caster.name, table.name_of(id)])
	var targets: Array = []
	# Silver Blades numbers the whole party 3 (game.json camp_party_target; Talonius' Silver Blades magic.pas
	# NoncombatCastTargetMenu, read only); Pool and Curse 4. DOSBox (Combat Chat 181, save J's camp): NESSA's HASTE
	# hastened and aged all six. Ours cast it at no one.
	var tt := table.target(id)
	if tt == int(GameData.game().get("camp_party_target", SpellTable.TARGET_PARTY)):
		tt = SpellTable.TARGET_PARTY
	match tt:
		SpellTable.TARGET_SELF:
			targets = [caster]
		SpellTable.TARGET_MEMBER:
			targets = [target if target != null else caster]
		SpellTable.TARGET_PARTY:
			targets = party.duplicate()
	# A spell from an item (a scroll) is cast at level 6, whatever the reader's level (chat 79,
	# check 179, DOSBox: LIRA at magic-user 1 and at 8 both gave PROTECTION FROM GOOD 12
	# minutes, power 6; chat 80, check 185: a clerical scroll too). The item spells (class 2) keep
	# their fixed 12 (START.EXE 0xba:0x26c2 gives 6 for an item in use only below class 2; check 186).
	var lvl := caster.caster_level(table, id)
	if from_item and table.spell_class(id) != SpellTable.MONSTER:
		lvl = 6
	# Curse's own cleric spells on Pool's item-power ids (58, 67, 71; game.json camp_spells): Curse's handlers, ahead of
	# Pool's (main chat 212, DOSBox: ALWYN's CURE SERIOUS WOUNDS in camp, 10 -> 26 HP, past Pool's 58's 1d4 + 8;
	# Talonius' Curse magic.pas, read only).
	var kind := String(GameData.game().get("camp_spells", {}).get(str(id), ""))
	if kind != "":
		return _curse_cleric(kind, targets[0], rng, out)
	match id:
		CURE_LIGHT:
			var t: PartyMember = targets[0]
			if _heal(t, _roll(rng, 1, 8)):     # GAME.OVR 0x28083: one d8
				out.append("%s %s" % [t.name, "IS FULLY HEALED" if t.hp >= t.hp_max else "IS PARTIALLY HEALED"])
			return out
		CURE_DISEASE:
			# GAME.OVR 0x29347 -> 0x292A2 (chat 75, DOSBox: effect 0x22 alone is lifted too,
			# "IS CURED"; the mummy's disease and rot: one "IS CURED"; nothing on the healthy).
			for t in targets:
				_cure_292a2(t, out)
			return out
		CURE_BLINDNESS:
			# The first blindness effect (0x21) only, as the temple's (main chat 82, check 217: of two, the
			# second stays).
			for t in targets:
				for a in t.affects:
					if int(a.effect) == 0x21:
						t.affects.erase(a)
						ended(t, a, PackedStringArray())
						break
			return out
		REMOVE_CURSE:
			# GAME.OVR 0x29558 (as the temple's, temple_screen.gd): effect 0x24 (Bestow Curse) goes if
			# there is one ("IS UN-CURSED"), else the first carried item with its curse byte (54) set
			# loses it ("'S ITEM IS UN-CURSED"). Chat 81, check 211 (DOSBox: CEDRIC at cleric 5 on ARN's
			# cursed Long Sword: byte 54 cleared, the sword still readied).
			for t in targets:
				var m: PartyMember = t
				var gone := false
				for b in m.affects:
					if int(b.effect) == 0x24:
						m.affects.erase(b)
						gone = true
						break
				if gone:
					out.append("%s IS UN-CURSED" % m.name)
					continue
				for it in m.items:
					if it.cursed:
						it.cursed = false
						out.append("%s'S ITEM IS UN-CURSED" % m.name)
						break
			return out
		SLOW_POISON:
			# GAME.OVR 0x28873 (lab, chat 23: save J's Thrender poisoned, Brother Sean casts in
			# camp: "IS AFFECTED", "GETS BACK UP", HP 1, OKAY; resting, about an hour later
			# "DIES FROM POISON"): only on the poisoned; HP 0 becomes 1, the effect for its
			# duration (60 minutes a level), the member back up, and the 10-minute tick.
			var t: PartyMember = targets[0]
			if t.status == PartyMember.STATUS_ANIMATED or not t.has_affect(POISONED):
				return out
			if t.hp <= 0:
				t.hp = 1
			# The effect's power is 0xFF, not the level (GAME.OVR 0x288CA; main chat 133, DOSBox, check 497: 22/280/255).
			# Through the add-effect routine (0x278DB -> 0x2C540): an elf's or half-elf's d100 as it goes on (Combat
			# Chat 61, DOSBox in a fight, the same handler: BAKSHI, a half-elf, drew one; a small change in main's file).
			if not SpecialAffects.blocks(t, SLOWED_POISON, func(): return _roll(rng, 1, 100), table.level(id)):
				add_affect(t, SLOWED_POISON, id, table.duration_for(id, lvl), 0xFF)
			out.append("%s IS AFFECTED" % t.name)
			if t.status != PartyMember.STATUS_OKAY:
				t.status = PartyMember.STATUS_OKAY
				out.append("%s GETS BACK UP" % t.name)
			add_affect(t, POISON_TICK, id, 10, 0xFF)
			return out
		12, 35, 59:         # Enlarge, Strength, Giant Strength
			var t: PartyMember = targets[0]
			var v := Strength.enlarge_target(lvl) if id == 12 else Vector2i(21, 0)
			if id == 35:
				v = Strength.spell_target(t, func(n, d): return _roll(rng, n, d))
			if id == 12:     # Curse's Enlarge (Combat Chat 94: SpecialAffects.enlarge_target / enlarge_refused)
				v = SpecialAffects.enlarge_target(lvl, v)
				if SpecialAffects.enlarge_refused(t, v):
					out.append("%s IS UNAFFECTED" % t.name)
					return out
			# Curse's Strength and Giant Strength by the same test (Combat Chat 98; magic.pas SpellStrength: nothing and
			# no message; SpellGiantStrength: no IS STRONGER, its 1d4 x 10 + 40 minutes still drawn)
			elif SpecialAffects.enlarge_refused(t, v):
				if id == 59:
					special_duration(table, id, lvl, rng, false)
					SpecialAffects.giant_strength_refused(t)
				return out
			var minutes := special_duration(table, id, lvl, rng, false)
			if Strength.add(t, table.effect(id), id, v.x, v.y, minutes):
				out.append("%s %s" % [t.name, SpecialAffects.enlarge_words(id)])
			return out
		58:                 # Neutralize Poison (an item's power): GAME.OVR 0x29E65
			# The poison and Slow Poison's effects go, "IS CURED" (0x2BF6B: a found effect is
			# named cured and removed); a member dead of it stays dead. Chat 27: not poisoned,
			# the other cures (0x292A2): effect 0x22; 0x2B (with 0x2C and 0x1F); 0x32, the
			# mummy's disease (with 0x39, the rot), each "IS CURED"; none of them: 1d4 + 8 HP
			# (0x2BCCD, the heal 0x2C647), "IS HEALED" when it heals.
			var t: PartyMember = targets[0]
			if t.has_affect(POISONED):
				for b in t.affects.duplicate():
					if int(b.effect) in [POISONED, SLOWED_POISON, POISON_TICK]:
						t.affects.erase(b)
				out.append("%s IS CURED" % t.name)
				return out
			if not _cure_292a2(t, out) and _heal(t, _roll(rng, 1, 4) + 8):
				out.append("%s IS HEALED" % t.name)
			return out
		57:                 # Potion of Speed: haste, unless slowed
			var t: PartyMember = targets[0]
			if not t.has_affect(42):
				# The 5d4 minutes (0x27826), then the add (0x2C540) runs the race handlers: a half-elf's or an
				# elf's d100 (0x11A4D), as every effect laid outside a fight (Combat Chat 48, DOSBox spd_kob:
				# BAKSHI drinks it from VIEW, ITEMS: the 5d4, then the d100; ours had no d100).
				var minutes := special_duration(table, id, lvl, rng, false)
				if SpecialAffects.blocks(t, 39, func(): return _roll(rng, 1, 100), table.level(id)):
					out.append("%s IS UNAFFECTED" % t.name)
					return out
				add_affect(t, 39, id, minutes, lvl)
				out.append("%s %s" % [t.name, String(GameData.game().get("speed_words", "IS SPEEDY"))])
			return out
		41, 46:             # Dispel Magic: GAME.OVR 0x293A0
			# Each of the target's effects with a power below 255 (not the racial ones) goes on a
			# d100 at most 50, plus 5 a level the caster is above the power's low four bits, or
			# minus 2 a level below; an effect that goes runs its end. Chat 81, checks 202, 203
			# (DOSBox: ARN's Protection from Evil, power 6 against cleric 5 (48%) stays; power 1
			# against cleric 6 (75%) goes, the d100 71).
			for t in targets:
				var m: PartyMember = t
				var gone := false
				for a in m.affects.duplicate():
					var p := int(a.value)
					if p >= 0xFF:
						continue
					p &= 0x0F
					var chance := 50
					if lvl > p:
						chance = 50 + 5 * (lvl - p)
					elif lvl < p:
						chance = 50 - 2 * (p - lvl)
					if _roll(rng, 1, 100) <= (chance & 0xFF):
						m.affects.erase(a)
						ended(m, a, out)
						gone = true
				if gone:
					out.append("%s IS AFFECTED" % m.name)
			return out
		48:                 # Haste (the magic-user's)
			# Chat 81, checks 204, 205 (DOSBox: LIRA at magic-user 5 hastes the first five in
			# party order, DORN not; at 3 the first three, herself not): effect 39 for 3 + level
			# minutes, and the effect's handler (GAME.OVR 0xF8A5) runs at once: a power without
			# bit 0x10 gets it ("AGES") and the member's age (record word 0x30) goes up a year,
			# once per effect (power 5 -> 21). A slowed member's Slow ends instead (as combat's).
			for t in targets.slice(0, maxi(lvl, 0)):
				var m: PartyMember = t
				# Curse (game.json "haste_reaches_dead"; Combat Chat 143's DOSBox film mb143a, main chat 241): a camp
				# HASTE hastes and ages a dead member too (ALIAS dead: age 7 -> 8); Talonius' Curse HasteSlowLogic, read
				# only, tests only the side. Pool skips the dead until checked there.
				if m.status == PartyMember.STATUS_DEAD and not GameData.game().get("haste_reaches_dead", false):
					continue
				if m.has_affect(42):
					remove_effect(m, 42)
					continue
				if SpecialAffects.blocks(m, table.effect(id), func(): return _roll(rng, 1, 100), table.level(id)):
					out.append("%s IS UNAFFECTED" % m.name)
					continue
				add_spell_affect(m, table.effect(id), id, special_duration(table, id, lvl, rng, false), lvl)
				out.append("%s %s" % [m.name, WORDS[id]])
				# The handler gets the member's first record of the type: one already aged (bit
				# 0x10) ages nobody and the new record keeps its plain power (chat 84, check 236,
				# DOSBox: ARN hasted [39, 8, 21], a second HASTE of 8 minutes: [39, 8, 21] and
				# [39, 8, 5], his age unchanged; check 235: a shorter old one goes, he ages).
				# Curse (game.json "haste_ages_in_fight"): adding the effect runs no handler (Talonius' Curse AddEffect,
				# read only), so the camp's Haste ages nobody; the fight's handler does (BeginRound, condition 18: ours's
				# haste_mark). DOSBox bs44444444 (Combat Chat 155): NESSA's camp HASTE ran out on the long walk to 6.66's
				# brush and nobody aged; with the fight soon after (tb11111111, rm11111111) everyone did.
				# Silver Blades ("round": its cast runs the handler on the targets at once, as Pool's; DOSBox, Combat Chat
				# 181, save J's camp: NESSA's HASTE aged all six by 1, [39, 14, 27]; a second cast aged nobody).
				if GameData.game().get("haste_ages_in_fight", false) and str(GameData.game().get("haste_ages_in_fight")) != "round":
					continue
				for a in m.affects:
					if int(a.effect) == table.effect(id):
						if int(a.value) & 0x10 == 0:
							a.value = int(a.value) + 0x10
							_age_up(m)
							out.append("%s AGES" % m.name)
						break
			return out
		36:                 # Animate Dead: GAME.OVR 0x29087
			# Up to the caster's level of the dead (status 6, record +0x9F 0), in party order, rise: each joins the
			# caster's side (+0x10E, +0x10F 1), +0x76 2, +0x6B 0, base movement (+0x72) 6, no spells in memory,
			# morale (+0x84) 0xB2 (over 0x7F) or 0xB3, +0x9F 4; stood up at full HP (0x2C753: +0x10D 1); then the
			# effect 0x20 for no time at power (old +0x10E << 4) + level through the common add (0x2C540, "IS
			# ANIMATED") and status 1, ANIMATED. Nobody else is touched (chat 83, check 231, DOSBox: CEDRIC at
			# cleric 5 with ARN dead: ARN ANIMATED, HP 14 of 14, [0x20, 0, 5]; ours had put 0x20 on the living).
			var n := lvl
			for t in party:
				var m: PartyMember = t
				if n <= 0:
					break
				if m.status != PartyMember.STATUS_DEAD or (m.raw.size() > 0x9F and m.raw[0x9F] != 0):
					continue
				n -= 1
				var power := lvl
				if m.raw.size() > 0x10F:
					power = ((m.raw[0x10E] << 4) + lvl) & 0xFF
					m.raw[0x10E] = caster.raw[0x10E] if caster.raw.size() > 0x10E else 0
					m.raw[0x10F] = 1
					m.raw[0x76] = 2
					m.raw[0x6B] = 0
					m.raw[0x72] = 6
					m.raw[0x84] = 0xB2 if m.raw[0x84] > 0x7F else 0xB3
					m.raw[0x9F] = 4
					m.raw[0x10D] = 1
					m.base_movement = 6
					m.morale = m.raw[0x84]
				m.memorized.clear()
				m.hp = m.hp_max
				m.status = PartyMember.STATUS_OKAY
				if SpecialAffects.blocks(m, 0x20, func(): return _roll(rng, 1, 100), table.level(id)):
					out.append("%s IS UNAFFECTED" % m.name)
				else:
					add_affect(m, 0x20, id, 0, power)
					out.append("%s IS ANIMATED" % m.name)
				m.status = PartyMember.STATUS_ANIMATED
			return out
		13:                 # Reduce: GAME.OVR 0x28387
			# The target saves against spells (0x2BC4D: a d20, kind 4, no bonus; a natural 1 fails, 20 saves).
			# Failing, an Enlarge on it is lifted through 0x2BF6B ("<NAME> IS CURED", its first record removed,
			# the end handler giving the strength back) and "<NAME> HAS BEEN REDUCED". Reduce adds no effect of
			# its own (chat 83, checks 225, 226, DOSBox: LIRA's REDUCE on the enlarged CEDRIC leaves him no
			# record; on ARN, not enlarged, nothing).
			var t: PartyMember = targets[0]
			if t.status == PartyMember.STATUS_DEAD:
				return out
			var d := _roll(rng, 1, 20)
			var need: int = t.saves[4] if t.saves.size() > 4 else 20
			if d != 1 and (d == 20 or d + t.item_save + SpecialAffects.save_bonus(t, 4) >= need):     # item_save: main chat 201
				return out
			for a in t.affects:
				if int(a.effect) == Strength.ENLARGE:
					t.affects.erase(a)
					ended(t, a, PackedStringArray())
					out.append("%s IS CURED" % t.name)
					out.append("%s HAS BEEN REDUCED" % t.name)
					break
			return out
		14:                 # Friends: GAME.OVR 0x283F1
			# The caster's charisma (record 0x15) goes up 2d4, at most 25, before the effect is
			# added through the common cast (0x278DB); the effect's power holds the old charisma,
			# which comes back when it ends (0xF231). Chat 81, check 199 (DOSBox: LIRA 18 -> 24,
			# [14, 3 minutes, 18]).
			var t: PartyMember = targets[0]
			if t.stats.size() <= 5 or t.status == PartyMember.STATUS_DEAD:
				return out
			var old: int = t.stats[5]
			_set_charisma(t, mini(old + _roll(rng, 2, 4), 25))
			if SpecialAffects.blocks(t, table.effect(id), func(): return _roll(rng, 1, 100), table.level(id)):
				out.append("%s IS UNAFFECTED" % t.name)
				return out
			add_spell_affect(t, table.effect(id), id, special_duration(table, id, lvl, rng, false), old)
			out.append("%s %s" % [t.name, WORDS[id]])
			return out
		62:                 # Potion of Healing
			var t: PartyMember = targets[0]
			if _heal(t, _roll(rng, 2, 4) + 2):
				out.append("%s IS HEALED" % t.name)
			return out
		67:                 # Manual of Bodily Health
			var t: PartyMember = targets[0]
			add_affect(t, MANUAL_READING, id, 1440, 0xFF)
			out.append("%s IS READING" % t.name)
			return out
	var effect := table.effect(id)
	if effect == 0 and not WORDS.has(id):
		return out
	for t in targets:
		var m: PartyMember = t
		if m.status == PartyMember.STATUS_DEAD:
			continue
		if effect > 0:
			# The original adds it through its add-effect routine (GAME.OVR 0x2C540) here too, which runs
			# the target's race and resistance handlers for any effect: an elf (0x115ED) and a half-elf
			# (0x11A3F) each draw a d100 even for a camp's Bless (chat 65, DOSBox: CEDRIC's Bless, d100s
			# for ELWEN and LIRA, then the cure's d8; check 102).
			var minutes := special_duration(table, id, lvl, rng, false)
			if SpecialAffects.blocks(m, effect, func(): return _roll(rng, 1, 100), table.level(id)):
				out.append("%s IS UNAFFECTED" % m.name)
				continue
			add_spell_affect(m, effect, id, minutes, lvl)
			if effect == SPIRITUAL_HAMMER and _hammer_on(m):
				out.append("%s GAINS AN ITEM" % m.name)
		if WORDS.has(id):
			out.append("%s %s" % [m.name, WORDS[id]])
	return out


const MANUAL_READING := 4
const MANUAL_TRAINING := 7
const FRIENDS := 14


const SPIRITUAL_HAMMER := 23
const CHARM := 0x0B           # Charm Person's effect (CombatSpells.EFFECT_CHARM)


static func _is_hammer(it: GameItem) -> bool:
	var h := _hammer_item()
	return it.raw.size() >= GameItem.SIZE and it.type == h[0] and it.raw[49] == h[2]


## The hammer's item type and name words 2 and 3: Pool's and Curse's 0x14, 0x14, 0xF3; Silver Blades' 6, 6, 121 (game.json
## hammer_item; Talonius' Silver Blades effhndlr.pas EffSpiritualHammer, read only; DOSBox main chat 270).
static func _hammer_item() -> Array:
	var h: Array = GameData.game().get("hammer_item", [])
	return [int(h[0]), int(h[1]), int(h[2])] if h.size() == 3 else [0x14, 0x14, 0xF3]


## Spiritual Hammer's effect handler (GAME.OVR 0xF420) runs as the effect is added: unless the
## member already has the spell's hammer (type 0x14, name word 49 = 0xF3) or carries 16 items, a
## new record goes on the end of the list: type 0x14, name words 0x14 0xF3, +1, bytes 61-62
## 0x17 0x89, nothing else (no name, weight or price), not readied. Chat 81, check 209 (DOSBox:
## CEDRIC, cleric 3, in camp: [23, 3 minutes, power 3] and the hammer, his mace still readied).
## Whether or not a hammer was made, the handler then works the record out again (Talonius' Pool v1.3 EffSpiritHammer:
## RecalcStats; main chat 165, checks 209, 210: CEDRIC's cached load 550 in the original after the camp's SPIRITUAL
## HAMMER, ours a made start's 0).
## True when a hammer was made: the handler then says "<NAME>" / "GAINS AN ITEM" and pauses (Talonius' Pool v1.3, Curse and
## Silver Blades EffSpiritualHammer, read only; camp and fight alike). DOSBox main chat 296, camp CAST at game speed 4: Pool
## (check 209's start, slot G) CEDRIC CASTS / SPIRITUAL HAMMER, then CEDRIC / GAINS AN ITEM (rows 18-19), then the list;
## Silver Blades (st270's save J) ALWYN the same, seen twice (lab data/c296/st296/op h*, i*, t*).
static func _hammer_on(m: PartyMember) -> bool:
	var made := _hammer_add(m)
	_recount(m)
	return made


## The record worked out again (the cached load, movement, THAC0 and AC), as RecalcStats.
static func _recount(m: PartyMember) -> void:
	if CharacterSheet.types != null:
		m.recalculate(CharacterSheet.types)
	m.refresh_load_word()


static func _hammer_add(m: PartyMember) -> bool:
	if m.items.size() >= 16:
		return false
	for it in m.items:
		if _is_hammer(it):
			return false
	var rec := PackedByteArray()
	rec.resize(GameItem.SIZE)
	var h := _hammer_item()
	rec[46] = h[0]
	rec[48] = h[1]
	rec[49] = h[2]
	rec[50] = 1
	rec[61] = 0x17
	# Its special byte: Pool's 0x89, Curse's 0xA0 (game.json hammer_special; Talonius' Curse EffSpiritualHammer, read only;
	# DOSBox ma151b, 3.18's cultists: GARRET's hammer picked up after the fight held 0xA0; Combat Chat 152).
	rec[62] = int(GameData.game().get("hammer_special", 0x89))
	m.items.append(GameItem.from_record(rec))
	return true


static func _age_up(m: PartyMember) -> void:
	if m.raw.size() > 0x31:
		var w := (m.raw[0x30] | m.raw[0x31] << 8) + 1
		m.raw[0x30] = w & 0xFF
		m.raw[0x31] = (w >> 8) & 0xFF
		m.age = w
	else:
		m.age += 1


static func _set_charisma(m: PartyMember, v: int) -> void:
	m.stats[5] = v
	if m.raw.size() > 0x15:
		m.raw[0x15] = v


## Dice of a spell cast outside a fight: from the original's dice when a replay runs on them (tpseed), so a
## segment's draws stay in step past a camp's cure (Combat Chat 18: Player 15's p15c7, the d8 at 0x280A2).
static func _roll(rng: RandomNumberGenerator, n: int, d: int) -> int:
	var t := 0
	for i in n:
		t += TpDice.between(1, d, "spell outside a fight") if TpDice.on else rng.randi_range(1, d)
	return t


## A spell's duration in minutes: the original's own for some item spells, otherwise the
## table's (fixed + per caster level).
static func special_duration(table: SpellTable, id: int, lvl: int, rng: RandomNumberGenerator,
		in_combat: bool) -> int:
	var d := SpellTable.special_duration(id, func(n, s): return _roll(rng, n, s), in_combat)
	return d if d >= 0 else table.duration_for(id, lvl)


## Removes every effect of `type` from `m`, running its end (strength comes back).
static func remove_effect(m: PartyMember, type: int) -> void:
	for a in m.affects.duplicate():
		if int(a.effect) == type:
			m.affects.erase(a)
			ended(m, a, PackedStringArray())


## What happens when effect `a` ends (it is already out of m.affects). Lines go to `out`.
static func ended(m: PartyMember, a: Dictionary, out: PackedStringArray) -> void:
	# Curse's recently-cured effect (game.json "paladin" "recently_cured"; Talonius' Curse effhndlr.pas EffRecentCure,
	# read only; main chat 200): its end refills a paladin's Cure Disease uses to (paladin levels - 1) div 5 + 1.
	var pal = GameData.game().get("paladin", {})
	if pal is Dictionary and not pal.is_empty() and int(a.effect) == int(pal.get("recently_cured", 141)):
		CharacterSheet.set_cure_uses(m, maxi(CharacterSheet.paladin_levels(m) - 1, 0) / 5 + 1)
		return
	# Feeblemind's mark (game.json "feeblemind": Curse's 68, held as 0x100 + 68 by effects_own; Silver Blades' 68 raw):
	# its end works Intelligence and Wisdom out again from the record, as Heal does in the original (Talonius' Silver
	# Blades magic.pas SpellHeal, read only; Combat 177's request, main chat 266). Pool has no "feeblemind": untouched.
	var fbm = GameData.game().get("feeblemind", {})
	if fbm is Dictionary and not fbm.is_empty() and (int(a.effect) & 0xFF) == int(fbm.get("effect", 68)):
		ItemPowers.curse_recalc(m, 1)
		ItemPowers.curse_recalc(m, 2)
		return
	match int(a.effect):
		Strength.ENLARGE, Strength.STRENGTH:
			Strength.ended(m, a)
		CHARM:
			# The charm's handler with its end flag (GAME.OVR 0xF05B -> 0xF07E): a control byte of 0xB3 (the charm's,
			# a charmed member run as an NPC) back to 0, so Dispel Magic in camp gives the member back (Combat Chat 46;
			# in a fight the side comes back from the power's bit 6 too: combat_spells.gd's Dispel Magic). Nothing else
			# ends it outside a fight: it is added for 0 minutes, which the effect clock passes over.
			if m.morale == 0xB3:
				set_control(m, 0)
		SPIRITUAL_HAMMER:
			# 0xF420 with its end flag: the hammer the effect made goes, and the record is worked out again.
			for it in m.items:
				if _is_hammer(it):
					m.items.erase(it)
					break
			_recount(m)
		FRIENDS:
			# 0xF231: the charisma the effect held comes back.
			if m.stats.size() > 5 and int(a.value) < 0xFF:
				_set_charisma(m, int(a.value))
		MANUAL_READING:
			out.append("%s STARTS TO TRAIN" % m.name)
			m.affects.append({"effect": MANUAL_TRAINING, "spell": 67, "minutes": 43200, "value": 0xFF})
		SLOWED_POISON:
			# 0xF3D0: still poisoned when it ends, the member dies; the tick stops.
			if m.has_affect(POISONED):
				m.hp = 0
				m.status = PartyMember.STATUS_DEAD
				if m.raw.size() > 0x10D:
					m.raw[0x10D] = 0     # the kill (0xECB3 -> 0xED06; main chat 135, checks 496, 502: DORN's 0x10D 0)
				out.append("%s DIES FROM POISON" % m.name)
				kill_strip(m, out)   # 0xECB3 -> 0x2BEF4, as the rot's kill
			for b in m.affects.duplicate():
				if int(b.effect) == POISON_TICK:
					m.affects.erase(b)
		POISON_TICK:
			# 0xF246: every 10 minutes while slowed, 1 point of damage above 1 HP.
			if m.has_affect(SLOWED_POISON):
				m.affects.append({"effect": POISON_TICK, "spell": int(a.get("spell", 0)), "minutes": 10, "value": 0xFF})
				if m.hp > 1:
					# Through the damage routine (0xB0:0x7F -> START.EXE 0xBA:0x2228): a member down with HP left
					# keeps 0 (chat 150, DOSBox: CEDRIC unconscious at 9 HP, 0 after the tick).
					m.take_damage(1)
					out.append("%s TAKES 1 POINT OF DAMAGE" % m.name)
		MANUAL_TRAINING:
			out.append("%s IS HARDIER" % m.name)
			if m.stats.size() > 4:
				m.stats[4] += 1
				if m.raw.size() > 0x14:
					m.raw[0x14] = m.stats[4]


## A member's record byte +0x84 (who controls him; morale for a monster), kept in ours' npc and morale and in the
## record saved: the charm makes a player character's 0xB3 (GAME.OVR 0xF0E4) and its end puts it back to 0 (0xF07E).
## Seen (Combat Chat 46, chm2): BAKSHI charmed by his own Charm Person beside THRENDER GRONE, the party won: the save
## holds +0x84 0xB3 and the charm (0x0B, power 0x21, byte +4 = 1: its handler runs at removal); after the fight
## "BAKSHI TAKES AND HIDES HIS SHARE." (an NPC's share); Dispel Magic in camp on him: the charm gone, +0x84 0.
static func set_control(m: PartyMember, v: int) -> void:
	m.npc = v
	m.morale = v
	if m.raw.size() > 0x84:
		m.raw[0x84] = v


## As the original's common add (GAME.OVR 0x2C540): the member's first record of the type (0xba:0x2199) is
## removed (0x2AF10) only when the new one lasts longer (the old one not 0) or the new one is 0; the new record
## is always appended (0x2BD3C). So an equal or shorter one is a second record (chat 83, DOSBox: CEDRIC's
## BLESS cast twice in camp leaves two [1, 6 minutes, 1] records on each member; check 218).
## A camp spell's effect, through the game's add-effect routine (Pool's GAME.OVR 0x2C540; Curse's AddEffectWithMessage,
## content game.json "add_replaces_timed": the first copy held goes first when it is timed, whatever the new time, a
## permanent one stays; Combat Chat 95's reading of Talonius' Curse fxengine.pas, read only, as combat_spells.gd
## _add_spell_effect; main chat 190). Pool: add_affect.
static func add_spell_affect(m: PartyMember, effect: int, spell: int, minutes: int, value: int) -> void:
	if str(GameData.game().get("add_replaces_timed", false)) == "raise":
		raise_affect(m, effect, spell, minutes, value)
		return
	if not GameData.game().get("add_replaces_timed", false):
		add_affect(m, effect, spell, minutes, value)
		return
	for a in m.affects:
		if int(a.effect) == effect:
			if int(a.minutes) > 0:
				m.affects.erase(a)
				ended(m, a, PackedStringArray())
			break
	m.affects.append({"effect": effect, "spell": spell, "minutes": minutes, "value": value})


## Silver Blades (game.json add_replaces_timed "raise"; Talonius' Silver Blades fxengine.pas AddEffectWithMessage, read
## only): never a second record. A held timed copy's time is raised to the new one when longer (its strength kept); a
## held permanent one is left; else the new record goes on. DOSBox (Combat Chat 181, save J's commander fight): KELVAN's
## Protection from Evil [8, 17 minutes, strength 6] cast again at caster level 15: [8, 45, 6]; again at level 6 (18):
## [8, 44, 6], IS PROTECTED, no second record. Pool appends a shorter or equal one; Curse replaces a timed one.
static func raise_affect(m: PartyMember, effect: int, spell: int, minutes: int, value: int) -> void:
	SpecialAffects.note_effect(effect)    # Silver's stale effect (special_affects.gd last_effect)
	for a in m.affects:
		if int(a.effect) == effect:
			if int(a.minutes) != 0 and minutes > int(a.minutes):
				a.minutes = minutes
			return
	m.affects.append({"effect": effect, "spell": spell, "minutes": minutes, "value": value})


static func add_affect(m: PartyMember, effect: int, spell: int, minutes: int, value: int) -> void:
	SpecialAffects.note_effect(effect)    # Silver's stale effect (special_affects.gd last_effect)
	for a in m.affects:
		if int(a.effect) == effect:
			if (int(a.minutes) > 0 and minutes > int(a.minutes)) or minutes == 0:
				m.affects.erase(a)
				ended(m, a, PackedStringArray())
			break
	m.affects.append({"effect": effect, "spell": spell, "minutes": minutes, "value": value})


## Lets `minutes` of game time pass for everyone's effects, in the original's steps of at most 10 minutes (0x240A4);
## those that run out end. A disease or its rot that runs out is renewed: the record ends and a new one goes on at
## the list's end with fresh time (_disease_runs_out). Returns the lines to show ("ROTS...").
static func pass_time(party: Array, minutes: int, rest_step := false) -> PackedStringArray:
	if OriginalBugs.on():
		return _pass_time_original(party, minutes, rest_step)
	var out := PackedStringArray()
	var left := minutes
	while left > 0:
		var step := mini(left, 10)
		left -= step
		for p in party:
			var m: PartyMember = p
			var keep: Array = []
			var ending: Array = []
			for a in m.affects:
				if int(a.minutes) == 0:
					keep.append(a)          # 0 = until removed
					continue
				a.minutes = int(a.minutes) - step
				if int(a.minutes) > 0:
					keep.append(a)
				else:
					ending.append(a)
			m.affects = keep
			for a in ending:
				_run_out(m, a, out)
	return out


## An effect whose time ran out: its end (ended), or for a disease or its rot the end handler's renewal
## (_disease_runs_out).
static func _run_out(m: PartyMember, a: Dictionary, out: PackedStringArray) -> void:
	if int(a.effect) in [SpecialAffects.DISEASE, SpecialAffects.ROT]:
		_disease_runs_out(m, a, out)
	else:
		ended(m, a, out)


## A disease (0x32) or its rot (0x39) that ran out (GAME.OVR 0xFF56 / 0xFFF4, the end handlers the clock's removal
## runs): through 0xEC7A each appends a new record of its type with fresh time (0x32: 14400 minutes, the old power;
## 0x39: 43200, a month less in the power's high nibble) by 0xB0:0x52, at the list's end; the cures set DS:0x681F
## and get no new record (the cures don't come here). The old record's overshoot is not carried (main chat 141,
## DOSBox at 3:0's inn: an 11-day REST with four members diseased, the renewed 0x32 at 14400 less the steps after
## the one it ran out in; check 547).
static func _disease_runs_out(m: PartyMember, a: Dictionary, out: PackedStringArray) -> void:
	var renewed: Dictionary = a.duplicate()
	renewed.minutes = 0
	var was := m.status
	if SpecialAffects.disease_expires(m, renewed, out):
		m.affects.append(renewed)
	elif m.status != was:
		# The rot's last month kills through 0xECB3 (status 8, "DIES ROTS AWAY"), which clears +0x10D as every kill
		# (0xED06; main chat 135). DOSBox, a 59 d 23 h 55 min rest at 3:0's inn: DORN status 8, HP 0, +0x10D 0
		# (check 551).
		if m.raw.size() > 0x10D:
			m.raw[0x10D] = 0
		kill_strip(m, out)


## The kill outside a fight (GAME.OVR 0xECB3, from the rot's last month and a slowed poison's end) runs 0x2BEF4:
## for each of the 16 types of DS:0xC14 (Combat.DOWN_STRIPS, the table a fight's fall uses too) the member's first
## record of the type is removed with its end (0x2AF10). Main chat 142, DOSBox at 3:0's inn (check 554): DORN, his rot
## in its last month, reads the Manual of Bodily Health; the rot kills him with 1445 minutes of the training left:
## the training is gone and its end ran (DIES ROTS AWAY, CON 18 -> 19); ours had kept the training.
static func kill_strip(m: PartyMember, out: PackedStringArray) -> void:
	for type in Combat.DOWN_STRIPS:
		for a in m.affects:
			if int(a.effect) == type:
				m.affects.erase(a)
				ended(m, a, out)
				break


## The original's effect clock (GAME.OVR 0x23DCD, ORIGINAL'S BUGS on: bug #17): time passes in steps of at most
## 10 minutes (0x240A4); in each, every member's list is walked from its head to the record that was last when the
## walk began (0x23F03). A record with 0 minutes is passed over; one with more minutes than the step loses the step
## (0x23F83); else it is removed (0x2AF10, its end run). After a removal the walk goes on from the head when the
## removed record's predecessor was the head (0x23FCF, the predecessor found before the removal), else from the
## record that followed it: so when the second record runs out, the first loses a step more (Combat Chat 40, DOSBox,
## Player 37's p37i1: CEDRIC's Haste ahead of his Bless and Prayer, both out in one round, lost 2 minutes, the
## others' Haste 1, and ran out a minute before theirs).
static func _pass_time_original(party: Array, minutes: int, rest_step := false) -> PackedStringArray:
	var out := PackedStringArray()
	var left := minutes
	if not rest_step:
		rest_begins(party)
	while left > 0:
		var step := mini(left, 10)
		left -= step
		for p in party:
			var m: PartyMember = p
			var id := m.get_instance_id()
			if m.affects.is_empty() or not _counted.get(id, true):
				continue
			_counted[id] = false
			var tail: Dictionary = m.affects.back()
			var i := 0
			var done := false
			while i < m.affects.size() and not done:
				var a: Dictionary = m.affects[i]
				if is_same(a, tail):
					done = true
				if int(a.minutes) == 0:
					i += 1
					continue
				if int(a.minutes) > step:
					a.minutes = int(a.minutes) - step
					_counted[id] = true
					i += 1
					continue
				a.minutes = int(a.minutes) - step
				var after_head := i == 1
				var next: Variant = m.affects[i + 1] if i + 1 < m.affects.size() else null
				m.affects.remove_at(i)
				_run_out(m, a, out)
				if after_head:
					i = 0
				elif next == null:
					i = m.affects.size()
				else:
					# The walk goes on from the record that followed (read before the removal, 0x23FA6), wherever the
					# end put it; one a kill's strip removed (kill_strip) is freed memory: the original follows it
					# and steps nothing more of the member's list in that step (main chat 142, check 554: DORN's
					# disease, after the training the rot's kill took, kept the 5 minutes of the death step; ours
					# had renewed it).
					i = -1
					for k in m.affects.size():
						if is_same(m.affects[k], next):
							i = k
							break
					if i < 0:
						done = true
						i = m.affects.size()
			for k in range(maxi(i, 0), m.affects.size()):
				if int(m.affects[k].minutes) > 0:
					_counted[id] = true
					break
	return out


## The clock's flag per member (DS:0x471D+i; bug #24): set for everyone as a call begins outside camp (0x23DD9) and
## as a REST begins (0x24AB1); in camp it carries from one step of the REST to the next (rest_step). A member without
## it is passed over (0x23E98). Each walk clears it (0x23EA9); a record that loses a step sets it (0x23F8E), as does
## one with time from where the walk ended on (0x2405A, records appended during the walk included). So a member whose
## timed records all run out in one step, what they add lying past the walk's end, is not counted again until the
## next REST. Main chat 142, DOSBox at 3:0's inn (lab check 555): ELWEN with two 0-minute records (a dwarf has four,
## the racial ones) reads the Manual of Bodily Health and RESTs 31 d 1 h: the reading ends after a day, its training is
## appended at 43200 minutes and stays there to the REST's end (CON 18; with one record, check 553, the walk starts
## again from the head and counts it: CON 19); lab check 552, DORN killed by the rot with his disease renewed in the
## same step: the 14400 minutes kept to the end of a 61-day REST.
static var _counted := {}


static func rest_begins(party: Array) -> void:
	for p in party:
		_counted[(p as Object).get_instance_id()] = true


## The cures of GAME.OVR 0x292A2 (Cure Disease's handler 0x29347, and Neutralize Poison's
## on the unpoisoned): each of effects 0x22, 0x2B (with 0x2C and 0x1F) and 0x32 (with 0x39,
## the rot) found is named cured (0x2BF6B: "<NAME> IS CURED") and removed with its partners;
## true if any was found.
static func _cure_292a2(t: PartyMember, out: PackedStringArray) -> bool:
	var cured := false
	for pair in [[0x22, []], [0x2B, [0x2C, 0x1F]], [0x32, [0x39]]]:
		if t.has_affect(pair[0]):
			cured = true
			out.append("%s IS CURED" % t.name)
			for b in t.affects.duplicate():
				if int(b.effect) == pair[0] or int(b.effect) in pair[1]:
					t.affects.erase(b)
	return cured


## Curse's cures and Neutralize Poison (SpellCureSeriousWounds 2d8 + 1, SpellCureCriticalWounds 3d8 + 3: the heal,
## then "IS FULLY HEALED" / "IS PARTIALLY HEALED" as Cure Light Wounds; SpellNeutralizePoison: nothing on the animated,
## the poisoned at 0 HP put at 1, the poison's three effects gone, "IS UNPOISONED", up and in the fight's list again;
## anyone else "IS UNAFFECTED").
static func _curse_cleric(kind: String, t: PartyMember, rng: RandomNumberGenerator,
		out: PackedStringArray) -> PackedStringArray:
	match kind:
		"cure_serious", "cure_critical", "cure_light":
			var amount := _roll(rng, 1, 8) if kind == "cure_light" else \
					(_roll(rng, 2, 8) + 1 if kind == "cure_serious" else _roll(rng, 3, 8) + 3)
			if _heal(t, amount):
				out.append("%s %s" % [t.name, "IS FULLY HEALED" if t.hp >= t.hp_max else "IS PARTIALLY HEALED"])
		"neutralize_poison":
			if t.status == PartyMember.STATUS_ANIMATED:
				return out
			if not t.has_affect(POISONED):
				out.append("%s IS UNAFFECTED" % t.name)
				return out
			if t.hp == 0:
				t.hp = 1
			for b in t.affects.duplicate():
				if int(b.effect) in [POISONED, SLOWED_POISON, POISON_TICK]:
					t.affects.erase(b)
			out.append("%s IS UNPOISONED" % t.name)
			t.status = PartyMember.STATUS_OKAY
			if t.raw.size() > 0x10D:
				t.raw[0x10D] = 1
		"heal":
			heal(t, _roll(rng, 1, 4), out)
		"raise_dead":
			_curse_raise_dead(t, out)
		"remove_curse":
			_curse_remove_curse(t, out)
	return out


## Silver Blades' Heal, its cleric's 36 and the item power 90 (game.json camp_spells "heal"; P244, Combat 216; Talonius'
## Silver Blades magic.pas SpellHeal, read only), in camp and in a fight: the four disease effects go (0x1F, 0x22, 0x2B,
## 0x2C: "IS CURED", Strength worked out again), then blindness (0x21: "IS NO LONGER BLIND") and Feeblemind's mark (68:
## "REGAINS INTELLECT", Intelligence and Wisdom again); then d4 is rolled and the target put at its maximum less that
## roll (nothing when it is already within the roll of it), "IS HEALED" whenever the status takes hit points (OKAY,
## unconscious, dying; animated too), the unconscious up again outside a fight. Ours ran Pool's id 36: nothing.
const HEAL_DISEASES := [0x1F, 0x22, 0x2B, 0x2C]
static func heal(t: PartyMember, d4: int, out: PackedStringArray, in_fight: bool = false) -> void:
	var cured := false
	for b in t.affects.duplicate():
		if int(b.effect) in HEAL_DISEASES:
			t.affects.erase(b)
			cured = true
	if cured:
		ItemPowers.curse_recalc(t, 0)
		out.append("%s IS CURED" % t.name)
	for b in t.affects:
		if int(b.effect) == 0x21:
			t.affects.erase(b)
			out.append("%s IS NO LONGER BLIND" % t.name)
			break
	var fbm = GameData.game().get("feeblemind", {})
	var fb := int(fbm.get("effect", 68)) if fbm is Dictionary else 68
	for b in t.affects:
		if (int(b.effect) & 0xFF) == fb:
			t.affects.erase(b)
			ended(t, b, out)
			out.append("%s REGAINS INTELLECT" % t.name)
			break
	var amount := 0 if t.hp + d4 > t.hp_max else t.hp_max - t.hp - d4
	if not t.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_UNCONSCIOUS,
			PartyMember.STATUS_DYING]:
		return
	t.hp = mini(t.hp + amount, t.hp_max)
	if t.status == PartyMember.STATUS_DYING:
		t.status = PartyMember.STATUS_UNCONSCIOUS
	if t.status == PartyMember.STATUS_UNCONSCIOUS and not in_fight and t.hp > 0:
		t.status = PartyMember.STATUS_OKAY
		if t.raw.size() > 0x10D:
			t.raw[0x10D] = 1
	out.append("%s IS HEALED" % t.name)


## Curse's Remove Curse outside fights, the cleric's 43 and the magic-user's 89 (one handler: Talonius' Curse magic.pas
## SpellRemoveCurse, read only; main chat 216): a Bestow Curse effect (0x24) goes ("IS UN-CURSED"); else the first
## cursed item is unreadied, its curse byte kept, an item effect over 0x7F taken off ("HAS AN ITEM UN-CURSED"). Pool's
## clears the byte and leaves it readied (check 211). Seen in DOSBox (check 844, lab `data/c216/rc`): ALWYN's 43 on
## GARRET took his cursed Shield off; NESSA's 89 found the Shield again: his cursed Banded Mail stayed readied.
## Pools (game.json remove_curse_effect 43, Combat 248; Talonius' Pools magic.pas SpellRemoveCurse and fxengine.pas
## RemoveEffectWithMessage, read only): its effect is 43, taken with "IS CURED" and then "IS UN-CURSED".
static func _curse_remove_curse(t: PartyMember, out: PackedStringArray) -> void:
	var own := int(GameData.game().get("remove_curse_effect", 0x24))
	for b in t.affects:
		if int(b.effect) == own:
			t.affects.erase(b)
			if own != 0x24:
				ended(t, b, PackedStringArray())
				out.append("%s IS CURED" % t.name)
			out.append("%s IS UN-CURSED" % t.name)
			return
	for it in t.items:
		if it.cursed:
			it.readied = false
			if it.raw.size() > 62 and it.raw[62] > 0x7F:
				ItemPowers.changed(t, it, false)
			out.append("%s HAS AN ITEM UN-CURSED" % t.name)
			return


## Curse's Raise Dead outside fights (Talonius' Curse magic.pas SpellRaiseDead, read only; main chat 213): the dead or
## animated, not an elf (the game record's race, 0x74), with a permanent CON (the record's 0x18) above 0: the first
## Animate Dead (0x20) and poison (0x37) effects go, OKAY and back in the list, permanent CON - 1 and the CON recount
## (ItemPowers.curse_recalc: the maximum HP worked out again from the rolled ones), HP 1, "IS RAISED"; anyone else
## nothing. Seen in DOSBox (check 827, lab `data/c213/rd`): GARRET, human fighter 9 dead, CON 16, 90 HP max, rolled
## 68: OKAY, CON 15, 1 of 70 HP.
static func _curse_raise_dead(t: PartyMember, out: PackedStringArray) -> void:
	var rec: PackedByteArray = t.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if rec.size() <= 0x74 or not t.status in [PartyMember.STATUS_DEAD, PartyMember.STATUS_ANIMATED] \
			or rec[0x18] == 0 or rec[0x74] == 2:
		return
	# Silver Blades' SpellRaiseDead takes off poison alone (game.json raise_dead_removes; Combat 180: its 32 is Dispel
	# Evil's touch, kept).
	for type in GameData.game().get("raise_dead_removes", [0x20, POISONED]):
		for a in t.affects:
			if int(a.effect) == int(type):
				t.affects.erase(a)
				break
	t.status = PartyMember.STATUS_OKAY
	if t.raw.size() > 0x10D:
		t.raw[0x10D] = 1
	rec[0x18] -= 1
	t.set_meta(PartyMember.GAME_RECORD_META, rec)
	ItemPowers.curse_recalc(t, 4)
	t.hp = 1
	out.append("%s IS RAISED" % t.name)


static func _heal(m: PartyMember, amount: int) -> bool:
	if not m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
		return false
	if SpecialAffects.diseased(m) and m.hp < m.hp_max:
		return false    # the original's heal (GAME.OVR 0x2C647) skips the diseased
	m.hp = mini(m.hp + amount, m.hp_max)
	if m.hp > 0:
		m.status = PartyMember.STATUS_OKAY
		if m.raw.size() > 0x10D:
			m.raw[0x10D] = 1     # back in the fight's list (main chat 134, DOSBox: DIRTEN cured: OKAY, +0x10D 1)
	return true
