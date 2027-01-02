class_name CharacterSheet
extends Control
## The original's VIEW screen and its pages, drawn as the original draws them (Jeremy,
## 2026-11-12: every screen matches the original). Captured in the lab (chat 11, saves J, I,
## H and F) and matched pixel for pixel:
##
## The view page: the frame; the name light cyan at row 1; sex race AGE, alignment, class
## (white) rows 3-5; STR..CHA rows 7-12 (green); the money (jewelry, gems, platinum, gold,
## electrum, silver, copper: those held, the names right-aligned to column 20, green) from
## row 7; LEVEL and EXP row 15; AC THAC0 ENCUMBRANCE row 17; HP DAMAGE MOVEMENT row 18 (HP
## yellow below the maximum); WEAPON (the readied weapon) row 20, ARMOR row 21, STATUS row 22.
## The portrait in its own frame at the top right only from the party menu (training hall);
## the walking screen's and the camp's VIEW show none. Menu "VIEW:" (magenta) ITEMS SPELLS
## TRADE DROP EXIT; SPELLS only for someone with spells in memory.
##
## Menus as everywhere: the hot letter, or Left/Right and Enter; the chosen item's place
## carries over to the next menu (from the walking screen's VIEW, the third item is lit),
## an index past the end lights the first.
##
## ITEMS: "<NAME>'S ITEMS" (name cyan, ITEMS green), rope across at row 2, "READY ITEM" row 3,
##   the items from row 5 (YES/NO at column 2, the name at 7; the chosen one white). Menu
##   READY USE TRADE DROP HALVE JOIN EXIT (HALVE only with room for another item: fewer
##   than 16). READY toggles silently; refusals and other messages show on row 24 in green
##   for about 0.7 s (lab: MUST BE READIED, MUST BE UNREADIED, CAN'T HALVE THAT).
##   USE on a readied item with no power does nothing.
##   TRADE: the walking screen, "TRADE WITH WHOM?" (magenta) SELECT EXIT; Home/End choose.
##   DROP: "YOUR <ITEM> WILL BE GONE FOREVER" yellow at row 21, the chosen item green, menu
##   "DROP IT?" YES NO with NO lit.
## SPELLS: "<NAME>'S SPELLS IN MEMORY", rope at row 2, from row 5 the spells in memory in
##   their order, a level heading ("1ST LEVEL", magenta) wherever the level changes; the
##   spells at column 3, green, the last one white (Curse: inverse, and EXIT too). Menu " EXIT".
## TRADE (money): the walking screen, "TRADE TO?" SELECT EXIT; then the view page with the
##   chosen coin white, "SELECT TYPE OF COIN" (magenta) EXIT; Home/End choose; Enter asks
##   "HOW MUCH <COIN> WILL YOU TRADE?" (green; digits white one column after); then back to
##   the coin choice, on the first. EXIT goes back to TRADE TO?, its EXIT to the view page.
## DROP (money): the coin choice at once, "HOW MUCH <COIN> WILL YOU DROP?"; more than held
##   drops all.
## In a shop (VIEW from the shop, which shows the portrait) the item menu is READY TRADE DROP
##   HALVE JOIN SELL ID EXIT: SELL offers half the price, "I'LL GIVE YOU n GOLD PIECES FOR
##   YOUR <item>" (yellow from row 21, wrapped at 37) / "IS IT A DEAL?" YES NO, paid in the
##   largest coins; a readied item can't be sold. ID: "FOR 200 GOLD PIECES I'LL IDENTIFY YOUR
##   <item>" / "IS IT A DEAL?"; NOT ENOUGH MONEY when short (row 24, the question kept). Paid,
##   GAME.OVR 0x22F8D (lab, Combat Chat 5): an item whose record byte 53 (the hidden name
##   words) is 0 gets "I CAN'T TELL ANYTHING NEW ABOUT YOUR <item>"; otherwise byte 53 is
##   cleared and "IT LOOKS LIKE SOME SORT OF <whole name>" (HAMMER +1). Either answer shows
##   yellow from row 21 under the item list (still the old name) with IS IT A DEAL? YES NO
##   left on row 24, for about 0.7 s; then the item menu, the list with the new name. The
##   record keeps the new name and byte 53 = 0 (the original's save: " No   Hammer +1 ").
## Not compared yet: the combat-only USE question and what using an item prints.

signal closed
## In a fight: CAST chose a spell, or USE chose an item that casts one.
signal spell_chosen(id: int)
signal item_used(item: GameItem)
## A READY in a fight whose item hurt the member (an aligned sword of another alignment): its damage line, and when it
## put the member down `past` = the HP short (else -1). The fight shows the line, then gives the list back (resume).
signal member_hurt(words: String, past: int)
## In a fight: CAST from a scroll's page by a member who can't read it (game.json item_use oops_in_fight): the fight shows
## <NAME> / OOPS!, then ends the turn with the spell spent (end_for_turn) or gives the list back (resume).
signal scroll_oops(item: GameItem)

## Set once by the game: the item types (slots, hands, classes) and spell table.
static var types: ItemTypes
## A scroll's spell chosen on its page in a fight: the item -> its record byte (60-62), for
## item_spell and spend_use when the fight casts it.
static var scroll_pick := {}
static var spells: SpellTable
## Set by the game: the game folder (portraits).
static var game_path := ""
## The anti-magic shell (ECL 0x49E5 above 0): the item list offers no USE (GAME.OVR 0x21FD6, in and out of fights).
## Set by the fight (CombatScreen) and by main.
static var anti_magic := false

const MAGENTA := 13
const COIN_NAMES := ["COPPER", "SILVER", "ELECTRUM", "GOLD", "PLATINUM", "GEMS", "JEWELRY"]
const LEVEL_WORDS := ["1ST LEVEL", "2ND LEVEL", "3RD LEVEL", "4TH LEVEL", "5TH LEVEL",
	"6TH LEVEL", "7TH LEVEL", "8TH LEVEL", "9TH LEVEL"]


## A spell list's level heading. Level 0 has its own word where game.json gives one (Death Knights: "SPECIAL", DOSBox,
## Combat 211: BOO BEGONE's SILENCE 15' RADIUS under SPECIAL, lab combat211/n8.png; Talonius' Pools gdconsts.pas, read
## only, heads level 0 so); elsewhere it is headed as the 1st.
static func level_word(lv: int) -> String:
	if lv <= 0 and GameData.game().has("spell_level_zero"):
		return String(GameData.game()["spell_level_zero"])
	return LEVEL_WORDS[clampi(lv - 1, 0, LEVEL_WORDS.size() - 1)]


const MESSAGE_TIME := 0.7       # lab: a message stays about 0.7 s
const MAX_ITEMS := 16
const ID_PRICE := 200           # lab: "FOR 200 GOLD PIECES I'LL IDENTIFY YOUR BANDED MAIL"


## The shop's ID price: Pool's and Curse's 200; Silver Blades' 100 (game.json id_price; Talonius' Silver Blades viewchar.pas
## IdentifyItem, read only: "For 100 gold pieces I'll identify your ...", the purse then the pile paying 100; not filmed).
static func id_price() -> int:
	return int(GameData.game().get("id_price", ID_PRICE))

var _people: Array[PartyMember] = []
var _index := 0
var _title := ""
var _mode := "view"      # view, items, spells, whom, coin_whom, coin, amount, confirm
var _drawn_mode := ""    # the mode last drawn: Curse lights the item menu's first word as the list comes back
var _items_word := -1    # the item menu's word taken last on this list (menus items_keep_word), -1 none
var _view_word := -1     # the sheet's word taken last (menus view_keeps_word), -1 none
var _cursor := 0         # the chosen item
## The lit menu item: the highlight every horizontal menu shares (GAME.OVR 0x2CC8C's DS:0x6B2B, EclVM.menu_hl;
## main chat 122: after VIEW's EXIT, its 4th word, the walking menu lights ENCAMP).
var _pick: int:
	get:
		return EclVM.menu_hl
	set(v):
		EclVM.menu_hl = v
var _pending := ""       # what whom/confirm/coin/amount are for: trade, drop, use, sell, coin_trade, coin_drop
var _target := 0         # member chosen for a trade; -1 no one (after Esc), -2 past the party's end (bug 19)
## CAST SPELL ON WHOM's member (the original's castTarget): the one last cast on, -1 none. The session's one
## (EclVM.cast_target), shared with the camp's CAST and kept across VIEW's visits (main chat 347, DOSBox w347/a08, b05).
var _cast_target: int:
	get: return _people.find(EclVM.cast_target) if EclVM.cast_target != null else -1
	set(v): EclVM.cast_target = _people[v] if v >= 0 and v < _people.size() else null
var _trade_from := 0     # TRADE TO? / WITH WHOM? open on the last member chosen on this VIEW, else the viewed one
var _coin_asked := false # TRADE's coins: HOW MUCH asked on this visit (EXIT / Esc then go back to TRADE TO?)
var _coin := 4           # the coin type chosen
var _coin_cursor := 0    # index into the coins held
var _amount := ""
var _note := ""          # the last thing said (also the bot's log)
var _message := ""       # shown on row 24 for MESSAGE_TIME
var _question := ""      # the confirm page's line at row 21
var _reveal: GameItem = null   # ID's answer is up; this item's name changes after it
var _scroll: GameItem = null   # USE on a clerical scroll: its spell page, then WHOM
var _scroll_cursor := 0
var _scroll_target: PartyMember = null
var _said: Array = []          # the scroll spell's result lines still to show ([name, words])
var _use_it: GameItem = null   # USE on a potion, wand or ring outside a fight: the item, while its lines and WHOM show
var _use_id := 0               # and its spell
var _use_asks := false         # Silver Blades: the combat-only question waits for USES AN ITEM (item_use uses_first)
var _said_on_items := false    # the result lines show under the item list (an item used with no CAST SPELL ON WHOM)
var _rng := RandomNumberGenerator.new()
var in_shop := false     # opened from a shop's VIEW: the item menu offers SELL
## A shop's item menu offers SELL and ID; Pools' temple not (TempleScreen sets it from menus temple_no_sell_id).
var shop_sells := true
## Platinum a SELL put on the shop's pile (the seller overloaded); the shop takes it when the sheet closes.
var shop_pile_platinum := 0
## The shop's (or the temple's) pile while its VIEW is open: an ID the buyer's purse can't pay comes from it (GAME.OVR
## 0x23043); the shop takes it back when the sheet closes. Empty outside a shop.
var shop_pile := PackedInt32Array()
## No USE in the item menu: the original adds USE only in camp, walking, the wilderness and a fight (DS:0x49F3 2-5;
## GAME.OVR 0x21FDE): the training hall's party menu (mode 0) leaves it out (main chat 143, DOSBox: check 96's
## start, 3:11's hall, VIEW, ITEMS: READY TRADE DROP HALVE JOIN EXIT). Set after open(); open() clears it.
var no_use := false
## Silver Blades' vault (main chat 256's request; Talonius' Silver Blades viewchar.pas ViewCharMenu, UseItemMenu and
## DropMoneyMenu, money.pas DropMoney, read only; DOSBox main 256, data/c256/vlt/o_items.png, o_dep.png): the vault's
## pile while its VIEW is open. DEPOSIT stands for DROP on VIEW (money) and in the item menu (READY TRADE DEPOSIT HALVE
## JOIN EXIT); a deposited item goes to the end of the pile after "YOUR <ITEM> WILL BE LEFT IN THE VAULT" (yellow,
## row 21, PauseOnly; no question), deposited money onto the pile. Set after open(); open() clears it.
var vault_pile: Spoils = null
## Death Knights' vault ITEMS (Combat 213; TreasureScreen._open_items_deposit): the sheet opened on the item page, whose
## EXIT closes it (back to the vault's menu, DOSBox o_v9). Set after open(); open() clears it.
var items_only := false
var camp_look := false   # opened from the camp: CAST SPELL ON WHOM and TRADE TO? show the camp's picture
## Opened from a screen with its own picture (the treasure): the party picks (TRADE TO?, TRADE WITH
## WHOM?) show it with this place line (main chat 106, P97: DOSBox, the treasure's VIEW, TRADE: the
## treasure's picture and no place line; ours drew the walking screen's last view, an encounter's portrait).
var own_look := false
var own_view: Image
var own_place := ""
var portrait := false    # opened from the party menu: the portrait shows
## In a fight (lab, chat 11): VIEW offers ITEMS DROP EXIT (DROP lit: VIEW's place), the item
## menu READY USE DROP HALVE JOIN EXIT. USE and CAST open their pages on the fight's grey
## (the frame's black left out): USE the items page with READY lit; CAST the spells page,
## "CHOOSE SPELL:" (magenta) CAST EXIT, the last spell chosen, Home/End to choose.
var in_combat := false
var grey := false
## The lit menu item's place when the sheet closed (it carries over to the next menu).
var last_pick := 0
var _cast_cursor := 0      # CAST: the lit row of _spell_rows (a spell's row, not a level's)
var _cast_top := 0         # CAST: the list's first row on the page (NEXT / PREV)
const CAST_PAGE := 18      # rows 5-22

var _scr: GameScreen
var _timer: Timer
var _rows: Array = []    # the screen as text (for the lab and the bot)
## The encumbrance shown: worked out when the sheet opens and after item changes, not
## after money changes (lab: trading 10 silver left ENCUMBRANCE 388 on the page).
var _enc := {}
## MOVEMENT the same (P138, main chat 157, DOSBox: ARN's 4000 platinum dropped from camp VIEW left
## ENCUMBRANCE 7116 and MOVEMENT 3 on the page, back on VIEW's menu too; the coin rows close up at once).
var _move := {}
## Kept for the lab's sheet= key and the bot: the screen as text, and the bottom line.
var _body := Label.new()
var _foot := Label.new()


func _init() -> void:
	_body.visible = false
	_foot.visible = false
	add_child(_body)
	add_child(_foot)


## Opens the sheet on people[start]. `pick`: the place of the menu item that opened it
## (the walking screen's VIEW is the third).
func open(people: Array[PartyMember], title: String, start: int = 0, shop: bool = false,
		pick: int = 0, with_portrait: bool = false) -> void:
	in_shop = shop
	shop_sells = true
	no_use = false
	shop_pile_platinum = 0
	shop_pile = PackedInt32Array()
	vault_pile = null
	items_only = false
	# Curse's sheet has no portrait (viewchar.pas DisplayChar; game.json chargen "portraits" false; main chat 200, DOSBox,
	# check 752: the hall's VIEW drew none, ours drew the head and body).
	portrait = with_portrait and CurseCreation.portraits()
	camp_look = false
	own_look = false
	own_view = null
	own_place = ""
	_people = people
	_title = title
	_index = clampi(start, 0, maxi(people.size() - 1, 0))
	_target = _index
	_trade_from = _index    # tradeTarget := curChar on VIEW's entry (Talonius' viewchar.pas, read only)
	if not people.is_empty() and not people[_index].is_monster:
		people[_index].refresh_load_word()     # VIEW's entry works the record out again (GAME.OVR 0x2165C)
	_mode = "view"
	_view_word = -1
	_drawn_mode = ""
	_note = ""
	_message = ""      # `pick`: unused; the shared highlight is as the menu that opened the sheet left it
	# From the global generator, which RECORD MY GAME's seed (main _seed_all) sets: a replay rolls the same
	# dice (main chat 72: a camp scroll's d8 differed); random otherwise, as Godot seeds it at start.
	_rng.seed = randi()
	_measure()
	if _scr == null:
		_build()
	visible = true
	_refresh()


## In a fight: VIEW (black, the fight's menus), USE (the items page on grey) or CAST (the
## spells page on grey, to choose a spell).
func open_combat(people: Array[PartyMember], index: int, what: String, pick: int) -> void:
	in_combat = true
	grey = what != "view" and CombatArt.swaps()     # Silver Blades' fights have no grey (no combat palette)
	open(people, "COMBAT", index, false, pick)
	if what == "use":
		_mode = "items"
		_cursor = 0
		_pick = 0
	elif what == "cast":
		_mode = "cast"
		_pick = 0
		# The original opens the list on the page's last spell, the page being the list's first 18 rows (rows
		# 5-22; DOSBox, Combat Chat 52: ELWEN's 19 spells, 22 rows with the level lines, opened lit on the second
		# STINKING CLOUD at row 22, FIREBALL on the NEXT page; Player 48's p45i5: Home, Home took HOLD PERSON).
		_cast_top = 0
		var vis := _cast_visible()
		_cast_cursor = vis[vis.size() - 1] if not vis.is_empty() else 0
	_refresh()


## Straight to the item page (Death Knights' vault ITEMS).
func open_items() -> void:
	_mode = "items"
	_cursor = 0
	_pick = 0
	_refresh()


func _close() -> void:
	last_pick = _pick
	visible = false
	in_combat = false
	grey = false
	closed.emit()


func _build() -> void:
	ShopScreen._fill(self, 0)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	ShopScreen._fill(bg, 0)
	add_child(bg)
	_scr = GameScreen.new()
	add_child(_scr)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(func() -> void:
		_message = ""
		var was_id := _mode == "id_reply"
		if was_id:
			_end_id_reply()
		elif _mode == "item_uses":
			_after_uses()
		elif _mode == "deposit_note":
			_deposit_item()
		elif _mode == "scroll_said":
			_next_said()
		elif _mode == "pal_said":
			_mode = "view"
			_pick = _pal_back_pick()
		elif _mode == "scroll_oops":
			_scroll = null
			_mode = "items"
		_refresh()
		# Keys typed during a timed text (ID's answer, an item's USES AN ITEM, a spell's result) wait for the menu
		# after it, which reads them as the get-key does (KeyBurst: one kind, the last key).
		if _held_key.has_key() and _mode not in ["item_uses", "scroll_said"]:
			var ev := _held_key.take()
			if ev != null and visible:
				_unhandled_input(ev))
	add_child(_timer)


func _who() -> PartyMember:
	return _people[_index] if _index < _people.size() else null


func _editable() -> bool:
	var m := _who()
	return m != null and not m.is_monster and types != null


static func item_label(it: GameItem) -> String:
	# P30: an item read from a character's .ITM file (a save) keeps the record's cached name,
	# which is blank for monster loot (MONnITM); name it from its words as the original does.
	var named := false
	if game_path != "":
		var names := ItemNames.shared(game_path)
		named = names.is_loaded()
		if named and it.name == "":
			it.name = names.name_of(it)
	var label := it.name if it.name != "" else "(item type %d)" % it.type
	# The original builds the shown name from the record's words each time (START.EXE 0x1210, the stack's "S"), not
	# from the cached text (Combat Chat 58, DOSBox: check 24's start, BRAM's ITEMS "2 JAVELINS" where the record caches
	# "2 Javelin"; ours showed 2 JAVELIN).
	if named and it.raw.size() >= GameItem.SIZE:
		var built := ItemNames.shared(game_path).name_of(it).strip_edges()
		if built != "" and not built.is_valid_int():
			label = built
	# The plus shows only through the name's words (lab: the orc leader's scroll, plus 1, is
	# "CLERICAL SCROLL WITH 2 SPELLS"; an unidentified item's "+1" word stays hidden).
	if not named and it.plus != 0 and not label.contains("+") and not label.contains("-"):
		label += " %+d" % it.plus
	if it.count > 1:
		# The cached name may carry the count from when the record was written.
		var words := label.split(" ", false, 1)
		if words.size() == 2 and words[0].is_valid_int():
			label = words[1]
		label = "%d %s" % [it.count, label]
	return label


## The text of the screen (rows 0-24), for the lab and the bot.
func screen_text() -> String:
	var out := PackedStringArray()
	for r in _rows.size():
		var s: String = _rows[r]
		if s.strip_edges() != "":
			out.append("%2d|%s" % [r, s.rstrip(" ")])
	return "\n".join(out)


# --- drawing ---------------------------------------------------------------------------

func _t(col: int, row: int, s: String, color: int) -> void:
	_scr.text(col, row, s, color)
	if row >= 0 and row < _rows.size():
		var line: String = _rows[row]
		_rows[row] = line.left(col) + s + line.substr(mini(col + s.length(), line.length()))
		_rows[row] = (_rows[row] as String).left(40)


func _clear() -> void:
	_scr.clear()
	_scr.transparent_tiles = grey
	if grey:
		_scr.img.fill(GameScreen.EGA[8])
	_rows = []
	for r in 25:
		_rows.append(" ".repeat(40))


func _frame(rope_row: int = -1, with_portrait: bool = false) -> void:
	var g := _scr
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 23, 22)
	for r in range(1, 23):
		g.tile(0, r, 21)
		g.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]:
		g.tile(p.x, p.y, 20)
	if rope_row > 0:
		for c in range(1, 39):
			g.tile(c, rope_row, 22)
		g.tile(0, rope_row, 20)
		g.tile(39, rope_row, 20)
	if with_portrait:
		for c in range(27, 40):
			g.tile(c, 12, 22)
		for r in range(1, 12):
			g.tile(27, r, 21)
		for p in [Vector2i(27, 0), Vector2i(27, 12), Vector2i(39, 12)]:
			g.tile(p.x, p.y, 20)


## The coin types held, in the order the page lists them (jewelry first, copper last).
static func coins_held(m: PartyMember) -> Array[int]:
	var out: Array[int] = []
	for i in range(6, -1, -1):
		if m.money[i] > 0:
			out.append(i)
	if _boxed():
		out.reverse()     # Silver Blades lists copper first (viewchar.pas PrintMoney, DropMoneyMenu)
	return out


## Silver Blades' boxed VIEW page (game.json sheet "layout").
static func _boxed() -> bool:
	return String(GameData.game().get("sheet", {}).get("layout", "")) == "boxed"


func _readied_in(m: PartyMember, slot: int) -> GameItem:
	if types == null:
		return null
	for it in m.items:
		if it.readied and types.slot(it.type) == slot:
			return it
	return null


func _draw_page(m: PartyMember, coin_lit: int = -1) -> void:
	# VIEW's page works the cached THAC0 and AC (+0x110/+0x111) out again (GAME.OVR 0x2165C; main chat 82).
	m.refresh_cache()
	if _boxed():
		_draw_boxed_page(m, coin_lit)
		return
	var W := GameScreen.WHITE
	var G := GameScreen.GREEN
	var show_portrait := portrait and not m.is_monster and game_path != ""
	_frame(-1, show_portrait)
	if show_portrait:
		# The record keeps the choices 1-based (0xBB head, 0xBC body; checked on Thrender: 4, 1).
		var pic := CharacterCreator.portrait_for(game_path, (m.raw[0xBB] if m.raw.size() > 0xBC else 1) - 1,
			(m.raw[0xBC] if m.raw.size() > 0xBC else 1) - 1)
		if pic != null:
			_scr.img.blit_rect(pic, Rect2i(0, 0, 88, 88), Vector2i(224, 8))
	_t(1, 1, m.name, GameScreen.CYAN)
	# GAME.OVR 0x210CC (main chat 104, DOSBox: SWORDSMAN's VIEW): a hired NPC (record 0x84 above 0x7F) is marked.
	if not m.is_monster and m.raw.size() > 0x84 and m.raw[0x84] > 0x7F:
		_t(m.name.length() + 3, 1, "(NPC)", G)
	if m.is_monster:
		_t(1, 3, "MONSTER", W)
	else:
		_t(1, 3, "%s %s AGE %d" % [m.gender, m.race, m.age], W)
		_t(1, 4, m.alignment, W)
		_t(1, 5, m.char_class.replace("MAGE", "MAGIC-USER"), W)
	var names := ["STR", "INT", "WIS", "DEX", "CON", "CHA"]
	for i in 6:
		var v := str(m.stats[i])
		if i == 0 and m.stats[0] == 18 and m.strength_exceptional > 0:
			v += "(%02d)" % (m.strength_exceptional % 100)
		_t(1, 7 + i, names[i], G)
		_t(5, 7 + i, v, G)
	var held := coins_held(m)
	for k in held.size():
		var name: String = PartyMember.coin_names()[held[k]]
		var color := W if k == coin_lit else G
		_t(20 - name.length(), 7 + k, name, color)
		_t(21, 7 + k, str(m.money[held[k]]), color)
		if k == coin_lit and GameScreen.inverse_highlight():
			# Curse: the lit coin as one inverse line from its name to its count (DOSBox, main chat 198, lab ck94's DROP)
			_scr.text_inverse(20 - name.length(), 7 + k, name + " " + str(m.money[held[k]]))
	var levels := PackedStringArray()
	for c in m.class_indices():
		levels.append(str(m.level_in(c)))
	_t(1, 15, "LEVEL", W)
	_t(7, 15, "/".join(levels) if not levels.is_empty() else "0", W)
	_t(17, 15, "EXP", W)
	_t(21, 15, str(m.experience), W)
	_t(1, 17, "AC", W)
	_t(4, 17, str(m.ac), G)
	_t(9, 17, "THAC0", W)
	_t(15, 17, str(m.thac0), G)
	_t(22, 17, "ENCUMBRANCE", W)
	_t(34, 17, str(_enc.get(m, m.encumbrance())), G)
	_t(1, 18, "HP", W)
	_t(4, 18, str(m.hp), GameScreen.YELLOW if m.hp < m.hp_max else G)
	_t(8, 18, "DAMAGE", W)
	_t(15, 18, PartyMember.dice_text(m.damage).to_upper(), G)
	_t(25, 18, "MOVEMENT", W)
	# The page doubles the movement while Slowed and halves it while Hasted (GAME.OVR's sheet, a byte: main chat 161,
	# DOSBox at 3:0's camp, LIRA's Potion of Speed: MOVEMENT 9, then 4; Talonius' Pool v1.3, viewchar.pas, led there).
	var mv: int = _move.get(m, m.movement)
	if m.has_affect(CombatSpells.EFFECT_SLOW):
		mv = (mv * 2) & 0xFF
	if m.has_affect(CombatSpells.EFFECT_HASTE):
		mv /= 2
	_t(34, 18, str(mv), G)
	# The two lines come from the item-line routine too (GAME.OVR 0x21489, 0x214E3: START.EXE 0xBA:0x442 at
	# column 8), which puts "* " before a magic item's name while any member has Detect Magic.
	var detect := PartyMember.party_detects_magic(_people)
	var weapon := _readied_in(m, ItemTypes.SLOT_WEAPON)
	if weapon != null:
		_t(1, 20, "WEAPON", W)
		_t(8, 20, ("* " if detect and weapon.detect_magic_marks() else "") + item_label(weapon).to_upper(), G)
	var armor := _readied_in(m, ItemTypes.SLOT_ARMOR)
	if armor != null:
		_t(2, 21, "ARMOR", W)
		_t(8, 21, ("* " if detect and armor.detect_magic_marks() else "") + item_label(armor).to_upper(), G)
	_t(1, 22, "STATUS", W)
	_t(8, 22, m.status_name(), G)
	if _orders_on(m):
		_t(24, 22, "ORDER", W)
		_t(30, 22, SmartQuick.ORDER_NAMES[clampi(m.quick_order, 0, 4)], G)


## Silver Blades' VIEW page (game.json sheet "layout" "boxed"; Talonius' Silver Blades viewchar.pas DisplayChar,
## PrintStat, PrintMoney, PrintCombatStats, border.pas DrawCharViewFrame, charhlp.pas PrintHitPoints, PrintArmorClass,
## Int32Str, read only; DOSBox main chat 258, lab data/c258/tmp258/tf/view_garret.png, view_pooled.png): rules across
## rows 8, 16 and 20 and an upright at column 19 (rows 9-19); STATUS on the name's row, HIT POINTS cur/max beside the
## age, the experience with commas centred under EXPERIENCE:, the abilities in the box's left half and the coins in its
## right (copper first, counts to column 37), AC / THAC0 / DAMAGE and ENCUMBRANCE / MOVEMENT right-aligned below, the
## readied weapon and armour on rows 21-22.
func _draw_boxed_page(m: PartyMember, coin_lit: int = -1) -> void:
	var W := GameScreen.WHITE
	var G := GameScreen.GREEN
	_frame()
	var sheet: Dictionary = GameData.game().get("sheet", {})
	# Pools of Darkness (game.json sheet rules false; Combat 238, DOSBox main chat 307 lab data/c307/pd307/ext_p231_inn3
	# k10: VIEW ALWYN; Talonius' Pools border.pas DrawCharViewFrame, read only: ClearBox and the outer frame only): the
	# same rows and columns with no rules across and no upright.
	var rules := bool(sheet.get("rules", true))
	if rules:
		for r in [8, 16, 20]:
			for c in 40:
				_scr.tile(c, r, 22)
		for r in range(9, 20):
			if r != 16:
				_scr.tile(19, r, 21)
	if rules and not bool(sheet.get("mid_pillar_caps", false)):
		# Silver Blades: the middle pillar runs on through the stats box's bottom row and the next box's top row.
		# Champions (game.json sheet mid_pillar_caps; Combat Chat 186, DOSBox, the Champions lab's save G, VIEW SIR LOIN):
		# a base at row 15 and a top at row 17, as the frame puts them.
		_scr.fixed_side(19, 15)
		_scr.fixed_side(19, 17)
	# Death Knights (Combat 221, DOSBox lab combat221 f/g51: VIEW SIR LOIN in light magenta): a member who can level up
	# is named in the game's level-up colour, as on the party list (game.json name_level_up).
	var name_col := GameScreen.CYAN
	var lu: Dictionary = GameData.game().get("name_level_up", {})
	if lu.has("at") and String(lu["at"]).hex_to_int() < m.raw.size() and m.raw[String(lu["at"]).hex_to_int()] != 0:
		name_col = int(lu.get("colour", name_col))
	_t(1, 1, m.name, name_col)
	_t(20, 1, "STATUS:", W)
	_t(27, 1, m.status_name(), G)
	_t(1, 3, m.gender, W)
	_t(8, 3, "%d YEARS" % m.age, W)
	_t(20, 3, "HIT POINTS", W)
	var hp := str(m.hp)
	_t(31, 3, hp, GameScreen.YELLOW if m.hp < m.hp_max else G)
	_t(31 + hp.length(), 3, "/%d" % m.hp_max, G)
	_t(1, 4, m.alignment, W)
	var g_rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	_t(20, 4, _game_name(sheet.get("race", {}), g_rec, m.race), W)
	var class_line := _game_name(sheet.get("class", {}), g_rec, m.char_class.replace("MAGE", "MAGIC-USER"))
	# Champions (game.json sheet class_prefix; main chat 274, DOSBox, the Player's p387 save I, camp VIEW of all six): a
	# cleric's line starts with the god (record byte 0x5D: BAND AIDA 4 MISHAKAL CLERIC, BOO BEGONE 2 MAJERE CLERIC), a
	# mage's with the robe (0x5E: MOONSHINE, LUNA TICK 1 WHITE MAGE). Multi-classes not seen: as they are.
	# Silver Blades (game.json sheet dual_line; main chat 357, DOSBox olab c340/st310/hl357b k01: Jeremy's SIR KILLEMGOOD,
	# paladin 12 with an old fighter level 8, reads PALADIN/FIGHTER and LEVEL 12/8; Talonius' Silver viewchar.pas
	# DisplayChar, read only): a human's class line adds the first earlier class whose old level is below the current
	# class's, and once any old level is held the level line is the current level, then that old level after a slash.
	var dual_old := -1
	var dual_seen := false
	if bool(sheet.get("dual_line", false)) and CurseTraining.dual_level(m) > 0:
		for c in 7:
			var o := CurseTraining.old_level(m, c)
			if o > 0:
				dual_seen = true
				if o < CurseTraining.dual_level(m):
					dual_old = c
					class_line += "/" + PartyMember.CLASSES[c].replace("MAGE", "MAGIC-USER")
					break
	var prefix: Dictionary = sheet.get("class_prefix", {}).get(class_line, {})
	if not prefix.is_empty():
		class_line = _game_name(prefix, g_rec, "") + class_line
	var order: Dictionary = sheet.get("order", {})
	if not order.is_empty() and class_line == String(order.get("class", "")):
		# Champions (game.json sheet order; Combat Chat 186): a knight's line names the order, the record's byte 0x5C (1
		# Crown, 2 Sword, 3 Rose; GAME.OVR's strings " of the Crown" / " of the Sword" / " of the Rose" after the
		# class). DOSBox, the Champions lab's save G: SIR LOIN (0x5C 1) KNIGHT OF THE CROWN.
		var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		var at := int(order.get("byte", -1))
		var names: Array = order.get("names", [])
		if at >= 0 and at < g.size() and g[at] < names.size():
			class_line += String(names[g[at]])
	_t(1, 5, class_line, W)
	var levels := PackedStringArray()
	for c in m.class_indices():
		levels.append(str(m.level_in(c)))
	if dual_seen:
		levels = PackedStringArray([str(CurseTraining.dual_level(m))])
		if dual_old >= 0:
			levels.append(str(CurseTraining.old_level(m, dual_old)))
	_t(1, 7, "LEVEL", W)
	_t(7, 7, "/".join(levels) if not levels.is_empty() else "0", W)
	if bool(sheet.get("xp_one_line", false)):
		# Champions (game.json sheet xp_one_line; Combat Chat 186, DOSBox, save G: "EXPERIENCE 3785" on row 7 from column
		# 20, all white; GAME.OVR's string "Experience " then the number, no commas).
		_t(20, 7, "EXPERIENCE %d" % m.experience, W)
	else:
		_t(24, 6, "EXPERIENCE:", W)
		# Pools (game.json sheet xp_commas false; Talonius' Pools charhlp.pas Int32Str is a plain Str, read only; DOSBox
		# main chat 307 ext_p231_inn3 k10: 4859820): no commas.
		var xp := _with_commas(m.experience) if bool(sheet.get("xp_commas", true)) else str(m.experience)
		_t(20 + (20 - xp.length()) / 2, 7, xp, G)
	var names := ["STR", "INT", "WIS", "DEX", "CON", "CHA"]
	for i in 6:
		_t(1, 9 + i, names[i], G)
		_t(6 if m.stats[i] < 10 else 5, 9 + i, str(m.stats[i]), G)
		if i == 0 and m.stats[0] == 18 and m.strength_exceptional > 0:
			_t(7, 9, "(%02d)" % (m.strength_exceptional % 100), G)
		# Main chat 276, Champions (game.json sheet changed_mark; DOSBox: AXEL GREASE's STR 21 over a base of 18): a *
		# where the current value differs from the game record's base (pairs from 0x10), or STR's exceptional from its
		# max (0x1D).
		var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		if bool(sheet.get("changed_mark", false)) and g.size() > 0x1D and (m.stats[i] != g[0x10 + 2 * i] \
				or (i == 0 and m.strength_exceptional != g[0x1D])):
			_t(12, 9 + i, "*", G)
	# DROP / TRADE's coin pick (DropMoneyMenu): the same lines, 18 wide from column 20, as a vertical menu, the lit one
	# inverse (not filmed in Silver Blades; Curse's lit coin is inverse, DOSBox main chat 198).
	var held := coins_held(m)
	# Champions (game.json sheet_coin_pick_pad): each count from the line's 15th column, left-aligned (main chat 274,
	# DOSBox, camp VIEW TRADE: SIR LOIN's STEEL 2524 and GEMS 2, BOO BEGONE's STEEL 830, all from column 34; the lit
	# line inverse to the count's end). VIEW's own page keeps them right-aligned (AXEL GREASE's STEEL 1359, GEMS 1 at 37).
	var pad := int(GameData.game().get("sheet_coin_pick_pad", 0)) if _mode in ["coin", "amount"] else 0
	for k in mini(held.size(), 7):
		var n := str(m.money[held[k]])
		var line: String = String(PartyMember.coin_names()[held[k]]).rpad(pad if pad > 0 else 18 - n.length()) + n
		if k == coin_lit:
			_t(20, 9 + k, line, W)
			_scr.text_inverse(20, 9 + k, line)
		else:
			_t(20, 9 + k, line, G)
	_t(1, 17, "ARMOR CLASS", W)
	# PrintArmorClass's column comes from DisplayChar's colour table: 16 for AC 10 and up or -1 to -9, 17 for 9 to 0, 15
	# beyond (the value is green).
	var ac_col := 15
	if m.ac >= 10 or (m.ac <= -1 and m.ac >= -9):
		ac_col = 16
	elif m.ac >= 0:
		ac_col = 17
	_t(ac_col, 17, str(m.ac), G)
	_t(20, 17, "ENCUMBRANCE", W)
	_t(33, 17, str(_enc.get(m, m.encumbrance())).lpad(5), G)
	_t(1, 18, "THAC0", W)
	_t(16, 18, str(m.thac0).lpad(2), G)
	_t(20, 18, "MOVEMENT", W)
	_t(35, 18, str(_move.get(m, m.movement)).lpad(3), G)
	_t(1, 19, "DAMAGE", W)
	_t(11, 19, PartyMember.dice_text(m.damage).to_upper().lpad(7), G)
	var detect := PartyMember.party_detects_magic(_people)
	var weapon := _readied_in(m, ItemTypes.SLOT_WEAPON)
	if weapon != null:
		_t(1, 21, ("* " if detect and weapon.detect_magic_marks() else "") + item_label(weapon).to_upper(), G)
	var armor := _readied_in(m, ItemTypes.SLOT_ARMOR)
	if armor != null:
		_t(1, 22, ("* " if detect and armor.detect_magic_marks() else "") + item_label(armor).to_upper(), G)


## 433321 -> "433,321" (charhlp.pas Int32Str).
static func _with_commas(v: int) -> String:
	var d := str(absi(v))
	var out := ""
	while d.length() > 3:
		out = "," + d.right(3) + out
		d = d.left(-3)
	return ("-" if v < 0 else "") + d + out


func _heading(m: PartyMember, what: String) -> void:
	# Pools (main chat 314, *seen*: pdlab from H_p178_foyer, the scrolls room's loot VIEW, ITEMS, data/g314/pd/pa2_H_p178_foyer
	# k17: HALDOR'S in light magenta; Talonius' Pools charhlp.pas DisplayCreatureName, read only, names the heading as the
	# list does): a member who can level up is named in the level-up colour here too, as on the sheet's first line.
	var name_col := GameScreen.CYAN
	var lu: Dictionary = GameData.game().get("name_level_up", {})
	if lu.has("at") and String(lu["at"]).hex_to_int() < m.raw.size() and m.raw[String(lu["at"]).hex_to_int()] != 0:
		name_col = int(lu.get("colour", name_col))
	_t(1, 1, m.name + "'S", name_col)
	_t(m.name.length() + 4, 1, what, GameScreen.GREEN)


## The item list cut at row 15 over a text box (rows 17-22): an item's USES AN ITEM and its result lines.
func _draw_item_box(m: PartyMember) -> void:
	if bool(GameData.game().get("item_use", {}).get("whole_box", false)):
		# Silver Blades: no bar across the box; the lines go in its rows 17-22 (DOSBox, save J: film nk frame 71,
		# TOMAS / USES AN ITEM / NECKLACE; use4, GARRET's POTION)
		_draw_items(m, false, 16)
	else:
		_draw_items(m, false, 15)
		for c in range(1, 39):
			_scr.tile(c, 16, 22)
		_scr.tile(0, 16, 20)
		_scr.tile(39, 16, 20)
	if not _said.is_empty():
		_t(1, 18, _said[0][0], GameScreen.CYAN)
		_t(1, 19, _said[0][1], GameScreen.GREEN)
	_menu(_item_menu(), 0)


func _draw_items(m: PartyMember, cursor_lit: bool, last_row := 99) -> void:
	# Silver Blades' list frame has no rope under the title (border.pas DrawListFrame; game.json menus list_title_rope;
	# DOSBox main chat 258, lab data/c258/tmp258/tf/items_garret.png).
	_frame(2 if bool(GameData.game().get("menus", {}).get("list_title_rope", true)) else -1)
	_heading(m, "ITEMS")
	_t(1, 3, "READY", GameScreen.WHITE)
	_t(7, 3, "ITEM", GameScreen.WHITE)
	# Detect Magic (START.EXE 0xBA:0x443, main's chat 26 lab): while any member has its effect,
	# "* " goes before the name of a magic item (" YES  * FLAIL" for a +1 flail).
	var detect := PartyMember.party_detects_magic(_people)
	# Death Knights (Combat 213, DOSBox lab combat213 o_bk4.png, o_v7.png: " YES PLATE MAIL +1"): the name one column
	# nearer, at 6; the heading's ITEM stays at 7.
	var name_col := int(GameData.game().get("menus", {}).get("item_name_col", 7))
	for i in mini(m.items.size(), MAX_ITEMS):
		if 5 + i > last_row:
			break
		var it := m.items[i]
		var lit := i == _cursor and cursor_lit and _message == ""
		var color := GameScreen.WHITE if lit else GameScreen.GREEN
		var mark := "* " if detect and it.detect_magic_marks() else ""
		if lit and GameScreen.inverse_highlight():
			# Curse (main chat 188, DOSBox lab data/c188/hl/v5.png, the camp's VIEW ITEMS): the lit line one inverse block
			# from column 2 to the name's end, the gap included.
			var line := ("YES" if it.readied else "NO").rpad(name_col - 2) + mark + item_label(it).to_upper()
			_t(2, 5 + i, line, GameScreen.WHITE)
			_scr.text_inverse(2, 5 + i, line)
		else:
			_t(2, 5 + i, "YES" if it.readied else "NO", color)
			_t(name_col, 5 + i, mark + item_label(it).to_upper(), color)
		_scr.list_line(5 + i, i)
	if cursor_lit:
		_scr.list_chosen(_cursor, KEY_HOME, KEY_END)      # mouse step 2: a click picks the line


## A spell list the way Curse builds it (content game.json "spell_list_counts"; Combat Chat 92: Talonius' Curse
## magic.pas AddSpellToList and GenerateSpellList, read only; DOSBox, Player 113's h5: NESSA's "MAGIC MISSILE (6)",
## "STINKING CLOUD (8)", the light on the last row, HOLD MONSTERS): each spell once, by level, in the order first met
## within its level, a repeat counted as " (n)"; a level heading where the level changes. Rows [text, id].
static func counted_rows(table: SpellTable, ids: Array) -> Array:
	var order := []
	var counts := {}
	for id in ids:
		if id <= 0:
			continue
		if counts.has(id):
			counts[id] += 1
			continue
		var lv := table.level(id) if table != null else 1
		var at := order.size()
		for i in order.size():
			if (table.level(order[i]) if table != null else 1) > lv:
				at = i
				break
		order.insert(at, id)
		counts[id] = 1
	var rows := []
	var last := -1
	for id in order:
		var lv := table.level(id) if table != null else 1
		if lv != last:
			rows.append([level_word(lv), 0])
			last = lv
		var name: String = table.name_of(id) if table != null else str(id)
		rows.append([name + (" (%d)" % counts[id] if counts[id] > 1 else ""), id])
	return rows


func _spell_rows(m: PartyMember) -> Array:
	var rows := []
	var last := -1
	# The record keeps them last first (party_member.gd reads 0x2B down); the page lists
	# them in the record's own order.
	if GameData.game().get("spell_list_counts", false):
		var ids := []
		for k in range(m.memorized.size() - 1, -1, -1):
			if m.memorized[k] < PartyMember.LEARNING:
				ids.append(m.memorized[k])
		return counted_rows(spells, ids)
	for k in range(m.memorized.size() - 1, -1, -1):
		var id := m.memorized[k]
		if id >= PartyMember.LEARNING:
			continue
		var lv := spells.level(id) if spells != null else 1
		if lv != last:
			rows.append([level_word(lv), 0])
			last = lv
		rows.append([spells.name_of(id) if spells != null else str(id), id])
	return rows


func _draw_spells(m: PartyMember) -> void:
	# The item list's frame (Talonius' Silver and Pools viewchar.pas SpellMenu: DrawListFrame, read only): Silver's and
	# Pools' without the rope under the title (menus list_title_rope; main chat 359, DOSBox olab c359/st310/vs359 k12).
	_frame(2 if bool(GameData.game().get("menus", {}).get("list_title_rope", true)) else -1)
	_heading(m, "SPELLS IN MEMORY")
	var rows := _spell_rows(m)
	var top := _cast_top if _mode == "cast" else 0
	for i in range(top, rows.size()):
		var y := 5 + i - top
		if y > 22:
			break
		if rows[i][1] == 0:
			_t(1, y, rows[i][0], MAGENTA)
		else:
			var lit := i == rows.size() - 1 if _mode != "cast" else i == _cast_cursor
			_t(3, y, String(rows[i][0]).to_upper(), GameScreen.WHITE if lit else GameScreen.GREEN)
			# Curse: the lit spell and the lone EXIT in inverse (main chat 211, DOSBox: SHARA's VIEW SPELLS, the last
			# spell lit from column 3 to its name's end; lab data/c211/ck217 o10, o17).
			# Death Knights inverts the lit spell on CAST's page too (Combat 211, DOSBox: MOONSHINE's first fight,
			# CAST, STINKING CLOUD (3) black on white from column 3; lab combat211/cs1.png); game.json cast_list_inverse.
			if lit and (_mode != "cast" or GameData.game().get("cast_list_inverse", false)) and GameScreen.inverse_highlight():
				_scr.text_inverse(3, y, String(rows[i][0]).to_upper())
	if _mode != "cast":
		_t(1, 24, "EXIT", GameScreen.WHITE)
		if GameScreen.inverse_highlight():
			_scr.text_inverse(1, 24, "EXIT")


## CAST's page: the spell rows of _spell_rows shown (rows _cast_top .. _cast_top + 17).
func _cast_visible() -> Array[int]:
	var rows := _spell_rows(_who())
	var out: Array[int] = []
	for i in range(_cast_top, mini(_cast_top + CAST_PAGE, rows.size())):
		if rows[i][1] != 0:
			out.append(i)
	return out


## CAST's menu: NEXT while rows lie below the page, PREV while above (the original's CAST NEXT EXIT / CAST PREV EXIT).
func _cast_menu() -> Array:
	var out := ["CAST"]
	var n := _spell_rows(_who()).size()
	if _cast_top + CAST_PAGE < n:
		out.append("NEXT")
	if _cast_top > 0:
		out.append("PREV")
	out.append("EXIT")
	return out


## NEXT / PREV: the page moves (NEXT so far that the list's end is the page's last row at most; DOSBox, Combat
## Chat 52: 22 rows, NEXT showed rows 4-21) and the lit line keeps its place on the screen (the second STINKING
## CLOUD's row 21 became the second PRAYER's; PREV took the first STINKING CLOUD's row 17 to a HOLD PERSON).
func _cast_page(down: bool) -> void:
	var n := _spell_rows(_who()).size()
	var at := _cast_cursor - _cast_top
	_cast_top = mini(_cast_top + CAST_PAGE, maxi(n - CAST_PAGE, 0)) if down else maxi(_cast_top - CAST_PAGE, 0)
	var vis := _cast_visible()
	if vis.is_empty():
		return
	var want := _cast_top + at
	_cast_cursor = vis[vis.size() - 1]
	for i in vis:
		if i >= want:     # a level's line there: the spell below it (not yet seen in the original)
			_cast_cursor = i
			break


func _spell_ids() -> Array[int]:
	var out: Array[int] = []
	for r in _spell_rows(_who()):
		if r[1] != 0:
			out.append(r[1])
	return out


# --- Curse's paladin on VIEW (main chat 200) ------------------------------------------------------------------------
# Talonius' Curse viewchar.pas ViewCharMenu, CanHeal, CanCure, PaladinLayOnHands, PaladinCureDisease and fxengine.pas
# RestoreHitPoints (read only); game.json "paladin". HEAL (lay on hands) and CURE (cure disease) show for a paladin, or a
# dual-class human whose earlier paladin levels count again, outside a fight and OKAY: HEAL while the day's effect
# (recently_healed) is off, CURE while uses are left (the game record's cure_disease_at). HEAL WHOM? / CURE WHOM? on the
# walking screen; HEAL gives 2 HP a paladin level (earlier ones while they count) to an OKAY, ANIMATED, unconscious or
# dying member, even at full HP ("FEELS BETTER"; else "IS UNAFFECTED"), then 1,440 minutes of recently_healed on the
# paladin; CURE takes the six disease effects (START.EXE's list at cure_effects_at), asking CURE ANYWAY: for a member
# with none, spends a use and starts recently_cured (10,080 minutes) unless it runs; its end refills the uses
# (SpellCaster.ended). The bottom line shows for game speed x 100 ms (PrintBottomLine's PauseOnly).

var _pal_line := ""
# Silver Blades (game.json menus heal_whom_back_lit; main chat 357, DOSBox olab c340/st310/hl357c k03-k07; Talonius'
# Silver viewchar.pas ViewCharMenu puts horizChoice back after H / C, read only): the sheet's light comes back on the
# place of the word taken (HEAL's), whatever the WHOM page ends with; Esc there takes the member off and stays.
var _pal_back := -1


func _pal_back_pick() -> int:
	if _pal_back >= 0 and bool(GameData.game().get("menus", {}).get("heal_whom_back_lit", false)):
		return mini(_pal_back, maxi(_view_menu().size() - 1, 0))
	return 0


static func _pal_cfg() -> Dictionary:
	var c = GameData.game().get("paladin", {})
	return c if c is Dictionary else {}


static func paladin_levels(m: PartyMember) -> int:
	return m.level_in(3) + CurseTraining.old_level(m, 3) * CurseTraining.earlier(m)


static func cure_uses(m: PartyMember) -> int:
	var g = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var at := String(_pal_cfg().get("uses_at", "0x191")).hex_to_int()
	return int(g[at]) if g is PackedByteArray and at < g.size() else 0


static func set_cure_uses(m: PartyMember, n: int) -> void:
	var g = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var at := String(_pal_cfg().get("uses_at", "0x191")).hex_to_int()
	if g is PackedByteArray and at < g.size():
		g[at] = clampi(n, 0, 255)
		m.set_meta(PartyMember.GAME_RECORD_META, g)


func _paladin_can(m: PartyMember, what: String) -> bool:
	var cfg := _pal_cfg()
	if cfg.is_empty() or m == null or in_combat or not _editable():
		return false
	if not (m.class_id == int(cfg.get("class", 3)) or (CurseTraining.old_level(m, 3) > 0 and CurseTraining.earlier(m) == 1)):
		return false
	if m.status != PartyMember.STATUS_OKAY:
		return false
	if what == "heal":
		return not m.has_affect(int(cfg.get("recently_healed", 140)))
	return cure_uses(m) > 0


static var _disease_ids: Array = []


func _paladin_diseases() -> Array:
	if _disease_ids.is_empty():
		var rules := CreationRules.new()
		if rules.load_ds(GameData.find_game_path()):
			var at := String(_pal_cfg().get("cure_effects_at", "0")).hex_to_int()
			for i in int(_pal_cfg().get("cure_effects", 6)):
				_disease_ids.append(rules.ds_byte(at + i))
	return _disease_ids


func _paladin_diseased(t: PartyMember) -> bool:
	for id in _paladin_diseases():
		if t.has_affect(int(id)):
			return true
	return false


func _paladin_say(line: String) -> void:
	_pal_line = line.left(40)
	_mode = "pal_said"
	_timer.start(maxf(CampScreen.speed * 0.1, 0.01))


func _paladin_heal(m: PartyMember, t: PartyMember) -> void:
	var ok := t.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_UNCONSCIOUS,
		PartyMember.STATUS_DYING]
	if ok:
		t.hp = mini(t.hp + paladin_levels(m) * 2, t.hp_max)
		if t.raw.size() > 0x10D and t.raw[0x10D] == 0:
			if t.status == PartyMember.STATUS_DYING:
				t.status = PartyMember.STATUS_UNCONSCIOUS
			if t.status == PartyMember.STATUS_UNCONSCIOUS and t.hp > 0:
				# Effect 78's handler (the delayed revival) outside a fight: up again.
				t.status = PartyMember.STATUS_OKAY
				t.raw[0x10D] = 1
	SpellCaster.add_affect(m, int(_pal_cfg().get("recently_healed", 140)), 0, 1440, 0)
	_paladin_say("%s %s" % [t.name, String(_pal_cfg().get("better" if ok else "unaffected",
		"FEELS BETTER" if ok else "IS UNAFFECTED"))])


func _paladin_cure(m: PartyMember, t: PartyMember, found: bool = true) -> void:
	var ids := _paladin_diseases()
	var keep: Array = []
	for a in t.affects:
		if not int(a.effect) in ids:
			keep.append(a)
	t.affects = keep
	set_cure_uses(m, maxi(cure_uses(m) - 1, 0))
	var cured := int(_pal_cfg().get("recently_cured", 141))
	if not m.has_affect(cured):
		# Added with its end handler on (AddEffect's last argument: the record's byte 4, 1; DOSBox, check 750).
		SpellCaster.add_affect(m, cured, 0, 10080, 0)
		for a in m.affects:
			if int(a.effect) == cured:
				a["end"] = 1
	# Silver Blades (game.json paladin healthy; main chat 357, Talonius' Silver viewchar.pas PaladinCureDisease, read
	# only): YES at CURE ANYWAY on a member with none names the paladin: "<paladin> CURES THE HEALTHY".
	if not found and _pal_cfg().has("healthy"):
		_paladin_say("%s %s" % [m.name, String(_pal_cfg()["healthy"])])
		return
	_paladin_say("%s %s" % [t.name, String(_pal_cfg().get("cured", "IS CURED"))])


## The walking screen with a prompt (TRADE WITH WHOM?, TRADE TO?) and SELECT EXIT.
func _draw_whom(prompt: String, camp: bool = false) -> void:
	if camp and OverlayLook.camp_view != null:
		_scr.draw_walk(OverlayLook.camp_view, _people, _target, OverlayLook.camp_place, PackedStringArray(), [])
	elif own_look:
		_scr.draw_walk(own_view, _people, _target, own_place, PackedStringArray(), [], false, false, -1)
	else:
		_scr.draw_walk(OverlayLook.last_view, _people, _target, OverlayLook.last_place, PackedStringArray(),
			[], OverlayLook.last_wild, OverlayLook.last_overland, -1)
	_rows = []
	for r in 25:
		_rows.append(" ".repeat(40))
	_t(0, 24, prompt, MAGENTA)
	_menu(["SELECT", "EXIT"], prompt.length() + 1)
	for i in _people.size():
		_rows[4 + i] = " ".repeat(17) + _people[i].name


## A name from the game's own record byte (game.json sheet {"byte": n, "names": [...]}; Champions' race, class, god and
## robe, main chat 274): `fallback` when the game names none or the byte is past the list.
func _game_name(cfg: Dictionary, g: PackedByteArray, fallback: String) -> String:
	var at := int(cfg.get("byte", -1))
	var names: Array = cfg.get("names", [])
	if at < 0 or at >= g.size() or g[at] >= names.size():
		return fallback
	return String(names[g[at]])


func _menu(items: Array, col: int) -> void:
	var lit := EclVM.menu_lit(items.size())
	_scr.menu_line(24, items, col, lit)
	var line: String = _rows[24]
	_rows[24] = line.left(col) + " ".join(items)


func _view_menu() -> Array:
	# GAME.OVR 0x21B3C-0x21BF5 (main chat 145, DOSBox: Player 9's party from spois): ITEMS only for a member
	# carrying an item (CEDRIC, his last item dropped: VIEW:SPELLS TRADE DROP EXIT); SPELLS for any spell byte,
	# one still being memorized too (LIRA, her one spell cast and MEMORIZE picked: VIEW:ITEMS SPELLS TRADE DROP
	# EXIT; S then shows nothing and the VIEW page stays).
	var items := []
	var m := _who()
	if m != null and not m.items.is_empty():
		items.append("ITEMS")
	if m != null and not m.memorized.is_empty():
		items.append("SPELLS")
	# TRADE and DROP (money) only for a member carrying some, gems and jewelry included (main chat 86, check
	# 256: DOSBox, camp VIEW: ARN with nothing VIEW:ITEMS EXIT, with one gem ITEMS TRADE DROP EXIT). In a
	# fight the same, TRADE never (GAME.OVR 0x21C1E-0x21C7C: DROP on the money alone; main chat 144, DOSBox, Player
	# 56's 4:2 ghouls: DORN VIEW:ITEMS DROP EXIT, ELWEN with her coins poked to 0 VIEW:ITEMS SPELLS EXIT).
	var money := false
	if m != null:
		for c in m.money:
			money = money or c > 0
	if money and not in_combat and not _npc_barred(m):
		items.append("TRADE")
	if money:
		items.append("DEPOSIT" if vault_pile != null else "DROP")
	# Curse's paladin: HEAL and CURE before EXIT (viewchar.pas ViewCharMenu; main chat 200).
	if _paladin_can(m, "heal"):
		items.append("HEAL")
	if _paladin_can(m, "cure"):
		items.append("CURE")
	if _orders_on(m):
		items.append("ORDER")
	items.append("EXIT")
	return items


## GAME.OVR 0x21BFE, 0x22034, 0x22107 (main chat 104, DOSBox: SWORDSMAN's VIEW): no TRADE (money or items) and no
## SELL for a hired NPC (record 0x84 from 0x80; 0x10D set; status not 1, ANIMATED).
func _npc_barred(m: PartyMember) -> bool:
	return m != null and not m.is_monster and m.npc >= 0x80 and m.raw.size() > 0x10D and m.raw[0x10D] != 0 \
			and m.status != PartyMember.STATUS_ANIMATED


## B3: ORDER on VIEW, for the party's own members, when TACTICS FOR QUICK is SMARTER.
func _orders_on(m: PartyMember) -> bool:
	return m != null and not m.is_monster and m.npc < 128 and SmartQuick.on()


func _item_menu() -> Array:
	var m := _who()
	var room := m != null and m.items.size() < MAX_ITEMS
	# GAME.OVR 0x21FCA: USE only for a member with record +0x10D set (main chat 143, DOSBox check 558: DORN, stoned by
	# the basilisk, his Manual readied: READY TRADE DROP HALVE JOIN EXIT; ours used it, CON 18 -> 19).
	var out_of_it := m != null and not m.is_monster and m.raw.size() > 0x10D and m.raw[0x10D] == 0
	var use: Array = [] if anti_magic or out_of_it or no_use else ["USE"]
	if in_combat:
		return ["READY"] + use + ["DROP"] + (["HALVE"] if room else []) + ["JOIN", "EXIT"]
	var trade: Array = [] if _npc_barred(m) else ["TRADE"]
	var sell: Array = [] if _npc_barred(m) else ["SELL"]
	if in_shop:
		var sell_id: Array = (sell + ["ID"]) if shop_sells else []
		return ["READY"] + trade + ["DROP"] + (["HALVE"] if room else []) + ["JOIN"] + sell_id + ["EXIT"]
	return ["READY"] + use + trade + ["DEPOSIT" if vault_pile != null else "DROP"] + (["HALVE"] if room else []) \
			+ ["JOIN", "EXIT"]


func _current_menu() -> Array:
	match _mode:
		"view":
			return _view_menu() if _editable() else ["EXIT"]
		"items":
			return _item_menu()
		"spells":
			return ["EXIT"]
		"coin":
			return TreasureScreen.coin_menu()     # Pool's EXIT, Curse's SELECT EXIT (game.json coin_menu)
		"cast":
			return _cast_menu()
		"order":
			return SmartQuick.ORDER_NAMES + ["EXIT"]
		"whom", "coin_whom", "pal_whom":
			return ["SELECT", "EXIT"]
		"pal_cure_q":
			return ["YES", "NO"]
		"confirm", "id_reply":
			return ["YES", "NO"]
		"scroll":
			return ["CAST", "EXIT"]
		"scroll_whom", "scroll_said", "use_whom":
			return ["SELECT", "EXIT"]
	return []


func _refresh() -> void:
	if _scr == null:
		return
	# Curse's item list is a vertical menu, which puts the shared light on its first word each time it runs (Talonius'
	# Curse menucore.pas MenuVertical and viewchar.pas UseItemMenu, read only; DOSBox, main chat 199, p106a1's camp:
	# GARRET's unreadied SCROLL, USE: MUST BE READIED, then READY lit). game.json menus.first_word_on_open; Pool keeps it.
	if _mode == "items" and _drawn_mode != "items":
		EclVM.menu_first("items")
		# Silver and Pools keep the item menu's own light across an action: back from TRADE WITH WHOM?, DROP IT?
		# and the rest, the word taken is lit again (game.json menus items_keep_word; main chat 359, DOSBox olab
		# c359/st310/vi359d k04 TRADE, k06 DROP; pdlab g359/pd/vk359 k08 TRADE after Esc, k10 DROP; Talonius' Silver
		# viewchar.pas UseItemMenu savedChoice and Pools' own selection, read only). Ours lit the sub-menu's word's place
		# (EXIT's, NO's: USE; Pools' Esc: READY).
		if _items_word >= 0 and bool(GameData.game().get("menus", {}).get("items_keep_word", false)):
			_pick = _items_word
	elif _mode == "view":
		_items_word = -1
		# Silver puts the sheet's light back on the word taken after each of its pages (game.json menus
		# view_keeps_word; main chat 359, DOSBox olab c359/st310/vs359 k13: SPELLS, EXIT: SPELLS lit; Talonius' Silver
		# viewchar.pas ViewCharMenu restores horizChoice after I, S, T, D, H, C, read only). Ours lit ITEMS.
		if _drawn_mode != "view" and _drawn_mode != "" and _view_word >= 0 \
				and bool(GameData.game().get("menus", {}).get("view_keeps_word", false)):
			_pick = mini(_view_word, maxi(_view_menu().size() - 1, 0))
	_drawn_mode = _mode
	_clear()
	if _people.is_empty():
		_frame()
		_t(1, 1, "NOBODY TO SHOW", GameScreen.WHITE)
		_scr.update()
		return
	var m := _who()
	match _mode:
		"view":
			_draw_page(m)
			if _message == "":
				# Curse's VIEW menu has no title (main chat 188, DOSBox lab data/c188/hl/v4.png; Talonius' Curse
				# viewchar.pas, read only): game.json menus.view_title.
				var title := String(GameData.game().get("menus", {}).get("view_title", "VIEW:"))
				if title != "":
					_t(0, 24, title, MAGENTA)
				_menu(_current_menu(), title.length())
		"items":
			_draw_items(m, true)
			if _message == "":
				_menu(_item_menu(), 0)
		"confirm", "id_reply":
			if _mode == "confirm" and _pending == "use" and _scroll != null:
				# A combat-only spell chosen on a scroll's page outside a fight: the page stays, its spell unlit, and
				# "THAT ITEM" / "IS A COMBAT-ONLY ITEM..." green on rows 19-20 (Combat Chat 62, DOSBox: BAKSHI under Read
				# Magic, MAGIC MISSILE's page; ours drew the item list and one yellow line at row 21).
				_draw_scroll(m, false)
				_t(1, 19, "THAT ITEM", GameScreen.GREEN)
				_t(1, 20, "IS A COMBAT-ONLY ITEM...", GameScreen.GREEN)
			elif _pending == "use" and _uses_first():
				# Silver Blades (magic.pas CastSpell, read only; DOSBox, save J: TOMAS's NECKLACE, film nk frames 76-77):
				# rows 17-22 cleared, "THAT ITEM" and the words green on rows 19-20, under the item list.
				_draw_items(m, false)
				_scr.img.fill_rect(Rect2i(8, 17 * 8, 38 * 8, 6 * 8), GameScreen.EGA[0])
				_t(1, 19, "THAT ITEM", GameScreen.GREEN)
				_t(1, 20, "IS ONLY USEFUL ON LOCKED DOORS." if _use_id == 31 else "IS A COMBAT-ONLY ITEM...",
						GameScreen.GREEN)
			else:
				_draw_items(m, false)
				var q := PrintWrap.lines(_question, 38)   # the original's printer (main chat 106); lab: "...IDENTIFY" (33) then "YOUR BANDED MAIL"
				for i in q.size():
					_t(1, 21 + i, q[i], GameScreen.YELLOW)
			# Pools asks LOSE IT? (game.json menus drop_prompt; main chat 359, DOSBox pdlab g359/pd/vk359 k09; Talonius' Pools
			# gdconsts.pas loseItemPrompt, read only).
			var drop_q := String(GameData.game().get("menus", {}).get("drop_prompt", "DROP IT?"))
			var prompt := {"drop": drop_q, "sell": _sell_prompt(_item()), "id": "IS IT A DEAL?", "use": "USE IT?"}.get(_pending, "?") as String
			if _message == "":
				_t(0, 24, prompt, MAGENTA)
				_menu(["YES", "NO"], prompt.length() + 1)
		"spells":
			_draw_spells(m)
		"scroll":
			_draw_scroll(m)
		"scroll_oops":
			# PrintCreatureMessage outside a fight over the scroll's page: rows 17-22 cleared, the name, OOPS! below; the
			# spell unlit, CAST still lit (DOSBox, lab data/c200/oops: DURGIN's MU scroll, frames g056-g062).
			_draw_scroll(m, false)
			_t(0, 24, "CHOOSE SPELL:", MAGENTA)
			_menu(["CAST", "EXIT"], 14)
			_scr.img.fill_rect(Rect2i(8, 17 * 8, 38 * 8, 6 * 8), GameScreen.EGA[0])
			_t(1, 18, m.name, GameScreen.name_color(m))
			_t(1, 19, "OOPS!", GameScreen.GREEN)
		"scroll_whom", "use_whom":
			_draw_whom("CAST SPELL ON WHOM", camp_look)
		"deposit_note":
			_draw_items(m, false)
			var dq := PrintWrap.lines(_question, 38)
			for i in dq.size():
				_t(1, 21 + i, dq[i], GameScreen.YELLOW)
		"item_uses":
			_draw_item_box(m)
			if _use_it != null:
				_t(1, 22, item_label(_use_it).to_upper(), GameScreen.GREEN)
		"scroll_said":
			if _said_on_items:
				_draw_item_box(m)
			else:
				_draw_whom("CAST SPELL ON WHOM", camp_look)     # typed over WHOM's screen, the camp's picture kept
				if not _said.is_empty():
					_t(1, 18, _said[0][0], GameScreen.CYAN)
					_t(1, 19, _said[0][1], GameScreen.GREEN)
		"cast":
			_draw_spells(m)
			_t(0, 24, "CHOOSE SPELL:", MAGENTA)
			# Death Knights: CAST straight after the colon, column 13 (same frame); game.json cast_menu_col.
			_menu(_cast_menu(), int(GameData.game().get("cast_menu_col", 14)))
		"order":
			_draw_page(m)
			_t(0, 24, "ORDER:", MAGENTA)
			_menu(_current_menu(), 6)
		"whom":
			_draw_whom("TRADE WITH WHOM?", camp_look)
		"coin_whom":
			_draw_whom("TRADE TO?", camp_look)
		"pal_whom":
			_draw_whom("HEAL WHOM? " if _pending == "pal_heal" else "CURE WHOM? ", camp_look)   # SelectChar's prompts end in a space: SELECT at column 12 (DOSBox, check 750)
		"pal_said":
			_draw_whom("", camp_look)
			_rows[24] = " ".repeat(40)
			_scr.img.fill_rect(Rect2i(0, 24 * 8, GameScreen.W, 8), GameScreen.EGA[0])
			_t(0, 24, _pal_line, GameScreen.GREEN)
		"pal_cure_q":
			# PrintCreatureMessage outside a fight: the box cleared, the name on row 18, the words from row 19.
			_draw_whom("", camp_look)
			_scr.img.fill_rect(Rect2i(8, 17 * 8, 38 * 8, 6 * 8), GameScreen.EGA[0])
			_scr.img.fill_rect(Rect2i(0, 24 * 8, GameScreen.W, 8), GameScreen.EGA[0])
			var tgt: PartyMember = _people[_target]
			_t(1, 18, tgt.name, GameScreen.name_color(tgt))
			_t(1, 19, String(_pal_cfg().get("not_diseased", "IS NOT DISEASED")), GameScreen.GREEN)
			var q := String(_pal_cfg().get("cure_anyway", "CURE ANYWAY:"))
			_rows[24] = " ".repeat(40)
			_t(0, 24, q, MAGENTA)
			_menu(["YES", "NO"], q.length() + 1)
		"coin":
			if _message != "":
				# A refusal (Champions' OVERLOADED, menus trade_says_overloaded) alone on row 24, no coin lit (main chat
				# 274, DOSBox: tr274/tl_0.png).
				_draw_page(m, -1)
			else:
				_draw_page(m, _coin_cursor)
				_t(0, 24, "SELECT TYPE OF COIN", MAGENTA)
				# Curse's sheet passes ' Select' (a leading space: viewchar.pas, read only): its menu from column 21 (DOSBox, ck94)
				_menu(TreasureScreen.coin_menu(), int(GameData.game().get("sheet_coin_col", 20)))
		"amount":
			_draw_page(m)
			var q := "HOW MUCH %s WILL YOU %s?" % [PartyMember.coin_names()[_coin], "TRADE" if _pending == "coin_trade" \
					else ("DEPOSIT" if vault_pile != null else "DROP")]
			_t(0, 24, q, GameScreen.GREEN)
			_t(q.length() + 1, 24, _amount, GameScreen.WHITE)
	if _message != "":
		_t(0, 24, _message, GameScreen.GREEN)
	_scr.update()
	_body.text = screen_text()
	_foot.text = _rows[24].strip_edges() if _rows.size() > 24 else ""


## The original offers SPELLS to those with spells in memory.
func _has_spells(m: PartyMember) -> bool:
	if m == null:
		return false
	for id in m.memorized:
		if id < PartyMember.LEARNING:
			return true
	return false


func _caster() -> bool:
	return _has_spells(_who())


func _item() -> GameItem:
	var m := _who()
	return m.items[_cursor] if m != null and _cursor < m.items.size() else null


## ID paid for (GAME.OVR 0x22F8D): the answer, held like a message; the name changes after it.
func _identify(it: GameItem) -> void:
	_mode = "id_reply"
	if it.raw.size() < GameItem.SIZE or it.raw[53] == 0:
		_question = "I CAN'T TELL ANYTHING NEW ABOUT YOUR %s" % item_label(it).to_upper()
		_reveal = null
	else:
		var shown := it.copy()
		shown.raw[53] = 0
		shown.name = ""
		shown.count = it.count
		_question = "IT LOOKS LIKE SOME SORT OF %s" % item_label(shown).to_upper()
		_reveal = it
	_note = _question
	_held_key.clear()
	if _timer != null:
		# a script DELAY: game speed x 225 ms (P104: speed 4's); Silver's IdentifyItem a PauseOnly, x 100 ms (game.json
		# menus id_pause_s; main chat 361, DOSBox olab sh361 k14: the list back by the 1.2 s shot; viewchar.pas, read only)
		_timer.start(CampScreen.TEXT_SPEED * float(GameData.game().get("menus", {}).get("id_pause_s", 0.225)))


var _held_key := KeyBurst.new()   # the keys typed during ID's answer, USES AN ITEM or a result line


## The vault's DEPOSIT after its line: the item to the end of the pile (Silver Blades' UseItemMenu, read only).
func _deposit_item() -> void:
	var m := _who()
	var it := _item()
	if m != null and it != null and vault_pile != null:
		m.items.erase(it)
		vault_pile.items.append(it)
	_mode = "items"
	_after_change()


func _end_id_reply() -> void:
	if _reveal != null:
		reveal_name(_reveal)
	_reveal = null
	_message = ""
	_mode = "items"
	_after_change()


## Clears the hidden name words (record byte 53) and caches the whole name in the record,
## as the original's ID does.
static func reveal_name(it: GameItem) -> void:
	if it.raw.size() < GameItem.SIZE:
		return
	it.raw[53] = 0
	recache_name(it)


## The item's name worked out again from its words, also into the record's cached name.
static func recache_name(it: GameItem) -> void:
	it.name = ""
	var label := item_label(it)
	var words := label.split(" ", false, 1)
	if it.count > 1 and words.size() == 2 and words[0].is_valid_int():
		label = words[1]
	it.name = label
	var bytes := label.to_ascii_buffer().slice(0, 41)
	it.raw[0] = bytes.size()
	for i in 41:
		it.raw[1 + i] = bytes[i] if i < bytes.size() else 0


## The fight hands the list back after a READY's damage (member_hurt): keys typed meanwhile wait for it (KeyBurst).
func hold_key(ev: InputEventKey) -> void:
	_held_key.add(ev)


func resume() -> void:
	visible = true
	_after_change()
	if _held_key.has_key():
		var ev := _held_key.take()
		if ev != null:
			_unhandled_input(ev)


func _say(text: String) -> void:
	_note = text
	_message = text.left(40)
	if text != "" and _timer != null:
		_timer.start(MESSAGE_TIME)


func _measure() -> void:
	_enc.clear()
	_move.clear()
	for p in _people:
		_enc[p] = p.encumbrance()
		_move[p] = p.movement


## CAST SPELL ON WHOM (a scroll's or an item's) opens on the member last cast on, else the viewed one: Esc or EXIT
## leaves no one (the original passes castTarget itself to SelectChar), so the next pick starts on the viewed member
## again (main chat 346, DOSBox, the Player's p117a2 save, FAELAR's REMOVE CURSE scroll: Home to NESSA, Esc, E, USE,
## CAST: FAELAR lit, frames w346/s08-s13; Talonius' Curse magic.pas lastSpellTarget and Pool's castTarget, read only).
func _cast_from() -> int:
	return _cast_target if _cast_target >= 0 and _cast_target < _people.size() else clampi(_index, 0, maxi(_people.size() - 1, 0))


## TRADE TO? / TRADE WITH WHOM? open on the last member chosen on this VIEW (the viewed one at first): the one lit
## when Esc or EXIT left the pick isn't kept (main chat 346, DOSBox at Curse's 7,13, MATHEW's coins: MARK chosen,
## then End End to LEDERA, Esc, E, TRADE: MARK lit, frames w346/p01-p05; Talonius' Curse and Pool viewchar.pas
## tradeTarget, read only).
func _open_trade_whom() -> void:
	_target = _trade_from if _trade_from < _people.size() else 0


func _after_change(items_changed: bool = true) -> void:
	for p in _people:
		p.recalculate(types)
	if items_changed:
		_measure()
		if _editable():
			_who().refresh_load_word()     # after an item action (GAME.OVR 0x224AF)
	var m := _who()
	_cursor = clampi(_cursor, 0, maxi(m.items.size() - 1, 0))
	# The ITEMS page's loop runs while the member carries an item (GAME.OVR 0x21F89, record +0xC7): the last one
	# dropped, traded or sold, the VIEW page is back (main chat 145, DOSBox: CEDRIC's seven items dropped).
	if _mode == "items" and m.items.is_empty() and _editable():
		_mode = "view"
	_refresh()


# --- item actions ---------------------------------------------------------------------

func _ready_item(m: PartyMember, it: GameItem) -> String:
	if it.readied:
		if it.cursed:
			return "IT'S CURSED"
		it.readied = false
		return " / ".join(ItemPowers.changed(m, it, false))
	var slot := types.slot(it.type)
	var hands := 0
	var blocking: GameItem = null
	var rings := 0
	for o in m.items:
		if not o.readied or o == it:
			continue
		hands += types.hands(o.type)
		if ItemTypes.ammo_slot(it.type) != "" and ItemTypes.ammo_slot(o.type) == ItemTypes.ammo_slot(it.type):
			blocking = o
		elif types.slot(o.type) == slot and slot <= 8:
			blocking = o
		elif types.slot(o.type) == 9 and slot == 9:
			rings += 1
			if rings >= 2:
				blocking = o
	if (m.class_flags & types.class_flags(it.type)) == 0:
		return "WRONG CLASS"
	if blocking != null:
		return "ALREADY USING " + item_label(blocking).to_upper()
	if hands + types.hands(it.type) > 2:
		return "YOUR HANDS ARE FULL!"
	var no := ItemPowers.refuse(m, it)
	if no != "":
		return no
	it.readied = true
	var hp0 := m.hp
	var st0 := m.status
	var lines := ItemPowers.changed(m, it, true)
	if in_combat and not lines.is_empty() and ItemPowers.handler(it) == ItemPowers.ALIGNED:
		# In a fight the damage goes through the damage routine on the fight's screen (GAME.OVR 0x11D45: 0xBA:0x2B88
		# draws the field, then 0xB0:0x7F's line, burst and fall words), and the item list comes back after it
		# (DOSBox, Combat Chat 63, sw_kob at speed 6: BAKSHI / TAKES 15 POINTS / OF DAMAGE FROM / MAGIC, the burst,
		# BAKSHI / IS KILLED with the skull, then BAKSHI'S ITEMS; ours said it on the sheet's line).
		var downed := st0 == PartyMember.STATUS_OKAY and m.status != PartyMember.STATUS_OKAY
		member_hurt.emit(lines[0], maxi((it.raw[61] >> 4) - hp0, 0) if downed else -1)
		return ""
	return " / ".join(lines)


func _is_scroll(it: GameItem) -> bool:
	return PartyMember.is_scroll(it)


## Silver Blades (game.json item_use scroll_class_list; Talonius' Silver Blades magic.pas AddScrollSpells and
## ClassCanCastSpell, read only; Combat Chat 184): a read scroll's page lists its spells in order while the reader could
## cast each from a scroll, and stops at the first one it couldn't. Elsewhere every spell on the scroll.
static func scroll_spells(m: PartyMember, it: GameItem, fighting: bool) -> Array[int]:
	var out: Array[int] = []
	if it == null:
		return out
	var by_class := bool(GameData.game().get("item_use", {}).get("scroll_class_list", false))
	for k in [60, 61, 62]:
		if it.raw.size() <= k or it.raw[k] & 0x7F == 0:
			continue
		var id: int = it.raw[k] & 0x7F
		if by_class and not scroll_class_can(m, id, fighting):
			break
		out.append(id)
	return out


## Silver Blades: can m's classes cast `id` from a scroll? A cleric spell: Wisdom over 8 and a cleric level, or a
## paladin over 8; a druid spell: Wisdom over 8 and a ranger over 6; a magic-user spell: Intelligence over 8 and a
## magic-user level (a human in body armour not in a fight), a ranger over 8, or a thief over 10. An earlier class's
## level counts once the current class has passed it. DOSBox, save J: DURGIN (fighter 8 / thief 10) and a read-or-not
## MAGE SCROLL 3 SPELLS, USE: nothing at all, the item list stays.
static func scroll_class_can(m: PartyMember, id: int, fighting: bool) -> bool:
	if spells == null or m == null:
		return false
	var act := CurseTraining.earlier(m)
	var lv := func(c: int) -> int: return maxi(m.level_in(c), CurseTraining.old_level(m, c) * act)
	var wis: int = m.stats[2] if m.stats.size() > 2 else 0
	var intel: int = m.stats[1] if m.stats.size() > 1 else 0
	match spells.spell_class(id):
		SpellTable.CLERIC:
			return wis > 8 and (lv.call(0) > 0 or lv.call(3) > 8)
		SpellTable.DRUID:
			return wis > 8 and lv.call(4) > 6
		SpellTable.MAGE:
			if intel <= 8:
				return false
			if lv.call(5) > 0 and (m.race_id != 7 or not fighting or not _wears_armour(m)):
				return true
			return lv.call(4) > 8 or lv.call(6) > 10
	return false


static func _wears_armour(m: PartyMember) -> bool:
	if types == null:
		return false
	for it in m.items:
		if it.readied and types.slot(it.type) == 2:
			return true
	return false


## Curse (game.json item_use oops_at_cast; main chat 200: Talonius' Curse viewchar.pas UseItem, read only; seen in
## DOSBox twice, main chat 170: MATHEW, paladin 5): any member's USE opens the scroll's spells; CAST by a member who
## isn't a reader prints "<NAME> / OOPS!" over the page for the item pause, the scroll kept whole, then the item list.
## Pool says OOPS! at USE.
## Silver Blades (game.json item_use uses_first; viewchar.pas UseItem, magic.pas CastSpell, read only; DOSBox, save J:
## TOMAS's NECKLACE, film nk frames 72-77): a combat-only item's USE outside a fight prints <NAME> / USES AN ITEM and the
## item first, pauses, then asks THAT ITEM / IS A COMBAT-ONLY ITEM... USE IT?; NO keeps it, YES spends a use. Curse
## too (main chat 361, DOSBox w361/y33: the question green on rows 19-20, its short pause unseen at 1.2 s); Pool's asks
## first.
static func _uses_first() -> bool:
	return bool(GameData.game().get("item_use", {}).get("uses_first", false))


static func _oops_at_cast() -> bool:
	return bool(GameData.game().get("item_use", {}).get("oops_at_cast", false))


## Pools and Silver Blades (game.json item_use oops_in_fight; Talonius' Pools and Silver viewchar.pas UseItem, read only;
## Silver seen in DOSBox, Combat 253: DURGIN / OOPS! in the Vault fight, the spell gone): in a fight the non-reader's OOPS! shows on the fight's screen, and a spell castable in a fight ends the
## turn and is gone from the scroll (EndActions, then RemoveSpellFromScroll); a camp-only one keeps the scroll and the list.
static func _oops_in_fight() -> bool:
	return bool(GameData.game().get("item_use", {}).get("oops_in_fight", false))


## USE IT?'s lit choice: NO (1), or YES (0) where game.json item_use use_yes (Pools: Talonius' Pools magic.pas CastSpell
## asks YesNoMenu with yesChoice, read only; DOSBox, Combat 252: RAIZEL's scroll, USE IT? with YES lit, o_r7 k01).
static func _use_pick() -> int:
	return 0 if bool(GameData.game().get("item_use", {}).get("use_yes", false)) else 1


## The fight ends the member's turn after a scroll's OOPS! (scroll_oops): the sheet closes as after a USE.
func end_for_turn() -> void:
	_close()


## Curse's reader: a cleric or magic-user level now or as an earlier class; else a thief over 9 on 1d100 <= 75.
func _scroll_caster(m: PartyMember) -> bool:
	if m.level_in(0) > 0 or m.level_in(5) > 0 or CurseTraining.old_level(m, 0) > 0 \
			or CurseTraining.old_level(m, 5) > 0:
		return true
	if m.level_in(6) > 9:
		var roll := (TpDice.random(100, "scroll oops") + 1) if TpDice.on else _rng.randi_range(1, 100)
		return roll <= 75
	return false


func _use_item(m: PartyMember, it: GameItem, wasted: bool) -> String:
	if not it.readied:
		return "MUST BE READIED"
	var id := 0
	if _is_scroll(it):
		if m.class_level(0) == 0 and m.class_level(1) == 0 and not _oops_at_cast():
			return "OOPS!"
		if not scroll_read(m, it):
			return ""
		if scroll_spells(m, it, in_combat).is_empty():
			return ""       # Silver Blades: nothing this reader could cast (scroll_spells)
		if not wasted and spells != null and it.raw.size() >= GameItem.SIZE:
			# Lab (Combat Chat 5, camp, Restoration and Cure Light Wounds scrolls): the
			# scroll's own page, "<NAME>'S SPELLS ON SCROLL", the last one lit (main chat 86,
			# check 250: also with the scroll at the top of the item list).
			_scroll = it
			_scroll_cursor = maxi(_scroll_ids().size() - 1, 0)
			_mode = "scroll"
			_pick = 0
			return "\u0001"
		for k in [60, 61, 62]:
			if it.raw.size() > k and it.raw[k] & 0x7F > 0:
				id = it.raw[k] & 0x7F
				break
	elif it.raw.size() > 62 and it.raw[61] > 0 and it.raw[62] < 0x80:
		id = SpellTable.from_item(it.raw[61] & 0x7F)
	if id == 0 or spells == null:
		return ""     # lab: USE on readied armour does nothing
	var combat_only := not wasted and not SpellCaster.castable_outside(spells, id)
	if combat_only and not _uses_first():
		_pending = "use"
		_question = "THAT ITEM IS A COMBAT-ONLY ITEM..."
		_mode = "confirm"
		_pick = _use_pick()
		return "\u0001"
	_use_asks = combat_only
	if wasted:
		_spend(m, it, id)
		return ""
	# A potion, wand or ring (GAME.OVR 0x22B40-0x22BF7): "<NAME>" and "USES AN ITEM" on rows 18 and 19, the item on
	# row 22, under the item list cut at row 15, then a game-speed Delay (START.EXE 0x709:0xDBE) that reads no keys:
	# a key typed meanwhile waits for the menu after it (CAST SPELL ON WHOM, or the item list). Then the spell
	# (0x96:0x39), with the camp's CAST SPELL ON WHOM for a one-member spell (Combat Chat 58, DOSBox at speed 4:
	# check 24's start, BRAM's readied potion: ours cast on BRAM himself at once, all on row 24).
	_use_it = it
	_use_id = id
	_said = [[m.name, "USES AN ITEM"]]
	_held_key.clear()
	_mode = "item_uses"
	if _timer != null:
		_timer.start(_line_time(m.name, "USES AN ITEM"))
	return "\u0001"


## A typed line's time (START.EXE 0x7782 types game speed x 10 ms a character other than spaces) and the Delay after
## it (0x709:0xDBE, game speed x 225 ms): at speed 0 none (Combat Chat 58, DOSBox: check 187's start at speed 0,
## LIRA's potion of Disappearance: the item list again at once; at speed 4 each line about 1.2 s).
## P104 (Q39, A): held at speed 4's pace whatever SETTINGS says (CampScreen.TEXT_SPEED).
## Curse (game.json "item_use", main chat 200; Talonius' viewchar.pas UseItem, read only): only the words are typed
## (game speed x 3 ms a character), then PauseOnly (game speed x 100 ms). The lab's DOSBox runs both faster
## (GARRET's SCROLL, lab data/c200/use: 83 ms at speed 4, 200 ms at speed 9; known-differences).
static func _line_time(who: String, words: String) -> float:
	var cfg: Dictionary = GameData.game().get("item_use", {})
	if not cfg.is_empty():
		return CampScreen.TEXT_SPEED * (float(cfg.get("char_s", 0.003)) * EclVM.typed_chars(words)
				+ float(cfg.get("pause_s", 0.1)))
	var chars := EclVM.typed_chars(who) + EclVM.typed_chars(words)
	return CampScreen.TEXT_SPEED * (0.010 * chars + 0.225)


## The Delay after USES AN ITEM is over: CAST SPELL ON WHOM for a one-member spell, else the spell at once.
func _after_uses() -> void:
	_said.clear()
	if _use_asks:
		# Silver Blades: the question after the item's lines (CastSpell's, called by UseItem after its PauseOnly)
		_use_asks = false
		_use_it = null
		_pending = "use"
		_question = "THAT ITEM IS A COMBAT-ONLY ITEM..."
		_mode = "confirm"
		_pick = _use_pick()
		return
	if SpellCaster.needs_member(spells, _use_id):
		_mode = "use_whom"
		_pick = 0
		_target = _cast_from()
		return
	_use_on(_who())


## The used item's spell on `target`; its result lines as a scroll's (held for their time, keys kept). With no
## CAST SPELL ON WHOM they show under the item list (DOSBox, check 187's start at speed 4: LIRA USES AN ITEM, then
## ARN / IS INVISIBLE, BRAM / IS INVISIBLE... on rows 18-19 under LIRA'S ITEMS).
func _use_on(target: PartyMember) -> void:
	var m := _who()
	_said_on_items = _mode == "item_uses"
	var lines := SpellCaster.cast_outside(spells, m, _use_id, _people, target, _rng, true)
	if not lines.is_empty() and lines[0].ends_with(" USES AN ITEM"):
		lines.remove_at(0)
	_spend(m, _use_it, _use_id)
	_use_it = null
	_show_said(lines)


## A clerical scroll's spells, in the record's order (bytes 60-62).
func _scroll_ids() -> Array[int]:
	var out: Array[int] = []
	if _scroll == null:
		return out
	return scroll_spells(_who(), _scroll, in_combat)


## The record byte of the spell lit on the scroll's page.
func _scroll_slot() -> int:
	var n := 0
	for k in [60, 61, 62]:
		if _scroll.raw[k] & 0x7F > 0:
			if n == _scroll_cursor:
				return k
			n += 1
	return 60


func _draw_scroll(m: PartyMember, lit := true) -> void:
	# The scroll's page in the list frame as the item list's (game.json menus list_title_rope; Talonius' Pools and Silver
	# Blades viewchar.pas SpellMenu, Border.DrawListFrame, read only; DOSBox, Combat 252: Pools' RAIZEL'S SPELLS ON SCROLL
	# with no rope under the title, o_r6 k01; ours drew Pool's).
	_frame(2 if bool(GameData.game().get("menus", {}).get("list_title_rope", true)) else -1)
	_heading(m, "SPELLS ON SCROLL")
	var ids := _scroll_ids()
	var row := 5
	var last := -1
	for i in ids.size():
		var lv := spells.level(ids[i]) if spells != null else 1
		if lv != last:
			_t(1, row, level_word(lv), MAGENTA)
			row += 1
			last = lv
		_t(3, row, spells.name_of(ids[i]).to_upper(), GameScreen.WHITE if lit and i == _scroll_cursor else GameScreen.GREEN)
		if lit and i == _scroll_cursor and GameScreen.inverse_highlight():
			# Curse: the lit spell one inverse block over its name (DOSBox, lab data/c200/oops/o3.png: CLOUD KILL).
			_scr.text_inverse(3, row, spells.name_of(ids[i]).to_upper())
		_scr.list_line(row, i)
		row += 1
	if not lit:
		return
	_scr.list_chosen(_scroll_cursor, KEY_HOME, KEY_END)
	_t(0, 24, "CHOOSE SPELL:", MAGENTA)
	_menu(["CAST", "EXIT"], 14)


## The scroll's chosen spell on `target` (lab: no CASTS line; "<NAME>" cyan on row 18,
## the result green on row 19, typed out, held for a Delay (_line_time); then the item list. Restoration
## on someone not drained says nothing.) The spell leaves the scroll.
func _cast_scroll(m: PartyMember, target: PartyMember) -> void:
	var it := _scroll
	var id: int = _scroll_ids()[clampi(_scroll_cursor, 0, _scroll_ids().size() - 1)]
	var lines := PackedStringArray()
	if id == LevelDrain.restoration_id():
		var ct := ClassTables.shared(game_path) if game_path != "" else null
		if ct != null:
			var said := LevelDrain.restore_any(target, ct, spells)
			if said != "":
				lines.append(said)
	else:
		lines = SpellCaster.cast_outside(spells, m, id, _people, target, _rng, true)
		if not lines.is_empty():
			lines.remove_at(0)      # "<NAME> USES AN ITEM": not shown for a scroll
	_spend_scroll(m, it, _scroll_slot())
	_scroll = null
	_said_on_items = false
	_show_said(lines)


## Result lines shown one at a time over the party (CAST SPELL ON WHOM's screen): "<NAME>" cyan on row 18, the
## rest green on row 19, each held for its time; then the item list.
func _show_said(lines: PackedStringArray) -> void:
	_said.clear()
	for l in lines:
		var who := ""
		for p in _people:
			if l.begins_with(p.name + " ") and p.name.length() > who.length():
				who = p.name
		if who != "":
			_said.append([who, l.substr(who.length() + 1)])
		else:
			_said.append(["", l])
	if _said.is_empty():
		_mode = "items"
		_after_change()
		return
	_mode = "scroll_said"
	_after_change()
	_hold_said()


func _hold_said() -> void:
	if _timer != null and not _said.is_empty():
		_timer.start(_line_time(_said[0][0], _said[0][1]))


func _next_said() -> void:
	if not _said.is_empty():
		_said.remove_at(0)
	if _said.is_empty():
		_mode = "items"
		_after_change()
	else:
		_hold_said()


## A clerical scroll gives up the spell in `slot`; its name says one spell fewer (word 48:
## 212 "With 3 Spells", 211 "With 2 Spells", 210 "With 1 Spell"; lab: 211 -> 210 after
## one of two Cure Light Wounds); an empty scroll is gone.
## The scroll spell in `slot` is used up: GAME.OVR 0x2A2A2 (PartyMember.spend_scroll_spell, main chat 76) takes the
## last of bytes 60-62 holding that spell, counts byte 48 down and drops the scroll below 210.
static func _spend_scroll(m: PartyMember, it: GameItem, slot: int) -> void:
	if slot < 60 or slot > 62 or it.raw.size() <= slot:
		return
	m.spend_scroll_spell(it, it.raw[slot] & 0x7F)
	if m.items.has(it):
		recache_name(it)


## The spell a readied item casts when used (a scroll: its first spell; a wand, potion or
## other charged item: record byte 61), 0 if none. Scrolls need a caster.
## A scroll's USE lists its spells only once it has been read (GAME.OVR 0x22AC4 -> 0x239D6 mode 2 -> 0x27466): an unread
## scroll (byte 53, its hidden flag, not 0) is read there if the user is under Read Magic (0xBA:0x2199, effect 0x10), or
## has cleric levels (+0x96) and the scroll is a cleric's (its type's slot 12); still unread, it lists nothing and the
## USE does nothing, the item list kept (DOSBox, Combat Chat 60: BAKSHI, magic-user 1, a copied unread Magic User Scroll
## of Magic Missile readied, U at the fight's item list: nothing; ours opened the scroll's page and cast).
static func scroll_read(m: PartyMember, it: GameItem) -> bool:
	if it.raw.size() < GameItem.SIZE or it.raw[53] == 0:
		return true
	var rm: int = spells.effect(PartyMember.READ_MAGIC) if spells != null else 0
	if (rm > 0 and m.has_affect(rm)) or (m.class_level(0) > 0 and types != null and types.slot(it.type) == 12):
		it.raw[53] = 0       # (only the flag: 0x27466 writes nothing else)
		return true
	return false


static func item_spell(m: PartyMember, it: GameItem) -> int:
	if types == null:
		return 0
	if PartyMember.is_scroll(it):
		if bool(GameData.game().get("item_use", {}).get("scroll_class_list", false)):
			if scroll_spells(m, it, true).is_empty():
				return 0
		elif m.class_level(0) == 0 and m.class_level(1) == 0 and not (_oops_at_cast() and _oops_in_fight()):
			return 0        # Pools: any reader gets the page, CAST decides (oops_in_fight)
		var k0: int = scroll_pick.get(it, -1)
		if k0 >= 60 and it.raw[k0] & 0x7F > 0:
			return it.raw[k0] & 0x7F
		for k in [60, 61, 62]:
			if it.raw.size() > k and it.raw[k] & 0x7F > 0:
				return it.raw[k] & 0x7F
		return 0
	if it.raw.size() > 62 and it.raw[61] > 0 and it.raw[62] < 0x80:
		return SpellTable.from_item(it.raw[61] & 0x7F)
	return 0


static func spend_use(m: PartyMember, it: GameItem, id: int) -> void:
	if types != null and PartyMember.is_scroll(it):
		# A scroll's USE spends through GAME.OVR 0x2A2A2 (0x22C77, after 0x2A255's scroll test), as SCRIBE does
		# (main chat 76): the last of bytes 60-62 holding the spell emptied, byte 48 one down, the scroll gone
		# below 210. Was: the chosen slot emptied, the scroll gone when all three were empty.
		scroll_pick.erase(it)
		m.spend_scroll_spell(it, id)
		if m.items.has(it):
			recache_name(it)
		return
	if it.raw[60] > 0:
		if it.count > 1:
			it.count -= 1
		else:
			it.raw[60] -= 1
			if it.raw[60] == 0:
				m.items.erase(it)


## A use spends a scroll's spell, a piece of a stack, or a charge (gone at none).
func _spend(m: PartyMember, it: GameItem, id: int) -> void:
	spend_use(m, it, id)


## TRADE's limit: GAME.OVR 0x23795, main's rule (PartyMember.can_take_item).
func _can_take(p: PartyMember, it: GameItem) -> bool:
	return p.can_take_item(it)


## SELL's and ID's question light YES where game.json menus deal_yes, else NO (Silver: main chat 361, DOSBox olab
## c361/st310/sh361 k08, sj361 k09 / k11 at the armoury from save D; Talonius' Silver Blades viewchar.pas SellItem and
## IdentifyItem call YesNoMenu with YES, read only).
static func _deal_pick() -> int:
	return 0 if bool(GameData.game().get("menus", {}).get("deal_yes", false)) else 1


static func _sell_will_you() -> bool:
	return bool(GameData.game().get("menus", {}).get("sell_will_you", false))


## SELL's prompt: Pool's IS IT A DEAL?; Silver's (game.json menus sell_will_you; main chat 361, DOSBox sj361 k09 / k14:
## MIRROR, CUTE YELLOW CANARY: WILL YOU SELL IT?; viewchar.pas SellItem, read only: THEM? for a stack, and for an item
## worth nothing YOUR .. IS WORTHLESS TO ME. / SHALL I DISPOSE OF IT FOR YOU?, a stack ARE WORTHLESS. / WOULD YOU LIKE
## TO DISCARD THEM?, not filmed).
static func _sell_prompt(it: GameItem) -> String:
	if not _sell_will_you() or it == null:
		return "IS IT A DEAL?"
	if _sale_price(it) == 0:
		return "SHALL I DISPOSE OF IT FOR YOU?" if it.count < 2 else "WOULD YOU LIKE TO DISCARD THEM?"
	return "WILL YOU SELL IT?" if it.count < 2 else "WILL YOU SELL THEM?"


## What a shop pays for an item: half its price.
## The shop's offer (GAME.OVR 0x22D41-0x22D8C): half the price; for a stack (count over 1) times the count over 20,
## the product a 16-bit word (the arrows' and quarrels' own branch, type 0x49 and also 0x1C, is never taken). Main chat 145,
## DOSBox (check 570, the arms shop): 10 QUARRELS (price 300) 75 GOLD PIECES, 15 ARROWS (price 100) 37; ours offered 150, 50.
static func _sale_price(it: GameItem) -> int:
	var half := it.price / 2
	if it.count > 1:
		return ((it.count * half) & 0xFFFF) / 20
	return half


## The shop pays for a sold item (GAME.OVR 0x22E47-0x22EE6, after the item is gone and before the record is
## worked out again): price / 5 platinum and price % 5 gold. When the coins don't fit the cached load
## word (0x24CDD), only the room left (ceiling - word, a 16-bit word) in platinum goes to the seller and the
## rest of the platinum on the shop's pile (DS:0x6804); the gold is his either way; the word isn't raised.
## Returns the message (Combat Chat 32: Player 30's p27d3, ARN's sales at 3:0 13,8 left money on the pile).
func _sell_pay(m: PartyMember, price: int) -> String:
	var plat := price / 5
	var gold := price % 5
	var said := "SOLD!"
	if not m.can_take_coins(plat + gold):
		said = "OVERLOADED.  MONEY WILL BE PUT IN POOL."
		var room := ((m.max_load() & 0xFFFF) - m.load_word) & 0xFFFF
		if not OriginalBugs.on():
			room = m.coins_room()      # bugs #9 and #10's fix: the load as carried, no wrap
		if room <= plat:
			m.money[4] += room
			shop_pile_platinum += plat - room
		else:
			m.money[4] += plat
	else:
		m.money[4] += plat
	m.money[3] += gold
	return said


func _halve(m: PartyMember, it: GameItem) -> String:
	var half := it.count / 2
	if half <= 0:
		return "CAN'T HALVE THAT"
	var copy := GameItem.from_record(it.raw)
	copy.name = it.name
	copy.count = half
	copy.readied = false
	it.count -= half
	# The new half goes right after the halved stack (main chat 145, DOSBox, check 572: 10 QUARRELS halved among six items:
	# 5 QUARRELS, 5 QUARRELS, 15 ARROWS; ours put it last).
	m.items.insert(m.items.find(it) + 1, copy)
	return ""


func _join(m: PartyMember, it: GameItem) -> void:
	if it.count <= 0:
		return
	var keep: Array[GameItem] = []
	for o in m.items:
		if o != it and o.count > 0 and o.type == it.type and o.name == it.name and o.plus == it.plus \
				and o.cursed == it.cursed and o.weight == it.weight and o.raw.slice(60, 63) == it.raw.slice(60, 63) \
				and (o.raw[60] if o.raw.size() > 60 else 0) < 2:
			it.count += o.count
		else:
			keep.append(o)
	m.items = keep


# --- input -----------------------------------------------------------------------------

## The menu item a key picks: its hot letter, or Enter on the lit one ("" if neither).
func _chosen(event: InputEvent, key: int, items: Array) -> String:
	if event.is_action("ui_accept") and not items.is_empty():
		var lit := EclVM.menu_lit(items.size())
		return items[lit]
	for i in items.size():
		var s: String = items[i]
		if key == OS.find_keycode_from_string(s.substr(0, 1)):
			return s
	return ""


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed():
		return
	if event is InputEventKey:
		var dk := KeyBurst.menu_key(event as InputEventKey)
		if dk == null:
			get_viewport().set_input_as_handled()
			return     # Ctrl / Alt and a letter: no menu letter (KeyBurst.menu_key; main chat 129, DOSBox)
		event = dk
	get_viewport().set_input_as_handled()
	if _mode in ["id_reply", "item_uses", "scroll_said", "pal_said", "scroll_oops", "deposit_note"]:
		# ID's answer waits with no key read (GAME.OVR 0x23138): a key typed meanwhile stays buffered and the item
		# menu after it takes the last one (main chat 126, DOSBox at speed 4: check 152's start, ID, then Y and E typed
		# during IT LOOKS LIKE SOME SORT OF BROAD SWORD: the item menu took EXIT; ours ended the answer on the key).
		# So do an item's USES AN ITEM and a spell's result lines (Combat Chat 58, DOSBox at speed 4, check 24's start:
		# E typed during BRAM USES AN ITEM: CAST SPELL ON WHOM took EXIT; E typed during BRAM IS FULLY HEALED: the
		# item list took EXIT; ours ended the line on the key).
		if event is InputEventKey and not (event as InputEventKey).echo:
			_held_key.add(event as InputEventKey)
		return
	if _message != "":
		_message = ""
		if _timer != null:
			_timer.stop()
	# The lists' digits as the keypad's keys (the list routine's menu, 0x2D8A0; KeyBurst.ext_digit; main chat 157).
	if event is InputEventKey and _mode in ["items", "coin", "cast", "whom", "coin_whom", "scroll_whom", "use_whom", "pal_whom"]:
		event = KeyBurst.ext_digit(event as InputEventKey)
	var key := (event as InputEventKey).keycode if event is InputEventKey else KEY_NONE
	# P33/P45 (an exception, Jeremy 2026-11-14): Up/Down move through every list here as
	# Home/End do (the item list, combat's CAST list, TRADE's and the coins' picks).
	if key in [KEY_UP, KEY_KP_7]:
		key = KEY_HOME
	elif key in [KEY_DOWN, KEY_KP_1]:
		key = KEY_END
	var cancel := event.is_action("ui_cancel")
	var items := _current_menu()
	# DROP IT?, IS IT A DEAL? (SELL, ID) and USE IT? take only Y and N: Enter, Esc and Left / Right do nothing (main
	# chat 90, DOSBox: 3:0's camp VIEW ITEMS DROP and the arms and armour shop's SELL; check 300; USE IT?: chat 91, 304).
	# Curse's YesNoMenu loops MenuHorizontal until Y or N, so Enter takes the lit word (game.json menus yes_no_enter;
	# main chat 361, DOSBox: w361/y33-y34, FAELAR's readied WAND OF FIREBALLS, USE IT? with NO lit, Enter: the list;
	# Talonius' Curse menucore.pas YesNoMenu, read only).
	var yn_enter := bool(GameData.game().get("menus", {}).get("yes_no_enter", false))
	# Pools moves the light with Left / Right, wrapping, on the VIEW page's and ITEMS' menus, the item list's YES / NO
	# questions and TRADE WITH WHOM? (game.json menus view_arrows_move; main chat 364, DOSBox pdlab g364/pd/yo364 k08-k13:
	# LOSE IT? NO lit, Right YES, Left NO; TRADE WITH WHOM? SELECT lit, Right EXIT, Left SELECT; Talonius' Pools
	# menucore.pas YesNoMenu and SelectChar go through MenuHorizontal, read only).
	var view_lr := bool(GameData.game().get("menus", {}).get("view_arrows_move", false))
	if _mode == "confirm" and _pending in ["drop", "sell", "id", "use"] and (cancel \
			or (event.is_action("ui_accept") and not yn_enter) \
			or (not view_lr and (event.is_action("ui_left") or event.is_action("ui_right")))):
		return
	# The VIEW page's menu (VIEW:ITEMS ... EXIT) and the ITEMS menu (READY USE TRADE ...) take only their letters and
	# Esc (EXIT): Enter and Left / Right do nothing (main chat 90, DOSBox at 3:0's camp, check 303).
	# Curse takes Enter for the lit word on both (its MenuHorizontal; DOSBox, main chat 199, p106a1's camp: '.' then
	# Enter on the VIEW page's TRADE opens TRADE TO?, on the item menu's USE gives MUST BE READIED; game.json menus
	# enter_takes_lit).
	var enter_lit := bool(GameData.game().get("menus", {}).get("enter_takes_lit", false))
	# Pools moves the light on both with Left / Right, wrapping (game.json menus view_arrows_move; main chat 363, DOSBox
	# pdlab g363/pd vx363 k03: VIEW's ITEMS EXIT, Right lit EXIT; vi363 k04-k06: ITEMS' menu, Right USE, Right TRADE,
	# Left USE; Talonius' Pools menucore.pas MenuHorizontal, read only, as the camp's lists: list_arrows_move).
	if _mode in ["view", "items"] and ((event.is_action("ui_accept") and not enter_lit) or (not view_lr \
			and (event.is_action("ui_left") or event.is_action("ui_right")))):
		return
	# TRADE WITH WHOM? SELECT EXIT keeps its light on Left / Right (Enter is SELECT; main chat 90, check 302); Pools
	# moves it (view_arrows_move, above).
	if _mode in ["whom", "coin_whom"] and not view_lr and (event.is_action("ui_left") or event.is_action("ui_right")):
		return
	# Space at TRADE TO? and TRADE WITH WHOM? does nothing: the menu routine returns 0x20 (GAME.OVR 0x2CEF7) and the
	# caller takes no word for it; Enter is SELECT (main chat 158, DOSBox at 3:0's camp; check 595). Ours took Space as
	# Enter (Godot's ui_accept). A scroll's and an item's CAST SPELL ON WHOM? are the same member pick (START.EXE
	# 0xBA:0x2C48), so the same by the code.
	if _mode in ["whom", "coin_whom", "scroll_whom", "use_whom", "pal_whom"] and key == KEY_SPACE:
		return
	if (key == KEY_COMMA or key == KEY_PERIOD) and not items.is_empty() and _mode != "amount":
		EclVM.menu_step(items.size(), -1 if key == KEY_COMMA else 1)     # 0x2CE93 / 0x2CEB7 (main chat 122)
		_refresh()
		return
	if (event.is_action("ui_left") or event.is_action("ui_right")) and not items.is_empty() and _mode != "amount":
		var lit := EclVM.menu_lit(items.size())
		_pick = (lit + (1 if event.is_action("ui_right") else items.size() - 1)) % items.size()
		_refresh()
		return
	var choice := "EXIT" if cancel and _mode in ["view", "items", "spells"] else _chosen(event, key, items)
	# Esc leaves the VIEW page's menu with the shared light where it was: the menu routine returns key 0 and moves no
	# highlight (Talonius' Silver menucore.pas MenuHorizontal, read only; main chat 333, DOSBox: Silver's barracks
	# treasure, VIEW then Esc lit VIEW again, VIEW then E lit TAKE; ours lit TAKE both times).
	if choice != "" and not (cancel and _mode == "view"):
		_pick = items.find(choice)
	var m := _who()
	if _mode == "view" and choice != "" and choice != "EXIT":
		_view_word = _pick
	match _mode:
		"view":
			if key == KEY_HOME or key == KEY_END:
				if not _editable() and not _people.is_empty():     # the monsters' sheet (developer aid)
					_index = (_index + (1 if key == KEY_END else _people.size() - 1)) % _people.size()
			match choice:
				"EXIT":
					_close()
					return
				"ITEMS":
					_mode = "items"
					_cursor = 0
				"SPELLS":
					if _has_spells(m):     # only spells being memorized: nothing (main chat 145, DOSBox)
						_mode = "spells"
				"TRADE":
					_pending = "coin_trade"
					_mode = "coin_whom"
					# TRADE TO? lights SELECT (main chat 158, DOSBox at 3:0's camp: T, then Enter took SELECT; ours kept
					# TRADE's place, the 2nd word, and lit EXIT: Enter went back to the view page; check 595).
					# Champions keeps the shared light (game.json menus trade_to_keeps_lit; main chat 274, DOSBox, camp VIEW
					# T: TRADE TO? SELECT EXIT with EXIT lit, Enter back to the sheet, twice; S selected).
					if not bool(GameData.game().get("menus", {}).get("trade_to_keeps_lit", false)):
						_pick = 0
					_open_trade_whom()
				"DROP", "DEPOSIT":
					_pending = "coin_drop"
					_coin_cursor = 0
					_mode = "coin"
				"ORDER":
					_mode = "order"
					_pick = clampi(m.quick_order, 0, 4)
				"HEAL", "CURE":
					# SelectChar from the party's first member, SELECT lit.
					_pending = "pal_heal" if choice == "HEAL" else "pal_cure"
					_pal_back = _view_menu().find(choice)
					_mode = "pal_whom"
					_target = 0
					_pick = 0
			_refresh()
		"pal_whom":
			# Curse (game.json menus heal_whom_as_trade): SelectChar with EXIT, as TRADE TO?: Esc takes the light off
			# and stays; EXIT leaves the shared light on its place (DROP lit), SELECT with no one on TRADE (main chat
			# 346, DOSBox at slot A's 7,13: MATHEW's HEAL, frames w346/q01-q07; Talonius' Curse PaladinLayOnHands, read only).
			var as_trade := bool(GameData.game().get("menus", {}).get("heal_whom_as_trade", false))
			var back_lit := bool(GameData.game().get("menus", {}).get("heal_whom_back_lit", false))
			if key == KEY_HOME:
				_target = (_target - 1 + _people.size()) % _people.size() if _target >= 0 else _people.size() - 1
			elif key == KEY_END:
				_target = (_target + 1) % _people.size() if _target >= 0 else 0
			elif cancel and (as_trade or back_lit):
				_target = -1
			elif back_lit and (choice == "EXIT" or (choice == "SELECT" and _target < 0)):
				_mode = "view"
				_pick = _pal_back_pick()
			elif choice == "EXIT" and as_trade:
				_mode = "view"
			elif cancel or choice == "EXIT" or (choice == "SELECT" and _target < 0):
				_mode = "view"
				_pick = 0
			elif choice == "SELECT":
				if _pending == "pal_heal":
					_paladin_heal(m, _people[_target])
				elif _paladin_diseased(_people[_target]):
					_paladin_cure(m, _people[_target])
				else:
					_mode = "pal_cure_q"
					_pick = 1
			_refresh()
		"pal_cure_q":
			if choice == "YES":
				_paladin_cure(m, _people[_target], false)
			elif choice == "NO":
				_mode = "view"
				_pick = _pal_back_pick()
			_refresh()
		"order":
			if choice == "EXIT" or cancel:
				_mode = "view"
				_pick = _view_menu().find("ORDER")
			elif choice != "":
				m.quick_order = SmartQuick.ORDER_NAMES.find(choice)
				_mode = "view"
				_pick = _view_menu().find("ORDER")
			_refresh()
		"spells":
			if choice == "EXIT":
				_mode = "view"
			_refresh()
		"scroll":
			var ids := _scroll_ids()
			if key == KEY_HOME and not ids.is_empty():
				_scroll_cursor = (_scroll_cursor - 1 + ids.size()) % ids.size()
			elif key == KEY_END and not ids.is_empty():
				_scroll_cursor = (_scroll_cursor + 1) % ids.size()
			elif choice == "EXIT" or cancel:
				_mode = "items"
			elif choice == "CAST" and not ids.is_empty():
				var id: int = ids[clampi(_scroll_cursor, 0, ids.size() - 1)]
				if in_combat and _oops_at_cast() and _oops_in_fight() and not _scroll_caster(m):
					var missed := _scroll
					scroll_pick[missed] = _scroll_slot()
					_scroll = null
					_mode = "items"
					scroll_oops.emit(missed)
					return
				if not in_combat and _oops_at_cast() and not _scroll_caster(m):
					_mode = "scroll_oops"
					_held_key.clear()
					_timer.start(_line_time(m.name, "OOPS!"))
					_refresh()
					return
				if in_combat:
					var used := _scroll
					scroll_pick[used] = _scroll_slot()
					_scroll = null
					_close()
					item_used.emit(used)
					return
				if not SpellCaster.castable_outside(spells, id):
					_pending = "use"
					_question = "THAT ITEM IS A COMBAT-ONLY ITEM..."
					_mode = "confirm"
					_pick = _use_pick()
				elif SpellCaster.needs_member(spells, id):
					_mode = "scroll_whom"
					_pick = 0
					_target = _cast_from()
				else:
					_cast_scroll(m, m)
			_refresh()
		"scroll_whom", "use_whom":
			# As TRADE's member lists (main chat 93, DOSBox: check 185's scroll): Esc takes the light off the party and
			# stays; SELECT with no one backs out to the ITEMS page; Home from no one lights the last member; End from
			# no one is bug 19: SELECT casts on no one, the scroll's spell used up. Check 316.
			if cancel:
				_target = -1
			elif key == KEY_HOME:
				if _target == -1:
					_target = _people.size() - 1
				elif _target == -2:
					_target = -1
				else:
					_target = (_target - 1 + _people.size()) % _people.size()
			elif key == KEY_END:
				if _target == -1:
					_target = -2 if OriginalBugs.on() else 0
				elif _target >= 0:
					_target = (_target + 1) % _people.size()
			elif choice == "EXIT" or (choice == "SELECT" and _target == -1):
				_mode = "items"
				_use_it = null
				_cast_target = -1
			elif choice == "SELECT" and _target == -2:
				# bug 19: cast on no one, the spell used up
				if _mode == "use_whom":
					_spend(m, _use_it, _use_id)
					_use_it = null
				else:
					_spend_scroll(m, _scroll, _scroll_slot())
					_scroll = null
				_cast_target = -1
				_target = _index
				_mode = "items"
				_after_change()
			elif choice == "SELECT" and _mode == "use_whom":
				_cast_target = _target
				_use_on(_people[_target])
			elif choice == "SELECT":
				_cast_target = _target
				_cast_scroll(m, _people[_target])
			_refresh()
		"cast":
			# Home / End step through the page's spells and wrap on the page (DOSBox, Combat Chat 52: Home from
			# BLESS, the page's first, lit its last).
			var vis := _cast_visible()
			var k := vis.find(_cast_cursor)
			if key == KEY_HOME and not vis.is_empty():
				_cast_cursor = vis[(k - 1 + vis.size()) % vis.size()] if k >= 0 else vis[vis.size() - 1]
			elif key == KEY_END and not vis.is_empty():
				_cast_cursor = vis[(k + 1) % vis.size()] if k >= 0 else vis[0]
			elif choice == "NEXT":
				_cast_page(true)
			elif choice == "PREV":
				_cast_page(false)
			elif choice == "EXIT" or cancel:
				_close()
				return
			elif choice == "CAST" and not vis.is_empty():
				var rows := _spell_rows(_who())
				var id: int = rows[clampi(_cast_cursor, 0, rows.size() - 1)][1]
				_close()
				spell_chosen.emit(id)
				return
			_refresh()
		"items":
			var it := _item()
			if choice != "":
				_items_word = _pick
			if key == KEY_HOME and not m.items.is_empty():
				_cursor = (_cursor - 1 + m.items.size()) % m.items.size()
			elif key == KEY_END and not m.items.is_empty():
				_cursor = (_cursor + 1) % m.items.size()
			elif choice == "EXIT":
				if (in_combat and grey) or items_only:      # USE's page closes straight back to the fight
					_close()
					return
				_mode = "view"
			elif it == null:
				pass
			elif choice == "READY":
				_say(_ready_item(m, it))
			elif choice == "SELL":
				if not it.readied:
					_pending = "sell"
					_question = "I'LL GIVE YOU %d GOLD PIECES FOR YOUR %s" % [_sale_price(it), item_label(it).to_upper()]
					if _sale_price(it) == 0 and _sell_will_you():
						_question = ("YOUR %s IS WORTHLESS TO ME." if it.count < 2 else "YOUR %s ARE WORTHLESS.") \
								% item_label(it).to_upper()
					_mode = "confirm"
					_pick = _deal_pick()
			elif choice == "ID":
				_pending = "id"
				_question = "FOR %d GOLD PIECES I'LL IDENTIFY YOUR %s" % [id_price(), item_label(it).to_upper()]
				_mode = "confirm"
				_pick = _deal_pick()
			elif choice == "USE" and in_combat:
				if not it.readied:
					_say("MUST BE READIED")
				elif _is_scroll(it) and not scroll_read(m, it):
					pass         # an unread scroll lists nothing: the item list stays (scroll_read)
				elif _is_scroll(it) and item_spell(m, it) > 0 and it.raw.size() >= GameItem.SIZE:
					# Lab (Combat Chat 5, the Slums' orcs): the scroll's page as in camp, then AIM. The last spell lit,
					# wherever the scroll stands in the item list (GAME.OVR 0x22AC4 starts the list at -1 in camp and
					# fight; DOSBox, Combat Chat 61: a read scroll of STINKING CLOUD, MAGIC MISSILE, SLEEP first in
					# BAKSHI's items: SLEEP lit; ours lit the item list's line, STINKING CLOUD).
					_scroll = it
					_scroll_cursor = maxi(_scroll_ids().size() - 1, 0)
					_mode = "scroll"
					_pick = 0
				elif item_spell(m, it) > 0:
					_close()
					item_used.emit(it)
					return
			elif choice == "USE":
				var r := _use_item(m, it, false)
				if r != "\u0001":
					_say(r)
			elif choice == "TRADE":
				if it.readied:
					_say("MUST BE UNREADIED")
				else:
					_pending = "trade"
					_mode = "whom"
					_open_trade_whom()
			elif choice == "DROP":
				if it.readied:
					_say("MUST BE UNREADIED")
				else:
					_pending = "drop"
					_question = "YOUR %s WILL BE GONE FOREVER" % item_label(it).to_upper()
					_mode = "confirm"
					_pick = 1
			elif choice == "DEPOSIT":
				if it.readied:
					_say("MUST BE UNREADIED")
				elif not bool(GameData.game().get("vault", {}).get("deposit_note", true)):
					# Death Knights (game.json vault deposit_note false; Combat 213, DOSBox at 20 frames a second, lab
					# combat213 film/dep.mkv frame 31, and o_v7.png): the item goes at once, no line, the light on the one
					# above when it was the last.
					_deposit_item()
				else:
					_question = "YOUR %s WILL BE LEFT IN THE VAULT" % item_label(it).to_upper()
					_held_key.clear()
					_mode = "deposit_note"
					if _timer != null:
						_timer.start(CampScreen.TEXT_SPEED * 0.1)     # PauseOnly: game speed x 100 ms
			elif choice == "HALVE":
				_say(_halve(m, it))
			elif choice == "JOIN":
				_join(m, it)
			if choice != "" and _mode == "items":
				EclVM.menu_first("items")     # the list's menu runs again: its first word lit (Curse; see _refresh)
			_after_change()
		"whom", "coin_whom":
			# Esc takes the light off the party (no one chosen) and stays; SELECT with no one backs out as EXIT;
			# Home from no one lights the last member; End from no one is original's bug 19: a member past the
			# party's end, not lit, and a trade to it loses the item or the coins (main chat 92, DOSBox at 3:0's
			# camp: TRADE TO? and TRADE WITH WHOM?; Home after it: no one again).
			# Pools: Esc leaves as EXIT (game.json menus whom_esc_exits: its menu returns an extended Esc and the pick
			# ends with no one; Combat 261, DOSBox: the Temple of Tyr's armory pile, VIEW, T, Esc: back on the sheet with
			# TRADE lit; Talonius' Pools charhlp.pas SelectChar, read only; Curse's and Silver's return key 0 and stay).
			if cancel and bool(GameData.game().get("menus", {}).get("whom_esc_exits", false)):
				_mode = "items" if _pending == "trade" else "view"
			elif cancel:
				_target = -1
			elif key == KEY_HOME:
				if _target == -1:
					_target = _people.size() - 1
				elif _target == -2:
					_target = -1
				else:
					_target = (_target - 1 + _people.size()) % _people.size()
			elif key == KEY_END:
				if _target == -1:
					_target = -2 if OriginalBugs.on() else 0
				elif _target >= 0:
					_target = (_target + 1) % _people.size()
			elif choice == "EXIT" or (choice == "SELECT" and _target == -1):
				_mode = "items" if _pending == "trade" else "view"
			elif choice == "SELECT":
				var to: PartyMember = _people[_target] if _target >= 0 else null
				if _target >= 0:
					_trade_from = _target     # kept only for a member chosen (Esc's or EXIT's light isn't)
				if _pending == "trade":
					var it := _item()
					if to == null and it != null:
						m.items.erase(it)      # bug 19: given past the party's end, gone
					elif to == m and it != null:
						# To the giver herself (the light starts on her): the item goes to her list's end (main chat 145,
						# DOSBox, check 573: LIRA's 10 QUARRELS, TRADE, SELECT; ours kept it in place).
						m.items.erase(it)
						m.items.append(it)
					elif to != m and it != null:
						if not _can_take(to, it):
							_say("OVERLOADED")
						else:
							m.items.erase(it)
							to.items.append(it)
							to.refresh_load_word()     # the receiver (GAME.OVR 0x2280B)
					_mode = "items"
				else:
					_coin_cursor = 0
					_coin_asked = false
					_mode = "coin"
			_after_change()
		"confirm":
			if choice == "YES":
				var it := _item()
				if _pending == "drop" and it != null:
					m.items.erase(it)
				elif _pending == "sell" and it != null:
					m.items.erase(it)
					_say(_sell_pay(m, _sale_price(it)))
				elif _pending == "id" and it != null:
					# Lab: paid from all the coins (1000 gold, 2 platinum, 144 silver -> 163
					# platinum, 2 gold); with too little, NOT ENOUGH MONEY.
					# GAME.OVR 0x2300B-0x23088: the purse pays if it is worth 200 gold (rounded, 0x238F8), else the
					# shop's pile if it is, else NOT ENOUGH MONEY (main chat 144, DOSBox check 565: check 152's start,
					# POOL, ARN's purse empty: the ID went through, the pile 200 gold less).
					var paid := m.pay_gold_in_shop(id_price())
					if not paid and in_shop and shop_pile.size() >= 5 and CoinPile.gold_of(shop_pile) >= id_price():
						shop_pile = CoinPile.set_gold(shop_pile, CoinPile.gold_of(shop_pile) - id_price())
						paid = true
					if not paid:
						_mode = "id_reply"
						_say("NOT ENOUGH MONEY")
						_after_change()
						return
					_identify(it)
					_after_change()
					return
				elif _pending == "use" and _scroll != null and _mode == "confirm":
					var ids := _scroll_ids()
					if not ids.is_empty():
						_spend_scroll(m, _scroll, _scroll_slot())
					_scroll = null
				elif _pending == "use" and it != null:
					_say(_use_item(m, it, true))
				_mode = "items"
				if _pending == "use" and _uses_first() \
						and bool(GameData.game().get("menus", {}).get("items_keep_word", false)):
					_pick = maxi(_item_menu().find("USE"), 0)   # Silver: USE stays lit (film nky); Curse lights READY (w361/z34)
			elif choice == "NO" or cancel:
				if _pending == "use":
					_scroll = null
				_mode = "items"
			_after_change()
		"coin":
			var held := coins_held(m)
			# Silver Blades' coin pick is a vertical menu: Up / Down move it too (menucore.pas MenuVertical).
			if _boxed() and key in [KEY_UP, KEY_DOWN]:
				key = KEY_HOME if key == KEY_UP else KEY_END
			if key == KEY_HOME and not held.is_empty():
				_coin_cursor = (_coin_cursor - 1 + held.size()) % held.size()
			elif key == KEY_END and not held.is_empty():
				_coin_cursor = (_coin_cursor + 1) % held.size()
			elif (choice == "SELECT" or (event.is_action("ui_accept") and not items.has("SELECT"))) and not held.is_empty():
				# Pool's Enter takes the coin under EXIT; Curse's takes the lit word (SELECT or EXIT)
				_coin = held[clampi(_coin_cursor, 0, held.size() - 1)]
				_amount = ""
				_mode = "amount"
				_coin_asked = true
			elif choice == "EXIT" or cancel:
				# TRADE's coins: EXIT and Esc go back to TRADE TO? once HOW MUCH was asked on this visit (answered
				# or not), else to the view page (main chat 92, DOSBox; DROP's always to the view page)
				_mode = "coin_whom" if _pending == "coin_trade" and _coin_asked else "view"
			_refresh()
		"amount":
			if cancel:
				_mode = "coin"
			elif key >= KEY_0 and key <= KEY_9:
				_amount = TreasureScreen.amount_digit(_amount, str(key - KEY_0), m.money[_coin])
			elif key == KEY_BACKSPACE:
				_amount = _amount.left(-1)
			elif key in [KEY_ENTER, KEY_KP_ENTER]:
				# only Enter ends HOW MUCH (GAME.OVR 0x2507C: Enter or Esc; Space is ignored: main chat 154,
				# DOSBox, camp VIEW DROP PLATINUM, 1 then Space: still asking; ours had dropped the 1)
				var n := mini(int(_amount) if _amount != "" else 0, m.money[_coin])
				if _pending == "coin_trade" and _target == -2:
					m.money[_coin] -= n     # bug 19: given past the party's end, gone
				elif _pending == "coin_trade" and _people[_target] != m:
					# GAME.OVR 0x250D5 lowers and raises the giver's cached load by the same amount: neither
					# word moves (Combat Chat 29). It first tests the receiver's word: word + n above his
					# most (0x24C89) moves nothing; its "Overloaded" never shows on the screen (chat 79,
					# check 181, DOSBox: 30000 platinum refused, then 3000 and 3000 taken: his word stays).
					if _people[_target].can_take_coins(n):
						m.money[_coin] -= n
						_people[_target].money[_coin] += n
					elif bool(GameData.game().get("menus", {}).get("trade_says_overloaded", false)):
						# Champions shows it (main chat 274, DOSBox, camp TRADE of SIR LOIN's 2524 steel to LUNA TICK:
						# OVERLOADED on row 24 for about 0.2 s, the coins unlit, then the coin list again).
						_say("OVERLOADED")
				else:
					m.money[_coin] -= n
					m.lower_load(n)     # a DROP (GAME.OVR 0x2568A)
					if vault_pile != null:
						vault_pile.money[_coin] += n     # Silver Blades' DropMoney in the vault: onto the pile
				_coin_cursor = 0
				# Back to the coin list while money is left, else to VIEW (main chat 86, checks 257-258:
				# DOSBox, a TRADE and a DROP of ARN's only gem: VIEW:ITEMS EXIT).
				_mode = "coin" if not coins_held(m).is_empty() else "view"
			_after_change(false)
