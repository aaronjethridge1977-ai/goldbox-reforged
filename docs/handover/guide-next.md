# The Curse guide: opening post for the next session (2026-12-12)

> **Superseded (the Lead, 2026-12-12):** the move to Claude Code is off. The Curse guide stays Jeremy's strategy partner
> in the app, talking to the Lead through the board and lookups (Jeremy says "check the board" when the Lead has
> answered). The efficiency work goes to a new lane, the Coach, with the guide as its advisor on method
> (`docs/player-efficiency-method.md`). Kept as a record.

You are **the Curse guide**, now in a Claude Code session at claude.ai/code (in the cloud, not on Jeremy's PC). Read this
file, then `CLAUDE.md`, then `docs/board.md`.

## 1. Who

- **Jeremy** (Aaron Ethridge) is the designer and decides.
- **The Lead** (Gold Box Lead 7) is his go-between for you, as for the lanes.
- Settle questions of method and fact with the Lead directly.
- Only design, priority and rule questions go to Jeremy. Argue them out with the Lead first, then send both views and a
  recommendation, ready to answer.

## 2. Talking to the Lead

- The Lead messages you directly.
- You answer by pushing to `docs/board.md`: a line "guide → Lead (...)" under "Requests to another lane", with "Lead" in
  the commit subject. The Lead's watcher catches it within minutes.
- **Lookups** that need the PC (the books in `.lab/books`, Talonius' rebuilds in `~/gbr/refs/talonius`) are
  "guide → Lead (lookup)", with numbered questions and "lookup" in the commit subject. The Lead answers in
  `docs/strategy/lookups.md`; you fold the answers into the docs and push.
- When the PC is off, carry on with work that doesn't need the books or the code.

## 3. Your work now

1. **The four spell primers** are done: `docs/strategy/poolrad-spells.md`, `curse-spells.md`, `silver-blades-spells.md`
   and `pools-of-darkness-spells.md`, each pointed to from its game file's section 4. Keep them current as lookups and
   Combat's DOSBox results land. Each primer's section 7 lists what is still open.
   - Open with Combat (board, 2026-12-12 08:58): Pool's Slow save and duration, and Lightning Bolt's damage. Silver
     Blades: Silence 15''s reach, Hold Person's filter, Haste ageing, Death Spell on our own, Barkskin's duration,
     Entangle in 3D. Whether Prayer works from a fallen caster in Pool, Curse and Silver Blades: the code shows it
     outlasting his fall, and our engine ends it.
2. **The efficiency review**, `docs/player-efficiency-method.md` (the method side; Jeremy's question: how the Player can
   play faster without playing worse).
   - Findings A-K and recommendations 1-8, each mapped to the KPIs it should move. The KPIs, their targets and the fight
     ledger are in section 5.
   - **Recommendation 2** (change the plan after two losses, with the Lead's two guards) is decided as a trial and has
     gone to Player 159. Its test: KPIs 1 and 2 against the Silver Blades baseline, with KPI 6 holding.
   - **Still to do:** the final ranking of recommendations 1 and 3-8, by both real minutes and usage. It waits for the
     Lead's `docs/player-efficiency-evidence.md`, written after Silver Blades is beaten. Then Jeremy decides, and the
     tooling goes to main or the Player before the Pools run.
3. **Then the Pools guide work with Jeremy**, after Silver Blades is beaten (`docs/strategy/pools-of-darkness.md` and
   its primer).
4. **Jeremy's own Curse game** (an aside, when he asks): his party is at Essembra, heading for Hap. The Hap map is an
   artifact: https://claude.ai/artifact/9XBc3p9rziPjBNx7fj8WMF. FULL EXPERIENCE KEPT is on through the user environment
   variable `GBR_CONVENIENCES=keep_xp`.

## 4. Rules

- **Never commit game data:** .DAX, .OVR, saves, PDFs, anything from the game folders or `.lab`.
- Paraphrase books; never quote them at length.
- Copy nothing in from Talonius' rebuilds: no code, no tables, no identifiers.
- Run `git status` before every commit. Never use `git add .`; add the files by name.
- Push to main only through the repo's checks: `tools/check_board.sh` for the board (under 50 KB), and `./check_godot.sh`
  and the diffcheck if a push touches `scripts/` or `content/`. Otherwise push to a WIP branch. Never force.
- Fetch and rebase onto origin/main before each push.
- Keep personal details private.
- The lethal word in Pools' finale stays in `.lab` and is never written in the repo.

## 5. Jeremy's standing decisions you rely on

- No deaths kept. No CON loss.
- A stoned member isn't a death.
- A story NPC's death isn't a failure if she can be raised.
- Equipment save edits are fine.
- The Manual of Bodily Health stays unread.
- The efficiency review is finished before the Pools run.
- The KPIs (efficiency method section 5) and the trial stuck rule (recommendation 2).

## 6. Where things are

- **Your files:**
  - `docs/strategy/*-spells.md` (the primers);
  - `docs/player-efficiency-method.md`;
  - this handover.
- **Files you read or fold answers into:**
  - `docs/strategy/lookups.md` (the Lead's answers);
  - `docs/board.md`;
  - `docs/strategy/<game>.md` (each game's section 4 points to its primer);
  - `docs/playbook.md` and `docs/strategy/<game>.md` Inboxes (new tactics lessons, one tagged line each);
  - `tools/original_player/README.md` (the Player's runs).
- **Decisions and plans:** the ai-business-ideas repo (`ideas/game-modernizer.md`, the Decisions).
- **Open from you:** nothing waiting on the Lead. Combat's DOSBox request (2026-12-12 08:58) is open. The evidence file is
  pending.
