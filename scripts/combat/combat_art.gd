class_name CombatArt
extends RefCounted
## Pictures for the combat screen: the battlefield tiles and combatant icons.
##
## Tiles: DUNGCOM.DAX block 1 (25 tiles, dungeons and towns) or WILDCOM.DAX block 1 (34,
## outdoors), 24x24 each. In combat the original swaps colours 0 and 8: the black of the
## art shows as the dark grey of the field, and dark grey becomes black (wall mortar).
##
## Icons, 24x24 (some 24x48 or 48x48), colour 0 transparent; block + 128 is the attack pose:
##   Monsters: CPIC<area>.DAX, block = the monster's block id in MON<area>CHA.
##   Characters: the body from CBODY.DAX (record 0xBE) with the head from CHEAD.DAX (0xBD)
##   laid over it; normal-sized characters (record 0xC0 = 2) use blocks + 64. Six colour
##   bytes (0xC1..0xC6) recolour the icon: for the six base colours 1, 2, 3, 4, 6, 7, the
##   low nibble replaces the colour itself and the high nibble its bright twin (+8).

const COMBAT_SWAP := {0: 8, 8: 0}
## Silver Blades has no combat palette (Talonius' Silver Blades cbtmap.pas SetCombatPalette / SetNoncombatPalette
## empty, read only; DOSBox Combat 173, the Well's ambush: the field's floor grey, the panel black): game.json
## "combat_palette_swap" false. Read once per fight (load_set).
static var _swap := true
const BASE_COLOURS := [1, 2, 3, 4, 6, 7]
## Pools of Darkness' fight art (game.json "pictures": "vga"; main chat 309's request, Combat Chat 240): DUNGCOM, WILDCOM,
## COMSPR, CPIC1, CBODY and CHEAD are VGA blocks (EgaPicture.vga_layout: one byte a pixel, each a palette slot), each
## setting its own slots (the field 32-63, COMSPR 64-95, CPIC 144-255, one palette for every CPIC block); the character
## parts' pixels are the 16 standard colours. Icons and sprites key on colour 8 (Talonius' Pools maptiles.pas
## LoadIconAnim: LoadPic's key colour 8; blit.pas ExpandPicFrames' MCGA copy keeps no mask, read only); the field has no
## combat palette (cbtmap.pas SetNoncombatPalette empty: no 0 / 8 swap). The field's block: in a dungeon the wall set's
## id, outdoors the area's tile set when 1 or 2, else 0 (combatst.pas LoadCombatTileSet: 25 and 39 pictures).
const VGA_KEY := 8
static var _vga := false
static var _pal := PackedByteArray()

var tiles: Array[Image] = []
var _game_path := ""
var _cache := {}


## `block`: a VGA game's field block (the wall set's or the tile set's; see VGA_KEY's note); Pool's, Curse's and the
## Krynn games' sets are block 1.
static func load_set(game_path: String, outdoors: bool = false, block: int = 1) -> CombatArt:
	var art := CombatArt.new()
	art._game_path = game_path
	_swap = swaps()
	_vga = EgaPicture.vga_game()
	if _vga:
		_pal = PackedByteArray(EgaPicture.PALETTE_RGB)
		_pal.resize(768)
	else:
		block = 1
	var dax := DaxFile.open(game_path.path_join("WILDCOM.DAX" if outdoors else "DUNGCOM.DAX"))
	if dax and dax.blocks.has(block):
		var frames := _frames(dax.blocks[block])
		if _vga:
			frames.resize(mini(frames.size(), 39 if outdoors else 25))
		for px in frames:
			art.tiles.append(_to_image(px, 24, 24, false))
	# RANDCOM.DAX's six pictures (clutter, see Battlefield.CLUTTER) follow at 34.
	art.tiles.resize(maxi(art.tiles.size(), 34))
	# Silver Blades has no RANDCOM.DAX (main 265: ours logged "cannot read" in every fight): look before opening.
	var rnd_path := game_path.path_join("RANDCOM.DAX")
	var rnd := DaxFile.open(rnd_path) if GameData.exists(rnd_path) else null
	if rnd and rnd.blocks.has(1):
		for px in _frames(rnd.blocks[1]):
			art.tiles.append(_to_image(px, 24, 24, false))
	return art


## Whether this game's fights swap colours 0 and 8 (Pool and Curse do, Silver Blades and Pools of Darkness don't).
static func swaps() -> bool:
	return bool(GameData.game().get("combat_palette_swap", true)) and not EgaPicture.vga_game()


func tile(t: int) -> Image:
	return tiles[t] if t >= 0 and t < tiles.size() else null


## COMSPR.DAX's combat sprites (24x24, colour 0 transparent), by block (P16, lab): 0-2 arrows
## up, up-right and right, 128-130 down, down-right and left (the original mirrors these for the
## two left diagonals); 3/131 a thrown axe, 4/132 a flask, 5/133 Magic Missile, 6/134 lightning,
## 7/135 a boulder, 8/136 a sling stone, 9/137 sparkles, 10/138 an explosion, 11/139 the skull,
## 25/153 the grey cursor box. The pairs n / n + 128 are a missile's two frames.
func sprite(block: int) -> Image:
	# A game whose COMSPR holds the pictures in another order (game.json comspr_blocks: Pool's block -> the game's, the
	# second frame's 128 bit kept). Pools (Combat 249; Talonius' Pools combatst.pas COMSPR 0-21 into icon slots 13-34,
	# cbtacts.pas AnimateMissile, charhlp.pas PrintNameStringAnim, magic.pas's spell flight, read only; ours' blocks
	# read in the lab, combat249 spr_pools24.png): 4 the spell's spark, 5 the crackle, 6 the rock, 7 the sling stone,
	# 8 the sparkles, 9 the skull, 10 the explosion; no flask (Pools' unknown missiles fly the rock).
	var remap: Dictionary = GameData.game().get("comspr_blocks", {})
	if not remap.is_empty() and remap.has(str(block & 127)):
		block = int(remap[str(block & 127)]) | (block & 128)
	var key := "s%d" % block
	if _cache.has(key):
		return _cache[key]
	var img: Image = null
	var dax := _dax("COMSPR.DAX")
	if dax and dax.blocks.has(block):
		var b: PackedByteArray = dax.blocks[block]
		var frames := _frames(b)
		if not frames.is_empty():
			var sz := _size(b)
			img = _to_image(frames[0], sz.x, sz.y, true)
	_cache[key] = img
	return img


## Icon for a monster of MON<file_no>CHA block `id`.
## A game.json "cpic_file" is the one CPIC whatever the disk (Silver Blades: CPIC1, the only one it ships; GAME.OVR
## 0x42D3B holds "CPIC" with its suffix "1" beside it; Talonius' Silver Blades maptiles.pas LoadIconAnim, read only).
## P238: ours opened CPIC2 / CPIC3 in an ECL2 / ECL3 fight and drew none of its monsters (DOSBox, Combat 206: the
## Temple Level's displacer beasts and minotaurs drawn in the original).
func monster_icon(file_no: int, id: int, attack: bool = false) -> Image:
	var fixed := int(GameData.game().get("cpic_file", 0))
	if fixed == 0 and _vga:
		fixed = 1     # Pools: CPIC's file is always CPIC1 (Talonius' Pools maptiles.pas LoadIconAnim, read only)
	if fixed > 0:
		file_no = fixed
	var key := "m%d:%d:%d" % [file_no, id, int(attack)]
	if _cache.has(key):
		return _cache[key]
	var img: Image = null
	var dax := _dax("CPIC%d.DAX" % file_no)
	var block := id + (128 if attack else 0)
	if dax and dax.blocks.has(block):
		var b: PackedByteArray = dax.blocks[block]
		var frames := _frames(b)
		if not frames.is_empty():
			var sz := _size(b)
			img = _to_image(frames[0], sz.x, sz.y, true, true)
	_cache[key] = img
	return img


## Icon for a party character, built from body, head and colours.
func character_icon(m: PartyMember, attack: bool = false) -> Image:
	var key := "c%s:%d" % [m.name, int(attack)]
	if _cache.has(key):
		return _cache[key]
	var img := record_icon(m.raw, attack)
	_cache[key] = img
	return img


## The icon a character record describes (no caching: the icon editor changes it).
func record_icon(d: PackedByteArray, attack: bool = false) -> Image:
	var offset := (64 if d[0xC0] == 2 else 0) + (128 if attack else 0)
	# Pools of Darkness' head is one picture for both poses (Talonius' Pools maptiles.pas LoadIconAnim: CHEAD loads
	# assetId twice, CBODY assetId + 128; Pool, Curse and Silver load + 128 for both, read only; DOSBox main 358
	# g358/pd/ic358c_p163a_start k03: ALTER's ICON, the ACTION icon with its head): game.json "icon_head_one_frame".
	var head_offset := offset - (128 if attack and bool(GameData.game().get("icon_head_one_frame", false)) else 0)
	var body_dax := _dax("CBODY.DAX")
	var head_dax := _dax("CHEAD.DAX")
	var img: Image = null
	if body_dax and body_dax.blocks.has(d[0xBE] + offset):
		var bb: PackedByteArray = body_dax.blocks[d[0xBE] + offset]
		var bsz := _size(bb)
		var w := bsz.x
		var h := bsz.y
		var bf := _frames(bb)
		if bf.is_empty():
			return null
		var px: PackedByteArray = bf[0]
		var key := VGA_KEY if _vga else 0
		if head_dax and head_dax.blocks.has(d[0xBD] + head_offset):
			var hb: PackedByteArray = head_dax.blocks[d[0xBD] + head_offset]
			var hsz := _size(hb)
			var hw := hsz.x
			var hh := hsz.y
			var hf := _frames(hb)
			var hp: PackedByteArray = hf[0] if not hf.is_empty() else PackedByteArray()
			for y in (mini(hh, h) if not hp.is_empty() else 0):
				for x in mini(hw, w):
					var c := hp[y * hw + x]
					if c != key:
						var under := px[y * w + x]
						# VGA: the head's pixel replaces the body's (Talonius' Pools saveload.pas MergeIcon's MCGA
						# branch, read only); EGA: laid over by OR where the body has colour.
						px[y * w + x] = c if _vga or under == 0 else (under | c)
		# Recolour
		var remap := PackedByteArray()
		for i in 16:
			remap.append(i)
		for i in 6:
			var cb := d[0xC1 + i]
			remap[BASE_COLOURS[i]] = cb & 15
			remap[BASE_COLOURS[i] + 8] = cb >> 4
		for i in px.size():
			if px[i] != key and px[i] < 16:
				px[i] = remap[px[i]]
		img = _to_image(px, w, h, true, true)
	return img


## Block ids (below 64) a part file has: the choices the icon editor steps through.
func part_ids(file_name: String) -> Array[int]:
	var out: Array[int] = []
	var dax := _dax(file_name)
	if dax != null:
		for id in dax.ids():
			if id < 64:
				out.append(id)
	out.sort()
	return out


func _dax(file_name: String) -> DaxFile:
	var key := "dax:" + file_name
	if not _cache.has(key):
		var path := _game_path.path_join(file_name)
		_cache[key] = DaxFile.open(path) if GameData.exists(path) else null
	return _cache[key]


## Colour indices for every frame of a plain picture block.
## A VGA block's frames are its bytes as they are, and its palette goes into the fight's (_pal) as the original's load
## writes the DAC's slots.
static func _frames(block: PackedByteArray) -> Array[PackedByteArray]:
	var out: Array[PackedByteArray] = []
	if _vga:
		var l := EgaPicture.vga_layout(block)
		if l.is_empty():
			return out
		for i in int(l.count):
			for c in 3:
				_pal[((int(l.first) + i) & 255) * 3 + c] = ((block[10 + i * 3 + c] & 63) * 255 + 31) / 63
		var size: int = l.w * l.h
		for f in int(l.n):
			var s: int = l.pixels + f * size
			out.append(block.slice(s, s + size))
		return out
	if block.size() < EgaPicture.HEADER_SIZE:
		return out
	var h := block.decode_u16(0)
	var w := block.decode_u16(2) * 8
	var n := block.decode_u8(8)
	var size := w * h / 2
	for f in n:
		var start := EgaPicture.HEADER_SIZE + f * size
		if start + size > block.size():
			break
		var px := PackedByteArray()
		px.resize(w * h)
		for i in size:
			var b := block[start + i]
			px[i * 2] = b >> 4
			px[i * 2 + 1] = b & 15
		out.append(px)
	return out


## A picture block's width and height: the EGA header's words (height, width in 8-pixel cells), a VGA block's bytes.
static func _size(block: PackedByteArray) -> Vector2i:
	if _vga:
		return Vector2i(block[1] * 8, block[0]) if block.size() >= 2 else Vector2i.ZERO
	return Vector2i(block.decode_u16(2) * 8, block.decode_u16(0)) if block.size() >= 4 else Vector2i.ZERO


## Colour indices to an image in the combat palette (0 and 8 swapped).
## With `transparent`, colour 0 is see-through instead.
## `icon`: a monster's or character's icon, whose colour 8 Silver Blades draws black (Talonius' Silver Blades
## maptiles.pas LoadIconAnim and saveload.pas LoadCharIconAnim: RemapPic 8 to 0 after the mask is made, read only;
## DOSBox Combat 173 op/a10: the necromancers' and the party's outlines black). With the swap, 8 is black already.
static func _to_image(px: PackedByteArray, w: int, h: int, transparent: bool, icon: bool = false) -> Image:
	var data := PackedByteArray()
	data.resize(w * h * 4)
	if _vga:
		for i in w * h:
			var v := px[i]
			data[i * 4] = _pal[v * 3]
			data[i * 4 + 1] = _pal[v * 3 + 1]
			data[i * 4 + 2] = _pal[v * 3 + 2]
			data[i * 4 + 3] = 0 if transparent and v == VGA_KEY else 255
		return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)
	var rgb := EgaPicture.PALETTE_RGB
	for i in w * h:
		var c := px[i]
		var a := 255
		if transparent and c == 0:
			a = 0
		if _swap:
			c = COMBAT_SWAP.get(c, c)
		elif icon and c == 8:
			c = 0
		data[i * 4] = rgb[c * 3]
		data[i * 4 + 1] = rgb[c * 3 + 1]
		data[i * 4 + 2] = rgb[c * 3 + 2]
		data[i * 4 + 3] = a
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)
