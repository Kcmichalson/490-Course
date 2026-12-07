# 1.0.9 run: PC host + laptop partner

The three 1.0.9 fixes (plans/patch-109-plan.md), then what the 1.0.8 run didn't
reach (checklists/patch-108-run.md steps 4-12). Keep the laptop plugged in: it
fell up to 29.5 s behind late in the 1.0.8 run. I record the game build ID when I
read the logs.

## Setup
1. `python -I tools\check_unrealscript.py` → `problems: 0`.
2. Build (VS Code: Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
3. Package: `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.9`,
   copy the zip to the laptop and unzip it over the old X2TacticalCoop folder.
4. Same mods as the 1.0.8 run (the 50 dummy mods on both, Fair Lost Targeting
   off). Launch both clean through the launcher.

## Instance 1: a new Skirmish (the squad starts concealed)
Host by IP, give 3 soldiers to P2, join from the laptop. Version shows 1.0.9.

**A. Follow cam while concealed (fix 1).** Before anyone shoots:
- FOLLOW CAM `[ON]`: move a P1 soldier and a P2 soldier → each camera follows.
- Co-op → FOLLOW CAM `[OFF]` on both. Move a P1 soldier (PC) and a P2 soldier
  (laptop). Pass: neither camera follows your own move. The partner's move may
  pan to the soldier once, then the camera stays put.
- After concealment breaks, with `[OFF]`: allied moves still don't follow; an
  enemy move still pans. Back to `[ON]`: allied moves follow again.

**B. Last action on a move (fix 2).** Laptop: spend a P2 soldier's last action
on a move.
- If another P2 soldier can act: the laptop moves to it, with its path.
- When no P2 soldier can act: no yellow path and no blue tile marker after the
  move ends. Clicking the ground doesn't move it.
- Next XCOM turn: the path and marker come back on a P2 soldier.

**C. From the 1.0.8 run, not reached yet:**
- Hack with a Specialist (hack screen, pick a reward, result shows).
- PC: one of **your own** soldiers loots or opens a door as normal.
- Laptop, P2 soldier with a grenade or rocket: (a) aim at an enemy, click
  once, then roll the wheel right away; (b) next time, roll the wheel one notch
  while aiming, then click. Tell me which enemy you aimed at and what got hit.
- EXPERIMENTAL FIXES → "Partner: simultaneous soldier moves" off: two P2 moves
  one after the other both play, the second after the first. Back on.
- PC: END TURN while a P2 soldier still has actions → the "partner has
  remaining actions" prompt appears.
- Laptop: Co-op → LEAVE, then JOIN BY IP again → replays, catches up, P2
  still owns its soldiers and can move one.
- Finish or evac: the laptop shows the mission summary with MAIN MENU.

**Save logs:** `local\m7-logs\m7-109-pc-1.log` and `m7-109-laptop-1.log`.

## Instance 2: mismatch, then the old save
As steps 11 and 12 of checklists/patch-108-run.md (save
`m7-109-laptop-2-mismatch.log` before relaunching), then
`m7-109-pc-2.log` and `m7-109-laptop-2.log`.

## What I'll check in the logs
- A: `Coop watcher: follow cam off: removed the game's own follow camera` for
  your OFF moves while concealed; none for enemy moves.
- B: `Coop follower: unit N can't act; path hidden`, and no `move state` line
  with `AP=0` and `hidden=False`.
- Log size: `move state` lines only when something changes.
- C: as in checklists/patch-108-run.md ("What I'll check in the logs").
