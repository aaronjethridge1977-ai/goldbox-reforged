class_name PartyMember
extends RefCounted
## A combatant: a party character (CHRDATxn.SAV, 285 bytes, plus its .ITM item file) or a
## monster (a block of MONnCHA.DAX plus the same block of MONnITM.DAX). Monsters use the
## very same 285-byte record, so one model serves both sides of a fight.
##
## Record offsets (checked on the twelve shipped characters and every monster block):
##   0x00 name (length byte + text)   0x10..0x15 STR INT WIS DEX CON CHA   0x16 STR 18/xx
##   0x2D THAC0 (60-based: THAC0 = 60 - value)   0x2E race   0x2F class   0x30 age
##   0x32 max HP   0x6B attack level   0x6D..0x71 saving throws   0x72 base movement
##   0x84 morale   0x88 coins (u16 x 7)   0x96..0x9D levels   0x9E gender   0xA0 alignment
##   0xA1 attacks per round x2   0xA3/0xA4 unarmed or natural damage dice count (two attacks)
##   0xA5/0xA6 dice size   0xA7/0xA8 damage bonus
##   0xA9 base AC (60-based: AC = 60 - value)   0xAA 1 = STR bonuses apply (characters and
##   humanoids with a strength score; 0 for most monsters)   0xAC experience
##   0xB1 hit points rolled   0xB8 experience value (u16)   0xBA experience per hit point
##   (a monster is worth 0xBA x 0xB1 + 0xB8: an orc 1 x 5 + 10 = 15; checked in the lab)
##   0x102 total weight carried (cached)   0x10C status   0x11B current HP
##   0x17..0x2B spells in memory (21 spell ids, the first in the last byte)
##   0x33..0x6A spell book (56 bytes, one per spell id 1..56: 1 = known)
##   0xB2..0xB4 cleric spells per day at levels 1-3   0xB5..0xB7 magic-user spells per day
##
## Derived stats (recalculate()) follow AD&D 1st edition, which the game implements:
## STR to-hit and damage, DEX defensive adjustment, armour, shield, magic pluses, and
## movement slowed by armour and by load. Everything is kept on the game's 60-based scale
## internally and shown as ordinary AC and THAC0.
##
## The answer key: a character record also caches the values the original last worked
## out (0x110 THAC0, 0x111 AC, 0x112 AC from behind, 0x115..0x11A damage dice, 0x11C
## movement). recalculate() reproduces them exactly for all twelve shipped characters
## (CHRDATA1-6 and CHRDATJ1-6). Monster records' cached values are stale editor leftovers
## (THAC0 -91 and the like), so they can't be used to check monsters.

const RACES := ["MONSTER", "DWARF", "ELF", "GNOME", "HALF-ELF", "HALFLING", "HALF-ORC", "HUMAN"]
const CLASSES := ["CLERIC", "DRUID", "FIGHTER", "PALADIN", "RANGER", "MAGE", "THIEF", "KNIGHT",
	"CLERIC/FIGHTER", "CLERIC/FIGHTER/MAGE", "CLERIC/RANGER", "CLERIC/MAGE", "CLERIC/THIEF",
	"FIGHTER/MAGE", "FIGHTER/THIEF", "FIGHTER/MAGE/THIEF", "MAGE/THIEF"]
const ALIGNMENTS := ["LAWFUL GOOD", "LAWFUL NEUTRAL", "LAWFUL EVIL", "NEUTRAL GOOD", "TRUE NEUTRAL",
	"NEUTRAL EVIL", "CHAOTIC GOOD", "CHAOTIC NEUTRAL", "CHAOTIC EVIL"]
const MONEY_NAMES := ["COPPER", "SILVER", "ELECTRUM", "GOLD", "PLATINUM"]
## Coin values in copper (AD&D: 1 pp = 5 gp = 10 ep = 100 sp = 1000 cp).
const COIN_VALUE := [1, 10, 100, 200, 1000]
const COIN_NAMES := ["COPPER", "SILVER", "ELECTRUM", "GOLD", "PLATINUM", "GEMS", "JEWELRY"]


## A game's own coins (game.json "money"; main chat 269, Champions: SILVER COPPER BRONZE PLATINUM STEEL, 1 steel = 2
## platinum = 5 bronze = 10 copper = 50 silver, steel the price coin): the five coins' values in the smallest, Pool's
## COIN_VALUE without one.
static func coin_values() -> Array:
	return GameData.game().get("money", {}).get("values", COIN_VALUE)


## The seven names (five coins, gems, jewelry) as the screens print them.
static func coin_names() -> Array:
	return GameData.game().get("money", {}).get("names", COIN_NAMES)


## The coin prices are counted in (Pool's gold, 3; Champions' steel, 4).
static func price_coin() -> int:
	return int(GameData.game().get("money", {}).get("price_coin", 3))
const RACE_ELF := 2
## Item types an elf gets +1 to hit with: long and short swords and bows.
const ELF_WEAPONS := [36, 37, 41, 42, 43, 44]
## The polearms the item table leaves without the melee bit (0x04): the Bill-Guisarme and the Guisarme-Voulge (bug #22).
const STRENGTHLESS_POLEARMS := [5, 17]

var name := ""
var race_id := 0
var race := ""
var char_class := ""
var alignment := ""
var gender := ""
var age := 0
var stats := PackedInt32Array()     # STR INT WIS DEX CON CHA
var strength_exceptional := 0
var hp := 0
var hp_max := 0
var experience := 0
## Health, as the record stores it (0x10C): OKAY, UNCONSCIOUS (0 HP), DYING (bleeding;
## combat only), DEAD and the rest. Only an OKAY character with HP above 0 fights.
var status := 0
var weapon_ranged := false          # readied weapon reaches more than 1 square
var weapon_ranged_melee := false    # ... and can also be used hand to hand
var missile_range := 1              # squares a missile weapon reaches (its range - 1; Pools': its range)
var missile_band := 0               # the to-hit range band: (its range - 1) div 3 in every game
var missile_half_attacks := 0       # missile attacks per round x2 (2 at least)
var ammo: GameItem = null           # what each shot uses up: the arrows, the quarrels or
                                    # the thrown weapon itself (null: a sling's stones)
var missile_ready := false          # has what it needs to shoot
var class_flags := 0                # 0xB0: which item classes the character may use
var size := 0                       # 0x6C: over 0x80, or low 3 bits over 1 = large
var half_attacks_2 := 0             # 0xA2: second attack type per round x2 (claw/bite...)
var class_id := 0
var hp_rolled := 0
var xp_value := 0                   # a monster's worth: xp_per_hp x hp_rolled + xp_value
var xp_per_hp := 0
## cp, sp, ep, gp, pp, gems, jewelry
var money := PackedInt32Array([0, 0, 0, 0, 0, 0, 0])
var items: Array[GameItem] = []
var raw := PackedByteArray()
var is_monster := false

# Base values from the record (60-based where noted)
var base_thac0_60 := 40
var base_ac_60 := 50
var base_movement := 12
var half_attacks := 2
var base_damage := [1, 2, 0]        # unarmed / natural attack dice: count, size, bonus
var base_damage_2 := [0, 0, 0]      # second natural attack (claw/claw/bite monsters)
var strength_applies := true
var morale := 0
var saves := PackedInt32Array()

# Spells (see the record notes above and "Spells" below)
var spell_book := PackedByteArray()   # by id - 1: known
var memorized: Array[int] = []        # spell ids; + LEARNING while still being memorized
var spell_slots := [[0, 0, 0], [0, 0, 0]]   # [cleric, magic-user][level - 1]
var affects: Array = []               # [{effect, spell, minutes, value}]
var learn_hours := 0                  # resting: hours still to go before memorizing starts
var quick_order := 0                  # B3: SmartQuick.FREE/NOSPELL/MELEE/HOLD/HEAL (ours only, quick saves)

# Derived by recalculate()
var ac := 10
var rear_ac := 10
## The readied items' bonus to every saving throw (the original's record saveBonus, worked out by RecalcStats; main
## chat 201): recalculate() sets it, the same rule in both games (Combat Chat 115).
var item_save := 0
var thac0 := 20
var damage := [1, 2, 0]             # against small and man-sized
var damage_large := [1, 2, 0]       # against large
var movement := 12
var weapon: GameItem = null
var armor: GameItem = null
var shield: GameItem = null

# The record's cached THAC0 and AC (+0x110, +0x111, 60-based) as the original keeps them (main chat 82).
# The original works them out again only at its refresh (START.EXE 0xba:0xbb8): VIEW, READY, TRADE, DROP,
# a gem's SELL, a fight's start and end; TRAIN raises the base THAC0 (+0x2D) and leaves the cache, and a
# load keeps the save's. PARTY_STRENGTH (GAME.OVR 0x200C) reads the cache: p36h1's band at 7:26 found
# ARN's and LIRA's stale after the fighters' hall (49, not ours' 51). Ours keeps the cache equal to the
# live values (recalculate()) except while frozen: from TRAIN, or a loaded record whose cache differs,
# until refresh_cache().
var cache_frozen := false
var cache_thac0 := 0
var cache_ac := 0
var _cache_from_record := false
var weight := 0
## The load the original keeps in the record (+0x102, a word): START.EXE 0x1924 writes it when GAME.OVR asks
## for the record to be worked out again (0xBA:0xBB8 -> 0x1758, 22 sites; ours: refresh_load_word() at
## each, not in every recalculate()), the coin sites raise and lower it (GAME.OVR 0x24CC3 / 0x24CA9: raise_load /
## lower_load), payments and item purchases leave it, and the coin tests read it (0x24CDD). Read from and
## written to saves (Q28 (a), chat 63: main's part; Combat Chat 29: the sites and the tests).
var load_word := 0
## The movement the original keeps in the record (+0x11C), written with the load at the same recompute (START.EXE
## 0x1924: refresh_load_word()) and read by the encounter menu's party speeds (GAME.OVR 0x9484, FLEE) and the
## scripts' party survey [6C1B]; coin changes, payments and TRAIN leave it (Talonius' Pool v1.3: only the record's
## recompute writes it outside a fight; Player 66's MIRA kept movement 6 and load 1174 after her training fee and a
## rest, and READY made them 12 and 144: main chat 164). A loaded record keeps the save's, 0 too; a member with no
## record yet reads the live movement.
var cache_move := 0
var move_cached := false
var _armor_move := 12          # recalculate()'s movement before the load's limit (the readied armour's step)


## The game's own record as a member was loaded, when the game's differs from the engine's (RecordMap): its fields the
## engine doesn't model go back into the save as they came (main chat 182).
const GAME_RECORD_META := "game_record"


static func load_files(sav_path: String, itm_path: String) -> PartyMember:
	sav_path = GameData.real_path(sav_path)
	itm_path = GameData.real_path(itm_path)
	var d := FileAccess.get_file_as_bytes(sav_path)
	var raw := PackedByteArray()
	if RecordMap.active():
		# Another game's record (Curse's 422 bytes, its items in .SWG) moved into the engine's (main chat 181).
		if d.size() < RecordMap.game_size():
			return null
		raw = d.slice(0, RecordMap.game_size())
		d = RecordMap.to_engine(d)
		itm_path = GameData.real_path(itm_path.get_basename() + "." + RecordMap.items_extension())
	if d.size() < 285:
		return null
	var item_data := PackedByteArray()
	if FileAccess.file_exists(itm_path):
		item_data = FileAccess.get_file_as_bytes(itm_path)
	var m := from_bytes(d, item_data)
	if m != null and not raw.is_empty():
		m.set_meta(GAME_RECORD_META, raw)    # saved back under the engine's fields (OriginalSave, main chat 182)
		m.memorized_from_game(raw)
	if m != null:
		m.raise_highest()     # a character joining the party: the recount (0x1F55A)
		# Chat 31 (Player 5): who controls a character (the scripts' 0x6BB8: 128 + morale / 2 for an NPC, 0 a
		# player character). An original's save loaded without it made DIRTEN a player character (the finale's
		# vote asked him). Chat 102: the record's 0x84, not 0xB8 (GAME.OVR 0x7D10: the window's read of 0xB8
		# returns +0x84, ADD_NPC writes +0x84; 0xB8 is the monster record's experience value: the shipped
		# DIRTEN 150 by chance, a hired SWORDSMAN 35, who came back a player character).
		m.npc = d[0x84]
	var spc_path := GameData.real_path(sav_path.get_basename() + "." + RecordMap.effects_extension())
	if m != null and FileAccess.file_exists(spc_path):
		SpecialAffects.add_records(m, FileAccess.get_file_as_bytes(spc_path))
	ItemPowers.repair_slipped_strength(m)    # P216: the Pool import's slipped Strength byte (ORIGINAL'S BUGS off)
	return m


## Lab dice (TpDice): icon colours the original drew as the script's LOAD_MON loaded the
## record (GAME.OVR 0x1EF8B under the LOAD_MON handler, before a TREASURE's random items and
## the fight), by monster id, oldest first; load_monster takes them instead of drawing.
static var colours_drawn := {}
## Play's icon-colour d6s (load_monster): their own generator, apart from the game's dice.
static var _colour_rng := RandomNumberGenerator.new()


## Whether loading a monster record draws its five icon colours (content/<game>/game.json "monster_colour_dice"; Pool
## true, GAME.OVR 0x1EF8B; Curse false: its LoadCreatureData keeps the record's own size and colours and draws no dice,
## Talonius' Curse, read only; Combat Chats 92-93, h5's stream; main chat 186).
static func monster_colours() -> bool:
	return bool(GameData.game().get("monster_colour_dice", true))


## LOAD_MON's draws: five d6 for the record's colours (lab dice only, as load_monster's).
static func draw_colours(id: int) -> void:
	if not TpDice.on or not monster_colours():
		return
	var five := []
	for k in 5:
		five.append(TpDice.random(6, "monster colour") + 1)
	if not colours_drawn.has(id):
		colours_drawn[id] = []
	colours_drawn[id].append(five)


## A monster: block `id` of MON<file_no>CHA.DAX, with its items from MON<file_no>ITM.DAX.
## Main chat 258 (Talonius' Silver Blades saveload.pas, read only; the shipped files: MON1 only, 439-byte records, the
## items 63 bytes): a game.json "monster_file" is the one file whatever the disk (Silver Blades: 1; ours took
## MON<disk>, so a fight on disks 2-3 had no monsters), and "monster_item_size" its items' size (Silver Blades' saves
## hold 67-byte items, its MON1ITM Curse's 63: ours read them at 67, a BC VETERAN's four items as garbage).
static func load_monster(game_path: String, file_no: int, id: int) -> PartyMember:
	var fixed := int(GameData.game().get("monster_file", 0))
	if fixed > 0:
		file_no = fixed
	var cha := DaxFile.open(game_path.path_join("MON%dCHA.DAX" % file_no))
	if cha == null or not cha.blocks.has(id):
		return null
	var item_data := PackedByteArray()
	var itm_path := game_path.path_join("MON%dITM.DAX" % file_no)
	if GameData.exists(itm_path):
		var itm := DaxFile.open(itm_path)
		if itm and itm.blocks.has(id):
			item_data = itm.blocks[id]
	var def_size := int(GameData.game().get("monster_item_def", 0))
	if def_size > 0 and not item_data.is_empty():
		# Pools' MON1ITM holds each item's definition alone (17 bytes: type, name ids, plus ... special), copied into the
		# item record after its name (Talonius' Pools saveload.pas LoadCreatureData, read only): here at byte 46 of an
		# empty 63-byte item, so the name is built from the ids (Combat 251: ours read them as 63-byte items, and a
		# ZHENTIL WARRIOR had no weapon and AC 7; the original AC -3 and LONG SWORD).
		var full := PackedByteArray()
		var i := 0
		while i + def_size <= item_data.size():
			var rec := PackedByteArray()
			rec.resize(GameItem.SIZE - def_size)
			rec.append_array(item_data.slice(i, i + def_size))
			full.append_array(rec)
			i += def_size
		item_data = full
	var block: PackedByteArray = cha.blocks[id]
	var game_raw := PackedByteArray()
	if RecordMap.active() and block.size() >= RecordMap.game_size():
		# Another game's monster record (Curse's MON<n>CHA blocks are its 422-byte records) moved into the engine's,
		# as a saved member's is (Combat Chat 91: ours read Curse's monsters at Pool's offsets: MOGION 8 HP, a
		# SHAMBLING MOUND 4, a BIT O' MOANDER 8, where MON3CHA 24-26 hold 60, 65 and 140 at Curse's 0x78/0x1A4).
		game_raw = block.slice(0, RecordMap.game_size())
		block = RecordMap.to_engine(block)
	var m := from_bytes(block, item_data, int(GameData.game().get("monster_item_size", 0)))
	if m and not game_raw.is_empty():
		m.set_meta(GAME_RECORD_META, game_raw)
		m.memorized_from_game(game_raw)
	if m and monster_colours():
		# As GAME.OVR loads a monster record (0x1EF8B, side chat 2): 0xC0 from the race (1,
		# 3, 5: 1; 2, 4, 6, 7: 2), then five icon colours, each (d6 + 8) * 16 + the same d6,
		# in 0xC1-0xC3 and 0xC5-0xC6, 0xC4 = 0xC4. ADD_NPC loads its record so (0x1F248 ->
		# 0x1EEAA), so a joined NPC's combat figure is CHEAD/CBODY at that size in those colours
		# (Combat Chat 67, P126: SKULLCRUSHER, MON4CHA 27, holds size 0 and colours 1-7 with no
		# bright twins: ours drew him small and dark; the original's saves c114 sSk and c102 o369
		# hold 2 and D5 91 91 C4 C4 D5). In play the d6s come from their own generator, so the
		# game's dice stream is unchanged; lab dice take the traced ones.
		var race: int = m.raw[0x2E]
		if race in [1, 3, 5]:
			m.raw[0xC0] = 1
		elif race in [2, 4, 6, 7]:
			m.raw[0xC0] = 2
		var drawn: Array = colours_drawn[id].pop_front() if TpDice.on and not colours_drawn.get(id, []).is_empty() else []
		var j := 0
		for k in [0xC1, 0xC2, 0xC3, 0xC5, 0xC6]:
			var r: int
			if j < drawn.size():
				r = drawn[j]
			elif TpDice.on:
				r = TpDice.random(6, "monster colour") + 1
			else:
				r = _colour_rng.randi_range(1, 6)
			j += 1
			m.raw[k] = ((r + 8) * 16 + r) & 0xFF
			if k == 0xC3:
				m.raw[0xC4] = 0xC4
	if m:
		m.is_monster = true
		m.affects.clear()
		var spc_path := game_path.path_join("MON%dSPC.DAX" % file_no)
		var spc := DaxFile.open(spc_path) if GameData.exists(spc_path) else null
		if spc and spc.blocks.has(id):
			SpecialAffects.add_records(m, spc.blocks[id])
		var names := ItemNames.shared(game_path)
		for it in m.items:
			if it.name == "":
				it.name = names.name_of(it)
	return m


static func from_bytes(d: PackedByteArray, item_data: PackedByteArray, item_stride := 0) -> PartyMember:
	if d.size() < 285:
		return null
	var m := PartyMember.new()
	m.raw = d
	m._cache_from_record = true
	if d[0x84] >= 128 and d[0xC0] == 0 and d[0x2E] >= 1 and d[0x2E] <= 7 and d.slice(0xC1, 0xC7) == PackedByteArray([1, 2, 3, 4, 6, 7]):
		# An NPC joined in ours before Combat Chat 67 kept its monster record's icon bytes (P126: size 0, colours
		# 01 02 03 04 06 07); the original's ADD_NPC always draws them anew, so no record of the original's holds that
		# (its shipped DIRTEN holds size 0 and colours 0, drawn so: the gate's checks): draw them now, as the join would.
		m.raw[0xC0] = 1 if d[0x2E] in [1, 3, 5] else 2
		for k in [0xC1, 0xC2, 0xC3, 0xC5, 0xC6]:
			var r := _colour_rng.randi_range(1, 6)
			m.raw[k] = ((r + 8) * 16 + r) & 0xFF
		m.raw[0xC4] = 0xC4
	m.name = d.slice(1, 1 + mini(d[0], 15)).get_string_from_ascii()
	# Champions keeps the name as the record has it, a trailing space too (game.json name_keeps_spaces; Combat 186's
	# request, DOSBox: LUNA TICK's camp CAST title "LUNA TICK 'S SPELLS IN MEMORY" from the record's 'luna tick ').
	if not bool(GameData.game().get("name_keeps_spaces", false)):
		m.name = m.name.strip_edges()
	m.race_id = d[0x2E]
	m.race = RACES[d[0x2E]] if d[0x2E] < RACES.size() else "?"
	m.class_id = d[0x2F]
	m.char_class = CLASSES[d[0x2F]] if d[0x2F] < CLASSES.size() else "?"
	# A word, as the creation writes it (CreationRules.start_record): Champions' elves are 290 and more (main chat 274, DOSBox,
	# the Player's p387 save I: BOO BEGONE 290 YEARS; ours showed the low byte, 34).
	m.age = d.decode_u16(0x30)
	m.alignment = ALIGNMENTS[d[0xA0]] if d[0xA0] < ALIGNMENTS.size() else "?"
	m.gender = "FEMALE" if d[0x9E] & 1 else "MALE"
	m.stats = PackedInt32Array([d[0x10], d[0x11], d[0x12], d[0x13], d[0x14], d[0x15]])
	m.strength_exceptional = d[0x16]
	m.hp_max = d[0x32]
	m.hp = d[0x11B]
	m.load_word = d.decode_u16(0x102)
	if d.size() > 0x11C:     # the save's byte as it is, 0 too (checks 587, 592: a made start's 0 kept to the end)
		m.cache_move = d[0x11C]
		m.move_cached = true
	m.experience = d.decode_u32(0xAC)
	m.status = d[0x10C]
	m.class_flags = d[0xB0]
	m.size = d[0x6C]
	m.half_attacks_2 = d[0xA2]
	m.hp_rolled = d[0xB1]
	# Unsigned in every game (Talonius' Pool, Curse, Silver and Pools types.pas: xpAward a Word, read only): Pools'
	# TANETAL (MON1CHA 14) is worth 44000; read signed, -21536 (Combat 256; main 328's tn6: 24580 each, ours 9094).
	m.xp_value = d.decode_u16(0xB8)
	m.xp_per_hp = d[0xBA]
	for i in 7:
		m.money[i] = d.decode_u16(0x88 + i * 2)
	m.base_thac0_60 = d[0x2D]
	m.base_ac_60 = d[0xA9]
	m.base_movement = d[0x72]
	m.half_attacks = d[0xA1]
	m.base_damage = [d[0xA3], d[0xA5], _signed(d[0xA7])]
	m.base_damage_2 = [d[0xA4], d[0xA6], _signed(d[0xA8])]
	m.strength_applies = d[0xAA] != 0
	m.morale = d[0x84]
	m.saves = PackedInt32Array([d[0x6D], d[0x6E], d[0x6F], d[0x70], d[0x71]])
	m.spell_book = d.slice(0x33, 0x6B)
	# A spell still to be memorized carries 0x80 (chat 83, DOSBox: ELWEN's MEMORIZE saved before a rest:
	# 129 for BLESS, 143 for MAGIC MISSILE); ours keeps it as id + LEARNING.
	for i in range(0x2B, 0x16, -1):
		if d[i] > 0:
			m.memorized.append((d[i] & 0x7F) + LEARNING if d[i] & 0x80 else d[i])
	m.spell_slots = [[d[0xB2], d[0xB3], d[0xB4]], [d[0xB5], d[0xB6], d[0xB7]]]
	if not item_data.is_empty():
		m.items = GameItem.list_from(item_data, item_stride if item_stride > 0 else RecordMap.item_size())
	m.thac0 = 60 - m.base_thac0_60
	m.ac = 60 - m.base_ac_60
	m.rear_ac = m.ac + 2
	m.damage = m.base_damage.duplicate()
	m.damage_large = m.base_damage.duplicate()
	m.movement = m.base_movement
	m._armor_move = m.base_movement
	# Racial abilities are standing effects, as character creation gives them. Pools (game.json racial_from_save; main
	# chat 303): the save's .EFX is the whole list, as the original's load reads it (an NPC dwarf of the Player's saves
	# holds 26 and 47 and no 97; ours gave him 97 and wrote it back).
	if not bool(GameData.game().get("racial_from_save", false)):
		SpecialAffects.add(m, SpecialAffects.racial(m.race_id))
	return m


## The readied weapon (slot 0), or null.
func readied_weapon(types: ItemTypes) -> GameItem:
	for it in items:
		if it.readied and types != null and types.slot(it.type) == ItemTypes.SLOT_WEAPON:
			return it
	return null


## An independent copy (for several monsters of one kind).
## Chat 33: the record is duplicated: a Packed array assigned in Godot 4 is the same array
## (from_bytes keeps it), so a copy's record writes went into the original's. The bot's
## branch explorer forks the script VM with cloned members; its tries of JOIN TYRANTHRAXUS
## (5:7 0xA771, side byte 0x10C -> record 0x10E) turned the real ARN, BRAM and CEDRIC against
## the party in every full run's Tyranthraxus fight; the arena's ROLF set the duelist's 0x84.
func clone() -> PartyMember:
	var m := from_bytes(raw.duplicate(), PackedByteArray())
	# The game's own record goes too (Combat Chat 112): a fight's second and later monsters of a kind are clones of
	# the first, and Curse's type flags (the ranger's damage, the dwarf's and gnome's to-hit) live only there.
	if has_meta(GAME_RECORD_META):
		m.set_meta(GAME_RECORD_META, (get_meta(GAME_RECORD_META) as PackedByteArray).duplicate())
	m.is_monster = is_monster
	m.hp = hp
	m.status = status
	m.experience = experience
	m.load_word = load_word
	m.cache_move = cache_move
	m.move_cached = move_cached
	m.money = money.duplicate()
	m.memorized = memorized.duplicate()
	m.affects = affects.duplicate(true)
	m.spell_book = spell_book.duplicate()
	m.npc = npc
	m.cache_frozen = cache_frozen
	m.cache_thac0 = cache_thac0
	m.cache_ac = cache_ac
	m._cache_from_record = _cache_from_record
	for it in items:
		var c := GameItem.from_record(it.to_record())
		c.name = it.name
		m.items.append(c)
	return m


const STATUS_OKAY := 0
## Missile weapons, as the original handles them: a thrown weapon (darts, axes, spears)
## is its own ammunition; a bow needs readied arrows and a crossbow readied quarrels (their
## plus adds to hit and damage); a sling needs nothing. A missile weapon reaches its range
## less 1 and attacks per round from the ITEMS table (darts 3, bows 2), never more than
## the ammunition left.
func _missiles(types: ItemTypes) -> void:
	ammo = null
	missile_ready = false
	missile_range = 1
	missile_band = 0
	missile_half_attacks = 0
	if weapon == null or not weapon_ranged:
		return
	var f := types.flags(weapon.type)
	# Pools of Darkness reaches the ITEMS range itself, Pool, Curse and Silver one less; the to-hit band is
	# (range - 1) div 3 in all four (Talonius' Pools cbtacts.pas CombatAimMenu effRange and combatai.pas
	# weaponRange, Silver and Curse effRange := range - 1, read only; DOSBox Combat 285 pd o_tt3 k60 / k68:
	# TOMAS's ITEMS type 6, range 5, offered TARGET at a WALKING TREE at RANGE = 5): game.json missile_full_range.
	var full := types.range_squares(weapon.type)
	missile_range = maxi(full - (0 if GameData.game().get("missile_full_range", false) else 1), 1)
	missile_band = maxi(full - 1, 1) / 3
	missile_half_attacks = maxi(types.half_attacks(weapon.type), 2)
	if f & ItemTypes.FLAG_THROWN:
		ammo = weapon
	elif f & ItemTypes.FLAG_LAUNCHER:
		var want := ItemTypes.ammo_for(f)
		if want.is_empty():
			missile_ready = true      # a sling
			return
		for it in items:
			if it.readied and it.type in want:
				ammo = it
				break
	missile_ready = ammo != null


## Shots left with the readied missile weapon (a big number for a sling).
func shots_left() -> int:
	if not missile_ready:
		return 0
	if ammo == null:
		return 99
	return maxi(ammo.count, 1)


## Uses up one shot. Returns the item if it is now gone (thrown or used up). The attack then works the attacker's
## record out again (Talonius' Pool v1.3 CombatAttack: RecalcStats after the quantity drops; main chat 164: DARKSTAR's
## darts thrown in his last turn left ours' cached load 48 after check 613's fight, the original's 38, his coins).
func use_shot() -> GameItem:
	if ammo == null:
		return null
	if ammo.count > 1:
		ammo.count -= 1
		refresh_load_word()
		return null
	items.erase(ammo)
	var gone := ammo
	ammo = null
	refresh_load_word()
	return gone


# --- Spells -------------------------------------------------------------------------------
# As the original does it (rules as documented by Pilgrim's reconstruction; screens and
# timings checked in the lab, save J: Brother Sean memorized Resist Cold in 4 hours 15
# minutes, the rest time MAGIC's REST offered):
# - The spells per day at each level are kept in the record (set when a level is gained).
# - MEMORIZE picks spells from the book into free slots; they wait, marked "*", until the
#   party rests. Resting to memorize takes 4 hours (6 if any is above 2nd level), then 15
#   minutes per spell level, one spell after another ("<NAME> HAS MEMORIZED <SPELL>").
# - Casting removes the spell from memory.
const LEARNING := 0x100
const LEVEL_INDEX := [0, 5]        # record levels (0x96..) of cleric and magic-user


func class_level(spell_class: int) -> int:
	if raw.size() < 0x9E or spell_class < 0 or spell_class > 1:
		return 0
	return raw[0x96 + LEVEL_INDEX[spell_class]]


## The caster's level for a spell (the original's spellMaxTargetCount): its cleric or
## magic-user level, or a paladin's level - 8; 6 for anyone who casts no spells (items).
func caster_level(table: SpellTable, id: int) -> int:
	# START.EXE 0xba:0x26c2 (chat 80, check 186): the item spells (class 2, ids 57-67: Speed, Giant
	# Strength, Healing...) are cast at a fixed 12, whoever uses the item (DOSBox: LIRA, magic-user 1,
	# drinks a Potion of Speed in camp: haste with power 12).
	if str(GameData.game().get("curse_caster_level", false)) == "silver":
		return _silver_caster_level(table, id)
	if GameData.game().get("curse_caster_level", false):
		return _curse_caster_level(table, id)
	if table.spell_class(id) == SpellTable.MONSTER:
		return 12
	var cl := class_level(0)
	var mu := class_level(1)
	var paladin: int = raw[0x99] if raw.size() > 0x99 else 0
	var ranger: int = raw[0x9A] if raw.size() > 0x9A else 0
	if cl == 0 and mu == 0 and paladin < 9 and ranger < 8:
		return 6
	match table.spell_class(id):
		SpellTable.CLERIC:
			return maxi(cl, paladin - 8)
		SpellTable.MAGE:
			return mu
	return 6


## Curse's caster level (game.json curse_caster_level; Talonius' Curse charhlp.pas GetCasterLevel and classcal.pas
## EarlierClassActive / CurrentDualClassLevel, read only; Combat Chat 103 for main's 14:57): no cleric or magic-user
## level, paladin under 9 and ranger under 8: 6, whatever the list (an item's special spell too, where Pool gives 12).
## Else a list's class level plus its old (dual-class) level when the earlier class is active (a human whose first
## current class level is over the level at the change): cleric list the better of cleric and paladin - 8, druid list
## ranger - 7 (not below 0), magic-user list the better of magic-user and ranger - 8, the special list 12. The old
## levels and the level at the change have no place in the engine's record: read from the game's own (record +0x111,
## +0xE6, race +0x74, human 7).
func _curse_caster_level(table: SpellTable, id: int) -> int:
	var cur: Array[int] = []
	for k in 8:
		cur.append(raw[0x96 + k] if raw.size() > 0x96 + k else 0)
	if cur[0] == 0 and cur[5] == 0 and cur[3] < 9 and cur[4] < 8:
		return 6
	var old: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
	var g: PackedByteArray = get_meta(GAME_RECORD_META, PackedByteArray())
	if g.size() > 0x118 and g[0x74] == 7:
		var i := 0
		while i < 7 and cur[i] == 0:
			i += 1
		if cur[i] > _signed(g[0xE6]):
			for k in 8:
				old[k] = _signed(g[0x111 + k])
	match table.spell_class(id):
		SpellTable.CLERIC:
			return maxi(cur[0] + old[0], cur[3] + old[3] - 8)
		SpellTable.DRUID:
			return maxi(cur[4] + old[4] - 7, 0)
		SpellTable.MAGE:
			return maxi(cur[5] + old[5], cur[4] + old[4] - 8)
		SpellTable.MONSTER:
			return 12
	return 6


## Silver Blades' caster level (game.json curse_caster_level "silver"; Talonius' Silver Blades charhlp.pas
## GetCasterLevel, read only): as Curse's, but the no-levels test has no paladin clause (no cleric or magic-user level
## and ranger under 8: 6, whatever the paladin level) and the cleric list takes the paladin level whole (no - 8). The old
## (dual-class) levels and the level at the change from the game record (class_rules). DOSBox (Combat Chat 181, save
## J's commander fight, ALWYN's Protection from Evil, its effect's strength byte): cleric 10 / paladin 15 poked: 15;
## cleric 0 / paladin 15: 6 (18 rounds). Pool's rule gave 10 and 7.
func _silver_caster_level(table: SpellTable, id: int) -> int:
	var cur: Array[int] = []
	for k in 8:
		cur.append(raw[0x96 + k] if raw.size() > 0x96 + k else 0)
	if cur[0] == 0 and cur[5] == 0 and cur[4] < 8:
		return 6
	var act := CurseTraining.earlier(self)
	var lv := func(k: int) -> int: return cur[k] + CurseTraining.old_level(self, k) * act
	match table.spell_class(id):
		SpellTable.CLERIC:
			return maxi(lv.call(0), lv.call(3))
		SpellTable.DRUID:
			return maxi(lv.call(4) - 7, 0)
		SpellTable.MAGE:
			return maxi(lv.call(5), lv.call(4) - 8)
		SpellTable.MONSTER:
			return 12
	return 6


func knows(id: int) -> bool:
	if id > spell_book.size():
		# Curse's spells past the engine's 56 (its 4th and 5th levels: 58-100) are known in the game record's own list
		# (record.json "spells known": 100 bytes from 0x79; main chat 205).
		var g: PackedByteArray = get_meta(GAME_RECORD_META, PackedByteArray())
		var kl := _known_list()
		var at := kl.x + id - 1
		return id <= kl.y and at < g.size() and g[at] != 0
	return id > 0 and spell_book[id - 1] != 0


## The game record's known-spell bytes: Curse's 100 from 0x79; Silver Blades' 117 from class_rules known_at (main
## chat 257); a game's own (game.json "spells_known": Champions' 107 from 0x63, main chat 271).
static func _known_list() -> Vector2i:
	var sk: Dictionary = GameData.game().get("spells_known", {})
	if not sk.is_empty():
		return Vector2i(String(sk.get("at", "0x79")).hex_to_int(), int(sk.get("count", 100)))
	if SilverRules.active():
		return Vector2i(SilverRules._hex("known_at", 0x71), int(SilverRules.cfg().get("spell_count", 117)))
	return Vector2i(0x79, 100)


## The highest spell level a caster can hold slots at: 3 (Pool), 5 in a game whose record keeps five (Curse's
## training slot_levels; main chat 205: P169's film, TOMAS's CAN MEMORIZE 6 6 3 2 1).
func top_level() -> int:
	if _wiz_slots():
		# Death Knights: the highest level the member's .WIZ holds a cleric or magic-user slot at (Combat 217).
		var top := 1
		for c in 2:
			for l in range(1, 9):
				if slots(c, l) > 0:
					top = maxi(top, l)
		return top
	var ss: Dictionary = GameData.game().get("spell_slots", {})
	if not ss.is_empty():
		return int(ss.get("levels", 3))
	var n := int(GameData.game().get("training", {}).get("slot_levels", 3))
	return n if n > 3 and get_meta(GAME_RECORD_META, PackedByteArray()).size() >= 0x12D + 15 else 3


## Spell slots of `spell_class` (0 cleric, 1 magic-user) at `level`: levels 1-3 the engine's, 4-5 the game record's
## (Curse's three lists of five from 0x12D: cleric, druid, magic-user; class_change spell_slots_at); Silver Blades' 4-7
## from its four lists of seven at 0x132, the magic-user's the fourth (game.json spell_slots).
func slots(spell_class: int, level: int) -> int:
	if spell_class == 3 and level >= 1:
		return _druid_slots(level)
	if spell_class < 0 or spell_class > 1 or level < 1:
		return 0
	if _wiz_slots():
		# Death Knights keeps the slot counts in the member's .WIZ (game.json spells_file slots_at, slots_stride,
		# slot_lists: four lists of eight from 0xBC, the cleric's the first, the magic-user's the fourth; Combat 211,
		# the Coach's B: BAND AIDA's cleric 5 5 4 3, MOONSHINE's magic-user at 0xD4 4 3 2 1; camp_fix.gd reads the
		# same). Combat 217: before, the record's Pool slots (none), so camp MEMORIZE opened nothing.
		var sf: Dictionary = GameData.game().get("spells_file", {})
		var w: PackedByteArray = get_meta("spells_file", PackedByteArray())
		var stride := int(sf.get("slots_stride", 8))
		var at := String(sf.slots_at).hex_to_int() + int((sf.get("slot_lists", [0, 3]) as Array)[spell_class]) * stride \
				+ level - 1
		return w[at] if level <= stride and at < w.size() else 0
	if level <= 3:
		return int(spell_slots[spell_class][level - 1]) if spell_class < spell_slots.size() else 0
	if level > top_level():
		return 0
	var g: PackedByteArray = get_meta(GAME_RECORD_META, PackedByteArray())
	var at := 0x12D + (0 if spell_class == 0 else 10) + level - 1
	var ss: Dictionary = GameData.game().get("spell_slots", {})
	if not ss.is_empty():
		# Silver Blades: its own lists (game.json spell_slots; Combat 158, NESSA's record in main 257's bundle save).
		at = String(ss.at).hex_to_int() + int(ss.lists[spell_class]) * int(ss.list_size) + level - 1
	return g[at] if at < g.size() else 0


## The druid's slots (the engine's spell class 3) at `level`: Pools keeps a druid list between the cleric's and the
## magic-user's (game.json spell_slots "druid", the list's index; Combat 242's request, board 2026-12-26 21:07: the
## original's KELVAN, a ranger, shows DRUID : 0  0 and lists his druid spells; Talonius' Pools types.pas spellSlots and
## camp.pas DisplaySpellSlots, read only). Every level from the game record; 0 in a game without the list.
func _druid_slots(level: int) -> int:
	var ss: Dictionary = GameData.game().get("spell_slots", {})
	if not ss.has("druid") or level > top_level():
		return 0
	var g: PackedByteArray = get_meta(GAME_RECORD_META, PackedByteArray())
	var at := String(ss.at).hex_to_int() + int(ss.druid) * int(ss.list_size) + level - 1
	return g[at] if at < g.size() else 0


## The spell classes a member can hold slots in: cleric and magic-user, and the druid where the game keeps its list.
static func slot_classes() -> Array[int]:
	var out: Array[int] = [0, 1]
	if (GameData.game().get("spell_slots", {}) as Dictionary).has("druid"):
		out.append(3)
	return out


## Death Knights: the slot counts are the .WIZ's (game.json spells_file slots_at) for a member that has the file.
func _wiz_slots() -> bool:
	return GameData.game().get("spells_file", {}).has("slots_at") and has_meta("spells_file")


## How many spells the record holds: Pool's 21, Curse's 84 (RecordMap's packed list).
static func memory_size() -> int:
	var pf := RecordMap.packed_field()
	return int(pf[1]) if not pf.is_empty() else 21


func ready_spells() -> Array[int]:
	var out: Array[int] = []
	for s in memorized:
		if s < LEARNING:
			out.append(s)
	return out


## SCRIBE: magic-user spells on this member's scrolls marked for copying into the spell
## book (the original sets bit 7 of the scroll's spell byte, record bytes 60..62). Resting
## copies them after any memorizing, a spell at a time ("<NAME> HAS SCRIBED <SPELL>").
const READ_MAGIC := 18


## A scroll: its type's slot is 11-13 (GAME.OVR 0x2A255). Every SCRIBE path asks it first (REST's time
## 0x17831, the rest's copying 0x247EE, SCRIBE's list 0x184BE): other items' bytes 60-62 hold other
## things (Player 18: LIRA's Cloak, byte 62 = 0x85, made ours offer 4:15 at the inn; the original 0:00).
static func is_scroll(it: GameItem) -> bool:
	# Silver Blades tells a scroll by its kind (game.json scroll_types: 39, 40 and a bundle's 73; Talonius' Silver Blades
	# magic.pas ItemReadable, read only; main chat 257): its ITEMS file gives scrolls slot 10, not Pool's and Curse's 11-13.
	var kinds: Array = GameData.game().get("scroll_types", [])
	if not kinds.is_empty():
		return float(it.type) in kinds
	var t: ItemTypes = CharacterSheet.types
	if t == null:
		return true
	var s := t.slot(it.type)
	return s >= 11 and s <= 13


## The spells marked for scribing: each scroll's, and each scroll's of a Silver Blades bundle (kind 73; its scrolls kept
## whole in the item's GameItem.BUNDLE_META: camp.pas CampSpellPrepTime counts every sub-record's marks, read only; DOSBox,
## main chat 257: NESSA's BUNDLE OF 3 SCROLLS with DISINTEGRATE and DELAYED BLAST FIREBALL marked, REST TIME 00:09:15).
func scribe_pending() -> Array[int]:
	var out: Array[int] = []
	for it in items:
		var inner: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
		if it.type == 73 and not inner.is_empty():
			var stride := RecordMap.item_size()
			for o in range(0, inner.size() - stride + 1, stride):
				for k in [60, 61, 62]:
					if inner[o + k] > 0x80:
						out.append(inner[o + k] & 0x7F)
			continue
		if not is_scroll(it):
			continue
		for k in [60, 61, 62]:
			if it.raw.size() > k and it.raw[k] > 0x80:
				out.append(it.raw[k] & 0x7F)
	return out


## Copies the first marked scroll spell into the book and spends it from the scroll
## (spend_scroll_spell). Returns the spell id (0 if none was marked).
func scribe_next() -> int:
	for it in items.duplicate():
		var inner: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
		if it.type == 73 and not inner.is_empty():
			var stride := RecordMap.item_size()
			for o in range(0, inner.size() - stride + 1, stride):
				for k in [60, 61, 62]:
					if inner[o + k] > 0x80:
						var bid: int = inner[o + k] & 0x7F
						learn_spell(bid)
						spend_bundle_spell(it, bid)
						return bid
			continue
		if not is_scroll(it):
			continue
		for k in [60, 61, 62]:
			if it.raw.size() > k and it.raw[k] > 0x80:
				var id: int = it.raw[k] & 0x7F
				it.raw[k] = id       # unmarked (spend_scroll_spell empties the spell's last slot)
				it.raw[53] = 0       # the scroll has been read (lab: "MAGIC USER SCROLL WITH 2 SPELLS" after)
				learn_spell(id)      # Curse's spells past the engine's book into the game record's list
				spend_scroll_spell(it, id)
				return id
	return 0


## A scroll gives up a spell (GAME.OVR 0x2A2A2): the last of its bytes 60-62 holding the spell
## is emptied, its name word 48 ("WITH n SPELLS": 212, 211, 210) counts one down, and below 210
## the scroll is gone, whatever its slots still hold (lab, chat 76: SCRIBE from a 211 scroll
## leaves it 210 with the other spell; a 210 scroll is gone; a 212 scroll with one spell stays,
## 211 and empty).
func spend_scroll_spell(it: GameItem, id: int) -> void:
	var slot := 0
	for k in [60, 61, 62]:
		if it.raw.size() > k and it.raw[k] & 0x7F == id:
			slot = k
	if slot == 0:
		return
	it.raw[slot] = 0
	var sc := _scroll_count()
	it.raw[sc.x] = (it.raw[sc.x] + 255) & 0xFF
	if it.raw[sc.x] < sc.y:
		items.erase(it)
	else:
		it.name = ""           # named again from its words (ItemNames): one spell fewer


## The scroll's spell-count name word and the least value a scroll keeps: Pool's and Curse's word 2 (byte 48, 210);
## Silver Blades' word 1 (byte 47, 100: game.json scroll_count; main chat 257, Talonius' Silver Blades magic.pas
## RemoveSpellFromScroll, read only).
static func _scroll_count() -> Vector2i:
	var sc: Dictionary = GameData.game().get("scroll_count", {})
	return Vector2i(int(sc.get("at", 48)), int(sc.get("least", 210)))


## A Silver Blades bundle gives up a spell (magic.pas RemoveSpellFromScroll, read only): the first of its scrolls holding
## the spell (marked or not) loses its last slot holding it and counts one down (scroll_count); a scroll below the least
## leaves the bundle, whose count (byte 57) drops; a bundle left with one scroll becomes that scroll.
func spend_bundle_spell(it: GameItem, id: int) -> void:
	var inner: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
	var stride := RecordMap.item_size()
	var sc := _scroll_count()
	for o in range(0, inner.size() - stride + 1, stride):
		var slot := 0
		for k in [60, 61, 62]:
			if inner[o + k] & 0x7F == id:
				slot = k
		if slot == 0:
			continue
		inner[o + slot] = 0
		inner[o + sc.x] = (inner[o + sc.x] + 255) & 0xFF
		if inner[o + sc.x] < sc.y:
			inner = inner.slice(0, o) + inner.slice(o + stride)
			it.raw[57] = maxi(it.raw[57] - 1, 0)
			it.count = it.raw[57]
		if inner.size() <= stride and inner.size() >= GameItem.SIZE:
			# One scroll left: it takes the bundle's place.
			var one := GameItem.from_record(inner.slice(0, GameItem.SIZE))
			items[items.find(it)] = one
			return
		it.set_meta(GameItem.BUNDLE_META, inner)
		it.name = ""
		return


## SCRIBE's list (lab, chat 22, save J's Darkstar with a scroll from the treasure): every
## magic-user spell on the member's scrolls that the member can read: a scroll read before
## (record byte 53 = 0, "... WITH n SPELLS"), or any scroll while Read Magic is on the member
## (an unread scroll, byte 53 = 6: "HAS NO COPYABLE SCROLLS" without it). Whatever the
## spell's level and whether it is known: choosing it says why not (CampScreen). The
## original's checks: GAME.OVR 0x1838D (SCRIBE), 0x17B9D (the member's condition).
func scribable(table: SpellTable) -> Array:
	var out: Array = []     # [item, record byte, id]
	# Silver Blades (game.json scribe_by_class; Talonius' Silver Blades magic.pas AddScrollSpells and ClassCanCastSpell,
	# read only; DOSBox olab main chat 359 c359/st310/mg359 k10: ALWYN, a cleric, lists SPELLS ON SCROLLS, RAISE DEAD to
	# SLAY LIVING): anyone lists the spells their classes can cast from a scroll, a scroll's list stopping at the first
	# they can't; a cleric reads a scroll of slot 12 unread. Curse (game.json scribe_any_class; Talonius' Curse magic.pas
	# AddScrollSpells / AddAllScrollSpells and camp.pas CampScribeMenu, read only; DOSBox main chat 360, w360/crun.sh t
	# from the lab start w360/sc360: ALWYN the cleric lists an unread cleric scroll's RAISE DEAD, FLAME STRIKE, CURSE,
	# DURGIN the fighter a magic-user scroll's MINOR GLOBE, CLOUD KILL, FAELAR the magic-user a cleric scroll's; ours said
	# HAS NO COPYABLE SCROLLS): anyone lists every spell on each scroll they can read, with no class test, and a cleric
	# reads slot 12's scrolls unread. Pool the same (game.json; DOSBox main chat 360, w360/prun.sh 23 p: ARN the fighter lists RESTORATION).
	var by_class := bool(GameData.game().get("scribe_by_class", false))
	var any_class := bool(GameData.game().get("scribe_any_class", false))
	if class_level(1) == 0 and not by_class and not any_class:
		return out
	var reading := table.effect(READ_MAGIC) > 0 and has_affect(table.effect(READ_MAGIC))
	var cleric := (by_class or any_class) and (level_in(0) > 0 or CurseTraining.old_level(self, 0) > CurseTraining.level_at_change(self))
	for it in items:
		if it.raw.size() < 63 or not is_scroll(it):
			continue
		if it.raw[53] != 0 and not reading and not (cleric and CharacterSheet.types != null \
				and CharacterSheet.types.slot(it.type) == 12):
			continue
		var inner: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
		if it.type == 73 and not inner.is_empty():
			# A Silver Blades bundle: each of its scrolls in turn, read as a scroll of its own (magic.pas
			# AddAllScrollSpells, AddScrollSpells; Talonius' Silver Blades, read only): the row's byte is the
			# scroll's spell byte inside the bundle's records, flagged by a fourth entry.
			var stride := RecordMap.item_size()
			for o in range(0, inner.size() - stride + 1, stride):
				if inner[o + 53] != 0 and not reading and not (cleric and CharacterSheet.types != null \
						and CharacterSheet.types.slot(inner[o + 46]) == 12):
					continue
				for k in [60, 61, 62]:
					var bid: int = inner[o + k] & 0x7F
					if bid == 0 or bid > SpellTable.named_count():
						continue
					if by_class:
						if not CharacterSheet.scroll_class_can(self, bid, false):
							break
					elif not any_class and table.spell_class(bid) != SpellTable.MAGE:
						continue
					out.append([it, o + k, bid, true])
			continue
		if not _scroll_robe_ok(it.raw):
			continue
		for k in [60, 61, 62]:
			var id: int = it.raw[k] & 0x7F
			if id == 0 or id > SpellTable.named_count():
				continue
			if by_class:
				if not CharacterSheet.scroll_class_can(self, id, false):
					break
			elif not any_class and table.spell_class(id) != SpellTable.MAGE:
				continue
			out.append([it, k, id])
	return out


## Champions (game.json scroll_robe_bits; main chat 363, DOSBox klab tr363 from g324/kr_p26 after READ MAGIC): a scroll's
## item byte 53 holds the robes that can read it, and SCRIBE lists only the scrolls with the reader's robe bit (the
## record's robe_byte: 1 White 0x20, 2 Red 0x10). MOONSHINE (White) lists her White MU Scrolls (byte 53 0x24), not the Red
## (0x10, ENLARGE): `so362` o17; the Red's byte poked 0x24 or 0x20 lists ENLARGE, 0x04 or 0 not (e24, e20, e04, e00 o17);
## MOONSHINE poked Red (robe 2) lists only the Red's ENLARGE (rb2 o17). A member with no robe in the table reads as before.
func _scroll_robe_ok(raw: PackedByteArray) -> bool:
	var bits: Dictionary = GameData.game().get("scroll_robe_bits", {})
	if bits.is_empty():
		return true
	var g: PackedByteArray = get_meta(GAME_RECORD_META, PackedByteArray())
	var rb := KrynnTraining._hex("robe_byte")
	var robe := str(g[rb]) if rb >= 0 and rb < g.size() else ""
	if not bits.has(robe):
		return true
	return raw.size() > 53 and (raw[53] & int(bits[robe])) != 0


## A SCRIBE row's spell byte (scribable): the scroll's, or a bundle's scroll's.
static func scroll_byte(row: Array) -> int:
	var it: GameItem = row[0]
	if row.size() > 3:
		var inner: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
		return inner[row[1]] if row[1] < inner.size() else 0
	return it.raw[row[1]]


## Marks a SCRIBE row's spell to be scribed while resting (bit 7 of its byte).
static func mark_scroll(row: Array) -> void:
	var it: GameItem = row[0]
	if row.size() > 3:
		var inner: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
		if row[1] < inner.size():
			inner[row[1]] |= 0x80
			it.set_meta(GameItem.BUNDLE_META, inner)
		return
	it.raw[row[1]] |= 0x80


## Why SCRIBE refuses a spell on the list ("" if it can be marked): the original's messages.
func scribe_refusal(table: SpellTable, row: Array) -> String:
	var b := scroll_byte(row)
	var id: int = b & 0x7F
	if knows(id):
		return "YOU ALREADY KNOW THAT SPELL"
	if b > 0x80:
		# Sic, Pool's and Curse's spelling; Silver Blades' GAME.OVR spells it right (game.json words).
		return GameData.word("already_scribing", "YOU ARE ALREADY SCIBING THAT SPELL")
	var lvl := table.level(id)
	# A slot at the spell's level (Curse's 4th and 5th too: Talonius' Curse camp.pas, spellSlots[class, level] > 0;
	# read only; main chat 206, beside P174).
	# Silver Blades' and Curse's by the spell's own class (scribe_by_class, scribe_any_class; camp.pas CampScribeMenu,
	# read only).
	var own := bool(GameData.game().get("scribe_by_class", false)) or bool(GameData.game().get("scribe_any_class", false))
	var sc := table.spell_class(id) if own else 1
	if lvl < 1 or lvl > top_level() or slots(sc, lvl) == 0:
		return "YOU CAN NOT SCRIBE THAT SPELL."
	return ""


## Unmarks every scroll spell marked for SCRIBE (NO at "SCRIBE THESE SPELLS?").
func cancel_scribing() -> void:
	for it in items:
		if not is_scroll(it):
			continue
		var inner: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
		if it.type == 73 and not inner.is_empty():
			# A bundle's scrolls too (camp.pas ResetScribe; Talonius' Silver Blades, read only).
			var stride := RecordMap.item_size()
			for o in range(0, inner.size() - stride + 1, stride):
				for k in [60, 61, 62]:
					if inner[o + k] > 0x80:
						inner[o + k] &= 0x7F
			it.set_meta(GameItem.BUNDLE_META, inner)
		for k in [60, 61, 62]:
			if it.raw.size() > k and it.raw[k] > 0x80:
				it.raw[k] &= 0x7F


func learning_spells() -> Array[int]:
	var out: Array[int] = []
	for s in memorized:
		if s >= LEARNING:
			out.append(s - LEARNING)
	return out


## Free slots for spells of `spell_class` at `level`, counting those being memorized.
func slots_left(table: SpellTable, spell_class: int, level: int) -> int:
	if not spell_class in slot_classes() or level < 1 or level > top_level():
		return 0
	var used := 0
	for s in memorized:
		var id := s % LEARNING
		if table.spell_class(id) == spell_class and table.level(id) == level:
			used += 1
	var left: int = slots(spell_class, level) - used
	if left < 0 and OriginalBugs.on():
		# The original's bug 27 (main chat 162, DOSBox; Talonius' Pool v1.3 camp.pas SpellSlotsRemaining): the count is a
		# byte, so a caster holding more spells at a level than his slots there (a level drain lowers the slots and
		# keeps the spells) has 256 less that many left and MEMORIZE takes more (BROTHER SEAN, slots poked 3 -> 1 with
		# two Cure Light Wounds held: CAN MEMORIZE 25, i.e. "255" in two characters; two Resist Cold taken). The
		# record holds 21 spells; past them the original writes beyond its array: ours stops there.
		return mini(left & 0xFF, maxi(memory_size() - memorized.size(), 0))
	return left


func has_slots() -> bool:
	for c in slot_classes():
		for l in range(1, top_level() + 1):
			if slots(c, l) > 0:
				return true
	return false


func cancel_learning() -> void:
	memorized = memorized.filter(func(s): return s < LEARNING)
	learn_hours = 0


## Minutes of rest this character needs to memorize what it has picked.
func learn_minutes(table: SpellTable) -> int:
	var total := 0
	var top := 0
	# Silver Blades counts a level-0 spell being memorized as level 1 (game.json spell_table memorize_min_level; main
	# chat 256, Talonius' Silver Blades camp.pas CampSpellPrepTime, read only); scribing doesn't.
	var least := int(GameData.game().get("spell_table", {}).get("memorize_min_level", 0))
	for id in learning_spells():
		var lv := maxi(table.level(id), least)
		total += lv
		top = maxi(top, lv)
	for id in scribe_pending():
		total += table.level(id)
		top = maxi(top, table.level(id))
	if total == 0:
		return 0
	return (6 if top > 2 else 4) * 60 + total * 15


## The hours of study before the spells themselves (4, or 6 with a 3rd-level spell); the
## 15 minutes a spell level come after them (learn_minutes is the whole).
func learn_study_hours(table: SpellTable) -> int:
	var top := 0
	var least := int(GameData.game().get("spell_table", {}).get("memorize_min_level", 0))
	for id in learning_spells():
		top = maxi(top, maxi(table.level(id), least))
	for id in scribe_pending():
		top = maxi(top, table.level(id))
	if top == 0:
		return 0
	return 6 if top > 2 else 4


## After each MEMORIZE pick the original sorts the record's spell bytes 0x17..0x2B by spell id (GAME.OVR
## 0x18055, called from 0x1827E: a selection sort, ascending, the being-memorized bit ignored; empties go to
## 0x17's end). `memorized` runs from 0x2B down, so the list then reads highest id first (Combat Chat 19,
## c18c7: CEDRIC's two new Cure Light Wounds listed above his Bless; ours had appended them below it).
func sort_memorized() -> void:
	# Curse's record holds 84 (Combat Chat 92: RecordMap's packed field); Pool's 21.
	var cap := 21 if RecordMap.packed_field().is_empty() else int(RecordMap.packed_field()[1])
	var b: Array[int] = []
	b.resize(cap)
	b.fill(0)
	for k in memorized.size():
		if k < cap:
			b[cap - 1 - k] = memorized[k]
	for i in cap - 1:
		for j in range(i, cap):
			if b[i] % LEARNING > b[j] % LEARNING:
				var t := b[i]
				b[i] = b[j]
				b[j] = t
	var out: Array[int] = []
	for k in range(cap - 1, -1, -1):
		if b[k] != 0:
			out.append(b[k])
	memorized = out


## A script's write into the record (the character window's 0x20..0x70, GAME.OVR 0x7F6C: record byte
## `r` = offset - 8): the memorized spells 0x17..0x2B (`memorized` from 0x2B down; a 0 between them drops
## out, as our list keeps no gaps), the maximum HP at 0x32, the spell book from 0x33, else the raw byte.
func set_record_byte(r: int, v: int) -> void:
	if r >= 0x17 and r <= 0x2B:
		var b: Array[int] = []
		b.resize(21)
		b.fill(0)
		for k in mini(memorized.size(), 21):
			b[20 - k] = memorized[k]
		b[r - 0x17] = v
		var out: Array[int] = []
		for i in range(20, -1, -1):
			if b[i] != 0:
				out.append(b[i])
		memorized = out
	elif r == 0x32:
		hp_max = v
	elif r >= 0x33 and r < 0x33 + mini(spell_book.size(), 0x6B - 0x33):
		spell_book[r - 0x33] = v     # Pool's book only (Combat 223: DKK's 115 flags would take its saves, coins, levels)
	elif r < raw.size():
		raw[r] = v


## Another game's memorized spells as its record holds them (Combat Chat 92: Curse's 84 slots; the engine's record
## keeps Pool's 21, so NESSA's 26 at Dexam's door came in as 21). `memorized` runs from the record's top down, as Pool's.
func memorized_from_game(game_raw: PackedByteArray) -> void:
	if RecordMap.packed_field().is_empty():
		return
	var b := RecordMap.packed_bytes(game_raw)
	var out: Array[int] = []
	for i in range(b.size() - 1, -1, -1):
		out.append((b[i] & 0x7F) + LEARNING if b[i] & 0x80 else b[i])
	memorized = out


## The memorized spells as the game's record bytes, in the record's order (0x80 on one still being memorized).
func memorized_game_bytes() -> Array:
	var out := []
	for k in range(memorized.size() - 1, -1, -1):
		var s: int = memorized[k]
		out.append((s - LEARNING) | 0x80 if s >= LEARNING else s)
	return out


## Removes one memorized copy of `id` (after casting it, or losing it).
func forget(id: int) -> void:
	# The copy lowest in the record goes (Combat Chat 18, DOSBox: ELWEN's Bless cast with the list's last
	# Bless lit took the first one listed); `memorized` runs from the record's top down, so the last here.
	var i := memorized.rfind(id)
	if i >= 0:
		# Death Knights (game.json spells_pending; Combat 212, Talonius' Pools charhlp.pas RemoveSpell, read only): the
		# slot stays, pending (0x80 in the record), and the next rest learns it again.
		if bool(GameData.game().get("spells_pending", false)):
			memorized[i] = id + LEARNING
		else:
			memorized.remove_at(i)


func has_affect(effect_id: int) -> bool:
	for a in affects:
		if int(a.effect) == effect_id:
			return true
	for it in items:
		if ItemPowers.lends(it) and it.raw[61] == effect_id:
			return true     # a readied item lends it (ItemPowers)
	return false


func is_large() -> bool:
	return size > 0x80 or (size & 7) > 1


## Signed, as both games keep their class levels (ShortInt: Talonius' Pool v1.3 and Curse TCreature.classLevels, read
## only): Curse's phase spider holds 255 (-1) there and is no thief (Combat Chat 119: 6.64's spiders, seed 22222222,
## draw 469: ours backstabbed TOMAS for 195; the original drew his save against the poison).
func thief_level() -> int:
	if raw.size() <= 0x9C:
		return 0
	return raw[0x9C] - 256 if raw[0x9C] > 127 else raw[0x9C]


const STATUS_ANIMATED := 1
const STATUS_RUNNING := 3
const STATUS_UNCONSCIOUS := 4
const STATUS_DYING := 5
const STATUS_DEAD := 6
const STATUS_NAMES := ["OKAY", "ANIMATED", "TEMP GONE", "RUNNING", "UNCONSCIOUS", "DYING",
	"DEAD", "STONED", "GONE"]


## The original's damage routine outside a fight's blows (START.EXE 0xBA:0x2228; a script's DAMAGE, an item's, a
## slowed poison's tick): short of the HP the excess decides (more than 9 dead, else dying), an ANIMATED member brought
## to 0 dies, one brought to 0 goes unconscious; then a member in any status but OKAY or ANIMATED (the set at
## 0xBA:0x2208) is out of the fight (record +0x10D 0, 0x22E1) **and keeps 0 HP** (0x22EA), even one already down with
## HP left: only an OKAY or ANIMATED member keeps HP less the damage. Chat 150, DOSBox: CEDRIC unconscious at 9 HP
## with a slowed poison, its first tick (1 point) left him at 0 (ours had 8). Main chats 61, 135, 136 (checks 87, 88,
## 121, 456, 523, 524) for the falls.
func take_damage(dmg: int) -> void:
	var past := dmg - hp if dmg > hp else 0
	var left := hp - dmg if dmg <= hp else 0
	if past > 9 or (left == 0 and status == STATUS_ANIMATED):
		status = STATUS_DEAD
	elif past > 0:
		status = STATUS_DYING
	elif left == 0:
		status = STATUS_UNCONSCIOUS
	if status not in [STATUS_OKAY, STATUS_ANIMATED]:
		if raw.size() > 0x10D:
			raw[0x10D] = 0
		hp = 0
	else:
		hp = left


func can_fight() -> bool:
	return status == STATUS_OKAY and hp > 0


func status_name() -> String:
	return STATUS_NAMES[status] if status < STATUS_NAMES.size() else "?"


## What this monster is worth in experience when defeated.
func experience_worth() -> int:
	return xp_per_hp * hp_rolled + xp_value


## Adds a share of a fight's experience the way the original does (GAME.OVR 0x58D3-0x5A26, main chat 96): +10% for
## a cleric with WIS, a fighter with STR, a magic-user with INT, a thief with DEX over 15 (no other class has a bonus:
## not the paladin or the ranger); half for the two-class kinds (8, 10-14 and 16, the magic-user/thief too), a third
## for the three-class ones (9, 15), whatever their level limits. Returns what was added. Curse (game.json
## xp_bonus_paladin_ranger) adds the paladin's with STR and WIS over 15 and the ranger's with STR, INT and WIS over 15
## (Talonius' Curse postcbt.pas AwardExperience, read only; seen: Combat Chat 115's check 790, MATHEW and MARK 14 short
## of the original's 140 share + 10%). Silver Blades (game.json xp_bonus_cleric_over 14; main chat 255, Talonius' Silver
## Blades postcbt.pas AwardExperience, read only) gives the cleric's at Wisdom 15.
func gain_experience(share: int) -> int:
	var st := stats
	var add := share
	var pr := bool(GameData.game().get("xp_bonus_paladin_ranger", false))
	match class_id:
		0:
			if st[2] > int(GameData.game().get("xp_bonus_cleric_over", 15)): add += share / 10
		2:
			if st[0] > 15: add += share / 10
		3:
			if pr and st[0] > 15 and st[2] > 15: add += share / 10
		4:
			if pr and st[0] > 15 and st[1] > 15 and st[2] > 15: add += share / 10
		5:
			if st[1] > 15: add += share / 10
		6:
			if st[3] > 15: add += share / 10
		8, 10, 11, 12, 13, 14, 16:
			add = share / 2
		9, 15:
			add = share / 3
	experience += add
	return add


static func _signed(b: int) -> int:
	return b - 256 if b > 127 else b


## Attacks per round (the record keeps half-attacks: 3 = three attacks every two rounds).
func attacks_text() -> String:
	if half_attacks % 2 == 0:
		return str(half_attacks / 2)
	return "%d/2" % half_attacks


static func dice_text(d: Array) -> String:
	if d[0] == 0 or d[1] == 0:
		return "-"
	var s := "%dd%d" % [d[0], d[1]]
	if d[2] > 0:
		s += "+%d" % d[2]
	elif d[2] < 0:
		s += str(d[2])
	return s


## What the original last worked out, from the record's cache (characters only; the
## monster files' caches are stale). Shown on the sheet beside our values.
func cached_text() -> String:
	var d := raw
	return "AC %d   THAC0 %d   DAMAGE %s   MOVE %d" % [60 - d[0x111], 60 - d[0x110],
		dice_text([d[0x115], d[0x117], _signed(d[0x119])]), d[0x11C]]


# --- Ability tables (AD&D 1st edition) ---------------------------------------------

## Strength as one number: 3..17 as is, 18 = 18, 18/01-50 = 19, /51-75 = 20, /76-90 = 21,
## /91-99 = 22, 18/00 = 23, and 19..25 = 24..30. A score above 25 (Curse's slipped byte 0x10 made the current
## Strength: original-bugs C2) is out of TranslatedStrength's range: no to-hit, no damage, no load allowance
## (Player 122's DOSBox look: GARRET STR 100, THAC0 4 to 7, damage +11 to +5, MV 3; Combat Chat 99).
func strength_group() -> int:
	var s := stats[0]
	if s < 18:
		return s
	if s > 18:
		return s + 5
	var e := strength_exceptional
	if e == 0:
		return 18
	if e <= 50:
		return 19
	if e <= 75:
		return 20
	if e <= 90:
		return 21
	if e <= 99:
		return 22
	return 23


func strength_hit_bonus() -> int:
	if not strength_applies:
		return 0
	var g := strength_group()
	if g > 30:
		return 0
	if g <= 3:
		return -3
	if g <= 5:
		return -2
	if g <= 7:
		return -1
	if g <= 16:
		return 0
	if g <= 19:
		return 1
	if g <= 22:
		return 2
	if g <= 25:
		return 3
	if g <= 27:
		return 4
	return g - 23


func strength_damage_bonus() -> int:
	if not strength_applies:
		return 0
	var g := strength_group()
	if g > 30:
		return 0
	if g <= 2:
		return -2
	if g <= 5:
		return -1
	if g <= 15:
		return 0
	if g == 16:
		return 1
	if g <= 19:
		return g - 16
	if g <= 29:
		return g - 17
	return 14


## Coins of load before movement suffers (negative for the very weak).
func load_allowance() -> int:
	var g := strength_group()
	if g > 30:
		return 0
	if g <= 3:
		return -350
	if g <= 5:
		return -250
	if g <= 7:
		return -150
	if g <= 11:
		return 0
	if g <= 13:
		return 100
	if g <= 15:
		return 200
	if g == 16:
		return 350
	if g <= 21:
		return (g - 17) * 250 + 500
	if g <= 26:
		return (g - 22) * 1000 + 2000
	if g == 27:
		return 7500
	return (g - 28) * 3000 + 9000


## DEX defensive adjustment, as AC points gained (positive = better AC). The game's table (START.EXE
## 0xBA:0x10E6) has nothing outside 1-25: a DEX of 0 (monsters such as the hill giants, Combat Chat 8: AC 4
## in the original's record, 8 in ours) or above 25 gives 0.
func dex_ac_bonus() -> int:
	var x := stats[3]
	if x <= 0 or x > 25:
		return 0
	if x <= 3:
		return -4
	if x <= 6:
		return x - 7
	if x <= 14:
		return 0
	if x <= 18:
		return x - 14
	if x <= 20:
		return 4
	if x <= 23:
		return 5
	return 6


## DEX reaction/missile adjustment to hit.
func dex_missile_bonus() -> int:
	var x := stats[3]
	if x <= 2:
		return -4
	if x <= 5:
		return x - 6
	if x <= 15:
		return 0
	if x <= 18:
		return x - 15
	if x <= 20:
		return 3
	if x <= 23:
		return 4
	return 5


# --- Derived stats -------------------------------------------------------------------

## Works out AC, THAC0, damage and movement from the record and the readied items.
func recalculate(types: ItemTypes) -> void:
	weapon = null
	armor = null
	shield = null
	# The load counts all seven kinds of coins, gems and jewellery too, as a word (START.EXE 0x1924: record
	# +0x102; Combat Chat 16, p11t1: ARN's 1290 jewellery put him at his ceiling and moved him 3).
	weight = 0
	for i in 7:
		weight += money[i]
	var ring_plus := 0           # best ring/protection plus (slot 9); doesn't stack
	var other_plus := 0          # helms, cloaks, bracers... (plus only)
	# Pools of Darkness keeps the cloak's plus apart (game.json armor_cloak_slot; Combat 240's sheet, main chat 311;
	# Talonius' Pools charhlp.pas AddItemArmorAdjust / RecalcStats, read only): the last readied cloak's plus, which
	# magic body armour cancels as it does a ring's. Pool, Curse and Silver Blades add a cloak's plus to the rest.
	var cloak_slot := int(GameData.game().get("armor_cloak_slot", -1))
	var cloak_plus := 0
	var armor_60 := 0            # best body armour, 60-based, including its plus
	var magic_armor := false
	var shield_bonus := 0
	# The saves' item bonus (main chat 201; Talonius' Pool v1.3 charhlp.pas ArmorAdjustHelper and Curse AddItemArmorAdjust,
	# read only): every readied armour-code-0 item, rings too, adds its byte 51; a ring's plus counts for AC only. Both
	# games: Curse seen in DOSBox (check 757, NESSA's Ring of Prot. +3, byte 3); Pool seen in DOSBox (Combat Chat 115,
	# regress orig_B_tyr2: ELWEN's Rings of Prot. +2, byte 51 0, failed Tyranthraxus' fear on a d20 of 11 against 12; the
	# reconstruction's later "best ring's larger of plus and byte 51" is its own fix POR-0063, not the original).
	item_save = 0
	for it in items:
		weight += it.total_weight()
		if not it.readied or not types.has(it.type):
			continue
		var slot := types.slot(it.type)
		# START.EXE 0x1847: each readied item's slot pointer (record +0xCC + slot x 4) is set in list order, so
		# with two weapons readied (a monster's) the last is "the readied weapon" (Combat Chat 19, c18c7's orc leader).
		if slot == ItemTypes.SLOT_WEAPON:
			weapon = it
		var a := types.armor_byte(it.type)
		if (a & 0x80) == 0:
			continue
		a &= 0x7F
		if slot == ItemTypes.SLOT_SHIELD:
			shield = it
			shield_bonus = a + it.plus
		elif a == 0:
			var sb := it.raw[51] - 256 if it.raw.size() > 51 and it.raw[51] > 127 else (it.raw[51] if it.raw.size() > 51 else 0)
			if slot == 9:
				ring_plus = maxi(ring_plus, it.plus)
			elif slot == cloak_slot:
				cloak_plus = it.plus
			else:
				other_plus += it.plus
			item_save += sb
		elif a + it.plus > armor_60:
			armor_60 = a + it.plus
			armor = it
			magic_armor = it.plus > 0 and slot == ItemTypes.SLOT_ARMOR
	if magic_armor:
		ring_plus = 0   # magic armour and a ring of protection don't combine
		cloak_plus = mini(cloak_plus, 0)
	var body := maxi(armor_60, base_ac_60)
	ac = 60 - (body + shield_bonus + other_plus + ring_plus + cloak_plus + dex_ac_bonus())
	# From behind, the shield and DEX don't help, and the defender is 2 worse.
	rear_ac = 60 - (body + other_plus + ring_plus + cloak_plus - 2)

	# To hit and damage
	var hit_60 := base_thac0_60
	weapon_ranged = weapon != null and types.range_squares(weapon.type) > 1
	weapon_ranged_melee = weapon_ranged and (types.flags(weapon.type) & 0x14) == 0x14
	_missiles(types)
	if weapon == null:
		damage = base_damage.duplicate()
		damage_large = base_damage.duplicate()
		hit_60 += strength_hit_bonus()
		damage[2] += strength_damage_bonus()
		damage_large[2] += strength_damage_bonus()
	else:
		var t := weapon.type
		var f := types.flags(t)
		damage = types.damage(t, false)
		damage_large = types.damage(t, true)
		if f & ItemTypes.FLAG_DEX_TO_HIT:
			hit_60 += dex_missile_bonus()
		# Bug #22 (Combat Chat 47, Jeremy's P99; the Lead, 2026-11-22 18:16): the game's item table leaves the melee
		# bit off two polearms, the Bill-Guisarme (type 5, flags 0x01) and the Guisarme-Voulge (type 17, 0x00), so
		# the original adds no STR with them (DOSBox: a fighter with 18/00 and a Bill-Guisarme +2, THAC0 16, 2D4+2).
		# With ORIGINAL'S BUGS off they get STR like every other melee weapon.
		if f & ItemTypes.FLAG_MELEE or (t in STRENGTHLESS_POLEARMS and not OriginalBugs.on()):
			hit_60 += strength_hit_bonus()
			damage[2] += strength_damage_bonus()
			damage_large[2] += strength_damage_bonus()
		var ammo_plus := ammo.plus if ammo != null and ammo != weapon else 0
		damage[2] += weapon.plus + ammo_plus
		damage_large[2] += weapon.plus + ammo_plus
		var hit_plus := weapon.plus + ammo_plus
		var race_bonus: Array = GameData.game().get("race_hit_bonus", [])
		if race_id == RACE_ELF and t in ELF_WEAPONS and not GameData.game().has("weapon_hit_bonus") and race_bonus.is_empty():
			hit_plus += 1
		elif float(t) in GameData.game().get("weapon_hit_bonus", {}).get("types", []):     # JSON's numbers are floats
			# Silver Blades: +1 to hit with its swords and bows (types 18, 19, 22-26) for every race (game.json
			# weapon_hit_bonus; Talonius' Silver Blades charhlp.pas WeaponAdjust, read only: no race test, where Pool's and
			# Curse's give it to elves only; DOSBox main 258's lab data/c258/tmp258/tf/view_garret.png: GARRET, a human
			# fighter 9 with 18/00 and a long sword (type 18), THAC0 6; Combat 159).
			hit_plus += 1
		for rb in race_bonus:
			# Champions (game.json race_hit_bonus; Combat 193's request, GAME.OVR 0x365C9, the ready after the plus is
			# added to the damage, so to hit only): the elves +1 with their swords and bows, the kender +2 with the hoopak.
			if float(race_id) in rb.get("races", []) and float(t) in rb.get("types", []):
				hit_plus += int(rb.get("bonus", 0))
		hit_60 += hit_plus
	thac0 = 60 - hit_60

	# Movement: heavy armour first, then the load beyond what STR allows.
	# (Checked against the original's cached values: banded mail, 350 coins, gives 9;
	# splint mail, 400, gives 6.) Monsters too (lab, side chat 2: a goblin guard, 6 in its
	# record, had 9 in the original's fight record, +0x11C, and walked 18 half-moves).
	movement = base_movement
	if armor != null:
		var w := armor.weight
		if w > 150:
			movement = 9 if w < 400 else 6
		# Magic body armour (any plus or minus, item byte 0x32) lightens the step: +3 when
		# the movement is 9 or less here (START.EXE 0xDF4-0xE19, body armour only, slot 2).
		if armor.plus != 0 and movement <= 9 and types.slot(armor.type) == ItemTypes.SLOT_ARMOR:
			movement += 3
	weight &= 0xFFFF
	_armor_move = movement
	movement = movement_at(weight)
	_keep_record_cache()


## The movement at a load of `w` coins: the readied armour's step (recalculate()) limited by the load.
func movement_at(w: int) -> int:
	# START.EXE 0xF40: the load over the allowance is a 16-bit word tested signed, a negative one taken
	# as 0 (no limit): above 32767 over it, the original lets a member walk unburdened (Combat Chat 25:
	# main's 5:6 priest check, DORN at 47338 with an allowance of 2000 walked his splint mail's 6).
	var over := (w - load_allowance()) & 0xFFFF
	if over >= 0x8000:
		over = 0
	var by_load := _armor_move
	if over > 0x400:
		by_load = 3
	elif over > 0x300:
		by_load = 6
	elif over > 0x200:
		by_load = 9
	var mv := mini(_armor_move, by_load)
	# Silver Blades' Boots of Speed (game.json speed_effect 74, its own id): the movement doubled while the bearer has it
	# (Talonius' Silver Blades charhlp.pas RecalcMovement, read only: after the armour, the load, Haste and Slow; Combat
	# 176, DOSBox save E: GARRET's MOVEMENT 12 with the boots off, 24 on, frames lab combat176/op g2, g3). Not built: a
	# slowed bearer with an odd movement (the original halves before it doubles; ours' fight halves the doubled one).
	var speed := int(GameData.game().get("speed_effect", -1))
	if speed >= 0 and has_affect(SpecialAffects.own_id(speed)):
		mv *= 2
	return mv


## recalculate()'s last part: a record loaded with a cache unlike ours' values keeps it.
func _keep_record_cache() -> void:
	if _cache_from_record:
		_cache_from_record = false
		# A loaded record keeps its cache (a load doesn't refresh it): stale after a TRAIN in the original.
		if not is_monster and raw.size() > 0x111 and raw[0x110] != 0 \
				and (raw[0x110] != clampi(60 - thac0, 0, 255) or raw[0x111] != clampi(60 - ac, 0, 255)):
			cache_thac0 = raw[0x110]
			cache_ac = raw[0x111]
			cache_frozen = true


## The cache as the original holds it now (60-based THAC0 and AC).
func cached_thac0_60() -> int:
	return cache_thac0 if cache_frozen else clampi(60 - thac0, 0, 255)


func cached_ac_60() -> int:
	return cache_ac if cache_frozen else clampi(60 - ac, 0, 255)


## Keep the cache as it stands while the live values change (TRAIN).
func freeze_cache() -> void:
	if not cache_frozen:
		cache_thac0 = cached_thac0_60()
		cache_ac = cached_ac_60()
		cache_frozen = true


## The original's refresh (START.EXE 0xba:0xbb8): the cache follows the live values again.
func refresh_cache() -> void:
	cache_frozen = false


# --- Money ---------------------------------------------------------------------------

## Coins on hand, in copper.
func wealth_copper() -> int:
	var total := 0
	var v := coin_values()
	for i in 5:
		total += money[i] * int(v[i])     # coins only: gems and jewellery are not money
	return total


## Pays `gold` gold pieces. The change is regrouped into the largest coins but never
## electrum, as the original shows it (140 gold, after an 80-gold purchase, became 12
## platinum; lab 2026-11-11: 144 silver and 500 platinum, after 1000 gold of training,
## became 301 platinum, 2 gold, 4 silver).
func pay_gold(gold: int) -> bool:
	var left := wealth_copper() - gold * 200
	if left < 0:
		return false
	for i in range(4, -1, -1):
		if i == 2:
			money[i] = 0
			continue
		money[i] = left / COIN_VALUE[i]
		left -= money[i] * COIN_VALUE[i]
	return true


## A shop's ID (GAME.OVR 0x2300B): all the coins together pay, and what is left comes back in platinum
## and gold only (lab, chat 10, New Phlan's arms shop: 144 silver and 2 platinum paying 1 gold left
## 3 platinum and 1 gold; 3 platinum paying 1 gold left 2 platinum and 4 gold). The purse is worth
## its copper rounded to the nearest gold piece (0x238F8: (copper + 100) / 200, as CoinPile.gold_of;
## main chat 144, DOSBox: ARN's 42 copper, 110 silver, 10 electrum, 19 gold, 401 platinum (2034.71
## gold) paying Tempus' ID left 367 platinum; ours floored it to 366 platinum and 4 gold). Training
## gives silver change (pay_training).
func pay_gold_in_shop(gold: int) -> bool:
	var unit := int(coin_values()[price_coin()])
	var purse := (wealth_copper() + unit / 2) / unit
	if purse < gold:
		return false
	money = CoinPile.set_gold(money, (purse - gold) & 0xFFFF)     # 0x8F:0x52 takes a word
	return true


## A shop pays `gold` gold pieces in the largest coins, keeping the purse's other coins as
## they are (lab, chat 8: selling a Two-Handed Sword for 15 gold added 3 platinum, a Flail
## for 1 gold added 1 gold; silver untouched).
func receive_gold(gold: int) -> void:
	var v := coin_values()
	var pc := price_coin()
	var per := int(v[4]) / int(v[pc])     # price coins to the largest coin (Pool 5; Champions' steel the largest: 1)
	money[4] += gold / per
	if pc != 4:
		money[pc] += gold % per


## What Raise Dead costs the raised (the temple's RAISE DEAD, GAME.OVR 0x4B76-0x4C9D, after it sets HP 1
## and status 0): one point of constitution (if above 0); then, only when the new constitution is still
## 14 or more, max HP drops by (max HP - HP rolled) / w, where w sums each class's level x its new
## per-level bonus (fighters CON - 14, other classes 2 above 15, else 1), all in bytes as the original
## computes them; no drop at constitution 17 or more for a character without fighter levels.
func raised_from_dead() -> void:
	if stats[4] > 0:
		stats[4] -= 1
	if raw.size() > 0x14:
		raw[0x14] = stats[4]
	var con := stats[4]
	if con < 14:
		return
	var cut := (hp_max - hp_rolled) & 0xFF if hp_max > hp_rolled else 0
	var w := 0
	for c in 8:
		var lv := level_in(c)
		if lv > 127 or lv == 0:
			continue
		if c == 2:
			w += lv * (con - 14)
		elif con > 15:
			w += lv * 2
		else:
			w += lv
		w &= 0xFF
	if w > 0:
		cut = (cut / w) & 0xFF
	if con >= 17 and level_in(2) == 0:
		return
	hp_max = (hp_max - cut) & 0xFF
	if raw.size() > 0x32:
		raw[0x32] = hp_max


## Detect Magic (spells 5 and 11, effect 5) is on while any member of the party has its effect; the
## item lists then mark magic items (GameItem.detect_magic_marks). The effect's handler does nothing else.
const DETECT_MAGIC := 5

static func party_detects_magic(party: Array) -> bool:
	for m in party:
		if m != null and m.has_affect(DETECT_MAGIC):
			return true
	return false


## The most a character may carry, in coins of load: the strength allowance + 1500 (GAME.OVR
## 0x24C89 calls START.EXE 0xBA:0x13AB, the same table as load_allowance, and adds 0x5DC).
func max_load() -> int:
	return load_allowance() + 1500


## Whether the character can take an item (treasure TAKE, a shop's BUY, TRADE): GAME.OVR 0x23795
## refuses ("OVERLOADED") a 17th item (record byte 0xC7 above 15) or one whose weight (x its count
## when that is above 0) takes the load above max_load().
## GAME.OVR 0x23795 (Talonius' Pool v1.3 CannotCarryItem): the record is worked out again first, the cached load and
## movement too, refused or not (main chat 164, check 128: a BUY refused over the load left DORN's movement 3 in the
## original's record; the shop's BUY, TRADE and the treasure's TAKE all test here).
func can_take_item(it: GameItem) -> bool:
	refresh_load_word()
	if items.size() > 15:
		return false
	return encumbrance() + it.total_weight() <= max_load()


## Whether `n` coins (any kind: each weighs 1) fit: GAME.OVR 0x24CDD. The treasure's TAKE of money
## (0x2570F) takes nothing at all when they don't ("OVERLOADED"); coins_room() is what still fits.
## (Combat Chat 29: both read the cached word, load_word, as the original does.)
func can_take_coins(n: int) -> bool:
	if not OriginalBugs.on():
		return encumbrance() + n <= max_load()       # bug #10's fix: the load as carried
	return ((load_word + n) & 0xFFFF) <= (max_load() & 0xFFFF)


func coins_room() -> int:
	if not OriginalBugs.on():
		return maxi(max_load() - encumbrance(), 0)  # bug #10's fix
	return maxi((max_load() & 0xFFFF) - load_word, 0)


## The original's recompute of the cached load (START.EXE 0x1924, from GAME.OVR's 22 calls of 0xBA:0xBB8):
## a fight's setup for every figure (0xD8DA) and each figure's turn (0x9A8A), the character VIEW on entry and
## after its item actions (0x2165C, 0x224AF, 0x2280B), the treasure's item TAKE (0x237A1), APPRAISE (0x26ECA),
## ADD_NPC (0x3933), creation and MODIFY (0x1C22C / 0x1C23B), a level or strength change (0x10FE9, 0xF568,
## 0xF715, 0x2C14D), 0x7018.
func refresh_load_word() -> void:
	load_word = encumbrance()
	cache_move = movement_at(load_word)
	move_cached = true
	# The same recompute writes the cached THAC0 and AC (main chat 164, check 604: the temple's APPRAISE left with
	# Exit worked THRENDER's out again, 41 -> 39, in the original; Talonius' Pool v1.3 AppraiseMenu: RecalcStats after
	# every pick, Exit too).
	refresh_cache()


## The movement in the record (+0x11C) as the original holds it now (cache_move).
func cached_move() -> int:
	return cache_move if move_cached else movement


## GAME.OVR 0x24CC3 / 0x24CA9: the coin sites' changes to the cached load (a word: it wraps).
func raise_load(n: int) -> void:
	load_word = (load_word + n) & 0xFFFF


func lower_load(n: int) -> void:
	load_word = (load_word - n) & 0xFFFF


## Encumbrance in coins: every coin, gem and piece of jewelry weighs 1, plus item weights (stacks count each piece).
## Matches the record's cached weight on all six shipped characters.
func encumbrance() -> int:
	var total := 0
	for i in 7:
		total += money[i]     # gems and jewelry weigh 1 each too (lab chat 11: save I)
	for it in items:
		total += it.total_weight()
	return total & 0xFFFF     # a word, as the original keeps it (record +0x102): a count wrapped below 0 cancels out


func money_text() -> String:
	var parts := PackedStringArray()
	for i in range(4, -1, -1):
		if money[i] > 0:
			parts.append("%s %d" % [coin_names()[i], money[i]])
	return ", ".join(parts) if not parts.is_empty() else "no money"


# --- Training (the training halls' TRAIN CHARACTER) --------------------------------------
# The original's rules (Pool of Radiance's own texts and tables; the rule order as Pilgrim's
# reconstruction of the engine documents it):
# - Only conscious characters train ("WE ONLY TRAIN CONSCIOUS PEOPLE"), and training costs
#   1000 gold pieces' worth of the trainee's own money ("TRAINING COSTS 1000 GP."), the purse
#   rounded to the nearest gold piece (GAME.OVR 0x1C369 -> 0x238F8, as the shop's ID).
# - A class can advance when the character's experience reaches the next level's total
#   and the class isn't at its cap. If several classes can, the original trains only the
#   one whose next level costs the most experience.
# - The hall trains only its own classes ("WE DON'T TRAIN THAT CLASS HERE"), and only if
#   that class has the experience ("NOT ENOUGH EXPERIENCE").
# - On training: the level goes up; THAC0, saving throws, spells per day and attacks are
#   recalculated from the class tables; hit points go up by the better of two rolls of the
#   class's hit die (summed over the classes trained), divided among all the character's
#   classes, plus constitution (1 at least); clerics learn every cleric spell of the levels
#   they can now cast; a magic-user who gained a level picks one new spell to learn.

## Who controls this member, as scripts see it at 0x6BB8: 0 a player character; 128 and
## up an NPC (128 + morale / 2), whom the computer runs in fights and who won't pay for
## the party ("THAT PERSON WON'T PAY.").
var npc := 0
## 0x6C0C: 0x80 the computer runs this member in the fight, 0x81 it turns against the party.
var script_team := 0


## Thief skill k (0 climb ... 1 open locks ...). Curse (a game whose record differs from the engine's, RecordMap): the
## record's own bytes (engine 0x77 + k, the game's 0xEA), which the original's PickLock and window reads use and which
## RecalcThiefSkills fills with its item bonuses and the uninitialised extra (Talonius' Curse explore.pas PickLock,
## classcal.pas, read only; ours keeps them as it does: training, READY, class change, the import). DOSBox, main chat
## 224 (check 889, Yulash 1,11): DURGIN's record holds open locks 79, the tables 72; a d100 of 76 opened. Pool: the tables.
func thief_skill(t: ClassTables, k: int) -> int:
	if RecordMap.active() and raw.size() > 0x77 + k:
		return raw[0x77 + k]
	return t.thief_skill(k, level_in(6), race_id, stats[3])


## Constitution's hit point adjustment per class (index = constitution).
## Hit points from constitution, per class the character has (GAME.OVR 0x1D8B0): the
## table, and for a (single-class) fighter one more at CON 17 and another at 18.
static func con_hp_bonus(con: int, whole_class: int) -> int:
	var b: int = CON_HP[clampi(con, 0, CON_HP.size() - 1)]
	if whole_class == 2:
		b += (1 if con > 16 else 0) + (1 if con > 17 else 0)
	return b


const CON_HP := [0, 0, 0, -2, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2]


## Signed, as thief_level (both games keep class levels as ShortInt): Curse's monster records hold 255 (-1) in the
## classes they lack (MON6CHA 65 PHASE SPIDER: six of eight; Combat Chat 119's finding, main chat 210).
func level_in(c: int) -> int:
	if raw.size() <= 0x96 + c:
		return 0
	var v: int = raw[0x96 + c]
	return v - 256 if v > 127 else v


func set_level(c: int, value: int) -> void:
	raw[0x96 + c] = value


## Record byte 0x73, the highest level the character has had: the original's level recount
## (GAME.OVR 0x2AA87, after training and as a character joins the party, 0x1F55A) raises it
## to the highest class level and never lowers it. A level drain kills "forever" below 2
## (0x10F15), so a trained character left at creation's 1 died forever at the first drain
## (chat 26's full run, Valhingen Graveyard).
func raise_highest() -> void:
	if raw.size() <= 0x9E:
		return
	var top := 0
	for c in 8:
		top = maxi(top, level_in(c))
	if raw[0x73] < top:
		raw[0x73] = top


func class_indices() -> Array[int]:
	var out: Array[int] = []
	for c in ClassTables.CLASS_COUNT:
		if level_in(c) > 0:
			out.append(c)
	return out


## What the hall (its class bits) would do with this character: {"error": text} or
## {"classes": [class indices that would advance]}. As the original's TRAIN (GAME.OVR 0x1C32B;
## Player 3 played each hall, chat 28): once the fee can be paid, every class not at its race's
## cap whose next level the experience reaches is ready, and the experience is lowered at once
## (trained or not) to the largest "experience for the level after next, less 1" among the ready
## classes that it reaches (0x1C5A3..0x1C61C: no carrying two levels' worth); then the hall
## trains every ready class it teaches (a cleric/fighter/magic-user trains fighter in the
## fighters' hall when that class is ready).
## The Conveniences (main chat 201): `cut` false keeps the experience (FULL EXPERIENCE KEPT); `free` skips the fee's
## test (LEVEL UP ANYWHERE).
func training_plan(t: ClassTables, hall_mask: int, cut := true, free := false) -> Dictionary:
	if KrynnTraining.active():
		return KrynnTraining.plan(self, t.game_path, hall_mask, cut)     # Champions of Krynn's rows (main chat 270): free
	if SilverRules.active():
		return SilverRules.plan(self, t, hall_mask, cut)     # Silver Blades' rules (main chat 255): free
	if CurseTraining.active():
		return CurseTraining.plan(self, t, hall_mask, cut, free)     # Curse's rules (main chat 186)
	if status != STATUS_OKAY:
		return {"error": "WE ONLY TRAIN CONSCIOUS PEOPLE"}
	if not free and (wealth_copper() + 100) / COIN_VALUE[3] < 1000:     # 0x238F8: rounded (main chat 146)
		return {"error": "TRAINING COSTS 1000 GP."}
	var have_mask := 0
	var exp_mask := 0
	var cap := 0
	for c in class_indices():
		have_mask |= ClassTables.CLASS_MASKS[c]
		if LevelDrain.race_capped(self, c):
			continue
		var need := t.needed(c, level_in(c) + 1)
		if need <= 0 or experience < need:
			continue
		exp_mask |= ClassTables.CLASS_MASKS[c]
		var after := t.needed(c, level_in(c) + 2)
		if after > 0 and experience >= after and after - 1 > cap:
			cap = after - 1
	if cap > 0 and cut:
		experience = cap
	if have_mask & hall_mask == 0:
		return {"error": "WE DON'T TRAIN THAT CLASS HERE"}
	if exp_mask & hall_mask == 0:
		return {"error": "NOT ENOUGH EXPERIENCE"}
	var classes: Array[int] = []
	for c in class_indices():
		if ClassTables.CLASS_MASKS[c] & exp_mask & hall_mask:
			classes.append(c)
	return {"classes": classes}


## Trains: pays, raises the levels in `classes` and recalculates everything that depends
## on level. Returns true if the character is a magic-user who should now learn a spell.
## Hit points (0x1C923): one roll of each trained class's dice (DS:0x8B6 count, 0x8BE size,
## the game's dice at 0x1DC04; at level 1 at least two thirds of the die), summed; record 0xB1
## gains that / the number of classes (at least 1), max HP that plus the CON bonus, / classes.
## `fee` false: LEVEL UP ANYWHERE's free training (the Conveniences, main chat 201).
func train(t: ClassTables, table: SpellTable, classes: Array[int], rng: RandomNumberGenerator, fee := true) -> bool:
	if KrynnTraining.active():
		return KrynnTraining.train(self, t.game_path, classes, rng)
	if SilverRules.active():
		return SilverRules.train(self, t, classes, rng, ItemTypes.load_file(t.game_path))
	if CurseTraining.active():
		return CurseTraining.train(self, t, table, classes, rng, t.game_path, ItemTypes.load_file(t.game_path), fee)
	freeze_cache()     # the original's TRAIN leaves +0x110/+0x111 as they were (main chat 82)
	if fee:
		pay_training(1000)
	var old_mu := level_in(5)
	for c in classes:
		set_level(c, level_in(c) + 1)
		# GAME.OVR 0x1C89C: a level trained while drained pays back one drained level's share
		# of the drain's record (0x75 less 0x75 / 0x74, 0x74 - 1); the hit points come from the
		# roll below, not from the drain.
		if raw[0x74] > 0:
			raw[0x75] -= raw[0x75] / raw[0x74]
			raw[0x74] -= 1
	apply_class_tables(t, table)
	# Hit points.
	var count := class_indices().size()
	var rolled := 0
	for c in classes:
		var die: int = t.hit_die[c]
		var r := 0
		for k in maxi(int(t.first_dice[c]), 1):
			r += (TpDice.random(die, "training HP") + 1) if TpDice.on else rng.randi_range(1, die)
		if level_in(c) == 1:
			r = maxi(r, die * 2 / 3)
		rolled += r
	hp_rolled += maxi(rolled / count, 1)
	var con := 0
	for c in class_indices():
		con += con_hp_bonus(stats[4], class_id)
	var gain := maxi((rolled + con) / count, 1)
	var lost := hp_max - hp
	hp_max += gain
	hp = hp_max - lost
	raw[0x32] = hp_max
	raw[0xB1] = hp_rolled
	return level_in(5) > old_mu


## Training's fee as the original takes it (GAME.OVR 0x1DC6C): coin by coin from copper up,
## each kind giving what it has up to one coin past the rest of the fee; what was paid over
## comes back as change from platinum down (1500 gold pays 1001 and gets 1 back: 500 left;
## 144 silver and 500 platinum: 144 silver and 199 platinum, change 2 gold 4 silver).
## A purse worth 999.5 to 999.99 gold passes the hall's rounded test (training_plan); the
## original's loop then runs out of coins and stops with "Runtime error 200" (original-bugs.md
## #26; main chat 145, DOSBox from 10 silver and 999 gold): ours takes all the coins instead
## (the Lead, 2026-11-26 11:22, B).
func pay_training(gold: int) -> bool:
	var left := gold * 200
	if (wealth_copper() + 100) / COIN_VALUE[3] < gold:
		return false
	for i in 5:
		if left <= 0:
			break
		var n := mini(left / COIN_VALUE[i] + 1, money[i])
		left -= n * COIN_VALUE[i]
		money[i] -= n
	if left < 0:
		left = -left
		for i in range(4, -1, -1):
			if left <= 0:
				break
			var n: int = left / COIN_VALUE[i]
			left -= n * COIN_VALUE[i]
			money[i] += n
	return true


## THAC0, saving throws, attacks and spells per day from the levels (and clerics' spell
## books), as the original recalculates them after training.
func apply_class_tables(t: ClassTables, table: SpellTable) -> void:
	var best_thac0 := 0
	var best_saves := PackedInt32Array([20, 20, 20, 20, 20])
	for c in class_indices():
		best_thac0 = maxi(best_thac0, t.thac0_at(c, level_in(c)))
		var s := t.saves_at(c, level_in(c))
		for k in 5:
			best_saves[k] = mini(best_saves[k], s[k])
	base_thac0_60 = best_thac0
	saves = best_saves
	raise_highest()
	raw[0x2D] = base_thac0_60
	for k in 5:
		raw[0x6D + k] = saves[k]
	if level_in(2) >= 7 or level_in(3) >= 7 or level_in(4) >= 8:
		half_attacks = 3
		raw[0xA1] = 3
	var cl := t.slots_at(0, level_in(0))
	if level_in(0) > 0:
		var wis := stats[2]
		if wis > 12 and cl[0] > 0: cl[0] += 1
		if wis > 13 and cl[0] > 0: cl[0] += 1
		if wis > 14 and cl[1] > 0: cl[1] += 1
		if wis > 15 and cl[1] > 0: cl[1] += 1
		if wis > 16 and cl[2] > 0: cl[2] += 1
	var mu := t.slots_at(5, level_in(5))
	spell_slots = [cl, mu]
	for k in 3:
		raw[0xB2 + k] = cl[k]
		raw[0xB5 + k] = mu[k]
	# Clerics know every cleric spell of the levels they have slots for.
	if table != null and level_in(0) > 0:
		for id in range(1, mini(spell_book.size(), SpellTable.named_count()) + 1):
			if table.spell_class(id) == SpellTable.CLERIC and table.level(id) <= 3 \
					and cl[table.level(id) - 1] > 0:
				spell_book[id - 1] = 1


## Magic-user spells this character could learn now (levels it has slots for, not known).
## The magic-user spells the hall offers to learn: a free slot at the spell's level, not yet known. Curse's reach its
## 4th and 5th levels (P174, main chat 206: a magic-user 6 -> 7 was offered no 4th-level spell; Talonius' Curse magic.pas
## GenerateSpellList, type 4: spells 1-100 with slots at their class and level, not known; AddSpellToList puts each
## before the first spell of a higher level, so Bestow Curse, 100, lists with the 4th level; read only).
func learnable_spells(table: SpellTable) -> Array[int]:
	if KrynnTraining.active():
		return KrynnTraining.learnable(self, table)     # Champions: the robe's list (main chat 271)
	var out: Array[int] = []
	for want in range(1, top_level() + 1):
		if slots(1, want) <= 0:
			continue
		for id in range(1, SpellTable.named_count() + 1):
			if table.spell_class(id) == SpellTable.MAGE and table.level(id) == want and not knows(id):
				out.append(id)
	return out


## Marks a spell known: the engine's book, or for Curse's spells past it the game record's list (see knows).
func learn_spell(id: int) -> void:
	if id >= 1 and id <= spell_book.size():
		spell_book[id - 1] = 1
		return
	var g: PackedByteArray = get_meta(GAME_RECORD_META, PackedByteArray()).duplicate()
	var kl := _known_list()
	var at := kl.x + id - 1
	if id <= kl.y and at < g.size():
		g[at] = 1
		set_meta(GAME_RECORD_META, g)


## The character record with everything that changes in play written back (for saves).
func to_record() -> PackedByteArray:
	var d := raw.duplicate()
	if d.size() < 285:
		return d
	d[0x32] = hp_max
	d[0x11B] = clampi(hp, 0, 255)
	d.encode_u32(0xAC, experience)
	d[0x10C] = status
	# Chat 27 (Player 2's request): the combat cache the original keeps in the record, from
	# recalculate() (which reproduces the shipped characters' caches); left 0 for a member made
	# in ours, the original's party list showed AC 60 until a fight worked it out.
	if not is_monster:
		d[0x110] = cached_thac0_60()
		d[0x111] = cached_ac_60()
		d[0x112] = clampi(60 - rear_ac, 0, 255)
		d[0x115] = clampi(int(damage[0]), 0, 255)
		d[0x117] = clampi(int(damage[1]), 0, 255)
		d[0x119] = int(damage[2]) & 0xFF
		d[0x11C] = clampi(cached_move(), 0, 255)
	for i in 7:
		d.encode_u16(0x88 + i * 2, clampi(money[i], 0, 65535))
	d.encode_u16(0x102, load_word & 0xFFFF)
	# Pool's book is 0x33-0x6A; Death Knights' 115 known flags (its .WIZ, OriginalSave._write_spells_file) would run on
	# over the saves, the coins and the levels (Combat 223).
	for i in mini(spell_book.size(), 0x6B - 0x33):
		d[0x33 + i] = spell_book[i]
	for i in range(0x17, 0x2C):
		d[i] = 0
	for k in memorized.size():
		if 0x2B - k >= 0x17:
			var s: int = memorized[k]
			d[0x2B - k] = (s - LEARNING) | 0x80 if s >= LEARNING else s
	return d
