# 1.0.13 run: four separate checks in one session

plans/patch-1013-plan.md. Each part tests different code, so they don't affect each
other. 1.0.13 includes 1.0.9-1.0.12, so checklists/patch-109.md, patch-1010.md,
patch-1011.md and patch-1012.md can be run on this build too. Verbose log is on by
default in this build (leave it on). I record the game build ID when I read the logs.

## Setup
1. `python -I tools\check_unrealscript.py` → `problems: 0`.
2. Build, package with `--version 1.0.13`, copy to the other PC.
3. Both launched clean through the launcher, same mods. Version shows 1.0.13.
4. Host: a campaign mission that **starts concealed** (most do), ownership on (give
   the partner at least one soldier).

## A. The battle's multiplayer flag (logging only)
1. Host: CO-OP: HOST, partner joins. Nothing to click for this part.
   - Nothing changes on screen.

## B. Dropped-click messages (partner PC)
1. On the partner's turn, order one of the partner's soldiers to move, and **while it
   is still walking** click a new tile for the same soldier.
   - The top-right status shows `CO-OP: unit N is still moving: order not sent`.
     (Or `waiting for the host on unit N`, if the host hadn't played the first order
     yet; both are fine.)
2. During the **enemy turn**, left-click a tile or soldier on the partner PC.
   - Status shows `CO-OP: click ignored: it isn't XCOM's turn`.
3. If the partner falls behind (a long host action playing), click once then.
   - Status shows `CO-OP: click ignored: still playing the host's last actions`.
4. With the pause menu open, click: **no** new status line.

## C. Concealed own-move camera (both PCs)
1. Co-op dropdown: FOLLOW CAM **ON**. EXPERIMENTAL FIXES: turn on
   **Camera: skip following own moves**.
2. While the squad is still concealed, move one of **your own** soldiers on each PC.
   - The camera stays where you put it (no follow).
3. Still concealed, watch the **other** player move one of theirs.
   - The camera follows that move.
4. After the squad is revealed, repeat 2: still no follow on your own move.
5. A shot or a moving attack (e.g. a Ranger's Slash) by your own soldier still frames.

## D. Last mission capture (partner PC, logging only)
1. Finish the mission (win, or evac everyone).
2. On the partner's mission summary screen, note what it shows (name, objective,
   turns, enemies killed, wounded, killed, rating), or take a screenshot.
3. Click MAIN MENU as usual.

**Save logs:** `local\m7-logs\m7-1013-pc-1.log` (host) and `m7-1013-laptop-1.log`
(or `-friend-1`), plus the screenshot from D if taken.

## What I'll check in the logs
- A, both PCs: `Coop diagnostics (host started)` / `(guest follower installed)` with
  `battle data multiplayer=False` (or True). False means LWOTC could tell co-op from
  real multiplayer with that one flag (research/lwotc.md).
- B: `Coop status: unit N is still moving` after a `not sent: unit N is still
  animating` line; `Coop status: click ignored: ...` next to `left-click while input
  is off (input phase=..., behind=...)`.
- C: `Coop watcher: skip own moves: removed the game's own follow camera for unit N
  (StandardMove, concealed=True)` for own moves; `game's own follow camera kept` for
  partner moves.
- D, partner: `Coop last mission: captured <op name> (status 0, mission type
  found=True, the screen's own layout=single-player)`, then `text 0` to `text 17` and
  the enemies line, matching what the screen showed.
