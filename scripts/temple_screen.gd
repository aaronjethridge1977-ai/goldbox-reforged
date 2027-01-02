class_name TempleScreen
extends Control
## A temple, as the original shows it (Jeremy, 2026-11-12: every screen matches the original).
## A script opens it by writing 1 to TEMPLE_FLAG and running COMBAT (New Phlan's temples of
## Tyr, Sune and Tempus: "DO YOU SEEK HEALING?").
##
## Screens and keys from the lab (chat 10, the temple of Tempus, New Phlan 2,12):
##   the adventure screen with the priest's picture, the party list (Home/End: who), no place
##     line, HEAL VIEW POOL APPRAISE EXIT;
##   HEAL: a page headed "<NAME>, HOW CAN WE HELP YOU?" (row 1, rope under it at row 2), the
##     cures from row 4 at column 2 with EXIT last, the chosen one white (Home/End move it),
##     the text box below, HEAL EXIT;
##   a cure for something the character doesn't have: "<NAME>" (light cyan) "IS NOT BLIND."
##     in the text box, "CAST CURE ANYWAY:" then YES NO with NO lit;
##   "<CURE> WILL ONLY COST n GOLD PIECES." then "PAY FOR CURE" YES NO; "NOT ENOUGH MONEY."
##     otherwise; "<NAME> IS CURED." when paid. (Their exact look after paying: not yet.)
## Rules (texts and prices from Pool of Radiance's own GAME.OVR; as documented by Pilgrim's
## reconstruction): wound cures heal 1d8, 2d8+1 and 3d8+3 up to full HP (paid even at full
## HP); an unconscious character wakes; Raise Dead brings the dead back at 1 HP; Cure Disease
## ends a mummy's disease; Stone to Flesh brings the stoned back at 1 HP (GAME.OVR 0x4EB4).
## The wound cures don't heal the diseased (the original's heal skips them).
## NEUTRALIZE POISON (GAME.OVR 0x4CC9, Combat Chat 3): needed when the member has effect 0x37
## (poisoned); paid, it removes 0x37, Slow Poison's 0x16 and its tick 0x0F, nothing else (a
## member dead of poison stays dead: Raise Dead after).
## The money pile (GAME.OVR's temple loop 0x5280, Combat Chat 31; main's 3:0 temple ready check): the
## shop's pile (CoinPile, DS:0x67F4), emptied as the temple opens (0x529D). POOL (0x25191) puts the
## player characters' coins on it; with money on it the menu is HEAL VIEW TAKE POOL SHARE APPRAISE EXIT
## (0x51B6), TAKE the treasure's coin page (0x25974), SHARE the treasure's split (0x252C3: a stale load
## word's wrap included). A cure is paid (0x46E1) by the member's purse if it is worth the price (its
## coins become platinum and gold: CoinPile.set_gold), else by the pile if it is, else "NOT ENOUGH
## MONEY.". EXIT with money on the pile asks 'As you leave a priest says, "Excuse me but you have left
## some money here"' / "Do you want to go back and retrieve your money?" (0x53A3, YES NO): NO leaves
## it behind.
## Not yet: blindness and curses aren't conditions our characters can have, so those cures
## always ask "cast cure anyway"; Raise Dead's loss of constitution. APPRAISE is the shop's (main chat 74).

signal closed

const CURES := [["CURE BLINDNESS", 1000], ["CURE DISEASE", 1000], ["CURE LIGHT WOUNDS", 100],
	["CURE SERIOUS WOUNDS", 350], ["CURE CRITICAL WOUNDS", 600], ["NEUTRALIZE POISON", 1000],
	["RAISE DEAD", 5500], ["REMOVE CURSE", 3500], ["STONE TO FLESH", 2000]]
const NOT_NEEDED := ["IS NOT BLIND.", "IS NOT DISEASED.", "", "", "", "IS NOT POISONED.",
	"IS NOT DEAD.", "IS NOT CURSED.", "IS NOT STONED."]
const MENU := ["HEAL", "VIEW", "POOL", "APPRAISE", "EXIT"]
const POOL_MENU := ["HEAL", "VIEW", "TAKE", "POOL", "SHARE", "APPRAISE", "EXIT"]
const LIST_MENU := ["HEAL", "EXIT"]
const YES_NO := ["YES", "NO"]
## Extended keys the temple's menu reads as their scan code's letter (main chat 161): Del SHARE, F7 APPRAISE (Up's
## 0x48 and Down's 0x50, H and P, are kept from HEAL and POOL).
## Shift+F1 (0x54) is TAKE and Shift+F3 (0x56) VIEW, as the shop's.
const SCAN_LETTERS := {KEY_DELETE: KEY_S, KEY_F7: KEY_A, KEY_MASK_SHIFT | KEY_F1: KEY_T, KEY_MASK_SHIFT | KEY_F3: KEY_V}
const BLIND := 0x21     # Cause Blindness's effect (GAME.OVR 0x47D9 tests it, 0x4834 removes it)
## Curse's HEAL also lifts Feeblemind's effect (Talonius' Curse temple.pas CureWounds, read only).
const FEEBLEMIND := 68

## The game's cure list (content/<game>/game.json "temple"; main chat 184): Curse's ten with HEAL sixth and no EXIT line
## (Talonius' Curse temple.pas HealMenu, read only; DOSBox at Tilverton's Temple of Gond, lab data/c184/tmp1); Pool's
## CURES with its EXIT line when the game gives none.
var cures: Array = CURES
var _exit_row := true
## Silver Blades' temple (game.json temple "free"; Talonius' Silver Blades temple.pas HealMenu and its cures, read only;
## DOSBox, main chat 258, lab data/c258/temple258): no prices and no questions, Enter (or H) on a cure works it at once
## and the list stays. Each cure says its line (PrintCreatureMessage): the name light cyan on row 18, the words light green
## on row 19, cleared after the game speed's pause (PauseOnly); DOSBox main chat 259, lab data/c259/st259/tc: at game
## speed 9 "ALWYN" / "IS HEALED", "IS NOT BLIND", "HAS NO NEED OF HEALING", gone a moment later; at speed 4 gone before
## the first grab (0.12 s), so main 258's frames showed none.
var _free := false
var _said_id := 0
## Pools: the script's text kept under the menu in its PRINT colours (main.gd sets note_runs, as the shop's; main 312's
## request: Elminster's 'ANYTHING ELSE?' yellow, pdlab data/g312/pd/lb2 k01, ours green).
var note_runs: Array = []
var _runs_text := ""
## ... and its menu a plain horizontal one (game.json temple "plain_menu"; MenuHorizontal): Enter takes the lit word,
## Left / Right move the light, Up / Down (scan codes H / P with the extended flag) step the member, Home / End nothing.
var _plain_menu := false
## Death Knights' HEAL page, Pools' cure menu (game.json temple "heal_page"; Talonius' Pools temple.pas HealMenu and its cures,
## read only; DOSBox Combat 228, lab combat228, Vingaard's temple 2,5 from slot E): the title "<NAME>" + its "title" (the
## game's own ", HOW CAN WE HELP YO") on row 1, the cures from "list_row" (3), the member and HP on row 19 (the HP magenta
## below the maximum, "/max" white) while the box is empty; free; a cure the member doesn't need asks first (the name light
## cyan on row 18, the reason on row 19, "prompt" CAST CURE ANYWAY? with NO lit), the rest work at once and say nothing but
## CURE DISEASE's line (and the spells': RAISE DEAD's, REMOVE CURSE's) for the speed's pause.
var _pools := false
var _page: Dictionary = {}

var _party: Array[PartyMember] = []
var _who := 0
var _cure := 0               # the chosen line of the list (cures.size() is EXIT, where there is one)
var _mode := "menu"          # menu, list, anyway, pay, coins, amount, ask_leave, appraise, value
var _app_text := ""          # APPRAISE's text box (the shop's: ShopScreen), "" when none
var _flash := ""             # row 24's message in place of the menu for a moment (APPRAISE's NO GEMS OR JEWELRY)
var _flash_id := 0
var _jewel := false          # APPRAISE: the piece just valued is jewellery
var _app_counts := [0, 0]    # Curse's APPRAISE page: the gems and jewellery as the page last drew them
var _value := 0              # ... and its value
var _keep_ok := true         # ... and KEEP is offered for it
## The temple's money pile (CoinPile): POOL puts coins on it, TAKE and SHARE give them back.
var pile := PackedInt32Array([0, 0, 0, 0, 0, 0, 0])
var _coin := 0               # the coin page's lit line
var _amount_coin := -1
var _typed := ""
## The lit word: the highlight every horizontal menu shares (GAME.OVR 0x2CC8C's DS:0x6B2B, EclVM.menu_hl; main chat
## 122, Combat Chat 55): what a menu here leaves lit, the next menu anywhere lights, and the other way round.
var _pick: int:
	get:
		return EclVM.menu_hl
	set(v):
		EclVM.menu_hl = v
var _lines: Array = []       # the text box: [[text, colour], ...] a line each
var _note := Label.new()     # what happened (the bot logs it)
var _rng := RandomNumberGenerator.new()
var _scr: GameScreen
var _sheet: CharacterSheet


func _init() -> void:
	_note.visible = false
	add_child(_note)


func cure_index(name: String) -> int:
	for i in cures.size():
		if cures[i][0] == name:
			return i
	return -1


## The list's lines: the cures, then EXIT where the game has it (Pool).
func _rows() -> int:
	return cures.size() + (1 if _exit_row else 0)


## The member selected when the temple closes: it stays selected, as the shop's last buyer (Combat Chat 23).
func who() -> int:
	return _who


## `who`: the member selected on the walking screen (the original's temple opens on it: Player 3's
## sweep, Tyr's greeting runs the mad-man check, LOAD_CHAR 0..7, which leaves the last member
## selected, and the HEAL page reads "DORN, HOW CAN WE HELP YOU?"; Combat Chat 7).
func open(party: Array[PartyMember], who: int = 0, text: String = "") -> void:
	_party = party
	_who = clampi(who, 0, maxi(party.size() - 1, 0))
	var tc: Dictionary = GameData.game().get("temple", {})
	cures = tc.get("cures", CURES)
	_exit_row = bool(tc.get("exit_row", true))
	_free = bool(tc.get("free", false))
	_plain_menu = bool(tc.get("plain_menu", false))
	_page = tc.get("heal_page", {})
	_pools = not _page.is_empty()
	_cure = 0
	_mode = "menu"
	# Main chat 194 (DOSBox, check 719: Hillsfar's TEMPLE from the village menu opens with APPRAISE lit, the fourth
	# word as TEMPLE was): Curse's temple keeps the shared highlight (Talonius' Curse temple.pas, read only: no reset
	# before its menu); game.json temple open_keeps_lit. Pool's opens on HEAL.
	if not bool(tc.get("open_keeps_lit", false)):
		_pick = 0
	_lines = []
	_note.text = ""
	# Champions (game.json temple open_keeps_text; Combat Chat 186, DOSBox, the Champions lab copied to combat186/klab,
	# save D at Throtl: NEXT, TEMPLE: WHERE DO YOU WISH TO GO? stays on row 17 under HEAL VIEW POOL APPRAISE EXIT; gone
	# after VIEW's exit) keeps the script's text as the temple opens, as the shop's open_keeps_text; the next choice
	# clears it (as APPRAISE's words). Pool's opens with the box empty.
	_app_text = text if bool(tc.get("open_keeps_text", false)) else ""
	_runs_text = _app_text if not note_runs.is_empty() else ""
	pile = PackedInt32Array([0, 0, 0, 0, 0, 0, 0])
	_rng.randomize()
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
	visible = true
	_refresh()


# --- Drawing ----------------------------------------------------------------------------

func _refresh() -> void:
	if _scr == null:
		return
	if _mode in ["menu", "ask_leave", "appraise", "value"]:
		var lines := PackedStringArray()
		if _mode != "ask_leave":
			for l in _app_text.split("\n", false):
				lines.append_array(PrintWrap.lines(l, 38))
		Automap.mini_blocked = true     # no mini-map over the temple: Curse's place line is whole (main chat 185)
		var flash := _flash != "" and _mode == "menu"     # APPRAISE's refusal on row 24 in place of the menu
		if _runs_text != "" and _app_text == _runs_text and _mode != "ask_leave":
			_scr.message_runs = ShopScreen.line_runs(note_runs, lines, _app_text)
		_scr.draw_walk(OverlayLook.last_view, _party, _who, OverlayLook.shop_place, lines, [] if flash else _menu_items(),
			false, false, EclVM.menu_lit(_menu_items().size()))
		Automap.mini_blocked = false
		if flash:
			_scr.text(0, 24, _flash, GameScreen.GREEN)
			_scr.update()
		if _mode in ["appraise", "value"] and ShopScreen.appraise_page():
			ShopScreen.draw_appraise_page(_scr, _party[_who], _app_counts, _app_value_line(), _mode == "value",
				_menu_items(), EclVM.menu_lit(_menu_items().size()))
		if _mode == "ask_leave" and bool(GameData.game().get("temple", {}).get("leave_ask_question_only", false)):
			# Silver Blades (game.json temple leave_ask_question_only; main chat 365, *seen* twice: olab c365/st310 tp365
			# k16, tq365 b17 from 0.14 s; Talonius' Silver temple.pas TempleMainMenu, read only: each of its two lines
			# clears the window first): the question alone, green, from row 17.
			TreasureScreen.draw_ask(_scr, "DO YOU WANT TO GO BACK AND RETRIEVE YOUR MONEY?", "")
			_scr.update()
		elif _mode == "ask_leave":
			TreasureScreen.draw_ask(_scr, "AS YOU LEAVE A PRIEST SAYS, \"EXCUSE ME BUT YOU HAVE LEFT SOME MONEY HERE\"",
				"DO YOU WANT TO GO BACK AND RETRIEVE YOUR MONEY?")
			_scr.update()
		return
	if _mode in ["coins", "amount"]:
		ShopScreen.draw_coin_page(_scr, pile, _mode == "coins", _coin, _amount_coin, _typed)
		return
	_scr.clear()
	# Curse's list has no rule under the greeting (DrawRowDivider: rows 16 only; game.json "temple" "title_rule").
	var title_rule := bool(GameData.game().get("temple", {}).get("title_rule", true))
	for c in 40:
		_scr.tile(c, 0, 22)
		if title_rule:
			_scr.tile(c, 2, 22)
		_scr.tile(c, 16, 22)
		_scr.tile(c, 23, 22)
	for r in range(1, 23):
		_scr.tile(0, r, 21)
		_scr.tile(39, r, 21)
	for r in ([0, 2, 16, 23] if title_rule else [0, 16, 23]):
		_scr.tile(0, r, 20)
		_scr.tile(39, r, 20)
	var m: PartyMember = _party[_who] if not _party.is_empty() else null
	if m != null:
		_scr.text(1, 1, (m.name + String(_page.title)) if _pools else "%s, HOW CAN WE HELP YOU?" % m.name, GameScreen.WHITE)
	if _pools and m != null and _lines.is_empty() and _mode == "list":
		# HealMenu's row 19: the name white, the HP from column 18 (magenta below the maximum), "/max" white.
		var hp := str(m.hp)
		_scr.text(1, 19, m.name, GameScreen.WHITE)
		_scr.text(18, 19, hp, 13 if m.hp != m.hp_max else GameScreen.WHITE)
		_scr.text(18 + hp.length(), 19, "/" + str(m.hp_max), GameScreen.WHITE)
	var top := int(_page.get("list_row", 4))
	for i in _rows():
		var label: String = cures[i][0] if i < cures.size() else "EXIT"
		# While a Silver Blades cure's line shows, the list has no lit line (the menu has returned; DOSBox main 259, tc/clw9_00117).
		var lit_line := i == _cure and _mode == "list" and _lines.is_empty() if _free else i == _cure and _mode == "list"
		if lit_line and GameScreen.inverse_highlight():
			_scr.text_inverse(2, top + i, label)       # Curse: the lit line in inverse (DOSBox)
		else:
			_scr.text(2, top + i, label, GameScreen.WHITE if lit_line else GameScreen.GREEN)
	for i in mini(_lines.size(), 6):
		_scr.text(1, 17 + i, _lines[i][0], _lines[i][1])
	match _mode:
		"list":
			_scr.menu_line(24, LIST_MENU, 0, EclVM.menu_lit(LIST_MENU.size()))
		"anyway":
			_scr.text(0, 24, String(_page.get("prompt", "CAST CURE ANYWAY:")), 13)
			_scr.menu_line(24, YES_NO, 18, EclVM.menu_lit(YES_NO.size()))
		"pay":
			# This menu has no hot letters lit: the chosen item white but for its first letter,
			# the other light green (lab, two captures).
			_scr.text(0, 24, "PAY FOR CURE", 13)
			var col := 13
			for i in YES_NO.size():
				var w: String = YES_NO[i]
				_scr.text(col, 24, w.left(1), GameScreen.GREEN)
				_scr.text(col + 1, 24, w.substr(1), GameScreen.WHITE if i == EclVM.menu_lit(YES_NO.size()) else GameScreen.GREEN)
				col += w.length() + 1
	_scr.update()


## The walking menu's words: the pile's longer menu while money is on it (GAME.OVR 0x52C1).
func _menu_items() -> Array:
	if _mode == "ask_leave":
		return YES_NO
	if _mode == "appraise":
		return ShopScreen.appraise_words(_app_counts) if ShopScreen.appraise_page() else ["GEMS", "JEWELRY", "EXIT"]
	if _mode == "value":
		return ["SELL", "KEEP"] if _keep_ok else ["SELL"]
	# Pools' menu (game.json temple menu; Talonius' Pools temple.pas TempleMainMenu, gdconsts healBuildingMenu, read only;
	# main 312, pdlab data/g312/pd/lb2 k01): HEAL VIEW REPAIR EXIT, no pile.
	var own: Array = GameData.game().get("temple", {}).get("menu", [])
	if not own.is_empty():
		return own
	return POOL_MENU if CoinPile.has_money(pile) else MENU


func _say(lines: Array) -> void:
	_lines = []
	var text := PackedStringArray()
	for l in lines:
		for w in PrintWrap.lines(l[0], 38):
			_lines.append([w, l[1]])
			text.append(w)
	_note.text = " ".join(text)


# --- Actions (the bot calls these too) ----------------------------------------------------

## APPRAISE (main chat 74: the original's temple APPRAISE is the shop's, GAME.OVR 0x26680): the member's
## gems and jewellery one at a time, SELL or KEEP (ShopScreen's rules and helpers).
func _appraise() -> void:
	var m := _party[_who]
	if m.money[5] == 0 and m.money[6] == 0:
		# Main chat 198 (DOSBox, filmed in the shop; the temple's is the same routine): row 24 in green in place of
		# the menu for the speed's pause, the text box left as it was (ShopScreen._appraise).
		_note.text = "NO GEMS OR JEWELRY"
		_flash = _note.text
		_flash_id += 1
		var id := _flash_id
		_refresh()
		if not is_inside_tree():
			return
		await SafeWait.secs(self, CharacterSheet.MESSAGE_TIME * CampScreen.text_scale())
		if id == _flash_id and _flash != "":
			_flash = ""
			_refresh()
		return
	_mode = "appraise"
	_show_collection()


func _show_collection() -> void:
	_app_text = "\n".join(ShopScreen.collection_lines(_party[_who]))
	_note.text = _app_text.replace("\n", " ")
	_app_counts = [_party[_who].money[5], _party[_who].money[6]]
	if not ShopScreen.appraise_page():
		_pick = 0       # Pool's page opens on GEMS; Curse's keeps the shared highlight (ShopScreen.appraise_page)
	_refresh()


## The page's value line (Curse): the last words of APPRAISE while valuing.
func _app_value_line() -> String:
	return _app_text if _mode == "value" else ""


func appraise_one(jewel: bool) -> int:
	var m := _party[_who]
	var k := 6 if jewel else 5
	if m.money[k] <= 0:
		return -1
	m.money[k] -= 1
	m.refresh_cache()       # the appraisal works the cached THAC0 and AC out again (GAME.OVR 0x26ECA; main chat 82)
	_jewel = jewel
	_value = ShopScreen.piece_value(jewel, _rng)
	_keep_ok = ShopScreen.keep_offered(m)
	_mode = "value"
	_app_text = "THE %s IS VALUED AT %d GP." % ["JEWEL" if jewel else "GEM", _value]
	_note.text = _app_text
	if not ShopScreen.appraise_page():
		_pick = 0
	_refresh()
	return _value


func settle(sell: bool) -> void:
	var m := _party[_who]
	var said := ""
	if sell or not _keep_ok:
		var paid := ShopScreen.appraisal_pay(m, _value / 5)
		said = paid[0]
		pile[4] += int(paid[1])
	else:
		m.items.append(ShopScreen.appraised_item(_jewel, _value))
	m.refresh_load_word()     # GAME.OVR 0x26ECA
	if m.money[5] > 0 or m.money[6] > 0:
		_mode = "appraise"
		_show_collection()
		if said != "":
			_app_text = said + "\n" + _app_text
	else:
		_mode = "menu"
		_app_text = said
	_note.text = _app_text.replace("\n", " ")
	_refresh()


func _ask() -> void:
	if _cure >= cures.size():
		_mode = "menu"
		_pick = MENU.size() - 1
		_lines = []
		_refresh()
		return
	var m := _party[_who]
	if not _needs(m, _cure):
		_mode = "anyway"
		_pick = 1        # NO lit (lab)
		var why := String(NOT_NEEDED[CURES.map(func(c): return c[0]).find(cures[_cure][0])])
		_lines = [["", GameScreen.GREEN], [m.name, GameScreen.CYAN], [why, GameScreen.GREEN]]
		_note.text = "%s %s" % [m.name, why]
		_refresh()
		return
	_ask_price()


func _ask_price() -> void:
	_mode = "pay"
	_pick = 0
	_say([["%s WILL ONLY COST %d GOLD PIECES." % [cures[_cure][0], int(cures[_cure][1])], GameScreen.GREEN]])
	_refresh()


## Does character `m` have what cure `i` cures? (Wound cures are always offered.)
func _needs(m: PartyMember, i: int) -> bool:
	match cures[i][0]:
		"CURE LIGHT WOUNDS", "CURE SERIOUS WOUNDS", "CURE CRITICAL WOUNDS", "HEAL":
			return true
		"CURE DISEASE":
			return SpecialAffects.temple_cure_needed(m)
		"RAISE DEAD":
			return m.status == PartyMember.STATUS_DEAD
		"STONE TO FLESH":
			return m.status == SpecialAffects.STONED
		"NEUTRALIZE POISON":
			return m.has_affect(SpellCaster.POISONED)
		"CURE BLINDNESS":
			return m.has_affect(BLIND)
		"REMOVE CURSE":
			# GAME.OVR 0x4DB6: a carried item with its curse byte (record 54) set, or effect 0x24.
			for it in m.items:
				if it.cursed:
					return true
			return m.has_affect(0x24)
	return false


func _pay() -> void:
	var m := _party[_who]
	# GAME.OVR 0x46E1: the purse pays if it is worth the price, else the pile, else nothing.
	var price := int(cures[_cure][1])
	var purse := CoinPile.gold_of(m.money)
	if price <= purse:
		m.money = CoinPile.set_gold(m.money, purse - price)
	elif price <= CoinPile.gold_of(pile):
		pile = CoinPile.set_gold(pile, CoinPile.gold_of(pile) - price)
	else:
		# The original says nothing here, not even briefly (lab, three captures over 3 s): the
		# list comes back with an empty text box. Only the bot's note says why.
		_lines = []
		_note.text = "NOT ENOUGH MONEY."
		_mode = "list"
		_refresh()
		return
	match cures[_cure][0]:
		"CURE LIGHT WOUNDS":
			_heal(m, _d8(1))
		"HEAL":
			_heal_all(m)
		"CURE SERIOUS WOUNDS":
			_heal(m, _d8(2) + 1)
		"CURE CRITICAL WOUNDS":
			_heal(m, _d8(3) + 3)
		"CURE DISEASE":
			SpecialAffects.cure_disease(m)
		"RAISE DEAD":
			# GAME.OVR 0x4A86: HP 1, status 0, effects 0x20 and 0x37 off, then the loss
			# (main's PartyMember.raised_from_dead: CON - 1 and the max-HP cut; chat 26's lab).
			if m.status == PartyMember.STATUS_DEAD:
				m.status = PartyMember.STATUS_OKAY
				m.hp = 1
				if m.raw.size() > 0x10D:
					m.raw[0x10D] = 1     # GAME.OVR 0x4B70 (main chat 135, DOSBox: RHIANNON dead with +0x10D 0 raised: 1)
				for b in m.affects.duplicate():
					if int(b.effect) in [0x20, SpellCaster.POISONED]:
						m.affects.erase(b)
				m.raised_from_dead()
		"STONE TO FLESH":
			if m.status == SpecialAffects.STONED:
				m.status = PartyMember.STATUS_OKAY
				m.hp = 1
				if m.raw.size() > 0x10D:
					m.raw[0x10D] = 1     # GAME.OVR 0x4F18 (main chat 135: as RAISE DEAD's 0x4B70)
		"CURE BLINDNESS":
			# GAME.OVR 0x482C: the first effect 0x21 goes (0x2AF10).
			for b in m.affects:
				if int(b.effect) == BLIND:
					m.affects.erase(b)
					break
		"REMOVE CURSE":
			# GAME.OVR 0x29558 (the spell): effect 0x24 goes if there is one, else the first carried
			# item with its curse byte set loses it ("'S ITEM IS UN-CURSED").
			var gone := false
			for b in m.affects:
				if int(b.effect) == 0x24:
					m.affects.erase(b)
					gone = true
					break
			var said := ""
			if gone:
				said = "IS UN-CURSED"
			else:
				for it in m.items:
					if it.cursed:
						it.cursed = false
						said = "'S ITEM IS UN-CURSED"
						break
			# The spell's own text (GAME.OVR 0x29537 / 0x29544 through START.EXE 0x2B8B -> 0x228C: out of
			# combat the name on one line, the text on the next, as IS NOT CURSED), not "IS CURED.";
			# nothing when there was nothing to lift (CAST CURE ANYWAY). The original then holds and
			# clears the box (0x709:0xDBE, 0x2383); ours keeps it until the next key.
			if said == "":
				_lines = []
				_note.text = ""
			else:
				_lines = [["", GameScreen.GREEN], [m.name, GameScreen.CYAN], [said, GameScreen.GREEN]]
				_note.text = "%s %s" % [m.name, said]
			_mode = "list"
			_refresh()
			return
		"NEUTRALIZE POISON":
			for b in m.affects.duplicate():
				if int(b.effect) in [SpellCaster.POISONED, SpellCaster.SLOWED_POISON, SpellCaster.POISON_TICK]:
					m.affects.erase(b)
	_say([["%s IS CURED." % m.name, GameScreen.GREEN]])
	_mode = "list"
	_refresh()


## Silver Blades' cures (Talonius' Silver Blades temple.pas, read only): free, no question; each says its line (the
## bot's note; the screen shows none: see `_free`). Returns the line.
const SILVER_DISEASES := [0x1F, 0x22, 0x2B, 0x2C]     # its diseaseFx: CURE DISEASE and HEAL lift these four

func free_cure() -> String:
	var m := _party[_who]
	var name: String = cures[_cure][0]
	var said := ""
	match name:
		"CURE BLINDNESS":
			said = "IS NOT BLIND"
			if m.has_affect(BLIND):
				_drop_affects(m, [BLIND])
				said = "CAN SEE!"
		"CURE DISEASE":
			said = "IS NOT DISEASED"
			if _drop_affects(m, SILVER_DISEASES):
				said = "IS CURED"
				m.refresh_cache()     # RecalcAbility(Strength)
		"CURE LIGHT WOUNDS", "CURE SERIOUS WOUNDS", "CURE CRITICAL WOUNDS", "HEAL":
			said = _free_wounds(m, name)
		"NEUTRALIZE POISON":
			said = "IS NOT POISONED"
			if m.has_affect(SpellCaster.POISONED):
				if m.hp == 0:
					m.hp = 1
				_drop_affects(m, [SpellCaster.POISONED, SpellCaster.SLOWED_POISON, SpellCaster.POISON_TICK])
				m.status = PartyMember.STATUS_OKAY
				said = "IS NO LONGER POISONED"
		"RAISE DEAD":
			said = _free_raise(m)
		"REMOVE CURSE":
			said = "IS NOT CURSED"
			var cursed := m.has_affect(0x24)
			for it in m.items:
				cursed = cursed or it.cursed
			if cursed:
				# The spell (magic.pas SpellRemoveCurse): Bestow Curse's effect, else the first cursed item's curse.
				if not _drop_affects(m, [0x24]):
					for it in m.items:
						if it.cursed:
							it.cursed = false
							break
				said = "REJOICES.  THE CURSE HAS BEEN LIFTED!"
		"STONE TO FLESH":
			said = "IS NOT PETRIFIED"
			if m.status == SpecialAffects.STONED:
				m.status = PartyMember.STATUS_OKAY
				m.hp = 1
				said = "IS TURNED TO FLESH"
	_note.text = "%s %s" % [m.name, said]
	_mode = "list"
	_say_cure(m, _cured_first + [said])
	_cured_first = []
	return said


## Death Knights' cures (heal_page; Talonius' Pools temple.pas, read only; DOSBox Combat 228): HEAL on the page's lit
## cure. A member who doesn't need it is asked first (_pools_why: the reason and CAST CURE ANYWAY?); YES works it anyway
## (_pools_work: nothing changes but REMOVE CURSE's and RESTORATION's spells run). Returns the reason, "" when none.
func pools_cure() -> String:
	var m := _party[_who]
	var name: String = cures[_cure][0]
	var why := _pools_why(m, name)
	if why != "":
		_mode = "anyway"
		_pick = 1        # NO lit (f/th20)
		_lines = [["", GameScreen.GREEN], [m.name, GameScreen.name_color(m)], [why, GameScreen.GREEN]]
		_note.text = "%s %s" % [m.name, why]
		_refresh()
		return why
	_pools_work(m, name)
	return ""


## The effect ids as the game holds them (effects_own: Pools' numbers are Pool's).
func _fx(ids: Array) -> Array:
	var out := []
	for i in ids:
		out.append(SpecialAffects.own_id(int(i)))
	return out


const POOLS_DISEASES := [31, 34, 43, 44]      # its diseaseEffects: helpless, diseased, the Strength and HP losses


## The reason a member doesn't need cure `name` (the game's words: f/th20, g1, j1, m0), "" when it does or the cure asks
## nothing (CURE DISEASE and the wound cures).
func _pools_why(m: PartyMember, name: String) -> String:
	match name:
		"CURE BLINDNESS":
			return "" if _has_any(m, _fx([BLIND])) else "IS NOT BLIND."
		"NEUTRALIZE POISON":
			return "" if _has_any(m, _fx([SpellCaster.POISONED])) else "IS NOT POISONED."
		"RAISE DEAD":
			# An elf can't be raised, dead or not (DOSBox: LUNA TICK, Qualinesti, dead: CANNOT BE RAISED., f/m0; poked a
			# half-elf, raised, f/p0).
			if m.race_id == PartyMember.RACE_ELF:
				return "CANNOT BE RAISED."
			if m.status == 8:     # GONE
				return "IS BEYOND OUR HELP"
			return "" if m.status in [PartyMember.STATUS_DEAD, PartyMember.STATUS_ANIMATED] else "IS NOT DEAD."
		"REMOVE CURSE":
			for it in m.items:
				if it.cursed:
					return ""
			return "" if _has_any(m, _fx([0x24])) else "IS NOT CURSED."
		"STONE TO FLESH":
			return "" if m.status == SpecialAffects.STONED else "IS NOT STONED."
		"RESTORATION":
			return "" if not _lost_levels(m).is_empty() else "HAS NO LOST LEVELS."
	return ""


func _has_any(m: PartyMember, ids: Array) -> bool:
	for a in m.affects:
		if int(a.effect) in ids:
			return true
	return false


func _pools_work(m: PartyMember, name: String) -> void:
	var words: Array = []
	match name:
		"CURE BLINDNESS":
			_drop_affects(m, _fx([BLIND]))
		"CURE DISEASE":
			# Death Knights' temple calls an empty routine here (heal_page empty_cures; GAME.OVR 0x48E3 -> 0x426B; DOSBox
			# Combat 229 f/c1, d0 at game speed 200: nothing said, nothing changed).
			if not "CURE DISEASE" in _page.get("empty_cures", []):
				words = ["IS CURED"] if _drop_affects(m, _fx(POOLS_DISEASES)) else ["IS NOT DISEASED"]
				m.refresh_cache()
		"CURE LIGHT WOUNDS":
			_pools_restore(m, _d8(1))
		"CURE SERIOUS WOUNDS":
			_pools_restore(m, _d8(2) + 1)
		"CURE CRITICAL WOUNDS":
			_pools_restore(m, _d8(3) + 3)
		"HEAL":
			# All but a d4 (DOSBox: SIR LOIN 58 to 90 of 94, f/d3); nothing when the d4 would pass the maximum.
			var d := (TpDice.random(4, "cure") + 1) if TpDice.on else _rng.randi_range(1, 4)
			_pools_restore(m, 0 if m.hp + d > m.hp_max else m.hp_max - m.hp - d)
			_drop_affects(m, _fx([BLIND, FEEBLEMIND]))
			m.refresh_cache()
		"NEUTRALIZE POISON":
			if _has_any(m, _fx([SpellCaster.POISONED])):
				if m.hp == 0:
					m.hp = 1
				_drop_affects(m, _fx([SpellCaster.POISONED, SpellCaster.SLOWED_POISON, SpellCaster.POISON_TICK]))
				_up(m)
		"RAISE DEAD":
			# The spell (magic.pas SpellRaiseDead): poison lifted, HP 1, a point of Constitution and no maximum HP lost
			# (DOSBox: LUNA TICK, a poked half-elf, CON 18 to 17 and 17 to 16, max HP 33 kept both times, f/p0, r0).
			if m.status in [PartyMember.STATUS_DEAD, PartyMember.STATUS_ANIMATED] and m.race_id != PartyMember.RACE_ELF \
					and m.stats[4] > 0:
				_drop_affects(m, _fx([SpellCaster.POISONED]))
				_up(m)
				m.hp = 1
				m.stats[4] -= 1
				if m.raw.size() > 0x14:
					m.raw[0x14] = m.stats[4]
				var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
				var base_at := int(String(_page.get("con_base_at", "")).hex_to_int()) if _page.has("con_base_at") else -1
				if base_at >= 0 and base_at < g.size() and g[base_at] > 0:
					g[base_at] -= 1
					m.set_meta(PartyMember.GAME_RECORD_META, g)
				m.refresh_cache()
				words = ["IS RAISED"]
		"REMOVE CURSE":
			# The spell (magic.pas SpellRemoveCurse): an effect, else the first cursed item unreadied (still cursed). The
			# effect it takes is not the one the temple asks about (heal_page curse_spell_drops: Death Knights' GAME.OVR
			# 0x4587 asks about 0x24, its spell 0x2CD35 takes 0x2B, saying IS CURED. at 0x31165 and then IS UNCURSED).
			var drop := int(_page.get("curse_spell_drops", 0x24))
			if _drop_affects(m, _fx([drop])):
				words = [String(_page.get("cured_line", "IS CURED.")), String(_page.get("uncursed", "IS UN-CURSED"))] \
						if _page.has("curse_spell_drops") else ["IS UN-CURSED"]
			else:
				for it in m.items:
					if it.cursed:
						it.readied = false
						m.refresh_cache()
						words = ["HAS AN ITEM UN-CURSED"]
						break
		"STONE TO FLESH":
			if m.status == SpecialAffects.STONED:
				_up(m)
				m.hp = 1
		"RESTORATION":
			_restore_level(m)
	_note.text = "%s %s" % [m.name, " ".join(words)] if not words.is_empty() else ""
	_mode = "list"
	if words.is_empty():
		_lines = []
		_refresh()
	else:
		_say_cure(m, words)


## Pools' REPAIR (Talonius' Pools temple.pas RepairParty, read only; main 312's request, pdlab data/g312/pd/lb, k06: 578 ->
## 626 HP over the party): no page and no question; every member in turn loses feeblemind, blindness and the four
## diseases; poison (HP 0 -> 1, okay); the dead but elves raised (Resurrection: okay, poison gone); stone okay; each lost
## level restored (RESTORATION, heal_page peak_levels_at); the abilities worked out again; HP to the maximum unless gone
## (the dead elf too, as the code); unconscious okay.
func _repair() -> void:
	for m in _party:
		_drop_affects(m, _fx([FEEBLEMIND, BLIND] + POOLS_DISEASES))
		if _has_any(m, _fx([SpellCaster.POISONED])):
			if m.hp == 0:
				m.hp = 1
			_drop_affects(m, _fx([SpellCaster.POISONED, SpellCaster.SLOWED_POISON, SpellCaster.POISON_TICK]))
			_up(m)
		if m.status == PartyMember.STATUS_DEAD and m.race_id != PartyMember.RACE_ELF and m.stats[4] > 0:
			_drop_affects(m, _fx([SpellCaster.POISONED, SpellCaster.SLOWED_POISON, SpellCaster.POISON_TICK]))
			_up(m)
		if m.status == SpecialAffects.STONED:
			_up(m)
		for _i in 40:
			var before := _lost_levels(m).size()
			if before == 0:
				break
			var levels := []
			for c in ClassTables.CLASS_COUNT:
				levels.append(m.level_in(c))
			_restore_level(m)
			var same := true
			for c in ClassTables.CLASS_COUNT:
				same = same and m.level_in(c) == levels[c]
			if same:
				break
		m.refresh_cache()
		_con_hp(m)
		if m.status != 8:      # GONE
			m.hp = m.hp_max
		if m.status == PartyMember.STATUS_UNCONSCIOUS:
			_up(m)
	_lines = []
	_refresh()


## REPAIR's Constitution again (game.json temple repair_con_hp; Combat 242, *seen*: pdlab data/g312/pd/lb2 k05, the
## Player's limbo party after REPAIR: GARRET 123 to 141, KELVAN 106 to 117, TOMAS 71 to 80, ALWYN 84 to 93, each its rolled
## HP plus the bonus; Talonius' Pools temple.pas RepairParty and fxengine.pas RecalcAbility, read only): the maximum HP
## rebuilt from the rolled HP (rolled_at) and the Constitution bonus (the base score, con_base_at) for each class's levels
## (levels_at; the earlier class's, old_levels_at, too; a human's new class only above its highest old level) up to
## the level before the class's fixed-HP level (GAME.EXE's image, fixed_level_at; a ranger one level more), per level
## warrior[Con] for fighter, paladin and ranger, else other[Con]; over the classes held; the HP moved by the change.
func _con_hp(m: PartyMember) -> void:
	var rc: Dictionary = GameData.game().get("temple", {}).get("repair_con_hp", {})
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if rc.is_empty() or g.size() < 0x180:
		return
	var fixed := _fixed_levels(rc)
	if fixed.size() < 7:
		return
	var at := func(k: String) -> int: return String(rc.get(k, "0")).hex_to_int()
	var con: int = g[at.call("con_base_at")]
	var lv_at: int = at.call("levels_at")
	var old_at: int = at.call("old_levels_at")
	var dual := 0
	for c in 7:
		dual = maxi(dual, g[old_at + c])
	var human := g[at.call("race_at")] == int(rc.get("human", 5))
	var accum := 0
	var count := 0
	for c in 7:
		if g[old_at + c] > 0:
			accum += _con_share(rc, fixed, c, g[old_at + c], con)
		var lv: int = g[lv_at + c]
		if lv > 0:
			count += 1
			lv = mini(lv, fixed[c])
			if not human:
				accum += _con_share(rc, fixed, c, lv, con)
			elif lv > dual:
				accum += _con_share(rc, fixed, c, lv - dual, con)
		accum &= 0xFF
	if count == 0:
		return
	var before := m.hp_max
	m.hp_max = (int(g[at.call("rolled_at")]) + accum / count) & 0xFF
	m.raw[0x32] = m.hp_max
	if m.hp_max > before:
		m.hp += m.hp_max - before
	elif m.hp_max < before:
		m.hp = m.hp - (before - m.hp_max) if m.hp > before - m.hp_max else 0


func _con_share(rc: Dictionary, fixed: Array, c: int, b: int, con: int) -> int:
	if fixed[c] <= b:
		b = fixed[c] - 1
	if c == 4:      # ranger
		b += 1
	var per: Array = rc.get("warrior" if c in [2, 3, 4] else "other", [])
	return b * int(per[clampi(con, 0, per.size() - 1)]) if not per.is_empty() else 0


static var _fixed_cache: Array = []


func _fixed_levels(rc: Dictionary) -> Array:
	if _fixed_cache.is_empty():
		var path := CharacterSheet.game_path if CharacterSheet.game_path != "" else SpellTable._shared_path
		var img := Exepack.unpack(GameData.read_bytes(path.path_join(String(rc.get("exe", "GAME.EXE")))))
		var at := String(rc.get("fixed_level_at", "0")).hex_to_int()
		if at > 0 and at + 7 <= img.size():
			_fixed_cache = Array(img.slice(at, at + 7))
	return _fixed_cache


func _up(m: PartyMember) -> void:
	m.status = PartyMember.STATUS_OKAY
	if m.raw.size() > 0x10D:
		m.raw[0x10D] = 1


## RestoreHitPoints out of a fight: the okay, animated, unconscious and dying gain `n` to the maximum; the fallen get up.
func _pools_restore(m: PartyMember, n: int) -> void:
	if not m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_UNCONSCIOUS,
			PartyMember.STATUS_DYING]:
		return
	m.hp = mini(m.hp + n, m.hp_max)
	if m.status in [PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
		_up(m)


## The classes below their old peak (heal_page "peak_levels_at": the game record's eight old levels, Death Knights' 0x4D):
## {class: peak}.
func _lost_levels(m: PartyMember) -> Dictionary:
	var out := {}
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if not _page.has("peak_levels_at"):
		return out
	var at := String(_page.peak_levels_at).hex_to_int()
	for c in ClassTables.CLASS_COUNT:
		if at + c < g.size() and m.level_in(c) < int(g[at + c]):
			out[c] = int(g[at + c])
	return out


## Restoration (magic.pas SpellRestoration, read only; DOSBox Combat 228 f/i0: SIR LOIN, knight 7 with a poked old level 8:
## knight 8, highest level 8, XP 407,990 to 425,000, base THAC0 46 to 47, the saves and max HP kept): of the lost classes
## the one whose next level needs the least experience gains a level; the maximum HP back by the lost share while below the
## old maximum (heal_page old_hp_at); THAC0 and saves worked out (KrynnTraining's recompute); the experience that level's,
## or the old experience (old_xp_at) when a single level was lost and it is more.
func _restore_level(m: PartyMember) -> void:
	var lost := _lost_levels(m)
	if lost.is_empty():
		return
	var path := CharacterSheet.game_path if CharacterSheet.game_path != "" else SpellTable._shared_path
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var levels_lost := 0
	var cls := -1
	var min_xp := 0x7FFFFFFF
	for c in lost:
		levels_lost += int(lost[c]) - m.level_in(c)
		var need := KrynnTraining.needed(KrynnTraining.row(m, c), m.level_in(c) + 1, path) if KrynnTraining.active() else -1
		if need >= 0 and need <= min_xp:
			min_xp = need
			cls = c
	if cls < 0:
		return
	var old_hp_at := String(_page.get("old_hp_at", "")).hex_to_int() if _page.has("old_hp_at") else -1
	var old_hp := int(g[old_hp_at]) if old_hp_at >= 0 and old_hp_at < g.size() else 0
	if m.hp_max < old_hp:
		var gain := (old_hp - m.hp_max) / levels_lost
		m.hp += gain
		m.hp_max = (m.hp_max + gain) & 0xFF
		m.raw[0x32] = m.hp_max
	var old_levels := []
	for c in ClassTables.CLASS_COUNT:
		old_levels.append(m.level_in(c))
	m.set_level(cls, m.level_in(cls) + 1)
	m.raise_highest()
	KrynnTraining._thac0_saves(m, old_levels, path)
	KrynnTraining._thief_skills(m, path)
	var old_xp_at := String(_page.get("old_xp_at", "")).hex_to_int() if _page.has("old_xp_at") else -1
	var old_xp := g.decode_u32(old_xp_at) if old_xp_at >= 0 and old_xp_at + 4 <= g.size() else 0
	m.experience = old_xp if levels_lost == 1 and m.experience < old_xp else min_xp
	m.refresh_cache()


## HEAL's "IS CURED" first when it lifted something (temple.pas CureWounds 4).
var _cured_first: Array = []


## The cure's lines one after another, each held for PauseOnly (game speed x 100 ms), then the box cleared.
func _say_cure(m: PartyMember, words: Array) -> void:
	_said_id += 1
	var id := _said_id
	# Death Knights' name in its list colour (Pools' DisplayCreatureName; DOSBox Combat 229 f/h10, p11: LUNA TICK, who can
	# level up, light magenta); Silver's cyan.
	var colour := GameScreen.name_color(m) if _pools else GameScreen.CYAN
	for w in words:
		_lines = [["", GameScreen.GREEN], [m.name, colour], [w, GameScreen.GREEN]]
		_refresh()
		if not is_inside_tree():
			return
		await SafeWait.secs(self, CampScreen.TEXT_SPEED * 0.1)
		if id != _said_id:
			return
	_lines = []
	_refresh()


## Removes every effect in `ids`; true when there was one.
func _drop_affects(m: PartyMember, ids: Array) -> bool:
	var keep: Array = []
	for a in m.affects:
		if not int(a.effect) in ids:
			keep.append(a)
	var had := keep.size() != m.affects.size()
	m.affects = keep
	return had


## temple.pas CureWounds 1-4: nothing for the dead, the stoned or the gone, nor at full HP; HEAL lifts Blind,
## Feeblemind and the diseases first and lands at the maximum less a d4 (as Curse's: original-bugs C3).
func _free_wounds(m: PartyMember, name: String) -> String:
	var said := "IS HEALED"
	var can := m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_UNCONSCIOUS,
		PartyMember.STATUS_DYING]
	if m.status == PartyMember.STATUS_DEAD:
		said = "MUST BE RAISED FROM DEAD"
	elif m.status == SpecialAffects.STONED:
		said = "CAN ONLY BE HEALED BY A STONEMASON"
	elif not can:
		said = "IS NOT HERE"
	var fully := m.hp == m.hp_max
	if fully:
		said = "HAS NO NEED OF HEALING"
	var to := -1
	match name:
		"CURE LIGHT WOUNDS":
			if not fully:
				to = m.hp + _d8(1)
		"CURE SERIOUS WOUNDS":
			if not fully:
				to = m.hp + _d8(2) + 1
		"CURE CRITICAL WOUNDS":
			if not fully:
				to = m.hp + _d8(3) + 3
		"HEAL":
			if not fully:
				var d := (TpDice.random(4, "cure") + 1) if TpDice.on else _rng.randi_range(1, 4)
				to = maxi(m.hp_max - d, 0)
				if not OriginalBugs.on():
					to = maxi(to, m.hp)
			var cured := _drop_affects(m, [BLIND, FEEBLEMIND] + SILVER_DISEASES)
			if cured:
				_cured_first = ["IS CURED"]
			if not fully and cured:
				said = "IS FULLY HEALED"
			m.refresh_cache()     # RecalcAbility(Intelligence, Wisdom)
	if to >= 0 and can:
		m.hp = mini(to, m.hp_max)
		if m.status in [PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
			m.status = PartyMember.STATUS_OKAY     # out of a fight the fallen get up (RestoreHitPoints)
			if m.raw.size() > 0x10D:
				m.raw[0x10D] = 1
	return said


## temple.pas RaiseDead: not for the living, nor an elf; HP 1, poison lifted, a point of Constitution lost, and from
## Constitution 14 the HP above the rolled ones divided by the Constitution bonus over the class levels (fighters,
## paladins and rangers (CON - 14) a level, the rest 2 above 15 else 1) come off the maximum below 17 or for a fighter.
func _free_raise(m: PartyMember) -> String:
	if m.status != PartyMember.STATUS_DEAD:
		return "IS NOT DEAD YET"
	if m.race_id == PartyMember.RACE_ELF:
		return "CANNOT BE RAISED"
	_drop_affects(m, [SpellCaster.POISONED])
	m.hp = 1
	m.status = PartyMember.STATUS_OKAY
	if m.raw.size() > 0x10D:
		m.raw[0x10D] = 1
	if m.stats[4] > 0:
		m.stats[4] -= 1
	if m.raw.size() > 0x14:
		m.raw[0x14] = m.stats[4]
	var con: int = m.stats[4]
	if con >= 14:
		var cut := (m.hp_max - m.hp_rolled) & 0xFF if m.hp_max > m.hp_rolled else 0
		var w := 0
		for c in 8:
			var lv := m.level_in(c)
			if lv <= 0:
				continue
			if c in [2, 3, 4]:
				w += (con - 14) * lv
			elif con > 15:
				w += lv * 2
			else:
				w += lv
			w &= 0xFF
		if w > 0:
			cut = cut / w
		if con < 17 or m.level_in(2) > 0:
			m.hp_max = (m.hp_max - cut) & 0xFF
			if m.raw.size() > 0x32:
				m.raw[0x32] = m.hp_max
		m.refresh_cache()
	return "IS RESSURECTED"


## n d8 from the game's dice, as GAME.OVR 0x49AB / 0x49F7 / 0x4A45 draw them after the payment
## (main's 3:0 temple ready check: the original's d8 at 0x49B0, draw 20).
func _d8(n: int) -> int:
	var t := 0
	for k in n:
		t += (TpDice.random(8, "cure") + 1) if TpDice.on else _rng.randi_range(1, 8)
	return t


## Curse's HEAL (Talonius' Curse temple.pas CureWounds 4, read only): a d4 from the game's dice after the payment, HP
## to the maximum less it (the original adds max - HP - d4 as a byte, so it lands there even below the member's HP:
## original-bugs C3, DOSBox three times in main chat 171; with ORIGINAL'S BUGS off never below the member's HP), then
## Blind, the diseases and Feeblemind lifted and Intelligence and Wisdom worked out again.
func _heal_all(m: PartyMember) -> void:
	var d := (TpDice.random(4, "cure") + 1) if TpDice.on else _rng.randi_range(1, 4)
	var to := maxi(m.hp_max - d, 0)
	# As the other cures' HP (RestoreHitPoints): none while diseased, nor for the dead.
	if not SpecialAffects.diseased(m) and m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
		m.hp = to if OriginalBugs.on() else maxi(m.hp, to)
		if m.hp > 0:
			m.status = PartyMember.STATUS_OKAY
			if m.raw.size() > 0x10D:
				m.raw[0x10D] = 1
	for b in m.affects.duplicate():
		if int(b.effect) in [BLIND, FEEBLEMIND]:
			m.affects.erase(b)
	SpecialAffects.cure_disease(m)


func _heal(m: PartyMember, amount: int) -> void:
	if SpecialAffects.diseased(m):
		return
	if m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING]:
		m.hp = mini(m.hp + amount, m.hp_max)
		if m.hp > 0:
			m.status = PartyMember.STATUS_OKAY
			if m.raw.size() > 0x10D:
				m.raw[0x10D] = 1     # as the camp's cure (main chat 134)


func _pool() -> void:
	pile = CoinPile.pool(_party, pile)
	_refresh()


func _share() -> void:
	pile = CoinPile.share(_party, pile)
	_pick = EclVM.menu_lit(_menu_items().size())
	_refresh()


func _close() -> void:
	visible = false
	closed.emit()


## A SELL whose seller was overloaded left platinum on the pile (CharacterSheet._sell_pay), as the shop's.
func _after_view() -> void:
	if _sheet != null and _sheet.shop_pile.size() == pile.size():
		pile = _sheet.shop_pile     # an ID paid from the pile
		_sheet.shop_pile = PackedInt32Array()
	if _sheet != null and _sheet.shop_pile_platinum > 0:
		pile[4] += _sheet.shop_pile_platinum
		_sheet.shop_pile_platinum = 0
	EclVM.menu_first("temple_back")
	if visible:
		_refresh()


## E from the menu: with money on the pile a priest asks first (GAME.OVR 0x53A3).
func _leave() -> void:
	if CoinPile.has_money(pile):
		_mode = "ask_leave"
		_pick = 0
		_refresh()
		return
	_close()


# --- Keys ---------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or not event is InputEventKey or (_sheet != null and _sheet.visible):
		return
	get_viewport().set_input_as_handled()
	if event is InputEventKey:
		var dk := KeyBurst.menu_key(event as InputEventKey)
		if dk == null:
			get_viewport().set_input_as_handled()
			return     # Ctrl / Alt and a letter: no menu letter (KeyBurst.menu_key; main chat 129, DOSBox)
		event = dk
	_flash = ""          # a key brings the menu back at once
	if _party.is_empty():
		visible = false
		closed.emit()
		return
	var key := (event as InputEventKey).keycode
	if _mode == "amount":
		if key >= KEY_0 and key <= KEY_9:
			_typed = TreasureScreen.amount_digit(_typed, char(key), pile[_amount_coin])
		elif key == KEY_BACKSPACE:
			_typed = _typed.left(-1)
		elif key in [KEY_ENTER, KEY_KP_ENTER]:
			var left := ShopScreen.take_from(_party[_who], pile, _amount_coin, _typed.to_int())
			if left.is_empty():
				_note.text = "OVERLOADED"
			else:
				pile = left
			_mode = "coins"
			_coin = mini(_coin, maxi(ShopScreen.coin_kinds_of(pile).size() - 1, 0))     # the light keeps its row (GAME.OVR 0x25974: main chat 155)
			if ShopScreen.coin_kinds_of(pile).is_empty():
				_mode = "menu"
				_pick = 0
		elif key == KEY_ESCAPE:
			_mode = "coins"
		_refresh()
		return
	# Digits as the keypad's keys at the menus and lists that take extended keys (KeyBurst.ext_digit; main chat 157)
	if _mode in ["menu", "appraise", "value", "list", "coins"]:
		event = KeyBurst.ext_digit(event as InputEventKey)
		key = (event as InputEventKey).keycode
	if _mode == "appraise":
		# APPRAISE's menu (GEMS JEWELRY EXIT) reads keys as the original's own loop (main chat 90, DOSBox at 3:0's
		# shop and temple, checks 297, 298): Home (keypad 7 or 7: scan code 0x47, the letter G) appraises a gem; Enter,
		# Space, the digits, the arrows and End choose nothing but work the cached load out again (the word KEEP's
		# offer reads with ORIGINAL'S BUGS on); other letters and Backspace do nothing.
		if key in [KEY_HOME, KEY_KP_7]:
			key = KEY_G
		elif (key in [KEY_ENTER, KEY_KP_ENTER] and not ShopScreen.appraise_page()) or key in [KEY_SPACE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_END, KEY_KP_1,
				KEY_KP_2, KEY_KP_4, KEY_KP_6, KEY_KP_8] or (key >= KEY_0 and key <= KEY_9):
			_party[_who].refresh_load_word()
			return
	var items: Array = _menu_items()
	match _mode:
		"list": items = LIST_MENU
		"anyway", "pay": items = YES_NO
		"coins": items = TreasureScreen.coin_menu()
	# The original moves through lists and the party with Home and End (keypad 7 and 1).
	var up := key in [KEY_HOME, KEY_KP_7, KEY_UP]
	var down := key in [KEY_END, KEY_KP_1, KEY_DOWN]
	if _mode == "menu" and _plain_menu and key in [KEY_HOME, KEY_KP_7, KEY_END, KEY_KP_1]:
		return     # Silver Blades: Home / End are G / O with the extended flag, no word of the menu
	if _mode == "menu" and _plain_menu and key in [KEY_UP, KEY_DOWN]:
		_who = (_who + (1 if key == KEY_DOWN else -1) + _party.size()) % _party.size()
		_refresh()
		return
	if _mode == "menu" and key in [KEY_UP, KEY_DOWN]:
		# Up and Down do nothing at this horizontal menu: only Home / End (keypad 7 / 1) step the member (their scan codes,
		# 0x48 / 0x50, are H / P, and the letters test the extended flag; main chat 161, DOSBox after check 100's kobolds:
		# End, Down, Down kept BRAM lit; the Lead, 2026-11-28, match the original). Lists keep P33's Up / Down.
		return
	if up or down:
		var step := 1 if down else -1
		if _mode == "menu":
			_who = (_who + step + _party.size()) % _party.size()
		elif _mode == "list":
			# Home / End wrap (the list routine 0x3C5:0x34, GAME.OVR 0x50E7: EXIT is the list's last line; main chat
			# 156, DOSBox at 3:0's temple: eight Homes from CURE BLINDNESS light CURE LIGHT WOUNDS; check 586).
			_cure = posmod(_cure + step, _rows())
		elif _mode == "coins":
			var nk := ShopScreen.coin_kinds_of(pile).size()     # Home / End wrap (the list routine 0x3C5:0x34: main chat 155)
			if nk > 0:
				_coin = posmod(_coin + step, nk)
		_refresh()
		return
	var choice := ""
	# Del is SHARE and F7 APPRAISE at the temple's menu (main chat 161, DOSBox at 3:0's temple of Tyr, check 604;
	# Talonius' Pool v1.3 led there).
	if _mode == "menu" and (event as InputEventKey).get_keycode_with_modifiers() in SCAN_LETTERS:
		key = SCAN_LETTERS[(event as InputEventKey).get_keycode_with_modifiers()]
	# The temple's menu (HEAL VIEW ... EXIT), CAST CURE ANYWAY, PAY FOR CURE and GO BACK AND RETRIEVE YOUR
	# MONEY? take only their letters, Esc
	# and the party keys: Enter and Left / Right do nothing there; the HEAL list keeps Enter for its lit word
	# but not Left / Right (GAME.OVR's own loop 0x5280; main chats 88-89, DOSBox at 3:0's temple, checks 284,
	# 291, 293; Q24 extended to it, the Lead 2026-11-21).
	# Curse's temple menu is a plain horizontal menu that takes Enter for its lit word (Talonius' Curse temple.pas, read
	# only; DOSBox, main chat 194, check 719: Enter on Hillsfar's lit APPRAISE opens it): game.json menus enter_takes_lit.
	var enter_lit := _mode == "menu" and key in [KEY_ENTER, KEY_KP_ENTER] \
			and (_plain_menu or bool(GameData.game().get("menus", {}).get("enter_takes_lit", false)))
	# Pools (game.json menus temple_yes_no_enter; main chat 334, *seen*: pdlab, Elminster's camp in Limbo, HEAL's CURE
	# BLINDNESS on HALDOR, HALDOR IS NOT BLIND. CAST CURE ANYWAY? YES NO with NO lit: Enter went back to the list, EXIT
	# lit, g334 lve k62-k64; ours held the question; Talonius' Pools temple.pas ConfirmCureAnyway and menucore.pas
	# YesNoMenu / MenuHorizontal, read only: Enter answers with the lit word): the temple's YES NO take Enter.
	if _mode in ["anyway", "pay", "ask_leave"] and key in [KEY_ENTER, KEY_KP_ENTER] \
			and bool(GameData.game().get("menus", {}).get("temple_yes_no_enter", false)):
		enter_lit = true
	if _plain_menu and _mode == "menu" and key in [KEY_LEFT, KEY_RIGHT]:
		EclVM.menu_step(items.size(), -1 if key == KEY_LEFT else 1)
		_refresh()
		return
	# Silver Blades (game.json menus temple_yes_no_arrows, temple_list_arrows; main chat 365, *seen*: olab c365/st310
	# tp365 from lab save sd361 at the Temple of Gond, 10,9 S: GO BACK AND RETRIEVE YOUR MONEY? Right lit NO, Left YES
	# (k16-k21); HEAL EXIT under the cure list, Right lit EXIT (k12; tq365 k12-k13: Enter on it left the list, VIEW
	# lit); Talonius' Silver temple.pas TempleMainMenu / HealMenu and menucore.pas MenuHorizontal, read only): Left /
	# Right move the light there, wrapping.
	var menus: Dictionary = GameData.game().get("menus", {})
	var yn_arrows := bool(menus.get("temple_yes_no_arrows", false))
	var list_arrows := bool(menus.get("temple_list_arrows", false))
	if not enter_lit and ((_mode == "menu" and key in [KEY_ENTER, KEY_KP_ENTER, KEY_LEFT, KEY_RIGHT])
			or (_mode in ["anyway", "pay", "ask_leave"] and (key in [KEY_ENTER, KEY_KP_ENTER]
				or (key in [KEY_LEFT, KEY_RIGHT] and not yn_arrows)))
			or (_mode == "list" and key in [KEY_LEFT, KEY_RIGHT] and not list_arrows)):
		return
	if (key == KEY_COMMA or key == KEY_PERIOD) and not items.is_empty():
		EclVM.menu_step(items.size(), -1 if key == KEY_COMMA else 1)     # 0x2CE93 / 0x2CEB7 (main chat 122)
		_refresh()
		return
	if key in [KEY_ENTER, KEY_KP_ENTER]:
		choice = items[EclVM.menu_lit(items.size())]
		if _mode == "coins":
			# the lit word, as the treasure's coin list (TreasureScreen.coin_lit; Combat 192)
			choice = "EXIT" if items.size() > 1 and items[TreasureScreen.coin_lit()] == "EXIT" else "COIN"
	elif _mode == "value" and key in [KEY_LEFT, KEY_KP_4, KEY_RIGHT, KEY_KP_6]:
		# YOU CAN: SELL KEEP: Right (keypad 6) sells, Left (keypad 4, scan code 0x4B, read as K) keeps, or sells
		# when KEEP isn't offered (main chat 90, DOSBox at 3:0's shop and temple; the Lead, 2026-11-21).
		choice = "SELL" if key in [KEY_RIGHT, KEY_KP_6] or not _keep_ok else "KEEP"
	elif key == KEY_LEFT or key == KEY_RIGHT:
		_pick = (_pick + (1 if key == KEY_RIGHT else -1) + items.size()) % items.size()
		_refresh()
		return
	elif key == KEY_ESCAPE and _mode == "value":
		# The original sells on Esc too: original's bug 18 (on under ORIGINAL'S BUGS; off, Esc keeps).
		choice = "SELL" if OriginalBugs.on() or not _keep_ok else "KEEP"
	elif key == KEY_ESCAPE and _mode in ["menu", "anyway", "pay", "ask_leave"]:
		# The temple's menu and its YES NO questions ignore Esc; HEAL's list and APPRAISE take it as EXIT (main chat 94,
		# DOSBox at Tyr's temple, check 318).
		pass
	elif key == KEY_ESCAPE:
		choice = "EXIT" if "EXIT" in items else "NO"
	else:
		for it in items:
			if String(it).unicode_at(0) == key:
				choice = it
		# Pool's K sells when KEEP isn't offered; Curse's SELL-only menu ignores it (DOSBox, main chat 195: ALWYN with
		# 16 items, K, G, K, E left YOU CAN : SELL up).
		if _mode == "value" and not _keep_ok and key == KEY_K and not ShopScreen.appraise_page():
			choice = "SELL"
	if choice == "":
		return
	# Curse's APPRAISE: Esc and the extended keys (Left / Right at SELL KEEP) leave the shared light where it was (its
	# MenuHorizontal sets it only for a letter; DOSBox, main chat 195, lab data/c195/ck40: Left's KEEP, then GEMS lit;
	# Esc from the page, then HEAL lit).
	var keeps_lit := _mode in ["appraise", "value"] and ShopScreen.appraise_page() and key in [KEY_ESCAPE, KEY_LEFT, KEY_RIGHT, KEY_KP_4,
			KEY_KP_6, KEY_HOME, KEY_KP_7]
	# Death Knights' HEAL page: Esc leaves it with the shared light where it was (DOSBox Combat 228 f/k0, l0, q0: HEAL lit
	# after Esc with HEAL lit; f/j4: Enter on a lit EXIT leaves VIEW lit, the light's place kept).
	# Silver Blades' too (temple_list_arrows; main chat 365, olab c365/st310/tp365 k13-k14: HEAL lit under the list, Esc:
	# the temple's menu with HEAL lit; ours lit VIEW, EXIT's place).
	keeps_lit = keeps_lit or ((_pools or list_arrows) and _mode == "list" and key == KEY_ESCAPE)
	if choice != "COIN" and not keeps_lit:
		_pick = items.find(choice)
	match _mode:
		"menu":
			_app_text = ""       # APPRAISE's last words go with the next choice
			match choice:
				"HEAL":
					# The list opens at its top every time (main's 3:0 temple check: End End reaches
					# CURE LIGHT WOUNDS on both visits; ours reopened it on the last cure).
					_mode = "list"
					_cure = 0
					_lines = []
					_refresh()
				"VIEW":
					# The temple runs as a shop (DS:0x49F3 = 1): VIEW's item menu is the shop's, READY TRADE DROP
					# HALVE JOIN SELL ID EXIT, no USE (GAME.OVR 0x21FDE, 0x22125, 0x22154; main chat 143, DOSBox
					# check 562: ARN sells a long bow for 30 gold at Tempus' temple; ours had no SELL).
					if not _sheet.closed.is_connected(_after_view):
						_sheet.closed.connect(_after_view)
					# Death Knights opens the sheet on ITEMS and comes back on HEAL (menus first_word_on_open temple_view,
					# temple_back; DOSBox combat227 f/t24c1, t24c2, Vingaard's temple); Pool keeps the shared light.
					EclVM.menu_first("temple_view")
					_sheet.open(_party, "PARTY", _who, true)
					# Pools (game.json menus temple_no_sell_id; Combat 262, *seen*: pdlab, Elminster's camp in Limbo, main
					# 334's g334 lve k72: READY DROP HALVE JOIN EXIT): its temple runs only as a script's healer request,
					# and the item menu offers SELL and ID only in a shop without one (Talonius' Pools viewchar.pas, read only).
					_sheet.shop_sells = not bool(GameData.game().get("menus", {}).get("temple_no_sell_id", false))
					_sheet.shop_pile = pile     # an ID the purse can't pay comes from the pile
				"TAKE":
					_mode = "coins"
					_coin = 0
					if TreasureScreen.coin_menu().size() > 1 and not GameData.game().get("coin_list_keeps_lit", false):
						_pick = 0      # Curse's list lights SELECT as it opens (TreasureScreen._open_coins)
					_refresh()
				"POOL": _pool()
				"SHARE": _share()
				"APPRAISE": _appraise()
				"REPAIR": _repair()
				"EXIT": _leave()
		"appraise":
			match choice:
				"GEMS": appraise_one(false)
				"JEWELRY": appraise_one(true)
				"EXIT":
					# EXIT works the load out again too, as every key that ends APPRAISE's menu (main chat 161: a stale
					# cached load, then POOL and SHARE: the original's pile empties, DOSBox at 3:0's temple, check 604)
					_party[_who].refresh_load_word()
					_mode = "menu"
					_app_text = ""
					if not ShopScreen.appraise_page():
						_pick = _menu_items().find("APPRAISE")
					_refresh()
		"value":
			settle(choice == "SELL")
		"coins":
			if choice in ["COIN", "SELECT"]:
				var kinds := ShopScreen.coin_kinds_of(pile)
				if _coin < kinds.size():
					_amount_coin = kinds[_coin]
					_typed = ""
					_mode = "amount"
			else:
				_mode = "menu"
				_pick = 0   # chat 88 (DOSBox): EXIT from TAKE's coin page lights HEAL, the pile kept or not
			_refresh()
		"ask_leave":
			if choice == "YES":
				_mode = "menu"
				_pick = 0
				_refresh()
			else:
				_close()
		"list":
			if choice == "HEAL" and _pools and _cure < cures.size():
				pools_cure()
			elif choice == "HEAL" and _free and _cure < cures.size():
				free_cure()
			elif choice == "HEAL":
				_ask()
			else:
				_mode = "menu"
				_lines = []
				_refresh()
		"anyway":
			if choice == "YES" and _pools:
				_lines = []
				_mode = "list"
				_pools_work(_party[_who], String(cures[_cure][0]))
			elif choice == "YES":
				_ask_price()
			else:
				_mode = "list"
				_lines = []
				_refresh()
		"pay":
			if choice == "YES":
				_pay()
			else:
				_mode = "list"
				_lines = []
				_refresh()
