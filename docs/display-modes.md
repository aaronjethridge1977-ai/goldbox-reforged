# Display adapters and sound devices offered by each game's setup

Survey, 2026-12-19. For each game the saved configuration file was removed from a copy and the game was run in
DOSBox Staging 0.83 (headless, own X display); the menus were read from screenshots. Menu order is as on screen.
Lab: `/home/aaron/gbr/player_lab/coach3/c24/modes/<short name>/` (screenshots in `_work/`).

| Game | Folder | Setup program or first-run prompt | Display adapters offered | Sound devices offered | How seen | Note |
|---|---|---|---|---|---|---|
| Pool of Radiance | `POOLRAD/` (nested in the GOG folder) | None in the GOG files: `START.EXE` with no `POOL.CFG` only prints "Please insert startup disk." (the original `INSTALL` floppy, not shipped, wrote the file). Removed: `POOL.CFG` | CGA, EGA, Tandy (C, E, T in line 1 of `POOL.CFG`) | PC speaker, Tandy, Silent (P, T, S in line 2) | Manual/readme text (Quick Reference Card "Configuration File" and "Installation Menu"); DOSBox screen reached only the "insert startup disk" message | The install menu itself could not be reached. The card lists TGA (Tandy 16 colour) and EGA; no VGA, no AdLib. Talonius' source confirms START has no setup of its own (its `POOLCFG` is an addition) |
| Curse of the Azure Bonds | root | `START.EXE` asks on first run. Removed: `CURSE.CFG` | CGA, EGA, Tandy | PC, Tandy 1000, Silent | Screen in DOSBox | Graphics prompt first, then sound. `INSTALL.BAT` is only a file-copy script. No AdLib. Pool's card letters match (C/E/T, P/T/S) |
| Secret of the Silver Blades | root | `START.EXE` asks on first run. Removed: `BLADES.CFG` | CGA, EGA, Tandy | AdLib, Tandy 1000, PC speaker, Silent | Screen in DOSBox | Card says VGA users enter the EGA number (2) |
| Pools of Darkness | root | `START.BAT` runs `STARTUP.EXE`, which asks, then `CONTROL.EXE`. Removed: `POOL4.CFG` | EGA, Tandy, VGA | Sound Blaster, AdLib, Tandy 1000 EX/TX/SX/HX, Tandy 1000 SL/TL, PC, Silent | Screen in DOSBox | Sound asked first, then graphics. First game with a VGA entry and Sound Blaster; drivers `EGA.DRV`, `TGA.DRV`, `VGA.DRV`; no CGA |
| Gateway to the Savage Frontier | root | `GO.BAT` (`sblaster`, `game UseStart`): `GAME.EXE` asks graphics then save path; `START1.EXE` asks sound. Removed: `GAME.CFG` | CGA, EGA, Tandy 1000, VGA | PC, Tandy 1000 EX/TX, Tandy 1000 SL/TL, AdLib, Sound Blaster, None | Screen in DOSBox | Via `GO.BAT` the sound prompt did not appear (graphics, then "PATH FOR SAVE DATA"); the sound menu was read by running `START1.EXE` directly (it then exited to DOS). Only game besides DQK with both CGA and VGA; no write-through of `GAME.CFG` seen |
| Treasures of the Savage Frontier | root | `START.BAT` runs `STARTUP.EXE`, then `CONTROL.EXE`. Removed: `TREASURE.CFG` | EGA, Tandy, VGA | Sound Blaster, AdLib, Tandy 1000 EX/TX/SX/HX, Tandy 1000 SL/TL, PC, Silent | Screen in DOSBox | Same prompts and order as Pools of Darkness (sound first, then graphics) |
| Champions of Krynn | root | `START.EXE` asks on first run. Removed: `KRYNN.CFG` | CGA, EGA, Tandy | C/MS, Roland LAPC, AdLib, Tandy 1000, PC, Silent | Screen in DOSBox | Only game offering Roland LAPC (MT-32 family) in the START menu; also C/MS (Creative Music System) |
| Death Knights of Krynn | root | `START.EXE` asks on first run. Removed: `DKK.CFG` | CGA, EGA, Tandy | C/MS, AdLib, Tandy 1000, PC, Silent | Screen in DOSBox | Like Champions without Roland |
| The Dark Queen of Krynn | root (`DISK1/` holds the data and the config) | `INSTALL.EXE` (the GOG launcher's "Game DOS Settings"; MicroMagic installer v1.1): Yes, then video mode, then sound devices. Removed: `DISK1/DQK.CFG` | VGA (256 colours), EGA (16 colours), Tandy 16 Color | PC Speaker; Tandy 3-Voice + speaker effects; AdLib music + PC speaker effects; Sound Blaster music and effects; Roland MT-32 + PC speaker effects; MT-32 music + Sound Blaster effects; None (silent) | Screen in DOSBox | Different engine and installer (boxed dialogs, music+effects pairs). Launcher passes `SB220 SI7 RB330` to `DQK.EXE`. No CGA. Recommended marks (*): VGA, EGA; PC speaker, AdLib, Sound Blaster, None |

## Summary

- No game offers Hercules, MCGA or composite as a choice. VGA runs through the EGA entry in the games before Pools of Darkness.
- CGA appears in Pool, Curse, Silver Blades, Champions, Death Knights and Gateway. It is gone from Pools of Darkness, Treasures and Dark Queen.
- VGA appears only in Pools of Darkness, Gateway, Treasures and Dark Queen.
- Tandy is in every game.
- Pool's installer could not be seen (it was on a floppy not in the GOG files); its row is from the manual text.
