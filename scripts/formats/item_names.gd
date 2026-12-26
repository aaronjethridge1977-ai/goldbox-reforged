class_name ItemNames
extends RefCounted
## Item names as the original builds them: up to three words from a table of 21-byte
## Pascal strings in START.EXE (EXEPACK-compressed, so it is unpacked first). An item
## record names its words by number at offsets 47..49 and hides unidentified ones with
## the bits of offset 53 (4 hides word 47, 2 word 48, 1 word 49). The name reads word 49,
## then 48, then 47 ("Clerical Scroll" + "With 2 Spells"); a stack of two or more gets an
## "s" on one word.
##
## The table is found by its second entry, "Battle Axe". Checked: all 28 items carried by
## the twelve shipped characters come out as their cached names, and the Slums orc leader's
## loot as the original shows it ("CLERICAL SCROLL WITH 2 SPELLS").

const ENTRY := 21

static var _shared: ItemNames = null
static var _shared_path := ""

var _words: PackedStringArray = []


static func shared(game_path: String) -> ItemNames:
	if _shared == null or _shared_path != game_path:
		_shared = ItemNames.load_from(game_path)
		_shared_path = game_path
	return _shared


static func load_from(game_path: String) -> ItemNames:
	var n := ItemNames.new()
	# Pools of Darkness keeps the words in GAME.EXE (game.json item_words_exe; main chat 311: without them ours showed
	# the plus after every name, "SCIMITAR +4" where the original's unidentified word stays hidden, "SCIMITAR").
	var exe := GameData.read_bytes(game_path.path_join(String(GameData.game().get("item_words_exe", "START.EXE"))))
	var image := Exepack.unpack(exe)
	if image.is_empty():
		return n
	var key := "\nBattle Axe".to_ascii_buffer()
	var at := _find(image, key)
	if at < ENTRY:
		return n
	var base := at - ENTRY
	for i in 256:
		var p := base + i * ENTRY
		if p + ENTRY > image.size():
			break
		var length := mini(image[p], ENTRY - 1)
		n._words.append(image.slice(p + 1, p + 1 + length).get_string_from_ascii())
	return n


static func _find(hay: PackedByteArray, needle: PackedByteArray) -> int:
	var first := needle[0]
	for i in hay.size() - needle.size():
		if hay[i] != first:
			continue
		var ok := true
		for j in range(1, needle.size()):
			if hay[i + j] != needle[j]:
				ok = false
				break
		if ok:
			return i
	return -1


func is_loaded() -> bool:
	return not _words.is_empty()


func word(i: int) -> String:
	return _words[i] if i > 0 and i < _words.size() else ""


## The item's name as the original shows it, with the stack count in front ("11 Darts").
func name_of(it: GameItem) -> String:
	if _words.is_empty() or it.raw.size() < GameItem.SIZE:
		return it.name
	var ids := [it.raw[47], it.raw[48], it.raw[49]]   # word 1, 2, 3
	var hidden: int = it.raw[53]
	var shown := 0
	if ids[0] != 0 and (hidden & 4) == 0:
		shown |= 1
	if ids[1] != 0 and (hidden & 2) == 0:
		shown |= 2
	if ids[2] != 0 and (hidden & 1) == 0:
		shown |= 4
	var parts := PackedStringArray()
	var plural_done := false
	# The stack's "s" (START.EXE 0x1210-0x127B; chat 105, P91: DOSBox "20 ARROWS +1", "20 QUARRELS +1",
	# "20 ARROWS QUARREL +1", "20 +1S", "6 LEATHER HOLY SYMBOLS"): the first shown word that is the only one
	# shown, word 47 after word 49 (not for type 0x56), word 48 with 47 hidden, word 49 of type 0x56, or
	# any word of type 0x49 / 0x1C (arrows, quarrels) unless word 49 is "Silver" (0xB1).
	var type: int = it.raw[46]
	var missile: bool = (type == 0x49 or type == 0x1C) and it.raw[49] != 0xB1
	# Curse (main chat 225, check 901, DOSBox: the ruins' queen's gift, "12 BLESSED QUARRELS"; ours "12 BLESSEDS QUARREL";
	# Talonius' Curse PrintItemString, read only): the missiles' clause also skips word 49 = 135 (content game.json
	# missile_plural_skip: the words besides Silver).
	if missile:
		for w in GameData.game().get("missile_plural_skip", []):
			if int(w) == it.raw[49]:
				missile = false
	# Silver Blades (game.json item_plural; Talonius' Silver Blades charhlp.pas PrintItemString, read only; DOSBox main
	# chat 270): the missiles' clause is word 3 alone, for its own types, unless word 3 is a skipped word; no 0x56 clause;
	# a scroll bundle (count_word_type, 73) shows no count in front, its count stands for word 2 and word 1 takes the s.
	# Pools of Darkness (game.json item_plural_pool; Talonius' Pools charhlp.pas PrintItemString, read only; main chat 311):
	# Pool's rule with its own numbers: type 55 where Pool's is 0x56, and the missiles' clause for types 30, 5, 7, 12
	# unless word 3 is 93.
	var pp: Dictionary = GameData.game().get("item_plural_pool", {})
	var whole_type := int(pp.get("whole_type", 0x56))
	if pp.has("missile_types"):
		missile = float(type) in pp.missile_types and not float(it.raw[49]) in pp.get("missile_skip", [])
	var pl: Dictionary = GameData.game().get("item_plural", {})
	var bundle := false
	if not pl.is_empty():
		missile = false
		bundle = type == int(pl.get("count_word_type", -1))
	for v in [3, 2, 1]:
		if (shown >> (v - 1)) & 1 == 0:
			continue
		var w := word(ids[v - 1])
		var s_rule: bool
		if pl.is_empty():
			s_rule = (1 << (v - 1)) == shown or (v == 1 and shown > 4 and type != whole_type) \
					or (v == 2 and (shown & 1) == 0) or (v == 3 and type == whole_type) or missile
		else:
			if bundle and v == 2:
				w = str(it.count)
			s_rule = (1 << (v - 1)) == shown or (v == 1 and (shown > 4 or bundle)) or (v == 2 and (shown & 1) == 0) \
					or (v == 3 and float(type) in pl.get("missile_types", []) \
					and not float(it.raw[49]) in pl.get("missile_skip", []))
		if it.count >= 2 and not plural_done and s_rule:
			w += "s"
			plural_done = true
		parts.append(w)
	var text := " ".join(parts)
	if it.count > 0 and not bundle:
		text = "%d %s" % [it.count, text]
	return text
