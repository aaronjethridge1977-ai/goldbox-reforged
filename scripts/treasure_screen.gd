class_name TreasureScreen
extends Control
## After a won fight or a treasure find: the results, then the treasure on the ground, as the
## original shows them (Jeremy, 2026-11-12: every screen matches the original). Screens and
## keys from the lab (chat 10: a quick fight with the Slums' orcs, save I):
##   results: "THE PARTY HAS WON." (or "THE PARTY HAS FOUND TREASURE!") and "EACH CHARACTER
##     RECEIVES n EXPERIENCE POINTS.", Enter to go on. (Layout not yet compared.)
##   the treasure: the adventure screen with the chest (picture 1 of the area's PIC file), the
##     party list (Up/Down: who takes), no place line, VIEW TAKE POOL SHARE EXIT;
##   TAKE: the same screen, "TAKE:" then MONEY ITEMS EXIT;
##   MONEY: a framed page listing the coins on the pile ("SILVER 732", from row 2, column 2;
##     copper first), the chosen one white; "SELECT TYPE OF COIN" then EXIT; Enter picks the
##     coin, then "HOW MUCH SILVER WILL YOU TAKE? " and the number typed in white;
##   ITEMS: the LOOT page (title at column 17, items from row 4, 19 a page), "ITEMS:" then TAKE NEXT PREV
##     EXIT (NEXT and PREV only when they'd move the page; the last page shows the pile's last 19);
##   EXIT with treasure left: "THERE IS STILL TREASURE LEFT." (light green) "DO YOU WANT TO
##     GO BACK AND CLAIM YOUR TREASURE?" (white), YES NO.
## Menus as everywhere: the hot letter, or Left/Right and Enter; the chosen item stays lit
## and its place carries over to the next menu (EXIT from LOOT leaves ITEMS lit).
## POOL puts the player characters' money on the pile; SHARE splits the pile's money among them
## (CoinPile, GAME.OVR 0x25191 / 0x252C3: an NPC neither pools nor shares; the remainder one coin at
## a time from the first character; a share over the load ceiling stays on the pile).
## Not yet: the original's load and item-count limits when taking.

signal closed

const MONEY_LABELS := ["COPPER", "SILVER", "ELECTRUM", "GOLD", "PLATINUM", "GEMS", "JEWELRY"]
const MENU := ["VIEW", "TAKE", "POOL", "SHARE", "EXIT"]
const TAKE_MENU := ["MONEY", "ITEMS", "EXIT"]
const PAGE := 19
## Curse's LOOT list (main chat 189; Talonius' Curse postcbt.pas LootTakeItemSelection, MenuVertical (1, 1, 38, 22),
## read only; DOSBox after Tilverton's patrol, lab data/c189/tr_t*.png): no LOOT title, 22 lines from row 1, the lit line
## inverse from its first to its last letter. game.json "loot": title, first_row, rows. Pool: LOOT, row 4, 19 lines.
static func _layout() -> Dictionary:
	return GameData.game().get("loot", {})


static func _rows() -> int:
	return int(_layout().get("rows", PAGE))
const ASK_MENU := ["YES", "NO"]
## main's results line for a treasure found without a fight (main.gd _after_fight's caller).
const FOUND_TEXT := "THE PARTY HAS FOUND TREASURE!"


## Silver Blades' treasure menus (game.json loot plain_menu; Talonius' Silver Blades postcbt.pas LootMenu / LootTakeMenu,
## menucore.pas MenuHorizontal, viewchar.pas SelectPrevNextChar, read only): Enter takes the lit word, Left / Right and
## 4 / 6 move the light (wrapping), Up / Down the previous / next member (wrapping); any other extended key lights the
## first member (Pool's Del = SHARE, F10 = DETECT, Home / End aren't keys there); comma and period are no keys. DOSBox
## main chat 260 (data/c260/st260/op/o09.png, o10.png): Enter on the lit VIEW opened the sheet.
static func _plain() -> bool:
	return bool(_layout().get("plain_menu", false))


## Silver Blades' vault (game.json vault plain_keys and shared_light; main chat 366, DOSBox olab c366/st310 vt366 k19-k24,
## second look vv366 k14-k18; Talonius' Silver Blades vault.pas PoolVault's MenuHorizontal, read only): VIEW TAKE POOL EXIT
## opens on the shared light (shared_light: WITHDRAW lit, TAKE; DEPOSIT lit, VIEW), Left / Right move it (wrapping) and
## Enter takes the lit word (plain_keys); only Up / Down of the extended keys do anything (the member). Before: VIEW lit
## each time, Left / Right and Enter nothing. The keys: Combat 286's vault_plain in _unhandled_input.
static func _vault_shared_light() -> bool:
	return bool(GameData.game().get("vault", {}).get("shared_light", false))

## The chest picture main sets before opening (88 x 88).
var picture: Image

var _spoils: Spoils
var _party: Array[PartyMember] = []
var _who := 0
var _mode := "results"   # hides, results, menu, take, coins, amount, items, ask_exit
## The lit word: the highlight every horizontal menu shares (GAME.OVR 0x2CC8C's DS:0x6B2B, EclVM.menu_hl; main chat
## 122, Combat Chat 55): what a menu here leaves lit, the next menu anywhere lights, and the other way round.
var _pick: int:
	get:
		return EclVM.menu_hl
	set(v):
		EclVM.menu_hl = v
var _menu_lit_asked := 0  # the menu's lit word when EXIT asked THERE IS STILL TREASURE LEFT (ask_yes_keeps_lit)
var _cursor := 0         # the chosen coin or item
var _top := 0            # the LOOT page's first item
var _amount_coin := -1
var _typed := ""
var _won_text := ""
var _hides := PackedStringArray()   # the hirelings' lines (main chat 104), a page before the results
var _share_xp := 0
## The results page's experience lines (main.gd: off when the script's no-XP cell is set; game.json no_xp_cell).
var _xp_lines := true
var _note := Label.new() # the last thing that happened (the bot logs it)
var _detect_line := ""   # DETECT's line while it shows (keys wait)
var _rng := RandomNumberGenerator.new()
var _flash := ""         # a refusal on row 24 for a moment (OVERLOADED)
var _flash_id := 0
const REFUSAL_TIME := 1.5   # P71: the least time a refusal (OVERLOADED) stays on row 24, at any SPEED
var _scr: GameScreen
var _sheet: CharacterSheet
## Silver Blades' vault (main chat 253's request; Talonius' Silver Blades vault.pas PoolVault, read only; DOSBox main 253,
## frames data/c253/sb6/vt_main.png, vt1_00184.png): this screen opened by open_vault, the script's picture kept, the roster
## and the place line, an empty text box, VIEW TAKE POOL EXIT (TAKE only with something in it; no SHARE, no DETECT, no
## results page); Up and Down change the member; EXIT closes without the leave-it-behind question.
var _vault := false
var _place := ""

# The bot and main look at these (kept from the old screen).
var _page: int:
	get: return 0 if _mode in ["results", "hides"] else 1
var _asking_exit: bool:
	get: return _mode == "ask_exit"
var _amount_open: bool:
	get: return _mode == "amount"


func _init() -> void:
	_note.visible = false
	add_child(_note)


func open(spoils: Spoils, party: Array[PartyMember], won_text: String, share: int,
		hides := PackedStringArray(), xp_lines := true) -> void:
	_xp_lines = xp_lines
	_vault = false
	_vault_saved = -1
	_place = ""
	_spoils = spoils
	_party = party
	_who = 0
	_hides = hides
	_mode = "hides" if not hides.is_empty() else "results"
	_pick = 0
	_won_text = won_text
	_share_xp = share
	_note.text = ""
	if _scr == null:
		ShopScreen._fill(self, 0)
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		ShopScreen._fill(bg, 0)
		add_child(bg)
		_scr = GameScreen.new()
		add_child(_scr)
		_sheet = CharacterSheet.new()
		_sheet.visible = false
		add_child(_sheet)
		# VIEW's sheet closed: the menu drawn again, lit as the sheet's menu left the shared highlight (main chat 206,
		# DOSBox: 4.34's pouch, VIEW then E: SHARE lit, EXIT's place on ITEMS TRADE DROP EXIT; ours kept VIEW lit).
		_sheet.closed.connect(func() -> void:
			# Death Knights' vault: back from ITEMS with ITEMS lit (DOSBox, lab combat213 o_v9.png).
			if _vault_words() and _sheet.items_only:
				_pick = maxi(_menu().find("ITEMS"), 0)
			elif _keeps_choice() and _mode == "menu":
				_vault_light()      # Combat 232: VIEW lit again (f/z0)
			if visible:
				_refresh())
	visible = true
	_refresh()


## The vault (above): main reads VAULT.DAT into `spoils` and writes it back from them when `closed` comes. `place`: the
## walk screen's place line, drawn under the picture as the original's vault keeps it.
func open_vault(spoils: Spoils, party: Array[PartyMember], place := "", who := 0) -> void:
	var lit := _pick
	open(spoils, party, "", 0)
	_who = clampi(who, 0, maxi(party.size() - 1, 0))
	_vault = true
	_place = place
	_show_treasure()
	if _vault_shared_light():
		_pick = lit     # the shared light as the script's menu left it (_vault_shared_light)
		_refresh()


## Death Knights' vault (game.json vault deposit_words; Combat 213; Talonius' Pools of Darkness vault.pas PoolVault and
## viewchar.pas DropMoneyMenu, read only; DOSBox, the outpost's bank at 7,5, lab combat213 o_bk2, o_v1-o_v10): VIEW TAKE
## POOL MONEY ITEMS EXIT, MONEY while the lit member has coins, ITEMS while he has items. MONEY lists his coins in the
## text window (name at column 1, the count ending at column 18, the lit line inverse), SELECT TYPE OF COIN SELECT EXIT,
## then HOW MUCH <COIN> WILL YOU DEPOSIT? moves them onto the vault's pile; ITEMS opens the sheet's item page with
## DEPOSIT (CharacterSheet.vault_pile), its EXIT back here. The caption under the picture (game.json vault caption,
## START.EXE's length-prefixed string) on row 15.
func _vault_words() -> bool:
	return _vault and bool(GameData.game().get("vault", {}).get("deposit_words", false))


## The menu lights again the place of the word last chosen from it, whatever the menus under it lit (the vault's, and with
## game.json loot menu_keeps_choice the loot menu's). Combat 232 (Death Knights; Talonius' Pools postcbt.pas LootMenu's
## savedMenuClear, read only; DOSBox lab combat232 f/z0: VIEW, Esc from the sheet: VIEW lit; f/zg1, zo1: TAKE, EXIT from
## TAKE: MONEY ITEMS EXIT: TAKE lit; f/zb0: the last item taken, TAKE gone: POOL lit, the same place). Ours lit EXIT,
## POOL and VIEW (Pool's shared light).
func _keeps_choice() -> bool:
	return _vault_words() or (not _vault and bool(_layout().get("menu_keeps_choice", false)))


## The lit member's coin kinds he holds, in the file's order (game.json vault coins).
func _deposit_kinds() -> Array:
	var out := []
	if _who < 0 or _who >= _party.size():
		return out
	for c in GameData.game().get("vault", {}).get("coins", []):
		if int(c) < _party[_who].money.size() and _party[_who].money[int(c)] > 0:
			out.append(int(c))
	return out


func _open_items_deposit() -> void:
	_sheet.open(_party, "PARTY", _who)
	_sheet.no_use = true
	_sheet.own_look = true
	_sheet.own_view = picture
	_sheet.vault_pile = _spoils
	_sheet.items_only = true
	_sheet.open_items()


func _deposit_key(key: int) -> void:
	var kinds := _deposit_kinds()
	var m := _party[_who]
	if _mode == "deposit_amount":
		if key >= KEY_0 and key <= KEY_9:
			_typed = amount_digit(_typed, char(key), m.money[_amount_coin])
		elif key == KEY_BACKSPACE:
			_typed = _typed.left(-1)
		elif key in [KEY_ENTER, KEY_KP_ENTER]:
			var n := mini(_typed.to_int(), m.money[_amount_coin])
			m.money[_amount_coin] -= n
			_spoils.money[_amount_coin] += n
			m.refresh_load_word()
			_mode = "deposit"
			_cursor = mini(_cursor, maxi(_deposit_kinds().size() - 1, 0))
			if _deposit_kinds().is_empty():
				_mode = "menu"
		elif key == KEY_ESCAPE:
			_mode = "deposit"
		_refresh()
		return
	var items := coin_menu()
	var choice := ""
	if key in [KEY_UP, KEY_DOWN, KEY_HOME, KEY_END, KEY_KP_7, KEY_KP_1]:
		if not kinds.is_empty():
			_cursor = posmod(_cursor + (1 if key in [KEY_DOWN, KEY_END, KEY_KP_1] else -1), kinds.size())
	elif key in [KEY_LEFT, KEY_RIGHT]:
		_pick = posmod(EclVM.menu_lit(items.size()) + (1 if key == KEY_RIGHT else -1), items.size())
	elif key in [KEY_ENTER, KEY_KP_ENTER]:
		choice = items[EclVM.menu_lit(items.size())]
	elif key == KEY_ESCAPE:
		choice = "EXIT"
	else:
		for it in items:
			if String(it).unicode_at(0) == key:
				choice = it
				_pick = items.find(it)
	if choice == "EXIT":
		_mode = "menu"
		_pick = maxi(_menu().find("MONEY"), 0)
	elif choice != "" and _cursor < kinds.size():
		_amount_coin = kinds[_cursor]
		_typed = ""
		_mode = "deposit_amount"
	_refresh()


func _draw_deposit() -> void:
	_scr.draw_walk(picture, _party, _who, _place, PackedStringArray(), [], false, false, 0)
	_vault_caption()
	var kinds := _deposit_kinds()
	var m := _party[_who]
	for i in kinds.size():
		var c: int = kinds[i]
		var name: String = PartyMember.coin_names()[c]
		var count := str(m.money[c])
		var line := name + " ".repeat(maxi(18 - name.length() - count.length(), 1)) + count
		if _mode == "deposit" and i == _cursor and GameScreen.inverse_highlight():
			_scr.text_inverse(1, 17 + i, line)
		else:
			_scr.text(1, 17 + i, line, GameScreen.WHITE if _mode == "deposit" and i == _cursor else GameScreen.GREEN)
	if _mode == "deposit":
		_scr.text(0, 24, "SELECT TYPE OF COIN", 13)
		_scr.menu_line(24, coin_menu(), 20, EclVM.menu_lit(coin_menu().size()))
	else:
		var ask := "HOW MUCH %s WILL YOU DEPOSIT?" % PartyMember.coin_names()[_amount_coin]
		_scr.text(0, 24, ask, GameScreen.GREEN)
		_scr.text(ask.length() + 1, 24, _typed, GameScreen.WHITE)
	_scr.update()


## Death Knights' vault menu keeps its own light: back from TAKE the word chosen there is lit again, on the menu as it
## now stands (Talonius' Pools vault.pas PoolVault's savedSelection, read only; DOSBox, lab combat214 o_vt10: TAKE lit
## after TAKE's EXIT). -1: not saved (Pool's shared light carries over).
var _vault_saved := -1


func _vault_light() -> void:
	if _keeps_choice() and _vault_saved >= 0:
		_pick = mini(_vault_saved, _menu().size() - 1)


## The vault's caption on row 15 under the picture (game.json vault caption: START.EXE's length-prefixed string).
func _vault_caption() -> void:
	var at := String(GameData.game().get("vault", {}).get("caption", ""))
	if not _vault_words() or at == "":
		return
	if _caption == "":
		var exe := GameData.read_bytes(GameItem.names_path.path_join("START.EXE"))
		var o := at.hex_to_int()
		if o > 0 and o < exe.size():
			_caption = exe.slice(o + 1, mini(o + 1 + exe[o], exe.size())).get_string_from_ascii().to_upper()
	_scr.text(1, 15, _caption, int(GameData.game().get("vault", {}).get("caption_colour", GameScreen.GREEN)))


static var _caption := ""


## The treasure menu (lab, Combat Chat 4): after Tyranthraxus's fight and the frogs', with
## nothing to take, the original showed VIEW POOL EXIT; with money, VIEW TAKE POOL SHARE EXIT.
## (TAKE with items only, SHARE only with money: assumed from those two.)
func _menu() -> Array:
	var items := ["VIEW"]
	if _spoils == null or _spoils.has_treasure():
		items.append("TAKE")
	items.append("POOL")
	if _vault:
		if _vault_words() and _who >= 0 and _who < _party.size():
			if not _deposit_kinds().is_empty():
				items.append("MONEY")
			if not _party[_who].items.is_empty():
				items.append("ITEMS")
		items.append("EXIT")
		return items
	if _spoils == null or _spoils.has_money():
		items.append("SHARE")
	if _detect_id() > 0:
		items.append("DETECT")
	items.append("EXIT")
	return items


## DETECT (GAME.OVR 0x64A6-0x6519, 0x65F0; main chat 145, DOSBox: check 402's chest, BAKSHI lit: VIEW TAKE POOL SHARE
## DETECT EXIT): offered while the pile holds items and the lit member has Detect Magic in memory (spell 5 or 11, the
## record's bytes 0x17 up; one still being memorized doesn't count); D casts it (BAKSHI / IS AFFECTED for 0.67 s, then
## the menu without DETECT, the LOOT list marked; check 571).
func _detect_id() -> int:
	if _spoils == null or _spoils.items.is_empty() or _who >= _party.size() or _party[_who] == null:
		return 0
	var mem := _party[_who].memorized
	for k in range(mem.size() - 1, -1, -1):
		if mem[k] == 5 or mem[k] == 11:
			return mem[k]
	return 0


func _detect() -> void:
	var m := _party[_who]
	var lines := SpellCaster.cast_outside(CharacterSheet.spells, m, _detect_id(), _party, null, _rng)
	_detect_line = lines[lines.size() - 1] if lines.size() > 1 else ""
	_refresh()
	await SafeWait.secs(self, 0.67)
	_detect_line = ""
	_refresh()


## The coin list's row-24 menu: Pool's EXIT; Curse's SELECT EXIT with the lit coin inverse (game.json "coin_menu";
## Talonius' Curse money.pas TakeMoneyMenu, MenuVertical with 'Select', read only; DOSBox, main chat 198, check 737).
static func coin_menu() -> Array:
	return GameData.game().get("coin_menu", ["EXIT"])


## The coin list's lit word. Curse's and Silver's list runs the same vertical menu, whose row-24 menu takes Enter for its
## lit word (SELECT a coin, EXIT leaves); Curse's puts the shared light on SELECT each time it opens (its menucore.pas
## MenuVertical sets menuChoice to 1), Silver's keeps it (game.json "coin_list_keeps_lit": its MenuVertical leaves
## horizChoice; Talonius' Curse and Silver Blades menucore.pas, read only). DOSBox, main chat 278 (Silver, the Well's
## pouch, lab data/c278/st278 op/pouch3-4): TAKE lit, no items, TAKE opens the list with EXIT lit; after TAKE's MONEY,
## SELECT (op/bis7). Pool's one-word EXIT: lit 0, Enter picks the coin.
func _open_coins() -> void:
	_mode = "coins"
	_cursor = 0
	if coin_menu().size() > 1 and not GameData.game().get("coin_list_keeps_lit", false):
		_pick = 0


static func coin_lit() -> int:
	return EclVM.menu_lit(coin_menu().size()) if coin_menu().size() > 1 else 0


## The take's question (game.json "take_ask", "take_ask_gems"; Pool's and Curse's HOW MUCH <COIN> WILL YOU TAKE?).
## Silver's asks HOW MANY of the gems and puts two spaces after the name (Talonius' Silver Blades money.pas TakeMoneyMenu,
## read only: the type's name ends in a space and ' will' follows; DOSBox, Combat 192, the Well's pouch, lab
## combat192/sv/op/pouch5: HOW MANY GEMS  WILL YOU TAKE?). The coins' form is the code's, not yet seen.
static func take_ask(coin: int) -> String:
	var g := GameData.game()
	var fmt := String(g.get("take_ask", "HOW MUCH %s WILL YOU TAKE? "))
	if coin == 5:
		fmt = String(g.get("take_ask_gems", fmt))
	return fmt % PartyMember.coin_names()[coin]


## Back from the coin list: TAKE: MONEY ITEMS EXIT again while the pile holds both, else the main menu with TAKE lit
## (the original's take loop ends once either kind runs out; LootTakeMenu, main chat 198, check 737).
## Curse's coin list ends on a word of SELECT EXIT, and the next menu lights the same place (the shared highlight,
## menuChoice: Talonius' Curse menucore.pas MenuHorizontal, read only; main chat 199, check 741, DOSBox: SELECT until the
## coins ran out lights VIEW; check 737's EXIT lit TAKE). `chosen`: that word's index.
func _after_take_part(chosen := -1) -> void:
	if _spoils.has_money() and not _spoils.items.is_empty():
		_mode = "take"
		if coin_menu().size() > 1 and chosen >= 0:
			_pick = chosen
	else:
		_mode = "menu"
		_pick = chosen if coin_menu().size() > 1 and chosen >= 0 else maxi(_menu().find("TAKE"), 0)
		_vault_light()


## TAKE goes straight to the items (no MONEY ITEMS EXIT step) when the pile has items and no money.
func _items_only() -> bool:
	return _spoils != null and not _spoils.has_money() and not _spoils.items.is_empty()


func _show_treasure() -> void:
	_mode = "menu"
	_pick = 0
	_refresh()


# --- Drawing ----------------------------------------------------------------------------

func _refresh() -> void:
	if _scr == null:
		return
	_draw_mode()
	if _flash != "":
		# P71: the refusal takes row 24 for its moment (text() draws only a letter's pixels, so the
		# menu's words stayed under it); the menu comes back after.
		_scr.img.fill_rect(Rect2i(0, 24 * 8, GameScreen.W, 8), GameScreen.EGA[0])
		_scr.forget_menu(24)
		_scr.text(0, 24, _flash, GameScreen.GREEN)
		_scr.update()


func _draw_mode() -> void:
	match _mode:
		"hides":
			# GAME.OVR 0x6866 (main chat 104, DOSBox: SWORDSMAN after 1:18's orcs): its own framed page, a line a
			# hireling from column 5, row 5 + 2 x i, wrapped at column 34; PRESS <ENTER> white.
			_page_frame()
			for i in _hides.size():
				var row := 5 + 2 * i
				var line := ""
				for w in _hides[i].split(" "):
					if line != "" and 5 + line.length() + 1 + w.length() > 35:
						_scr.text(5, row, line, GameScreen.GREEN)
						row += 1
						line = w
					else:
						line = w if line == "" else line + " " + w
				_scr.text(5, row, line, GameScreen.GREEN)
			_press_line()
			_scr.update()
		"results":
			_page_frame()
			# The original (main's cold-open capture, chat 38): green, a blank row between the
			# lines; PRESS <ENTER> white.
			var found_row := int(_layout().get("found_row", 0))
			# Death Knights (game.json loot found_text, won_row_always; Combat 212: START.EXE 0xD032's strings; DOSBox
			# lab combat212, the opening fight's page film/fight2.mkv and ECL1.36's TREASURE o_tr.png): the game's own
			# wording, and row 3 every time, the found line when no fight came first (row 10 says it again).
			var found_text := String(_layout().get("found_text", "THE PARTY HAS FOUND %sTREASURE!"))
			var row3 := found_text % "" if _won_text == FOUND_TEXT and _layout().has("found_text") else _won_text
			if found_row <= 0 or _won_text != FOUND_TEXT or bool(_layout().get("won_row_always", false)):
				_scr.text(1, 3, row3, GameScreen.GREEN)
			# Death Knights (game.json no_xp_cell; Combat 233, DOSBox Cerberus' rug, two runs pixel-equal, f/v0 and f/S0: no
			# experience lines, only the found line on rows 3 and 10; Combat 234 found the script's cell behind it).
			if _xp_lines:
				_scr.text(1, 5, "EACH CHARACTER RECEIVES %d" % _share_xp, GameScreen.GREEN)
				_scr.text(1, 7, "EXPERIENCE POINTS.", GameScreen.GREEN)
			# Pools (game.json loot found_row_after_fight; Combat 239, Talonius' Pools postcbt.pas PostCombatSummary, read
			# only: the row-10 line only when monsters were killed; DOSBox main 308, Sasha's TREASURE with no fight,
			# data/c308/pd307/bane_p163b_phlan_camp k105: rows 3, 5 and 7 only).
			if found_row > 0 and bool(_layout().get("found_row_after_fight", false)) and _won_text == FOUND_TEXT:
				found_row = 0
			if found_row > 0:
				# Silver Blades (game.json loot found_row; Talonius' Silver Blades postcbt.pas PostCombatSummary, read
				# only): the won line on row 3 only after a fight, and the treasure's own line on row 10 every time, the
				# pile's money or items: FOUND TREASURE! or FOUND NO TREASURE! (DOSBox main chat 260, ECL1.16's
				# TREASURE from save A: data/c260/st260/op/o08b.png, the XP on rows 5 and 7, the treasure on row 10).
				var none := _spoils != null and not _spoils.has_treasure()
				_scr.text(1, found_row, found_text % ("NO " if none else ""), GameScreen.GREEN)
			_press_line()
			_scr.update()
		"menu":
			_walk(_menu(), PackedStringArray([_detect_line]) if _detect_line != "" else PackedStringArray())
			if _vault_words():
				_vault_caption()
				_scr.update()
		"deposit", "deposit_amount":
			_draw_deposit()
		"take":
			_walk(TAKE_MENU, PackedStringArray(), "TAKE:")
			if _vault_words():
				_vault_caption()     # BANK OF GARGATH stays on row 15 (DOSBox, lab combat214 o_vt1, o_vt6)
				_scr.update()
		"ask_exit":
			_walk(ASK_MENU, PackedStringArray())
			_ask_text()
			_scr.update()
		"coins", "amount":
			_page_frame()
			if bool(_layout().get("coin_page_caps", false)):
				# Champions (game.json loot coin_page_caps): the coin list keeps the walking screen's rope caps on the
				# side pillars at row 16 (main chat 274, DOSBox at the Ogre Base's bedroom: tr274/b6.png, c_14.png;
				# the item list has none, main chat 273's sp/q3.png).
				_scr.tile(0, 16, 20)
				_scr.tile(39, 16, 20)
			var kinds := _coin_kinds()
			for i in kinds.size():
				var c: int = kinds[i]
				var lit := _mode == "coins" and i == _cursor
				if lit and GameScreen.inverse_highlight():
					_scr.text_inverse(2, 2 + i, "%s %d" % [PartyMember.coin_names()[c], _spoils.money[c]])
				else:
					_scr.text(2, 2 + i, "%s %d" % [PartyMember.coin_names()[c], _spoils.money[c]],
						GameScreen.WHITE if lit else GameScreen.GREEN)
				_scr.list_line(2 + i, i)
			if _mode == "coins":
				_scr.list_chosen(_cursor)
			if _mode == "coins":
				_scr.text(0, 24, "SELECT TYPE OF COIN", 13)
				_scr.menu_line(24, coin_menu(), 20, coin_lit())
			else:
				var ask := take_ask(_amount_coin)
				_scr.text(0, 24, ask, GameScreen.GREEN)
				_scr.text(ask.length(), 24, _typed, GameScreen.WHITE)
			_scr.update()
		"items":
			_page_frame()
			var title := String(_layout().get("title", "LOOT"))
			if title != "":
				_scr.text(17, 1, title, GameScreen.WHITE)
			var row0 := int(_layout().get("first_row", 4))
			# Each line is built by the item-line routine (GAME.OVR 0x60CF-0x6105 walks the pile, DS:0x6810, through
			# START.EXE 0xBA:0x442), so Detect Magic marks it as the sheet's lists: "* " before a magic item's name
			# while any member has the effect (Combat Chat 47, Jeremy's P96: ours left the loot unmarked).
			var detect := PartyMember.party_detects_magic(_party)
			for i in _rows():
				var k := _top + i
				if k >= _spoils.items.size():
					break
				var it := _spoils.items[k]
				var name := ("* " if detect and it.detect_magic_marks() else "") + (it.name if it.name != "" else "ITEM").to_upper()
				if k == _cursor and GameScreen.inverse_highlight():
					_scr.text_inverse(1, row0 + i, name.left(38).strip_edges(false, true))
				else:
					_scr.text(1, row0 + i, name.left(38), GameScreen.WHITE if k == _cursor else GameScreen.GREEN)
				_scr.list_line(row0 + i, k)
			_scr.list_chosen(_cursor)
			# Death Knights (game.json loot items_prompt; DOSBox, the vault's TAKE ITEMS, lab combat214 o_vt7): ITEMS : .
			var ip := String(_layout().get("items_prompt", "ITEMS:"))
			_scr.text(0, 24, ip, 13)
			_scr.menu_line(24, _list_menu(), ip.length() + 1, EclVM.menu_lit(_list_menu().size()))
			_scr.update()


## Row 24's PRESS <ENTER>/<RETURN> TO CONTINUE: white, or in Curse inverse as its one-word menu (main chat 189, DOSBox
## after Tilverton's patrol: THE PARTY HAS WON's page, lab data/c189/tr_f2.png).
func _press_line() -> void:
	# Death Knights (game.json loot press_own; Combat 212, DOSBox lab combat212/film/fight2.mkv): the game's own
	# wording (ecl.json press_text), inverse.
	var t := EclScript.press_text() if bool(_layout().get("press_own", false)) else EclVM.PRESS_TO_CONTINUE
	if GameScreen.inverse_highlight():
		_scr.text_inverse(0, 24, t)
	else:
		_scr.text(0, 24, t, GameScreen.WHITE)


## The LOOT list pages as the shop's list (Player 16's p16d1 after Norris: a 22-item pile shows
## "ITEMS: TAKE NEXT EXIT"; NEXT shows its last 19 with "TAKE PREV EXIT" and the light kept on its screen
## row: 17 Ends from the top row light item 21). Ours scrolled and had no NEXT.
func _list_menu() -> Array:
	var m: Array = ["TAKE"]
	if _top + _rows() < _spoils.items.size():
		m.append("NEXT")
	if _top > 0:
		m.append("PREV")
	m.append("EXIT")
	return m


func _turn_page(step: int) -> void:
	var n := _spoils.items.size()
	var row := _cursor - _top
	if step > 0:
		_top = mini(_top + _rows(), maxi(n - _rows(), 0))
	else:
		_top = maxi(_top - _rows(), 0)
	_cursor = clampi(_top + row, 0, maxi(n - 1, 0))


## Opens the LOOT list at its first item.
func _open_items() -> void:
	_mode = "items"
	_cursor = 0
	_top = 0
	_pick = 0


func _walk(menu: Array, lines: PackedStringArray, label: String = "") -> void:
	_scr.draw_walk(picture, _party, _who, _place, lines, [], false, false, 0)
	if _mode in ["menu", "take"]:
		_scr.party_clickable(_party.size(), _who)
	if label != "":
		_scr.text(0, 24, label, 13)
		_scr.menu_line(24, menu, label.length() + 1, EclVM.menu_lit(menu.size()))
	else:
		_scr.menu_line(24, menu, 0, EclVM.menu_lit(menu.size()))
	_scr.update()


## "THERE IS STILL TREASURE LEFT." in light green, the question in white, wrapped together.
## Pools (game.json loot ask_question; Combat 239, DOSBox main 308 data/c308/pd307/bane_p163b_phlan_camp k107): the
## game's own question, ... CLAIM IT?
func _ask_text() -> void:
	draw_ask(_scr, "THERE IS STILL TREASURE LEFT.",
			String(_layout().get("ask_question", "DO YOU WANT TO GO BACK AND CLAIM YOUR TREASURE?")))


## HOW MUCH's digit entry (GAME.OVR 0x24F1D, for TAKE, TRADE and DROP): a digit goes on the end (six at most);
## a number above `most` (the pile's or the member's coins of that kind) is replaced by `most` itself, on the
## screen too, so the amount asked is never more than there is (main chat 154, DOSBox: 99999 typed for a pile
## of 2 electrum reads 2 and takes them; ours had tested 99999 against the load and refused).
static func amount_digit(typed: String, digit: String, most: int) -> String:
	var t := (typed + digit).left(6)
	if t.to_int() > most:
		t = str(maxi(most, 0)).left(5)
	return t


## A question under the view, as the original prints it from row 17 (GAME.OVR 0x73A4, 0x709:0x768
## with 1, 17, 38, 22): `green` in light green, then `white` after two spaces, word-wrapped together.
static func draw_ask(scr: GameScreen, green: String, white: String, new_line := false) -> void:
	var words := []
	for w in green.strip_edges().split(" "):
		words.append([w, GameScreen.GREEN])
	# The original's two spaces after the full stop; Death Knights' one (START.EXE 0xD0CB "there is still treasure
	# left. " then the question; DOSBox, the patrol's fight, lab combat214 o_r2: game.json loot ask_one_space).
	if not bool(GameData.game().get("loot", {}).get("ask_one_space", false)):
		words.append(["", GameScreen.GREEN])
	var first_white := words.size()
	for w in white.split(" "):
		words.append([w, GameScreen.WHITE])
	var col := 1
	var row := 17
	for i in words.size():
		var p: Array = words[i]
		var w: String = p[0]
		if col > 1 and (col + w.length() > 39 or (new_line and i == first_white)):
			col = 1
			row += 1
		scr.text(col, row, w, p[1])
		col += w.length() + 1


func _page_frame() -> void:
	_scr.clear()
	for c in 40:
		_scr.tile(c, 0, 22)
		_scr.tile(c, 23, 22)
	for r in range(1, 23):
		_scr.tile(0, r, 21)
		_scr.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]:
		_scr.tile(p.x, p.y, 20)


## LOOT's Home / End wrap on the page shown, as the shop's BUY list (ShopScreen._move, GAME.OVR 0x2D594): End past
## the page's last line or the pile's last item lights the page's first line, Home above it the page's last line (or
## the pile's last item); only NEXT / PREV move the page (main chat 155, DOSBox after Player 11's ogres, 14 items:
## Home on the first lit the last, End there the first; ours had stopped at the ends).
func _step_loot(step: int) -> void:
	var n := _spoils.items.size()
	if n == 0:
		return
	var c := _cursor + step
	if step > 0:
		if c > _top + _rows() - 1 or c > n - 1:
			c = _top
	else:
		if c < _top:
			c = _top + _rows() - 1
		if c > n - 1:
			c = n - 1
	_cursor = c


## The coin kinds the pile holds, in the list's order: copper first; Silver Blades' from JEWELRY down (game.json
## coin_list_high_first: its take list puts each coin before the last; Talonius' Silver Blades money.pas TakeMoneyMenu,
## read only; DOSBox main chat 256, the vault at New Verdigris 7,9: data/c256/vlt/o_take.png).
func _coin_kinds() -> Array:
	var out := []
	for c in 7:
		if _spoils.money[c] > 0:
			out.append(c)
	if GameData.game().get("coin_list_high_first", false):
		out.reverse()
	return out


# --- Actions (the bot calls these too) ----------------------------------------------------

## Takes item `i` from the pile for the chosen character.
func _take_item(i: int) -> bool:
	if i < 0 or i >= _spoils.items.size() or _party.is_empty():
		return false
	var m := _party[_who]
	var it: GameItem = _spoils.items[i]
	# GAME.OVR 0x6F0D: 0x23795 refuses a 17th item or one over the load ceiling ("OverLoaded"), having
	# worked the taker's record out again (0x237A1: the cached load too).
	m.refresh_load_word()
	if not m.can_take_item(it):
		_refuse("OVERLOADED")
		return false
	_spoils.items.remove_at(i)
	Conveniences.gained(it)     # AUTO IDENTIFY (the Conveniences, main chat 201; off in every check)
	m.items.append(it)
	# ... and once the item is added, again (0x7018), as BUY: the cached load counts it (Combat Chat 34, Player 32's
	# p15c5: ARN's and ELWEN's words were stale at the next SHARE, and one electrum went to ELWEN, not ARN).
	m.refresh_load_word()
	_note.text = "%s TAKES THE %s." % [m.name, it.name.to_upper()]
	_cursor = clampi(_cursor, 0, maxi(_spoils.items.size() - 1, 0))
	# The page keeps its top after a take (main chat 96, DOSBox after Norris: items 2-19 of 19 as 18 rows, PREV).
	_top = clampi(_top, 0, _cursor)
	_refresh()
	return true


func _take_money(c: int, n: int) -> void:
	# GAME.OVR 0x2570F: when the amount asked doesn't fit under the load ceiling by the cached load (0x24CDD),
	# nothing is taken (main's lab, chat 26: Thrender at 1995 of 2000 took 5 gold, 6 refused); then at most
	# the pile's count is taken and the cached load raised by it (0x257DA).
	if not _party[_who].can_take_coins(maxi(n, 0)):
		_refuse("OVERLOADED")
		return
	n = clampi(n, 0, _spoils.money[c])
	_party[_who].money[c] += n
	_party[_who].raise_load(n)
	_spoils.money[c] -= n
	_note.text = "%s TAKES %d %s." % [_party[_who].name, n, PartyMember.coin_names()[c]]


## The original's refusal (START.EXE 0xBA:0x1693, as the sheet's messages): row 24 for a moment.
func _refuse(text: String) -> void:
	_note.text = text + "."
	_flash = text
	_flash_id += 1
	var id := _flash_id
	_refresh()
	if not is_inside_tree():
		_flash = ""
		return
	# P71 again (Jeremy, SPEED 0): the message time scaled by the speed (0.14 s at SPEED 0) was too short to
	# read; a refusal now stays at least REFUSAL_TIME, and a key takes it away sooner (_unhandled_input).
	await SafeWait.secs(self, maxf(CharacterSheet.MESSAGE_TIME * CampScreen.delay_scale(), REFUSAL_TIME))
	if id == _flash_id and _flash != "":
		_flash = ""
		_refresh()


## POOL and SHARE as the original (CoinPile: player characters only; Combat Chat 13).
func _pool() -> void:
	_spoils.money = CoinPile.pool(_party, _spoils.money)
	_refresh()


func _share() -> void:
	if _party.is_empty():
		return
	_spoils.money = CoinPile.share(_party, _spoils.money)
	_refresh()


func _view() -> void:
	if _party.is_empty():
		return
	_sheet.open(_party, "PARTY", _who)
	_sheet.no_use = true     # no USE at the treasure (main chat 143, DOSBox: 2:15's basilisk won, VIEW, ITEMS: READY TRADE DROP JOIN EXIT)
	# P97 (main chat 106, DOSBox): TRADE TO? from here keeps the treasure's picture, no place line.
	_sheet.own_look = true
	_sheet.own_view = picture
	if _vault:
		_sheet.vault_pile = _spoils     # Silver Blades: DEPOSIT for DROP, onto this pile (CharacterSheet.vault_pile)
		# open() drew the page with no pile yet: drawn again, so its first frame says DEPOSIT (main 312's request: Pools'
		# vault VIEW, pdlab data/g312/pd/lv2 k05 ITEMS TRADE DEPOSIT EXIT; ours' first frame DROP, lab combat242 v1/k05).
		_sheet._refresh()


func _exit() -> void:
	if _spoils.has_treasure() and not _vault:
		_mode = "ask_exit"
		# Death Knights lights NO (game.json loot ask_no_lit; Combat 212, DOSBox: lab combat212 o_ex1.png and
		# film/exit.mkv frame 9, both NO lit as asked; Pools' postcbt.pas LootMenu, read only: YesNoMenu's default NO).
		_menu_lit_asked = _pick
		_pick = 1 if bool(_layout().get("ask_no_lit", false)) else 0
		_refresh()
		return
	_close()


func _close() -> void:
	visible = false
	closed.emit()


# --- Keys ---------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or not event is InputEventKey or (_sheet != null and _sheet.visible):
		return
	if event is InputEventKey:
		var dk := KeyBurst.menu_key(event as InputEventKey)
		if dk == null:
			get_viewport().set_input_as_handled()
			return     # Ctrl / Alt and a letter: no menu letter (KeyBurst.menu_key; main chat 129, DOSBox)
		event = dk
	var key := (event as InputEventKey).keycode
	get_viewport().set_input_as_handled()
	if _detect_line != "":
		return     # DETECT's line: keys wait
	if _flash != "":
		_flash = ""            # a key takes a refusal away; the key then does what it does
		_refresh()
	if _mode == "hides":
		if key in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_SPACE]:
			_mode = "results"
			_refresh()
		return
	if _mode == "results":
		# Champions (game.json loot results_arrows; main chat 367, *seen* klab tr367 c13u o5, e27d o4, c7r o4, c7l: the
		# treasure's THE PARTY HAS FOUND TREASURE! page went on to VIEW TAKE POOL EXIT on Up, Down, Right and Left; a
		# letter (e, c7 o4) left it up): the arrows go on as Enter does.
		if key in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE, KEY_SPACE] or (bool(_layout().get("results_arrows", false)) \
				and key in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]):
			# The menu comes with nothing to take too (the original's VIEW POOL EXIT; lab,
			# Combat Chat 4: 4:21's frogs, Tyranthraxus; main's closing-scene request).
			# Silver Blades (game.json loot menu_only_with_treasure; Talonius' Silver Blades postcbt.pas PostCombat,
			# read only; code only, not filmed): with nothing on the pile the results page is the end.
			if bool(_layout().get("menu_only_with_treasure", false)) and _spoils != null and not _spoils.has_treasure():
				_close()
				return
			_show_treasure()
		return
	if _mode in ["deposit", "deposit_amount"]:
		_deposit_key(key)
		return
	if _mode == "amount":
		if key >= KEY_0 and key <= KEY_9:
			_typed = amount_digit(_typed, char(key), _spoils.money[_amount_coin])
		elif key == KEY_BACKSPACE:
			_typed = _typed.left(-1)
		elif key in [KEY_ENTER, KEY_KP_ENTER]:
			_take_money(_amount_coin, _typed.to_int())
			_mode = "coins"
			# The light keeps its row (GAME.OVR 0x25974 clears the list's index once, before its loop: main chat 155,
			# DOSBox after Player 11's ogres: ELECTRUM's 2 taken from SILVER ELECTRUM GOLD lights GOLD), on the last
			# row when the list got shorter.
			_cursor = mini(_cursor, maxi(_coin_kinds().size() - 1, 0))
			if _coin_kinds().is_empty():
				_after_take_part(0)
		elif key == KEY_ESCAPE:
			_mode = "coins"
		_refresh()
		return
	# Digits as the keypad's keys at the menus and lists that take extended keys (KeyBurst.ext_digit; main chat 157)
	if _mode in ["menu", "take", "items", "coins"]:
		event = KeyBurst.ext_digit(event as InputEventKey)
		key = (event as InputEventKey).keycode
	var items: Array = _menu()
	match _mode:
		"take": items = TAKE_MENU
		"items": items = _list_menu()
		"coins": items = coin_menu()
		"ask_exit": items = ASK_MENU
	var was_lit := _pick
	var choice := ""
	# Pools (game.json loot ask_arrows; main chat 319, pdlab g319/pd/lb4 k42-k59: Right at THERE IS STILL TREASURE LEFT's
	# NO lit YES, Left back, wrapping; Talonius' Pools postcbt.pas LootMenu's YesNoMenu is a MenuHorizontal, read only).
	if _mode == "ask_exit" and key in [KEY_LEFT, KEY_RIGHT] and bool(_layout().get("ask_arrows", false)):
		_pick = posmod(EclVM.menu_lit(ASK_MENU.size()) + (1 if key == KEY_RIGHT else -1), ASK_MENU.size())
		_refresh()
		return
	# Death Knights (game.json vault plain_keys; Combat 286, DOSBox lab combat286 dk/, the outpost's BANK OF GARGATH from
	# combat214's slot E): the vault's menus take the same keys: TAKE: MONEY ITEMS EXIT Right lit ITEMS, then EXIT (k04,
	# k07, second look k13), Enter on the lit EXIT went back (k11); VIEW TAKE POOL MONEY ITEMS EXIT Left / Right moved the
	# light, wrapping (k15, k21-k22), Down / Up stepped the member (k18-k20), Enter on the lit VIEW opened the lit
	# member's sheet (k24). Ours read Right as M (MONEY's coin list) and ignored the rest (Silver's vault too: main 366, _vault_shared_light).
	var vault_plain := not _vault or bool(GameData.game().get("vault", {}).get("plain_keys", false))
	if _plain() and _mode in ["menu", "take"] and vault_plain:
		# Silver Blades' keys (_plain): Enter as the lit word's letter; the rest change the light or the member.
		if key in [KEY_ENTER, KEY_KP_ENTER]:
			key = String(items[EclVM.menu_lit(items.size())]).unicode_at(0)
		elif key in [KEY_LEFT, KEY_RIGHT]:
			if items.size() > 1:
				_pick = posmod(EclVM.menu_lit(items.size()) + (1 if key == KEY_RIGHT else -1), items.size())
				_refresh()
			return
		elif key in [KEY_UP, KEY_DOWN, KEY_KP_8, KEY_KP_2]:
			_who = posmod(_who + (1 if key in [KEY_DOWN, KEY_KP_2] else -1), maxi(_party.size(), 1))
			_refresh()
			return
		elif key in [KEY_COMMA, KEY_PERIOD]:
			return
		elif _mode == "take" and key == KEY_PAGEUP:
			key = KEY_I         # its scan code 0x49 read as the letter, as Pool's
		elif key in [KEY_HOME, KEY_END, KEY_PAGEUP, KEY_PAGEDOWN, KEY_INSERT, KEY_DELETE, KEY_5, KEY_KP_5] \
				or (key >= KEY_F1 and key <= KEY_F12):
			# Death Knights (game.json loot plain_extended_keeps; Combat 234, DOSBox lab combat234 f/dd0: End at VIEW TAKE
			# POOL SHARE EXIT changed nothing; Talonius' Pools postcbt.pas LootMenu, read only: an extended key other than
			# Esc / Up / Down only loops the menu): the member stays.
			if not bool(_layout().get("plain_extended_keeps", false)) and not _vault:
				_who = 0
				_refresh()
			return
	# The treasure's menu (VIEW TAKE POOL ... EXIT) and THERE IS STILL TREASURE LEFT's YES NO take only their
	# letters: Enter and Left / Right do nothing (main chat 89, DOSBox at 3:14's rugs, check 290; Q24
	# extended, as the temple's).
	# TAKE: MONEY ITEMS EXIT the same, but Right (scan code 0x4D, the letter M) is MONEY; the LOOT list (ITEMS: TAKE
	# EXIT) takes Enter for its lit word, and Left / Right don't move its light (main chat 90, DOSBox at 8:27 after
	# check 100's kobolds, check 299).
	# Curse (game.json loot enter_takes_lit): Enter at VIEW TAKE POOL ... and at TAKE: takes the lit word, as its letter
	# (Talonius' Curse postcbt.pas LootMenu / LootTakeMenu, menucore.pas MenuHorizontal, read only; DOSBox main chat 261,
	# check 1076's start: Enter on the lit VIEW opened the sheet, data/c261/ctr/t4.png, t7.png; on TAKE's lit ITEMS the
	# list, t10.png). Left / Right, comma / period and the rest as Pool's (scan codes as letters).
	if _mode in ["menu", "take"] and key in [KEY_ENTER, KEY_KP_ENTER] and not _vault and not items.is_empty() \
			and bool(_layout().get("enter_takes_lit", false)):
		key = String(items[EclVM.menu_lit(items.size())]).unicode_at(0)
	# Death Knights (game.json loot ask_enter; Combat 212, DOSBox lab combat212 film/exit.mkv frames 9 -> 48): Enter at
	# the question takes the lit word (NO, lit as asked, left the treasure).
	if _mode == "ask_exit" and key in [KEY_ENTER, KEY_KP_ENTER] and not items.is_empty() \
			and bool(_layout().get("ask_enter", false)):
		key = String(items[EclVM.menu_lit(items.size())]).unicode_at(0)
	if _mode in ["menu", "ask_exit", "take"] and key in [KEY_ENTER, KEY_KP_ENTER, KEY_LEFT, KEY_RIGHT] \
			or (_mode == "items" and key in [KEY_LEFT, KEY_RIGHT] and not bool(GameData.game().get("list_arrows_move", false))):
		# Silver Blades and Pools (game.json list_arrows_move, as the camp's lists; Combat 259, DOSBox lab combat259
		# sb/op br6, br12-br14: level 5's secret compartment): at ITEMS: TAKE EXIT Right lit EXIT, again TAKE, Left EXIT
		# (wrapping); Pool's stays still.
		if _mode == "take" and key == KEY_RIGHT:
			key = KEY_M
		else:
			return
	# PgUp at TAKE is ITEMS (scan code 0x49, the letter I; main chat 91, DOSBox after check 100's kobolds, check 307).
	if _mode == "take" and key == KEY_PAGEUP:
		key = KEY_I
	# VIEW TAKE POOL SHARE EXIT reads an extended key's scan code as a letter: Del (0x53) is SHARE, Shift+F1 (0x54) TAKE,
	# Shift+F3 (0x56) VIEW (main chat 161, DOSBox after check 100's kobolds, check 602, and at 3:0's shop; Talonius' Pool
	# v1.3 led there). With nothing to share Del does nothing. F10 (0x44, D) is DETECT where it is offered (main chat 162,
	# DOSBox at check 571's chest, BAKSHI lit: F10 cast it; check 617; with no Detect Magic memorized the original casts
	# an unset spell number: ours does nothing).
	if _mode == "menu":
		key = {KEY_DELETE: KEY_S, KEY_MASK_SHIFT | KEY_F1: KEY_T, KEY_MASK_SHIFT | KEY_F3: KEY_V, KEY_F10: KEY_D}.get(
				(event as InputEventKey).get_keycode_with_modifiers(), key)
	if (key == KEY_COMMA or key == KEY_PERIOD) and not items.is_empty():
		EclVM.menu_step(items.size(), -1 if key == KEY_COMMA else 1)     # 0x2CE93 / 0x2CEB7 (main chat 122)
		_refresh()
		return
	if key in [KEY_ENTER, KEY_KP_ENTER]:
		choice = items[EclVM.menu_lit(items.size())]
		if _mode == "coins":
			# Pool's one-word EXIT: Enter picks the coin; Curse's and Silver's SELECT EXIT: the lit word (coin_lit)
			choice = "EXIT" if items.size() > 1 and items[coin_lit()] == "EXIT" else "COIN"
	elif key == KEY_LEFT or key == KEY_RIGHT:
		_pick = (_pick + (1 if key == KEY_RIGHT else -1) + items.size()) % items.size()
		_refresh()
		return
	elif _mode in ["menu", "take"] and key in [KEY_UP, KEY_DOWN] and not _vault:
		# Up and Down do nothing at this horizontal menu: only Home / End (keypad 7 / 1) step the member (their scan codes,
		# 0x48 / 0x50, are H / P, and the letters test the extended flag; main chat 161, DOSBox after check 100's kobolds:
		# End, Down, Down kept BRAM lit; the Lead, 2026-11-28, match the original). Lists keep P33's Up / Down.
		return
	elif key in [KEY_UP, KEY_DOWN, KEY_HOME, KEY_END, KEY_KP_7, KEY_KP_1]:
		# The original moves through lists and the party with Home and End (keypad 7 and 1).
		var step := 1 if key in [KEY_DOWN, KEY_END, KEY_KP_1] else -1
		if _mode in ["menu", "take"]:
			_who = (_who + step + _party.size()) % maxi(_party.size(), 1)
		elif _mode == "coins":
			# Home on the first coin lights the last, End on the last the first (main chat 155, DOSBox: the list
			# routine 0x3C5:0x34 wraps; ours had stopped at the ends)
			var nk := _coin_kinds().size()
			if nk > 0:
				_cursor = posmod(_cursor + step, nk)
		elif _mode == "items":
			_step_loot(step)
		_refresh()
		return
	elif key == KEY_ESCAPE:
		# Esc is EXIT; at the question after EXIT it does nothing (main chat 95, DOSBox at 1:18: check 326).
		choice = "EXIT" if "EXIT" in items else ""
	elif _mode == "items" and key in [KEY_PAGEDOWN, KEY_PAGEUP]:
		# PgDn / PgUp page the LOOT list as NEXT / PREV where the menu offers them (main chat 96, DOSBox after Norris's
		# fight, a 20-item pile, check 327; PgDn on the last page and PgUp on the first do nothing; the light keeps its
		# screen row), as the shop's BUY list.
		var word := "NEXT" if key == KEY_PAGEDOWN else "PREV"
		if word in items:
			choice = word
	else:
		for it in items:
			if String(it).unicode_at(0) == key:
				choice = it
	if choice == "":
		return
	if choice != "COIN":
		_pick = items.find(choice)
	if _mode == "menu" and _keeps_choice():
		_vault_saved = _pick
	match _mode:
		"menu":
			match choice:
				"VIEW": _view()
				"TAKE":
					# With no money on the pile the original's TAKE opens the item list at once, and its
					# EXIT comes back here (DOSBox, the Player's p11t1 after SHARE: VIEW TAKE POOL EXIT,
					# T, then "ITEMS: TAKE EXIT"; E, VIEW TAKE POOL EXIT again; Combat Chat 16).
					if _items_only():
						_open_items()
					elif _spoils.items.is_empty():
						# Main chat 198 (DOSBox, check 737: the temple's bedroom, coins only): with no items on the pile TAKE
						# opens the coin list at once (Talonius' Pool and Curse postcbt.pas LootTakeMenu, read only).
						_open_coins()
					else:
						_mode = "take"
						# Death Knights (Talonius' Pools postcbt.pas LootTakeMenu sets the light to 1, read only; DOSBox,
						# the bank's vault, lab combat214 o_vt1: TAKE: with MONEY lit): menus first_word_on_open loot_take.
						# Curse (game.json loot take_keeps_light; main chat 351, DOSBox check 723's start, the guild's treasure room,
						# lab data/w351 q04): T lit ITEMS, TAKE's place; its LootTakeMenu leaves the one light (read only).
						if not bool(_layout().get("take_keeps_light", false)):
							EclVM.menu_first("loot_take")
					_refresh()
				"POOL": _pool()
				"SHARE": _share()
				"DETECT": _detect()
				"MONEY":
					_mode = "deposit"
					_cursor = 0
					_pick = 0
					_refresh()
				"ITEMS": _open_items_deposit()
				"EXIT": _exit()
		"take":
			match choice:
				"MONEY":
					if _spoils.has_money():
						_open_coins()
						_refresh()
				"ITEMS":
					if not _spoils.items.is_empty():
						_open_items()
						_refresh()
				"EXIT":
					_mode = "menu"
					if key == KEY_ESCAPE and bool(_layout().get("take_esc_keeps_light", false)):
						# Curse, Champions (game.json loot take_esc_keeps_light; main chat 353, DOSBox: Curse check 723's start,
						# the guild's treasure room, lab data/w353 u05 / u09, second look u11; Champions the Citadel's cache,
						# klab tr353 ca353_o12, second look cb353_o6 / o10 / o13; Talonius' Curse menucore.pas MenuHorizontal
						# and postcbt.pas LootTakeMenu, read only: Esc leaves the one light): ITEMS lit, Esc lights TAKE;
						# MONEY lit, VIEW. EXIT still lights its own place (POOL). Ours lit POOL on Esc.
						var at := was_lit
						_pick = at if at >= 0 and at < _menu().size() else 0
					_vault_light()
					_refresh()
		"coins":
			if choice in ["COIN", "SELECT"]:
				var kinds := _coin_kinds()
				if _cursor < kinds.size():
					_amount_coin = kinds[_cursor]
					_typed = ""
					_mode = "amount"
			else:
				var part := maxi(coin_menu().find(choice), 0)
				# Curse too (and every game with a two-word coin menu): DOSBox main chat 350, check 737's start, the
				# elegant bedroom's pile at ECL6 10,12 (lab data/w350 p04-p05, second look p09-p10): T, Esc from SELECT
				# TYPE OF COIN SELECT EXIT lit VIEW (the list's lit SELECT; Talonius' Curse menucore.pas, read only: Esc
				# leaves the one light); ours lit TAKE. EXIT still lights its own place (check 737).
				if key == KEY_ESCAPE and (bool(_layout().get("list_exit_keeps_light", false)) or coin_menu().size() > 1):
					# Death Knights (Combat 238, DOSBox lab combat238 f/p244-p246: the Dragon Pit's lair, M from TAKE: MONEY
					# ITEMS EXIT, Esc from the coin list lit MONEY; Talonius' Pools money.pas TakeMoneyMenu, read only: its
					# vertical menu leaves the one shared light where it was): Esc keeps the list's light, as from the items.
					part = was_lit
				_after_take_part(part)
			_refresh()
		"items":
			match choice:
				"TAKE":
					_take_item(_cursor)
					if _spoils.items.is_empty():
						# The last item taken: the main menu, coins left or not (main chat 105, DOSBox 2:20's floorboard
						# chest: SHARE next; check 402). EXIT from the list still goes to TAKE (below).
						_mode = "menu"
						_pick = 0
						_vault_light()
						_refresh()
				"NEXT", "PREV":
					_turn_page(1 if choice == "NEXT" else -1)
					var now := _list_menu()      # the menu may have lost the item just used
					_pick = now.find(choice) if choice in now else EclVM.menu_lit(now.size())
					_refresh()
				"EXIT":
					# EXIT leaves ITEMS lit (TAKE when the list came straight from the menu).
					_mode = "menu" if _items_only() else "take"
					_pick = maxi((_menu() if _mode == "menu" else TAKE_MENU).find("TAKE" if _mode == "menu" else "ITEMS"), 0)
					if bool(_layout().get("list_exit_keeps_light", false)):
						# Death Knights (Combat 234, DOSBox lab combat234 f/dc0-dc1: an item taken, Esc from the list lit
						# MONEY; Talonius' Pools postcbt.pas LootTakeMenu and menucore.pas, read only: one shared light, which
						# Esc leaves where the list had it and EXIT puts on its own place; past the menu's end the first).
						# The same when the list came straight from the treasure menu (no money; both reconstructions'
						# LootTakeMenu, read only): DOSBox, Silver Blades, Combat 259 (lab combat259 sb/op bq4, br4, br7,
						# br10: level 5's secret compartment): Esc with TAKE lit came back on VIEW, Esc with EXIT lit and
						# EXIT on TAKE; ours lit TAKE every time.
						var at := was_lit if key == KEY_ESCAPE else items.find("EXIT")
						var size := TAKE_MENU.size() if _mode == "take" else _menu().size()
						_pick = at if at >= 0 and at < size else 0
					if _mode == "menu":
						_vault_light()
					_refresh()
		"ask_exit":
			if choice == "YES":
				_mode = "menu"
				# Combat 230 (Death Knights, game.json loot ask_yes_keeps_lit; DOSBox lab combat230 f/zu1): the menu comes
				# back with its own lit word, EXIT, not the question's YES (Talonius' Pools postcbt.pas LootMenu, read only).
				if bool(_layout().get("ask_yes_keeps_lit", false)):
					_pick = _menu_lit_asked
				_refresh()
			else:
				# With NO lit as asked (ask_no_lit), the walking menu after still opens on MOVE (DOSBox, Death Knights:
				# lab combat212 o_ex2.png; ours lit AREA, the question's light kept).
				if bool(_layout().get("ask_no_lit", false)):
					_pick = 0
				_close()
