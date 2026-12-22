#!/bin/bash
# ftest.sh TAG [dqedit args]: slot I = slot F (Caergoth gate, before the dragons) edited; boot, journal word, walk S E W; grab
cd /home/aaron/gbr/player_lab
python3 p470/dqedit.py p470/saves/dq_F_gate3_470/SAVGAMF.QSV dqroot/SAVE/SAVGAMI.QSV "${@:2}"
cp p470/saves/dq_F_gate3_470/VAULTF.DAT dqroot/SAVE/VAULTI.DAT
timeout 100 p470/boot.sh I >/dev/null
DISPLAY=:97 python3 keys.py b wait=2 >/dev/null; python3 p470/jw.py | tail -1
python3 p470/go.py S SEWEWEW
DISPLAY=:97 python3 keys.py wait=2 grab=/home/aaron/gbr/player_lab/p470/ft_$1.png >/dev/null
tesseract p470/ft_$1.png - --psm 6 2>/dev/null | grep -E "[A-Z]{4,}" | head -8
