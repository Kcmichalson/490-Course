# 1.0.2 checklist: stale-connection fix (PC host + laptop partner)

Plan: plans/patch-102-plan.md (approved 2026-12-01). What changed:
- **A (host, always on):** when a connection closes, the host decides one
  poll later (up to 1 s) whether the partner is really gone.
- **B (partner, switch on by default):** when HOST DISCONNECTED shows, the
  partner drops its connection at once instead of when you click the
  dialog. Switch: EXPERIMENTAL FIXES, **"Stability: partner drops the link
  when the host is lost"** (the third row under SAFE MODE, with the other
  "Stability" rows).

Everything is a **guess** until this run. No clock times needed: I read
them from the logs. Logs in `local\m7-logs\`, named
`m7-102-<pc|laptop>-<n>.log`; copy Launch.log after **every** quit.

## Part 0: build and install
- [ ] 1. **PC, build** (cmd, from `Artifact5`):
  ```
  powershell.exe -NonInteractive -ExecutionPolicy Unrestricted -File "mod\.scripts\build.ps1" -srcDirectory "%CD%\mod" -sdkPath "D:\SteamLibrary\steamapps\common\XCOM 2 War of the Chosen SDK" -gamePath "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen" -config default
  ```
  If it fails, paste me the output and stop.
- [ ] 2. **Package:**
  ```
  python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.2
  ```
- [ ] 3. **Laptop:** delete its `Mods\X2TacticalCoop`, unzip the 1.0.2 zip
  there. AML as in the 1.0.1 run (local copy ticked, Workshop unticked).
- [ ] 4. **Both:** the main menu reads **CO-OP (v1.0.2)**.
- [ ] 5. **Laptop, once in a mission:** EXPERIMENTAL FIXES shows the new
  row ticked.

## Run 1: the 12:01 case, B ON
- [ ] 1. **PC:** a small Skirmish, HOST BY IP. **Laptop:** JOIN BY IP; give
  it 2 soldiers; one action each.
- [ ] 2. **PC:** pause menu, quit to the main menu. **Laptop:** HOST
  DISCONNECTED appears. **Leave it open; don't click.**
- [ ] 3. **PC:** straight away, start another small Skirmish and HOST BY IP.
- [ ] 4. **Laptop:** now click the dialog, then JOIN BY IP. Give it 2
  soldiers.
- [ ] 5. **Play at least 2 minutes** (past the old 60 s timeout), both
  acting.
  - **Expected:** no "partner disconnected" at the top right of the PC;
    the laptop's actions keep going through.
- [ ] 6. **Quit both.** Logs `m7-102-pc-1.log`, `m7-102-laptop-1.log`.

## Run 2: the same, B OFF
- [ ] 1. Start both games again. Join as in Run 1, step 1.
- [ ] 2. **Laptop:** EXPERIMENTAL FIXES, **untick** "Stability: partner
  drops the link when the host is lost".
- [ ] 3. Steps 2-5 of Run 1 (PC quits, laptop leaves the dialog open, PC
  hosts again, laptop clicks and joins, play 2 minutes).
  - **Expected:** still no "partner disconnected" on the PC (A alone
    should handle it). Note anything odd.
- [ ] 4. **Quit both.** Logs `m7-102-pc-2.log`, `m7-102-laptop-2.log`.

## Run 3: short regression (B back ON: it resets every launch)
In one Skirmish, about 10 s between steps:
- [ ] 1. **LEAVE** on the laptop: no HOST DISCONNECTED on the laptop; the
  PC shows "partner disconnected" within about a second and can select
  every soldier.
- [ ] 2. **Rejoin:** the laptop's soldiers come back.
- [ ] 3. **Task Manager:** end the laptop's game while one of its actions
  plays. The PC is released within about 60 s (banner gone, End Turn
  works). Restart the laptop's game and rejoin.
- [ ] 4. **Host leaves:** the PC quits to the main menu. The laptop shows
  HOST DISCONNECTED; click it; main menu, no crash for 1 minute.
- [ ] 5. **Quit both.** Logs `m7-102-pc-3.log`, `m7-102-laptop-3.log`
  (plus `m7-102-laptop-3a.log` from the restart).

## What I'll look for
| Check | Lines |
|---|---|
| Version | `version 1.0.2` on both |
| Run 1 (B on) | L: `disconnected at once (host lost ...)` right after `WARNING: the host disconnected`; PC: no connection from the laptop's old port when hosting again; no `the partner is gone` until the end |
| Run 2 (B off) | PC: if a stale connection appears and times out, `an extra connection closed; the partner is still connected (connections=1)` and no `the partner is gone` |
| Leave, kill | PC: `the partner is gone` about 1 s after `connection closed`; `the partner can rejoin`; rejoin `sending history` |
| Host leaves | L: `WARNING: the host disconnected` and the dialog |
| Errors | no X2TC errors, no `Accessed None` naming X2TC, no crash |

## After the test
If it passes: I draft the Workshop change note (1.0.1 and 1.0.2 together,
**both players must update**), the "What's new" block and the known-issues
line; you re-upload item 3847962847.
