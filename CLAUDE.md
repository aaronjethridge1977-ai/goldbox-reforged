# Notes for Claude

- **Never commit game data.** No .DAX, .OVR, saves, PDFs or anything from the "Pool of Radiance" folder. `.gitignore` covers these; check `git status` before every commit.
- Engine: **Godot 4.7, GDScript**, Compatibility renderer; desktop builds (Windows first, then Mac and Linux); no web build in Stage 1 (2026-11-15).
- Target: **DOS Pool of Radiance**. Reproduce the original faithfully; additions are QoL only (automap, quest tracker, quick save, mouse) unless Jeremy says otherwise.
- Reference projects (ssi-engine, Curse of the Azure Bonds port) are GPL: use them as format documentation only, don't copy code.
- **Talonius' source reconstructions** (github.com/talonius, released 2026-11-08; Jeremy approved 2026-11-27 21:51, Gold Box Methods 9): byte-for-byte Turbo Pascal rebuilds of Pool (`bc-pool-of-radiance`), Curse, Silver Blades and Pools of Darkness, cloned in `~/gbr/refs/talonius/` (outside this repo: never a submodule, never copied in). **No licence and derived from SSI's code:** read them to learn rules and formats only, write our own code, **copy nothing** (no code, no tables pasted, no identifiers carried over), as with Simeon Pilgrim's Curse. For Pool, optional: where a lane reads GAME.OVR for a rule, `bc-pool-of-radiance`'s v1.3 tag (before its expansions) may answer faster; check every answer in DOSBox as usual. See ai-business-ideas `research/gold-box-prior-art.md`, "Source reconstructions".
- The roadmap and decisions live in the `ai-business-ideas` repo: `plans/game-modernizer-roadmap.md` and `ideas/game-modernizer.md`.
- Jeremy works one step at a time: finish a step, show the result, then move on.
- Use tabs for GDScript indentation; keep files LF.
- Keep content (maps, encounters, text, scripts) separate from the engine: loaded as data, so other Gold Box games and later converted modules are just content packs. Order of work: Pool of Radiance first, then its series, then other Gold Box series, then modules.

## Working as a team (from 2026-11-14)

Several chats work on this repo at once. Jeremy is the designer and decides; the chats build.

- **Lanes and ownership:** `docs/board.md` lists each lane, the chat in it and the files it owns. Change only
  your lane's files. Need a change in another lane's files? Put a request on the board instead.
- **Shared core:** `scripts/main.gd` and `scripts/ecl_vm.gd` belong to the main lane. The side lane may make
  small, contained changes there and says so on the board in the same push.
- **The board:** read `docs/board.md` when you start and after every pull; update it before you push (what
  you're on, requests, findings that matter to other lanes). It replaces Jeremy relaying messages by hand.
- **Before every push:** `git fetch` and rebase onto origin/main; `./check_godot.sh`; if the push touches `scripts/`
  or `content/`, `~/gbr/checks/diffcheck.sh <your repo or worktree>` (the differential checks; ~20 minutes in full with three
  lanes on the PC; it prints its run time; it must exit 0: any check failing that isn't in `~/gbr/checks/known_failures.txt`, or any `INVALID`, blocks the push until
  fixed, or the difference is explained on the board to design for Jeremy to accept; see `~/gbr/checks/README.md`). **Methods 10 (2026-11-28 12:44):** diffcheck runs every **sealed** check from
  its folder (a check is sealed when its folder holds a `SEALED` file; no hand-kept list), grouped by game; a push runs
  the fast set (`--fast`: the checks for the files it touches plus a fixed core), and the Lead's watcher runs the full
  set after every push to origin/main and on a failure the Lead sends it to the pushing lane; a release runs the full set (main builds
  this after 0.1.9; until then, the full list as now); after any change to
  `scripts/dev/bot.gd`, `refcheck.sh` (3:11 and 5:5 must not drop); `tools/check_board.sh` (fails when docs/board.md
  is 50 KB or more: archive answered requests to docs/board-archive.md); `git status` (no game data, no saves).
- **WIP branches (Methods 8):** after every finished item, push it to your lane's WIP branch
  (`git push origin HEAD:wip/<lane>-<run number>`, a fresh branch each run, so a rebase never needs a force push):
  an outage loses at most one item; after a rebase the WIP branch refuses the new history: push to a new suffix
  (`wip/main-70b`), never force. origin/main still takes only gated pushes.
- **Godot `.uid` files:** commit a new script's or scene's `.uid` together with it.
- **Tactics lessons:** add each new lesson to the Inbox at the end of `docs/playbook.md` (Gold Box) or
  `docs/strategy/<game>.md` (one game), one line with its tag (*seen* / *code* / *book* / *players* / *Jeremy*) and
  where it was learnt; don't edit the sections. The Lead folds the Inboxes in daily (Jeremy, Gold Box Guide 1, 2026-11-20).
- **Ending a chat:** board updated, repos pushed, lab archive saved, a dated entry at the top of ai-business-ideas `plans/chat-log.md`,
  and the next chat's opening post. **The chat-log entry is about five lines** (Methods 10): what landed; the commits;
  differences found (kind, main path or new area); the weekly usage % at the end (the Lead ranks each run's own
  tokens in the evening summary: with lanes in parallel, the weekly % isn't one run's); next. Detail goes in commit messages and the lane's docs. Routine opening posts don't ask for a review first. A chat that ends mid-task leaves the task on the board as open.
- **Evidence behind a decision** (Methods 10): a film or a save cited for a ruling names its frame or byte, and is
  confirmed by a second look (another frame, another run, or the reconstruction's routine) before it goes to Jeremy, the
  Lead or the Decisions (Q41 went to Jeremy on a misread film).
- **Questions for Jeremy:** design and priority questions go to him directly; keep them few and ready to answer
  (options and a recommendation). Everything else, decide within your lane and log it.
