class_name PrintWrap
extends RefCounted
## The original's text printer's layout (START.EXE 0x77F8; main chat 106, DOSBox): a string is cut into
## chunks and a chunk that doesn't fit the row goes whole to the next one. From index i: the characters of
## SEPARATORS (DS:0xD16: ! , - . : ; ?) at i, then the run up to a space or a separator, that space or
## separator included, then (after a separator) the separators after it, but never the string's last
## character (`j + 1 < L`). So the space after a word must fit too (a word ends at column 37 at most unless
## punctuation or the string's end follows it), and a closing quote after a full stop is a chunk of its own:
## Rolf's "...MOST IMPORTANT BUILDING." with "'" alone on the next row; the clerk's "...YOUR REWARD." the
## same. At a new row the spaces at i are skipped (0x77A4). Ours had wrapped whole words at 38 columns:
## 314 of the game's 1390 PRINT_CLEAR texts broke their rows elsewhere.
## A message is one string here; the original prints each PRINT's string apart, so at the seam between two
## PRINTs a row may break one chunk differently: so `lines` takes the seams (main chat 197, DOSBox: the Pit's "A SLIGHT
## TANG OF LEMON IS IN THE AIR.  " fills its row, its last space is never skipped and prints on the next row, then
## "ALIAS SAYS," from column 2). A row filled to the last column moves the cursor to the next row (the printer's end: Talonius' Pool v1.3 and Curse textrend.pas
## DisplayMessageWindow, read only), so a PRINT_RETURN after it leaves a blank row (main chat 197, DOSBox: the Pit's
## "ALIAS AND HER COMPANION AS DRAGONBAIT.", 38 columns, then a blank row; check 725).

const SEPARATORS := "!,-.:;?"


## `s` laid out `width` columns wide, as rows (trailing spaces cut); "\n" starts a new row (PRINT_RETURN). `seams`: where
## in `s` a new PRINT's string begins (EclVM.seams_of): the original prints each string apart, carrying the cursor, so
## the rules on a string's last character and on a row filled to its end apply per string.
static func lines(s: String, width: int, seams: PackedInt32Array = PackedInt32Array()) -> PackedStringArray:
	var out: Array = []
	var row := ""
	var at := 0
	var paras := s.split("\n")
	for k in paras.size():
		var para: String = paras[k]
		var cuts: Array = [0]
		for p in seams:
			if p > at and p < at + para.length():
				cuts.append(p - at)
		cuts.append(para.length())
		for c in cuts.size() - 1:
			if row.length() >= width:
				# The last string filled the row: the printer's end moved the cursor to the next one.
				out.append(row.rstrip(" "))
				row = ""
			row = _string(para.substr(cuts[c], cuts[c + 1] - cuts[c]), width, row, out)
		if k + 1 < paras.size():
			if row.length() >= width:
				out.append(row.rstrip(" "))
				row = ""
			out.append(row.rstrip(" "))
			row = ""
		at += para.length() + 1
	out.append(row.rstrip(" "))
	return PackedStringArray(out)


## One string printed from the cursor (`row`: the current row as printed so far); full rows go to `out`; returns the row.
static func _string(s: String, width: int, row: String, out: Array) -> String:
	var n := s.length()
	var i := 0
	while i < n:
		var j := i
		while j < n - 1 and SEPARATORS.contains(s[j]):
			j += 1
		while j < n - 1 and not SEPARATORS.contains(s[j]) and s[j] != " ":
			j += 1
		if s[j] != " ":
			while j + 1 < n - 1 and SEPARATORS.contains(s[j + 1]):
				j += 1
		if row.length() + (j - i) >= width:
			if row.length() == 0:
				# A chunk wider than the box (none in Pool's texts): cut it at the edge.
				out.append(s.substr(i, width))
				i += width
				continue
			out.append(row.rstrip(" "))
			row = ""
			while i < n - 1 and s[i] == " ":
				i += 1
			continue
		row += s.substr(i, j - i + 1)
		i = j + 1
	return row
