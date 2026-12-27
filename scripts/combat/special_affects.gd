class_name SpecialAffects
extends RefCounted
## Standing effects ("affects") that carry racial abilities and monsters' special powers, as
## the original runs them. Characters keep them in CHRDATxn.SPC, monsters in MONnSPC.DAX
## (same block id as the monster), as 9-byte records with the effect type first; character
## creation gives each race its own (GAME.OVR 0x1A12E). GAME.OVR fills a table of handlers
## per effect type (DS:0x682C, set up at file 0x11E00); the handlers decoded so far:
##
##   0x12 gnome    +1 to hit KOBOLD, KOBOLD LEADER, GOBLIN, GOBLIN LEADER (type 1, size 1)
##   0x1A dwarf    +1 to hit ORC, ORC LEADER, GOBLIN, GOBLIN LEADER, HOBGOBLIN,
##                 HOBGOBLIN CHIEF, GAGOOL, MACE (type 1, size 1)
##   0x2F dwarf, gnome: OGRE, OGRE LEADER, TROLL, FIRE GIANT, HILL GIANT of type 1 and
##                 size 2 hit them at -4
##   0x30 gnome    BUGBEAR and GNOLL (type 1) hit them at -4
##   0x5A dwarf, halfling: CON bonus to saves of kind 0 (poison)  (CON 4-6 +1, 7-10 +2,
##   0x61 dwarf, halfling, gnome: CON bonus to kinds 2 and 4      11-13 +3, 14-17 +4, 18+ +5)
##   0x6B elf      90% to throw off Sleep and Charm       0x7C half-elf  30%
##   0x6C          no Sleep or Charm                      0x6D  no Hold/paralysis
##   0x6F          no Hold or poison, always saves against kind 0
##   0x7D          no Charm, Sleep, Hold or poison, always saves against kind 0
##   0x6E          no cold damage      0x70  no fire damage      0x76  half cold damage
##   0x73          half damage from weapons that aren't blunt (item type field 7 not 128)
##   0x77          only magic weapons hurt it (or a race-0 attacker of 4+ levels: record 0x2E, 0x73)
##   0x40 / 0x41 / 0x42 / 0x46  a hit poisons: save vs kind 0 at +0 / +4 / +2 / -2 or
##                 "IS POISONED", "IS KILLED"
##   0x43          a hit paralyses for 2d8 rounds unless the target saves (kind 0)
##   0x44          a hit paralyses (63 rounds) unless the target saves; elves are immune
##   0x03          (a readied Two-Handed Sword +1 +3 vs Undead) +2 to hit and damage
##                 against undead (record 0x9F = 4)
##   0x45          (drider) a hit paralyses for 1d9+10 rounds unless the target saves
##   0x55 / 0x56   a hit drains 1 / 2 levels ("IS DRAINED A LEVEL" / " 2 LEVELS")
##   0x4F          a hit burns for 2d10 more (fire): Tyranthraxus
##   0x51          (Tyranthraxus) at the start of a fight every enemy saves vs spells (kind
##                 4): of levels 0-3 "IS PARALYZED WITH FEAR" (held for good), 4-5 "IS
##                 WEAKENED BY FEAR" (Curse); "IS UNAFFECTED" on a save (handler 0x10705)
##   0x52          (mummy) at the start of a fight, once: every enemy saves vs paralysis
##                 (+2 humans, +1 if its side has six or more) or is held 1d4 rounds
##                 "IS PARALYZED WITH FEAR" (0x10803)
##   0x53 + 0x7F   (basilisk, medusa) at the start of each of its turns it "GAZES..." at the
##                 figure it last aimed at; a readied Mirror sends it back ("REFLECTS IT!");
##                 a failed save vs petrification (kind 1): "IS STONED" (status 7) (0x10908)
##   0x54          (vampire) each turn, a gaze at its target in sight: Charm unless it saves
##                 vs spells at -2 (0x10AD2)
##   0x7E          (vampire) never attacks anyone with a readied Mirror or Wooden Holy
##                 Symbol (0x11A92)
##   0x57          (mummy) a hit gives disease, no save, "IS DISEASED" (0x11047): 0x32 for
##                 10 days (no healing but 1 HP each 10 days) and 0x39 for 30 days with
##                 1d6 months in its high nibble ("ROTS...": CHA -2, never below 3; at the
##                 last month "DIES ROTS AWAY", status 8). Cure Disease removes both.
##   0x62          regenerates 3 HP at the start of every round (vampires; trolls gain it)
##   0x65          (troll) on its first damage, after 3 rounds it gains 0x62 (via 0x3B)
##   0x64          (troll) going down to anything but fire or acid: after 3d6 rounds it
##                 "STANDS UP AND GRINS" at full HP if its square is free (0x66, 0x2C753)
##   0x67          (vampire) going down: "TURNS GASEOUS AND ESCAPES" (status 3, fled)
##   0x63          (wild boar) going down dying or unconscious: back up with 6 - rounds
##                 bled HP, then "FALLS DEAD" 1d4+1 rounds later (0x1138B, 0x5F)
##   0x59          (Tyranthraxus) once a fight, the first attack roll against it misses
##   0x48          (6th level thief) 95% to be invisible for the round, at the start of the
##                 fight and of each round
##   0x50 / 0x79   (ankheg) a bite burns 1d4 more (acid); at the start of a turn, 25% and a
##                 target within 3: "SPITS ACID" 8d4, half on a save vs breath (kind 3),
##                 once (both powers are then gone)
## Weapon hits (category 5, in this order): 0x78 (giants) 50% to avoid a Boulder thrown
## from range ("AVOIDS IT"); 0x73; 0x74 (mummy) magic weapons half; 0x77; 0x7B (wraith)
## magic full, silver half, others nothing; 0x60 (wight) only magic or silver weapons;
## 0x5E (juju zombie) arrows and quarrels half; 0x7A (mummy) a flask of oil does 3d8;
## 0x75 (undead) holy water does 1d6+1. Damage types (GAME.OVR's 0x6819 bits): 1 fire,
## 2 cold, 4 electricity, 8 magic, 0x10 acid; 0x72 halves electricity, 0x5D fire, 0x5B
## (juju zombie) ignores electricity and Magic Missile.
##   0x58          (Tyranthraxus) at the start of its turn, 50%: "BREATHES!" a line of
##                 lightning toward its target, damage = its HP (record 0x32), half on a save
##                 vs breath; its power byte counts the breaths (0xFF: three) (0x2A0F1)
## Damage messages (GAME.OVR 0x2C27B): "TAKES n POINTS OF DAMAGE" or "TAKES 1 POINT OF
## DAMAGE", then by type FROM FIRE / COLD / ELECTRICITY / ACID, or FROM MAGIC when the
## damage is only magic.
##   0x49          (tiger) both claws hit: "RAKES..." and two more attacks of 2d4
##   0x4D          (giant mantis) a hit on anyone with STR under 19: "IS HELD FAST"; each of
##                 its turns it attacks the one it holds (3d4) until they fall
##   0x4C          (stirge) a hit latches it on: at the start of each of its turns it "SUCKS
##                 SOME BLOOD" for 1d4 instead of attacking, until it has had ~12 or a side falls
##   0x68          (thri-kreen) avoids 60% of missiles ("AVOIDS IT")
##   0x71          (efreeti) fire: one less a die
##   0x69, 0x6A    magic resistance (magic_resists; Combat Chat 4: the byte wraps, so 0x6A
##                 resists every Pool spell; the original's bug #7, fixed with ORIGINAL'S BUGS off).
## Categories (when each type runs) are the lists of the dispatcher at GAME.OVR 0x2B1E4.

const POISONED := 0x37
const RING_INVISIBLE := 0x38     # the Ring of Invisibility (both games: renews Invisible each round; P214)
const PARALYZED := 0x34
const SLEEP := 0x35
const CHARM := 0x0B

const RACIAL := {1: [0x5A, 0x61, 0x1A, 0x2F], 2: [0x6B], 3: [0x61, 0x12, 0x2F, 0x30],
	4: [0x7C], 5: [0x5A, 0x61]}

## The race's standing effects in the loaded game: content/<game>/game.json "racial_effects" (Curse's: no 90 for the
## dwarf and the halfling; Talonius' Curse chargen.pas, read only; main chat 181), else Pool's RACIAL.
static func racial(race_id: int) -> Array:
	var t = GameData.game().get("racial_effects", null)
	if t is Dictionary:
		var ids: Array = t.get(str(race_id), [])
		if (GameData.game().get("effects_own", {}) as Dictionary).get("racial_own", false):
			# Champions' racial ids held as a loaded record's are (own_id), so the save's own copy is passed over
			return ids.map(func(e): return own_id(int(e)))
		return ids
	return RACIAL.get(race_id, [])


const DWARF_FOES := ["ORC", "ORC LEADER", "GOBLIN", "GOBLIN LEADER", "HOBGOBLIN",
	"HOBGOBLIN CHIEF", "GAGOOL", "MACE"]
const GNOME_FOES := ["KOBOLD", "KOBOLD LEADER", "GOBLIN", "GOBLIN LEADER"]
const BIG_FOES := ["OGRE", "OGRE LEADER", "TROLL", "FIRE GIANT", "HILL GIANT"]
const GNOME_BIG_FOES := ["BUGBEAR", "GNOLL"]
const POISON_BONUS := {0x40: 0, 0x41: 4, 0x42: 2, 0x46: -2}

# Damage types, as GAME.OVR's 0x6819 bits.
const FIRE := 1
const COLD := 2
const ELECTRIC := 4
const MAGIC := 8
const ACID := 0x10

const STONED := 7
const GONE := 8
const DISEASE := 0x32       # no healing; 1 HP every 10 days
const ROT := 0x39           # months left in the high nibble of its power
const DISEASE_MINUTES := 14400
const ROT_MINUTES := 43200
## The temple's CURE DISEASE (GAME.OVR 0x4864, Combat Chat 36): offered when the member has any of the table at
## DS:0x114 (0x1F 0x22 0x2B 0x2C 0x32 0x39; START.EXE's data, read beside 0x290E's directions), and lifts them all.
const CURES_DISEASE := [0x1F, 0x22, 0x2B, 0x2C, 0x32, 0x39]

# Item name words (START.EXE's word table) and item types the powers look for.
const WORD_MIRROR := 0x76
const WORD_HOLY_SYMBOL := 0x98
const WORD_WOODEN := 0xFC
const WORD_SILVER := 0xB1
const TYPE_HOLY_WATER := 0x55
const TYPE_OIL := 0x56
const TYPE_BOULDER := 0x57


## Adds standing effects (0 minutes = for good) of the given types, skipping ones present.
static func add(m: PartyMember, types: Array) -> void:
	for t in types:
		if int(t) > 0 and not m.has_affect(int(t)):
			m.affects.append({"effect": int(t), "spell": 0, "minutes": 0, "value": 0xFF})


## The effects in a .SPC file or MONnSPC block: 9-byte records of type, minutes left
## (u16, 0 = for good), power, then the game's own list pointers. A saved character keeps
## spells still running this way (the shipped party carries a Bless with 2 minutes left).
## A game's effect id whose handler differs from Pool's (game.json effects_own) is held as OWN + id (Combat Chat 91);
## the save writes it back as the id (original_save.gd: effect & 255). Curse's that the engine runs:
const OWN := 0x100
const CURSE_SNAKES := OWN + 3          # (EffSticksToSnakes, condition 7: the turn's start) Sticks to Snakes: its
										# strength (the caster's level) less the figure's attacks, gone at 0; "IS
										# FIGHTING WITH SNAKES" and the turn ends (combat_spells.gd snakes)
const CURSE_FAERIE_FIRE := OWN + 7     # (EffFaerieFire, condition 11, last) the struck figure's stored AC 2 better
										# (harder to hit, as the original), 60 at most: AC 0 from 2 or better (Combat
										# Chat 116; combat_spells.gd armour)
const CURSE_MINOR_GLOBE := OWN + 63     # (EffMinorGlobe, conditions 6 and 9) a spell of levels 1-3: no damage (no
										# line), no effect added ("IS UNAFFECTED") (combat_spells.gd 88)
const CURSE_CONFUSED := OWN + 35       # (EffConfusion, condition 21: the turn's start, not mid-cast) Confusion
										# (combat_spells.gd confusion_turn)
const CURSE_BERSERK := OWN + 137       # (EffConfusedBerserk) a confused figure's round on the other side; its
										# power the side it had (combat_spells.gd tick)
const CURSE_ENGULF := OWN + 57       # (cbtacts.pas AttackEngulf) both blows of the first attack hit: ENGULFS
const CURSE_HUG := OWN + 96          # (cbtacts.pas AttackHug) a first-kind hit with a d20 of 18+: HUGS, held
const CURSE_HALF_DAMAGE := OWN + 81     # (EffHalfDamage, condition 5) a weapon's damage halved
const CURSE_RESIST_PIERCE := OWN + 85   # (EffResistPiercing, condition 5) a piercing weapon's blow (ITEMS byte 7 = 1; a
										# shot's missile) does 1 point: the vegepygmies (Combat Chat 152)
const CURSE_FIRE_COLD := OWN + 82       # (EffFireColdResistance, condition 6) fire or cold: a save vs spells negates
										# where the spell allows a save, else half
const CURSE_FIRE_REDUCE := OWN + 113    # (EffFireDamageReduction, condition 6: before the save's halving) fire: one
										# less a die, raised to the dice count when below it (combat_spells.gd Fireball)
const CURSE_ABSORB_ELECTRIC := OWN + 84  # (EffAbsorbElectricity, condition 6) electricity: no damage, +8 HP (a d8
										# drawn and dropped)
const CURSE_IMMUNE_MAGIC := OWN + 129   # (EffImmuneMagic, conditions 6 and 9, last in both) a spell's damage (every
										# Curse spell's element has the magic bit) is 0, no line; any effect added is
										# refused ("IS UNAFFECTED"): the beholder (Combat Chat 93, h5's draw 1096)
const CURSE_WEAPON_RESIST := OWN + 60   # (EffWeaponResistance, condition 5) the blow's weapon (a shot's missile): no
										# plus, no damage; +1 or +2, half (the rakshasa)
const CURSE_BANISH := OWN + 130         # (EffBanishByWeapon, condition 5) a shot whose missile is a quarrel (type 28)
										# with name word 135 (record 0x31) banishes it (combat.gd _banished; the
										# rakshasa and the queen's bolts)
const CURSE_LIGHTNING := OWN + 132     # (magic.pas EffThrowLightning, condition 14) Tyranthraxus' lightning in the
										# fight's first four rounds (combat.gd _throw_lightning; Combat Chat 95)
const CURSE_IMMUNE_ELECTRIC := OWN + 135  # (EffImmuneElectricity, condition 6, after 129) electricity: no damage, no line
const CURSE_RANGER := OWN + 134         # (EffRangerDamageBonus, condition 4) a blow's damage + the ranger level (the
										# current class's, record 0x9A) when the target's type flags have bit 3 (the
										# giant kind: ettins, bugbears, trolls, ogres); a new ranger's record holds it
										# (game.json chargen class_effects; Combat Chat 111)
const CURSE_FIRE_BONUS := OWN + 103    # (EffFireDamageBonus, condition 4, after 29 and 6) a blow's damage + 1d6 fire
const CURSE_BANE := OWN + 76           # (EffBaneWeapon, conditions 10 and 4) +3 to hit and damage against char type 8
const CURSE_HOT_SHIELD := OWN + 50     # (EffFireVulnerable, conditions 12 and 20) Fire Shield's hot flames: cold +2 to save,
										# fire not saved against doubled (combat_spells.gd element_save_bonus, _damage)
const CURSE_COLD_SHIELD := OWN + 54    # (EffColdVulnerable, conditions 12 and 20) its cold flames: the reverse
const CURSE_LASTING_INVISIBLE := OWN + 138  # (EffLastingInvisibility, condition 22: the fight's start, every figure)
										# Invisible (0x19) for 255 minutes (combat.gd _battle_start_powers)
## Silver Blades' own ids (game.json effects_own base 0x200; Talonius' Silver Blades effhndlr.pas, read only; Combat 174):
const SB_OWN := 0x200
const SB_GAZE := SB_OWN + 58           # (EffPetrifyingGaze, condition 14) the medusa's aimed gaze (combat.gd _sb_gaze)
const SB_REFLECTABLE := SB_OWN + 59    # (condition-less marker) a gaze a mirror's 72 turns back
const SB_FIRE_ADJACENT := SB_OWN + 67   # (EffBreatheFireAdjacent, condition 14) the pyro-hydra's 8 fire at its target beside
										# it from round 2 (combat.gd _sb_fire_adjacent)
const SB_CONFUSING_GAZE := SB_OWN + 70  # (EffReflectSpell, condition 14) the umber hulk's gaze at a figure beside it:
										# STARES BLANKLY, confused (combat.gd _sb_confusing_gaze)
const SB_IMMUNE_FIRE := SB_OWN + 93    # (EffImmuneFire, condition 6) a fire attack's damage nullified, no line (the fire
										# giant; element_damage; DOSBox, Combat 175: a Fireball on one, lab combat175/sb/s2.log)
const SB_IMMUNE_BREATH := SB_OWN + 73  # (EffImmuneBreath, condition 6) a breath's damage nullified, no line (the dragons;
										# combat.gd _curse_breath; Combat 176, code only: a breath goes only where all in
										# its cone are the breather's foes, so only a charmed dragon meets one)
const SB_TOUCH := SB_OWN + 65          # (EffFleshToStone, conditions 2 and 3) a hit's target saves vs petrification or
										# IS TURNED TO STONE (the cockatrice; combat.gd _on_hit_specials)
const SB_GIANT_SLAYING := SB_OWN + 75  # (EffHolyWater, conditions 10 and 4) against a target with record byte 0x15E bit 0
										# (the giants): +1 to hit and the blow's damage 6d6 + Strength in place of the
										# weapon's (combat.gd attack, weapon_damage; Combat 177, DOSBox draws 249-264)
const SB_RANGER := SB_OWN + 105        # (EffRangerDamageBonus, condition 4, after 75) a blow from next to a target whose
										# creature type flags (0x15D) have bit 3: + the ranger level; a ranger's record
										# holds it (chargen class_effects). Before Combat 177 ours ran Pool's 0x69 for it
										# (magic resistance 50%).
## Champions of Krynn's own ids (game.json effects_own base 0x300; its GAME.OVR's handler table, DS:0x6B94 + 4 x id, set
## at file 0x144D5 and 0x33AF6, and its condition lists, 0x34527; no reconstruction: Combat 188, lab combat188/idmap.txt).
## Its ids whose handler and conditions are Pool's under another number run as Pool's (effects_own "as_pool"):
const CH_OWN := 0x300
const CH_HOOPAK := CH_OWN + 7      # Champions' hoopak (0x10DF0, conditions 10 and 4): its own damage (weapon_damage)
const CH_CON_SAVES := CH_OWN + 0x5E    # (0x13E90, condition 12) the dwarf's and kender's: the Constitution bonus (Pool's
										# 0x61 table) to saves of kinds 0, 2 and 4 (Pool's 0x5A and 0x61 in one)
const CH_DWARF_HIT := CH_OWN + 0x1A    # (0x115D0, condition 10) the dwarf's +1 to hit a target whose type flags
										# (type_flags_at: Champions' record 0x13F) have 0x80 (goblins, hobgoblins, ogres)
const CH_STENCH_HIT := CH_OWN + 0x76  # (0x14452, condition 10) -2 to hit a record; the ghast's stench (79) adds it to the ghast
const CH_DWARF_DEF := CH_OWN + 0x2F    # (0x1218B, condition 16) the dwarf's -4 to be hit by an attacker whose type
										# flags have 4 (the hill giant)
const CURSE_ZAP := OWN + 143           # (EffZapAttacker, condition 5, last) a blow from next to it: the attacker GETS
										# ZAPPED for twice the blow's damage, from magic (combat.gd _zap)
										# unless the target has 20, 54 or 61 (the salamanders; Combat Chat 116)


## A figure's creature type flags (game.json type_flags_at: Curse's record byte 0x14B; 0 for Pool, which has none).
## Curse's race to-hit rules by type flags, char type and size (type_flags_at.race_hit; Pool: the name lists).
static func race_hit_by_flags() -> bool:
	var at = GameData.game().get("type_flags_at", null)
	return at is Dictionary and bool(at.get("race_hit", false))


static func type_flags(m: PartyMember) -> int:
	var at = GameData.game().get("type_flags_at", null)
	if not (at is Dictionary):
		return 0
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var o := String(at.get("at", "0")).hex_to_int()
	return rec[o] if o > 0 and o < rec.size() else 0

static func add_records(m: PartyMember, data: PackedByteArray) -> void:
	# Each record of the file is an effect, two of a type too (main chat 82, check 217: ARN's two blindness
	# records, the camp's CURE BLINDNESS lifts the first); only the copy of an effect already on the member
	# (the racial ones, given at creation) is passed over, once per effect held.
	var held := {}
	for a in m.affects:
		held[int(a.effect)] = int(held.get(int(a.effect), 0)) + 1
	for o in range(0, data.size() - 8, 9):
		var type := data[o]
		if type == 0:
			continue
		type = own_id(type)         # a game's own meaning of the id (game.json effects_own; Combat Chat 91)
		if int(held.get(type, 0)) > 0:
			held[type] = int(held[type]) - 1
			continue
		# Byte 4, the end-handler flag (GAME.OVR 0x2AF70), is kept for the save written back (main chat 152).
		m.affects.append({"effect": type, "spell": 0, "minutes": data.decode_u16(o + 1), "value": data[o + 3],
				"end": data[o + 4]})


## Silver Blades' Giant Slaying target: its record's byte 0x15E (targetFlags) bit 0 (MON1CHA: the six giants).
static func giant_slain(target: PartyMember) -> bool:
	var rec: PackedByteArray = target.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	return rec.size() > 0x15E and (rec[0x15E] & 1) != 0


static func _raw(m: PartyMember, off: int) -> int:
	return m.raw[off] if m.raw.size() > off else 0


static func _signed(b: int) -> int:
	return b - 256 if b > 127 else b


static func _named(m: PartyMember, names: Array) -> bool:
	return m.name.strip_edges().to_upper() in names


## Bonus to a saving throw of `kind` from standing effects.
static func save_bonus(m: PartyMember, kind: int) -> int:
	var b := 0
	var con: int = m.stats[4] if m.stats.size() > 4 else 0
	var con_bonus := 0
	if con >= 18:
		con_bonus = 5
	elif con >= 14:
		con_bonus = 4
	elif con >= 11:
		con_bonus = 3
	elif con >= 7:
		con_bonus = 2
	elif con >= 4:
		con_bonus = 1
	if kind == 0 and m.has_affect(poison_con_effect()):
		b += con_bonus
	if (kind == 2 or kind == 4) and m.has_affect(0x61):
		b += con_bonus
	if (kind == 0 or kind == 2 or kind == 4) and m.has_affect(CH_CON_SAVES):
		b += con_bonus
	if kind == 0 and (m.has_affect(0x6F) or m.has_affect(0x7D)):
		b += 100
	return b


## The effect whose holder adds the Constitution bonus to its kind 0 (poison) saves in the loaded game:
## content/<game>/game.json "poison_con_effect", else Pool's 0x5A. Curse has none (-1): its effect 90 is the black
## dragon's acid breath, and the dwarf's and halfling's poison change sits in the stored save instead (Talonius' Curse
## fxengine.pas RollSavingThrow adds only the record's bonus and the condition-12 handlers: 97 for kinds 2 and 4, 111
## and 125 for kind 0; classcal.pas RecalcSaves; read only; original-bugs C4).
static func poison_con_effect() -> int:
	return int(GameData.game().get("poison_con_effect", 0x5A))


## Whether `m` throws off an effect of `type` (SLEEP, CHARM, PARALYZED, POISONED);
## `roll_d100` gives the elves' and half-elves' chance roll. The original's add-effect routine
## (GAME.OVR 0x2C540) runs category 9 for every effect it adds, saved or not, so an elf or
## half-elf draws its d100 whatever the effect (handlers 0x115ED, 0x11A3F), and only Sleep or
## Charm is thrown off by it (lab, Combat Chat 2: Bakshi, a half-elf, drew one after a
## wand's paralysis in 7:23).
static func blocks(m: PartyMember, type: int, roll_d100: Callable, spell_level: int = 0,
		caster_level: int = -1) -> bool:
	if magic_resists(m, spell_level, roll_d100, caster_level):
		# Curse runs every condition-9 handler after magic resistance cancels the effect: the elf's and half-elf's d100s
		# are still drawn (Talonius' Curse fxengine.pas TriggerEffectsWithCondition 9, effhndlr.pas MagicResistance,
		# NullifyAttack, read only; DOSBox: Combat Chat 116's br116a, Hap's barn, draws 1160-1161: a dark elf mage's
		# magic resistance, then its 90% roll, against a Stinking Cloud's nausea).
		if curse_magic_resistance():
			if m.has_affect(0x6B):
				roll_d100.call()
			if m.has_affect(0x7C):
				roll_d100.call()
		return true
	var mind := type == SLEEP or type == CHARM
	if mind and (m.has_affect(0x6C) or m.has_affect(0x7D)):
		return true
	if m.has_affect(0x6B) and int(roll_d100.call()) <= 90 and mind:
		return true
	if m.has_affect(0x7C) and int(roll_d100.call()) <= 30 and mind:
		return true
	if type == PARALYZED and (m.has_affect(0x6D) or m.has_affect(0x6F) or m.has_affect(0x7D)):
		return true
	if type == POISONED and (m.has_affect(0x6F) or m.has_affect(0x7D)):
		return true
	if spell_level > 0 and spell_level < 4 and minor_globe(m):
		return true
	return m.has_affect(CURSE_IMMUNE_MAGIC)


## Curse's Enlarge (content game.json "curse_enlarge"; Talonius' Curse magic.pas SpellEnlarge and fxengine.pas
## AdjustForNewStrength, read only; Combat Chat 94): the new Strength from the caster's level (1-6: 18 with 0, 1, 51,
## 76, 91, 100 percent; 7-11: 19, 20, 21, 22, 22; 12 or more: 18/00), else Pool's `v`. Silver Blades (curse_enlarge
## "silver"; Combat Chat 181, seen: NESSA's mage level poked to 12 at save J's commander fight, her Enlarge on herself
## left effect 12 with strength byte 123, i.e. 23; magic.pas SpellEnlarge's last case): any other level (12 or more,
## or 0) gives 23.
static func enlarge_target(lvl: int, v: Vector2i) -> Vector2i:
	var mode = GameData.game().get("curse_enlarge", false)
	if not mode:
		return v
	if lvl >= 1 and lvl <= 6:
		return Vector2i(18, [0, 1, 51, 76, 91, 100][lvl - 1])
	if lvl >= 7 and lvl <= 11:
		return Vector2i([19, 20, 21, 22, 22][lvl - 7], 0)
	return Vector2i(23, 0) if str(mode) == "silver" else Vector2i(18, 0)


## Enlarge's line (game.json enlarge_words; Pool's and Curse's IS STRONGER, Silver's IS ENLARGED: Combat Chat 181,
## c181scen.log row 148; Silver's AddEffectWithMessage with the effect's name).
static func enlarge_words(id: int) -> String:
	return str(GameData.game().get("enlarge_words", "IS STRONGER")) if id == 12 else "IS STRONGER"


## Does Curse's Enlarge do nothing on `m` ("IS UNAFFECTED")? (Also Strength's and Giant Strength's test, Combat Chat 98:
## the same AdjustForNewStrength.) AdjustForNewStrength takes the new Strength only above
## the record's byte 0x10 (Talonius' "permanent" Strength; in the Player's imported party it holds 50-100, not the
## score: GARRET 100 at 18/100), or at 18 above the rolled percentage (0x1D). Seen (Combat Chat 94, Player 113's h5
## held at its battle's start): NESSA's camp Enlarge spent, no effect 12 on anyone; the original's save H the same.
static func enlarge_refused(m: PartyMember, v: Vector2i) -> bool:
	if not GameData.game().get("curse_enlarge", false):
		return false
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if rec.size() <= 0x1D:
		return false
	return not (v.x > rec[0x10] or (v.x == 18 and v.y > rec[0x1D]))


## A refused Curse Giant Strength with ORIGINAL'S BUGS on (original-bugs C2; the Lead, 2026-12-04 14:48: (b)): magic.pas
## SpellGiantStrength still adds its effect and runs RecalcAbility(STRENGTH), whose base is the record's byte 0x10 and
## 0x1D: with no Strength effect in force the current Strength becomes them (an imported party's slipped 50-100;
## Player 122 saw GARRET STR 100, THAC0 4 to 7, damage +11 to +5, MV 3). With the switch off ours keeps the score.
static func giant_strength_refused(m: PartyMember) -> void:
	if not OriginalBugs.on():
		return
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if rec.size() <= 0x1D:
		return
	for a in m.affects:
		if int(a.effect) in Strength.TYPES and int(a.value) < 0x80:
			return
	Strength.set_to(m, Vector2i(rec[0x10], rec[0x1D]))


## Minor Globe of Invulnerability's effect: Curse's own 63, and Silver Blades' (its own 63 too: EffMinorGlobe, Talonius'
## Silver Blades effhndlr.pas, read only; Combat 174). Pool's 63 is a null handler.
static func minor_globe(m: PartyMember) -> bool:
	return m.has_affect(CURSE_MINOR_GLOBE) or m.has_affect(SB_OWN + 63)


## A game's own meaning of an effect id (game.json effects_own: Curse's): OWN + id, else the id (Combat Chat 94: a
## Curse spell's effect from the spell table, as the records' in add_records).
## effects_own "curse_ids" are held as Curse's (OWN + id) in a game whose base is another (Silver Blades' Fire Shield
## flames 50 and 54: Curse's rules; Combat Chat 183). The id's low byte is kept, so the save writes it back unchanged.
static func own_id(effect: int) -> int:
	if effect <= 0:
		return effect
	var eo := GameData.game().get("effects_own", {}) as Dictionary
	var ap = eo.get("as_pool", null)
	if ap is Dictionary and ap.has(str(effect)):
		return int(ap[str(effect)])   # Champions': another number's Pool handler (Combat 188)
	if float(effect) in (eo.get("curse_ids", []) as Array):      # JSON numbers are floats
		return OWN + effect
	return own_base() + effect if float(effect) in (eo.get("ids", []) as Array) else effect


## The id a held effect is saved under (original_save.gd): the game's own number, as the file had it (effects_own
## "as_pool" turned back; else the held id's low byte).
static func saved_id(effect: int) -> int:
	var ap = (GameData.game().get("effects_own", {}) as Dictionary).get("as_pool", null)
	if ap is Dictionary:
		for k in ap:
			if int(ap[k]) == effect:
				return int(k)
	return effect & 255


## The holy water's item type (Pool's 0x55; game.json holy_water_type: Champions' 0x36, its 101's handler 0x13FEE).
static func holy_water_type() -> int:
	return int(GameData.game().get("holy_water_type", TYPE_HOLY_WATER))


## The Fire Shield's zap (EffZapAttacker) as held: Curse's 143 (CURSE_ZAP), or the game's own id (game.json
## "zap_effect": Silver Blades' 112, held as 0x200 + 112; Combat Chat 183).
static func zap_id() -> int:
	var z = GameData.game().get("zap_effect", null)
	return CURSE_ZAP if z == null else own_id(int(z))


## Where a game's own ids are held: OWN (Curse's, whose rules the engine runs as OWN + id) unless game.json
## effects_own "base" says otherwise (Silver Blades: 0x200, so none of Curse's own rules runs for its ids; Combat 173).
static func own_base() -> int:
	return int((GameData.game().get("effects_own", {}) as Dictionary).get("base", OWN))


## Magic resistance (Combat Chat 4; GAME.OVR 0x11570, types 0x69 at 50 and 0x6A at 15, first in
## the add-effect list, category 9, and among the damage ones, category 6): the chance is
## base - 5 x (11 - the spell's level), worked out in a byte, so it wraps; a d100 at or under it
## resists (0xEC5B clears the effect being added, DS:0x6817). So 0x6A (Tyranthraxus) resists
## every spell of levels 1-7 and every effect with no spell behind it (level 0: 216), each time
## with a draw; 0x69 resists level 1 never (but draws), level 2 5%, level 3 10%.
## The original's bug #7 (docs/original-bugs.md), fixed with ORIGINAL'S BUGS off (the Lead's rule (c),
## Combat Chat 36): the rule book's resistance, the base + 5% for each caster level under 11, - 5% for
## each over, 0-100%; an effect with no caster (`caster_level` < 1: a blow's paralysis, a bounced
## breath) as against an 11th-level caster, the base.
static func magic_resists(m: PartyMember, spell_level: int, roll_d100: Callable,
		caster_level: int = -1, effect: int = 255) -> bool:
	var rb := record_resistance()
	if rb >= 0:
		return _record_resists(m, rb, roll_d100, caster_level, effect)
	var curse := curse_magic_resistance()
	for pair in [[0x69, 50], [0x6A, 15]]:
		if m.has_affect(pair[0]):
			if curse:
				# Curse's rule (Talonius' Curse effhndlr.pas MagicResistance, read only; Combat Chat 95): base + 5 x
				# (11 - the acting figure's caster level for the spell), in a byte; a figure with no cleric or
				# magic-user levels (a monster, a fighter's item) at 6 (charhlp.pas GetCasterLevel).
				var lvl := caster_level if caster_level >= 0 else 6
				var c_chance: int = (int(pair[1]) + 5 * (11 - lvl)) & 0xFF
				if not OriginalBugs.on():
					c_chance = clampi(int(pair[1]) + 5 * (11 - lvl), 0, 100)
				if int(roll_d100.call()) <= c_chance:
					return true
				continue
			var chance: int = (int(pair[1]) - 5 * (11 - spell_level)) & 0xFF
			if not OriginalBugs.on():
				var lvl := caster_level if caster_level >= 1 else 11
				chance = clampi(int(pair[1]) + 5 * (11 - lvl), 0, 100)
			if int(roll_d100.call()) <= chance:
				return true
	return false


## Curse's magic resistance (content game.json "curse_magic_resistance"): the caster's level, not the spell's, sets the
## chance; every spell's damage carries the magic bit, so the d100 is drawn for every damage spell, first among the
## damage handlers (condition 6: 105, 106 before 112, 114, 82, 84, 129, 135), whatever the damage left; damage
## brought to 0 prints no line (fxengine.pas InflictNonWeaponDamage).
static func curse_magic_resistance() -> bool:
	return bool(GameData.game().get("curse_magic_resistance", false))


## Silver Blades' magic resistance (content game.json "magic_resistance_byte": the record's byte 0x1A5; Talonius' Silver
## Blades fxengine.pas CheckSpellResistance, read only; Combat Chat 182): a byte of the creature's record, not an
## effect (Silver's condition 6 and 9 lists hold no 105 or 106), so ours read none for Silver's monsters before (the
## DRIDER 15, the LIZARD KING 20). With the byte not 0: a d100 at or under the byte + 5 x (11 - the acting figure's
## caster level; 6 for a figure with no caster levels) in a byte cancels the damage (no line) or the effect being
## added (IS UNAFFECTED); drawn after the save and the damage dice, first among the damage handlers, as Curse's. DOSBox
## (combat177/olab, save J's commander fight, a BC TROOPER's byte poked; c182scmm1.log): NESSA's Magic Missile at 50:
## D260 d100 3 at 0x3602c, no damage; at 100: D412 56, none; Hold Monsters at 100: a failed save, then D528 18 and D530
## 84, neither held. -1: the game has no such byte.
static func record_resistance() -> int:
	return int(GameData.game().get("magic_resistance_byte", -1))


## `effect`: the effect being added (its id, or 255 when the caller doesn't name it); 0 for damage.
static func _record_resists(m: PartyMember, off: int, roll_d100: Callable, caster_level: int, effect: int = 255) -> bool:
	if effect != 0:
		note_effect(effect)
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var gate: int = rec[off] if rec.size() > off else 0
	if gate == 0:
		return false
	if needs_effect() and last_effect == 0:
		return false
	var lvl := caster_level if caster_level >= 0 else 6
	var chance: int = (gate + 5 * (11 - lvl)) & 0xFF
	if not OriginalBugs.on():
		chance = clampi(gate + 5 * (11 - lvl), 0, 100)
	# Pools (game.json resistance_integer; Combat 248; Talonius' Pools fxengine.pas CheckSpellResistance, read only): the
	# chance is an Integer, no byte wrap: past 100 always, under 1 never.
	if bool(GameData.game().get("resistance_integer", false)):
		chance = gate + 5 * (11 - lvl)
	var resisted := int(roll_d100.call()) <= chance
	if resisted and last_effect != 91 and last_effect != 82:
		last_effect = 0
	return resisted


## Silver Blades' stale "current effect" (game.json resistance_needs_effect; Talonius' Silver Blades fxengine.pas
## CheckSpellResistance and AddEffectWithMessage, effhndlr.pas NullifyAttack, magic.pas SpellPoison, read only; Combat
## Chat 184): one byte for the whole session, never reset by a load, a fight or camp. Every effect added with its message
## sets it to the effect's id before the add's resistances run (saved or not); a resistance that cancels clears it
## (unless it is 91 or 82), and so does a handler that cancels an attack (ours: Mirror Image taking a spell or a blow,
## the Minor Globe). Resistance is tested only while it isn't 0, so a damage spell (Magic Missile) draws no d100 after a
## fresh load until some effect has been added. DOSBox (Combat Chat 182, c182scmm1_cl.log, explained in 183): the first
## Magic Missile of a fresh load at a trooper with the byte poked to 100 drew no d100 and did its 13.
## Not covered: the immunities' cancels (fire, cold, electricity, breath, fear, sleep and charm, paralysis and poison,
## the elves' resistance, the Globe of Invulnerability, the iron golem), which clear it too in the original.
static var last_effect := 0


static func needs_effect() -> bool:
	return bool(GameData.game().get("resistance_needs_effect", false))


static func note_effect(effect: int) -> void:
	last_effect = effect & 0xFF


## An attack cancelled by a handler (the original's NullifyAttack(0)): the stale effect is gone.
static func attack_cancelled() -> void:
	last_effect = 0


## Flame Tongue (effect 6, both games: Talonius' Pool v1.3 and Curse effhndlr.pas EffFlameTongue, read only): to hit
## and damage + 1 against char type 10, + 2 against 9 and 12, + 3 against 4 (undead); its blow is fire (element mask 9),
## which a target's Curse 82 resists (weapon_damage). DOSBox: Combat Chat 118, Yulash's shambling mounds, DURGIN's blow
## at draw 2073 and the mound's save at 2074.
const FLAME_TONGUE := 0x06


static func flame_tongue_bonus(target: PartyMember) -> int:
	match _raw(target, 0x9F):
		10:
			return 1
		9, 12:
			return 2
		4:
			return 3
	return 0


## The element of `attacker`'s blow: a Flame Tongue's handler (the attacker's condition 4) leaves the blow's element
## mask at 9 (fire and magic), which the downing's condition 13 reads, so a troll it drops doesn't come back (both games:
## Talonius' Pool v1.3 and Curse EffFlameTongue and EffTrollBurn, read only; DOSBox: Combat Chat 133, the sewers' hungry
## trolls, seed 44445555, DURGIN's blow at draws 3100-3101 and no 3d6 after).
static func blow_kind(attacker: PartyMember) -> int:
	return FIRE | MAGIC if attacker.has_affect(FLAME_TONGUE) else 0


## To-hit adjustment for `attacker` against `target` from either side's standing effects.
static func hit_bonus(attacker: PartyMember, target: PartyMember) -> int:
	var b := 0
	if attacker.has_affect(SB_GIANT_SLAYING) and giant_slain(target):
		b += 1      # Silver Blades' 75 in condition 10 (its 6d6 there is drawn and thrown away: combat.gd attack)
	if attacker.has_affect(FLAME_TONGUE):
		b += flame_tongue_bonus(target)
	if attacker.has_affect(0x03) and _raw(target, 0x9F) == 4:
		b += 2      # a weapon +3 against undead (handler 0x03: also +2 damage)
	if attacker.has_affect(CH_DWARF_HIT) and type_flags(target) & 0x80:
		b += 1      # Champions' dwarf (its 26)
	if target.has_affect(CH_DWARF_DEF) and type_flags(attacker) & 4:
		b -= 4      # Champions' dwarf (its 47)
	if attacker.has_affect(CH_OWN + 119):
		b -= 1      # Champions' 119 (condition 10: 0x1445E takes 1 off DS:0x6B3B; the red dragon's "IS AFRAID", combat.gd)
	if attacker.has_affect(CH_OWN + 57):
		b += 2      # Champions' mad aurak (its 57, condition 10: 0x123AE adds 2 to DS:0x6B3B; combat.gd _aurak_mad)
	for a in attacker.affects:
		if int(a.effect) == CH_STENCH_HIT:
			b -= 2      # Champions' 118 (condition 10: 0x14452 takes 2 off DS:0x6B3B), each record (combat.gd _ghast_stench)
	if race_hit_by_flags():
		# Curse (Combat Chat 112; Talonius' Curse effhndlr.pas, read only): the dwarf's +1 (26) against type flag 4 and
		# the gnome's (18) against flag 2, the attacker's condition 10; the target's condition 16: the dwarf's -4 (47)
		# against an attacker of char type 2 or 10 and size 2, the gnome's (48) against char type 1 and size 2.
		var tf := type_flags(target)
		if attacker.has_affect(0x1A) and tf & 4:
			b += 1
		if attacker.has_affect(0x12) and tf & 2:
			b += 1
		if attacker.has_affect(CURSE_BANE) and _raw(target, 0x9F) == 8:
			b += 3      # Curse's 76, the bane weapon (EffBaneWeapon; with its damage, weapon_damage)
		var kind := _raw(attacker, 0x9F)
		if (_raw(attacker, 0x6C) & 0x7F) == 2:
			if target.has_affect(0x2F) and (kind == 2 or kind == 10):
				b -= 4
			if target.has_affect(0x30) and kind == 1:
				b -= 4
		return b
	if _raw(target, 0x9F) == 1 and _raw(target, 0x6C) == 1:
		if attacker.has_affect(0x1A) and _named(target, DWARF_FOES):
			b += 1
		if attacker.has_affect(0x12) and _named(target, GNOME_FOES):
			b += 1
	if _raw(attacker, 0x9F) == 1:
		if target.has_affect(0x2F) and (_raw(attacker, 0x6C) & 0x7F) == 2 and _named(attacker, BIG_FOES):
			b -= 4
		if target.has_affect(0x30) and _named(attacker, GNOME_BIG_FOES):
			b -= 4
	return b


## Weapon damage after the target's standing effects, in the original's order (category
## 5). `weapon` is the attacker's readied weapon or null; `types` the ITEMS table; `ranged`
## for a missile from more than a square away; `roll(count, size)` rolls dice; messages
## ("AVOIDS IT") are added to `notes`.
static func weapon_damage(attacker: PartyMember, target: PartyMember, weapon: GameItem,
		types: ItemTypes, dmg: int, roll: Callable = Callable(), ranged: bool = false,
		notes: Array = [], save: Callable = Callable()) -> int:
	var wtype := weapon.type if weapon != null else -1
	if attacker.has_affect(CH_HOOPAK) and roll.is_valid():
		# Champions' 7 (conditions 10 and 4, GAME.OVR 0x10DF0; code only, Combat 192): the kender's hoopak sets the damage:
		# beside the target (distance under 2) 1d6 + 2 + Strength's damage bonus, further 1d4 + 1, each + the readied
		# weapon's byte 0x32 (record 0x147's item: its plus), kept to a byte. Its condition-10 copy is drawn and thrown
		# away (combat.gd hoopak_draw). Read as Pool's 0x07 (the Manual's training) before Combat 191.
		var held := attacker.readied_weapon(types) if types != null else weapon
		var plus := held.plus if held != null else 0
		if ranged:
			dmg = int(roll.call(1, 4)) + 1 + plus
		else:
			dmg = int(roll.call(1, 6)) + 2 + plus + attacker.strength_damage_bonus()
		dmg = posmod(dmg, 256)
	var fire := attacker.has_affect(FLAME_TONGUE)
	if fire:
		dmg += flame_tongue_bonus(target)     # the attacker's condition 4: after 29, before 103
	if attacker.has_affect(0x03) and _raw(target, 0x9F) == 4:
		dmg += 2
	if attacker.has_affect(CURSE_FIRE_BONUS) and roll.is_valid() and not target.has_affect(0x14) \
			and not target.has_affect(OWN + 54) and not target.has_affect(0x3D):
		# Curse's 103 (Talonius' Curse effhndlr.pas EffFireDamageBonus, read only; DOSBox: Combat Chat 116's cv116a,
		# Hap's lava tube, draw 185: a salamander's blow on DURGIN, its two d6 and then this d6)
		dmg += int(roll.call(1, 6))
	if attacker.has_affect(CH_OWN + 114):
		# Champions' 114 (condition 4, GAME.OVR 0x14357; code only): the Dragonlance: on a target whose record byte 0x140
		# has bit 1 (the dragons) the damage is the wielder's hit points (record 0x197). Read as Pool's 0x72 before.
		var trec: PackedByteArray = target.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		if trec.size() > 0x140 and (trec[0x140] & 1) != 0:
			dmg = attacker.hp
	if attacker.has_affect(CH_OWN + 105) and (type_flags(target) & 8) != 0:
		# Champions' 105 (condition 4, GAME.OVR 0x14084; code only): the attacker's record byte 0xFD added against a
		# target whose type byte 0x13F has 8. Ours read it as Pool's 0x69 (magic resistance 50%) before Combat 191.
		var rec: PackedByteArray = attacker.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		dmg += rec[0xFD] if rec.size() > 0xFD else 0
	if attacker.has_affect(CURSE_BANE) and _raw(target, 0x9F) == 8:
		# Curse's 76 (Talonius' Curse effhndlr.pas EffBaneWeapon, read only; DOSBox: Combat Chat 117's cv117f, Hap's lava
		# tube, seed 22222222: GARRET's blow at draws 900-901, d12 12, took the salamander 42 -> 18, ours 21)
		dmg += 3
	if attacker.has_affect(SB_GIANT_SLAYING) and giant_slain(target) and roll.is_valid():
		# Silver Blades' 75 in condition 4 (Talonius' Silver Blades fxengine.pas, effhndlr.pas EffHolyWater, read only):
		# the damage is set again, 6d6 + Strength. Seen: Combat 177's g5.log, draws 249-264: KELVAN's d20, 6d6 (the
		# condition-10 copy, thrown away), the sword's 3d6, 6d6 = 20; + 6 + his ranger level 13: HITTING FOR 39.
		dmg = int(roll.call(6, 6)) + attacker.strength_damage_bonus()
	if attacker.has_affect(SB_RANGER) and not ranged and (type_flags(target) & 8) != 0:
		dmg += attacker.level_in(4)     # Silver Blades' 105, after 75 (g4.log: 3d6 13 + 8 + 13 = 34 against a FIRE GIANT)
	if attacker.has_affect(CURSE_RANGER) and (type_flags(target) & 8) != 0:
		dmg += attacker.level_in(4)     # Curse's 134, last of the attacker's condition 4, before the target's 5
	if target.has_affect(0x78) and ranged and wtype == TYPE_BOULDER and roll.is_valid() \
			and int(roll.call(1, 100)) <= 50:
		notes.append("%s AVOIDS IT" % target.name)
		return 0
	# 0x29 Protection from Normal Missiles: a missile without a plus; 0x68 (thri-kreen) 60%
	# of missiles (GAME.OVR 0xFCE1, 0x1155C, both through 0xFC07: "AVOIDS IT").
	if ranged and weapon != null and roll.is_valid():
		var avoid := 0
		if target.has_affect(0x68):
			avoid = 60
		if target.has_affect(0x29) and weapon.plus == 0:
			avoid = 100
		if avoid > 0 and int(roll.call(1, 100)) <= avoid:
			notes.append("%s AVOIDS IT" % target.name)
			return 0
	if target.has_affect(CH_OWN + 59):
		return 0    # Champions' aurak in its new form (its 59, condition 5: 0x12479 sets the damage 0; combat.gd _aurak_arises)
	if target.has_affect(0x73) and weapon != null and types != null:
		var kind := types.field(weapon.type, 7)
		if kind == 0 or (kind & 1) != 0:
			dmg /= 2
	if target.has_affect(0x74) and weapon != null and weapon.plus > 0:
		dmg /= 2
	if target.has_affect(0x77):
		# The attacker's race byte (0x2E, signed: 0 a monster) and highest level (0x73, signed), not how it was loaded:
		# a monster joined to the party (6.66's TIRSHEYA, a rakshasa of level 7) still hurts it (Talonius' Pool v1.3
		# and Curse EffNeedMagic / EffNeedMagicWeapon, read only; DOSBox rk139a, held before draws 2340 and 2344:
		# his two blows took margoyle 18 from 30 to 26 HP, ours 0; check 1063).
		var magic_weapon := weapon != null and weapon.plus != 0
		var strong_monster := _signed(_raw(attacker, 0x2E)) <= 0 and _signed(_raw(attacker, 0x73)) >= 4
		var mr := int((GameData.game().get("effects_own", {}) as Dictionary).get("monster_race", -1))
		if mr >= 0:
			# Champions' 103 (GAME.OVR 0x14038; code only): a monster is race 7 (its list's MONSTER), the races 0-6
			# its characters' (a Silvanesti elf is 0): race >= 7 (byte 0x5A) and level >= 4 (0xD6).
			strong_monster = _signed(_raw(attacker, 0x2E)) >= mr and _signed(_raw(attacker, 0x73)) >= 4
		if not magic_weapon and not strong_monster:
			dmg = 0
	if target.has_affect(0x7B):
		if weapon == null:
			dmg = 0
		elif weapon.plus == 0:
			dmg = dmg / 2 if has_word(weapon, WORD_SILVER) else 0
	if target.has_affect(0x60):
		if weapon == null or (weapon.plus == 0 and not has_word(weapon, WORD_SILVER)):
			dmg = 0
	if target.has_affect(0x5E) and weapon != null and types != null and (types.flags(wtype) & 0x81) != 0:
		dmg /= 2
	if target.has_affect(0x7A) and wtype == TYPE_OIL and roll.is_valid():
		dmg = int(roll.call(3, 8))
	if target.has_affect(0x75) and wtype == holy_water_type() and roll.is_valid():
		dmg = int(roll.call(1, 6)) + 1
	var dw: GameItem = attacker.ammo if attacker.ammo != null else weapon
	if target.has_affect(CURSE_RESIST_PIERCE) and dw != null and types != null and types.field(dw.type, 7) == 1:
		# The item tested is FindDamagingWeapon's: a launcher's readied ammunition (arrows are class 0, so a bow's shot does
		# full damage), a thrown weapon itself, else the readied weapon (check 930, the Pit's vegepygmies: ours had tested
		# the bow, 9 differences).
		# Curse's 85 (Talonius' Curse effhndlr.pas EffResistPiercing, read only: the weapon FindDamagingWeapon finds, a
		# shot's missile or the readied weapon). DOSBox ma152a / ma151b (3.18's cultists, seed 22222222): DRAGONBAIT's
		# quarrel (a light crossbow) at draw 1970, d4 3, took SM VEGEPYGMY 14 from 15 to 14 HP (ours 11); held before 2390 it had 3.
		dmg = 1
	if target.has_affect(CURSE_WEAPON_RESIST):
		# Curse's 60 before 81 in condition 5 (Talonius' Curse effhndlr.pas EffWeaponResistance, read only; Combat
		# Chat 95)
		if weapon == null or weapon.plus == 0:
			dmg = 0
		elif weapon.plus < 3:
			dmg >>= 1
	if target.has_affect(CURSE_HALF_DAMAGE):
		dmg >>= 1       # Curse's 81 in the defender's condition 5 (cbtacts.pas CalcWeaponDamage, read only)
	if fire and target.has_affect(CURSE_FIRE_COLD) and save.is_valid():
		# Curse's 82 after 81 in condition 5 (Talonius' Curse effhndlr.pas EffFireColdResistance, read only): a fire
		# blow (Flame Tongue) draws a save vs spells; a made save clears the damage only where the spell being cast
		# allows a save, and between spells that is spell 0 (magic.pas clears it after each), whose byte reads 0 here:
		# half, saved or not (DOSBox: Combat Chat 118, the shambling mounds, draw 2074).
		save.call()
		dmg >>= 1
	return dmg


## "<NAME> TAKES n POINTS OF DAMAGE FROM FIRE" as the original words it.
## The words after the name are cut at 40 characters, as the original's line holds them (DOSBox at speed 6, Combat
## Chat 67: q20k's KOBOLD TAKES 9 POINTS OF DAMAGE FROM ELECTRICIT, and Combat Chat 65's lightning bolt film c65lb's
## TAKES 3 POINTS ... ELECTRICIT; ours printed the whole word).
static func damage_words(name: String, dmg: int, kind: int) -> String:
	var t := "TAKES 1 POINT OF DAMAGE" if dmg == 1 else "TAKES %d POINTS OF DAMAGE" % dmg
	match kind & ~MAGIC:
		FIRE:
			t += " FROM FIRE"
		COLD:
			t += " FROM COLD"
		ELECTRIC:
			t += " FROM ELECTRICITY"
		ACID:
			t += " FROM ACID"
		_:
			if kind == MAGIC:
				t += " FROM MAGIC"
	return "%s %s" % [name, t.left(40)]


## Does this item's name use word `word` (record bytes 47..49)?
static func has_word(it: GameItem, word: int) -> bool:
	for o in [0x2F, 0x30, 0x31]:
		if it.raw.size() > o and it.raw[o] == word:
			return true
	return false


## A readied item with this name word, or null.
static func readied_with(m: PartyMember, word: int) -> GameItem:
	for it in m.items:
		if it.readied and has_word(it, word):
			return it
	return null


## Does `attacker` (a vampire, 0x7E) shy away from `target`: a readied Mirror, or a readied
## Wooden Holy Symbol?
static func repels(attacker: PartyMember, target: PartyMember) -> bool:
	if not attacker.has_affect(0x7E):
		return false
	for it in target.items:
		if not it.readied:
			continue
		if has_word(it, WORD_MIRROR):
			return true
		if has_word(it, WORD_HOLY_SYMBOL) and it.raw.size() > 0x31 and it.raw[0x31] == WORD_WOODEN:
			return true
	return false


## The level the powers compare against: record 0x73 (a monster's hit dice; for characters
## the original keeps it at the highest class level).
static func level_of(m: PartyMember) -> int:
	var lvl := _raw(m, 0x73)
	if not m.is_monster:
		for c in 8:
			lvl = maxi(lvl, m.level_in(c))
	return lvl


# --- Disease (mummy rot) ---------------------------------------------------------------------

static func diseased(m: PartyMember) -> bool:
	return m.has_affect(DISEASE)


## A mummy's touch (0x57): nothing if already diseased; `months` is the 1d6 roll.
static func infect(m: PartyMember, months: int) -> bool:
	if m.has_affect(DISEASE):
		return false
	m.affects.append({"effect": DISEASE, "spell": 0, "minutes": DISEASE_MINUTES, "value": 0xFF})
	m.affects.append({"effect": ROT, "spell": 0, "minutes": ROT_MINUTES, "value": (months << 4) + 15})
	return true


## Whether the temple's CURE DISEASE is for `m` (0x4864: any effect of its table).
static func temple_cure_needed(m: PartyMember) -> bool:
	for e in CURES_DISEASE:
		if m.has_affect(e):
			return true
	return false


## The temple's Cure Disease (the camp spell is SpellCaster's 0x292A2): removes the table's effects; true if
## there was a disease.
static func cure_disease(m: PartyMember) -> bool:
	var keep: Array = []
	var had := false
	for a in m.affects:
		if int(a.effect) in CURES_DISEASE:
			had = had or int(a.effect) == DISEASE or int(a.effect) == ROT
		else:
			keep.append(a)
	m.affects = keep
	return had


## What happens when a disease's time runs out (GAME.OVR 0xFF56 / 0xFFF4); returns the
## lines to show, and whether the effect carries on (it is then given new time).
static func disease_expires(m: PartyMember, a: Dictionary, out: PackedStringArray) -> bool:
	match int(a.effect):
		DISEASE:
			a.minutes = int(a.minutes) + DISEASE_MINUTES
			if m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_UNCONSCIOUS, PartyMember.STATUS_DYING] \
					and m.hp < m.hp_max:
				m.hp += 1
				if m.status == PartyMember.STATUS_DYING:
					m.status = PartyMember.STATUS_UNCONSCIOUS
			return true
		ROT:
			out.append("%s ROTS..." % m.name)
			if m.stats.size() > 5:
				m.stats[5] = maxi(m.stats[5] - 2, 3)
				if m.raw.size() > 0x15:
					m.raw[0x15] = m.stats[5]
			if (int(a.value) >> 4) > 1:
				a.value = int(a.value) - 0x10
				a.minutes = int(a.minutes) + ROT_MINUTES
				return true
			if not m.status in [PartyMember.STATUS_DEAD, STONED, GONE]:
				out.append("%s DIES ROTS AWAY" % m.name)
				m.status = GONE
				m.hp = 0
			return false
	return false


## Spell damage of an element (FIRE, COLD, ELECTRIC...) after the target's standing effects.
static func element_damage(target: PartyMember, element: int, dmg: int) -> int:
	if (element & FIRE) and (target.has_affect(0x70) or target.has_affect(SB_IMMUNE_FIRE)):
		return 0
	if (element & COLD) and target.has_affect(0x6E):
		return 0
	if (element & ELECTRIC) and target.has_affect(0x5B):
		return 0
	if (element & ELECTRIC) and target.has_affect(CURSE_IMMUNE_ELECTRIC):
		return 0
	if (element & COLD) and target.has_affect(0x76):
		dmg /= 2
	if (element & ELECTRIC) and target.has_affect(0x72):
		dmg /= 2
	if (element & FIRE) and target.has_affect(0x5D):
		dmg /= 2
	return dmg


## Curse's 113 (the efreeti; held as OWN + 113): each die takes one off the damage, a byte, and a damage below the
## dice count is raised to it (Talonius' Curse effhndlr.pas EffFireDamageReduction, read only; Pool's 0x71 below leaves
## a damage already under the count alone).
static func curse_fire_reduce(dmg: int, dice: int) -> int:
	for k in dice:
		dmg = (dmg - 1) & 0xFF
		if dmg < dice:
			dmg = dice
	return dmg


## Fire after an efreeti's 0x71: one less a die, never below one a die (GAME.OVR 0x11683).
static func efreeti_fire(target: PartyMember, element: int, dmg: int, dice: int) -> int:
	if (element & FIRE) and target.has_affect(0x71):
		for k in dice:
			dmg = maxi(dmg - 1, dice)
	return dmg
