# 1.0.3 checklist: the "what's new" window (PC + laptop)

Plan: plans/patch-103-plan.md (approved 2026-12-01). 1.0.3 = the tested
1.0.2 plus a small window on the main menu. Everything new is a **guess**
until this run. Logs: `local\m7-logs\m7-103-<pc|laptop>-<n>.log`; copy
Launch.log after every quit. No clock times needed.

Each PC tests one way of closing the window, so nothing has to be reset
(no config file is touched by hand).

## Part 0: build and install
- [ ] 1. **PC, build** (cmd, from `Artifact5`):
  ```
  powershell.exe -NonInteractive -ExecutionPolicy Unrestricted -File "mod\.scripts\build.ps1" -srcDirectory "%CD%\mod" -sdkPath "D:\SteamLibrary\steamapps\common\XCOM 2 War of the Chosen SDK" -gamePath "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen" -config default
  ```
  If it fails, paste me the output and stop.
- [ ] 2. **Package:**
  ```
  python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.3
  ```
- [ ] 3. **Laptop:** delete its `Mods\X2TacticalCoop`, unzip the 1.0.3 zip.

## Part 1: the window (both PCs)
- [ ] 1. Start the game. The main menu's row reads **CO-OP (v1.0.3)**, and
  just above it, centred over CO-OP, a small window in the game's panel
  style (third layout, after Kc's marked-up m7-103-notice-2.png):
  ```
      Version 1.0.3  [X]
     - Partner drop fixed
  - Rejoin while loading fixed
             ...
      [DON'T SHOW AGAIN]
  ```
  About 40% narrower than before; text centred; the square X in the
  top-right corner, beside the title; DON'T SHOW AGAIN centred along the
  bottom. No READ MORE.
  📷 `m7-103-window.png` (PC). Note anything cut off, overlapping or in
  the wrong place, and whether the X and DON'T SHOW AGAIN light up under
  the mouse.
- [ ] 2. **The menu still works with it open:** open Options and back out;
  open LOAD GAME and back out; click CO-OP (the join screen opens; CANCEL).
  Is the window still there, and in place, after each?

**Rebuild 2 (2026-12-01, after Kc's report that X and DON'T SHOW AGAIN
didn't last past a restart):** the saved values now go to a file the mod
doesn't ship (X2TacticalCoop_NullConfig.ini, written to your config folder
on the first click); the window shows only on the **first** main menu of
each launch, and it appears only once the CO-OP button has settled (no
jumping, no stop at the left edge). Repeat Parts 0-2 with this build. The
first launch of rebuild 2 shows the window again on both PCs (the old
saved values were in the old file); that's expected.

Extra check for rebuild 2:
- [ ] Open and close the CO-OP join screen with the window up: it stays
  put.
- [ ] Play nothing; start a Skirmish and quit back to the main menu: the
  window doesn't come back that launch.

## Part 2: closing it
- [ ] 1. **PC: X.** The window goes. Quit and start again: it **doesn't**
  come back. Log `m7-103-pc-1.log` (the first launch) is the one to keep.
- [ ] 2. **Laptop: DON'T SHOW AGAIN.** The window goes. Quit and start
  again: it doesn't come back. Log `m7-103-laptop-1.log`.

## Part 3: co-op still works (short)
- [ ] 1. **PC:** a small Skirmish, HOST BY IP. **Laptop:** JOIN BY IP. Give
  it 2 soldiers; one action each; LEAVE and rejoin once.
- [ ] 2. **PC** quits to the main menu: the laptop shows HOST DISCONNECTED;
  click it. Neither main menu shows the window now.
- [ ] 3. **Quit both.** Logs `m7-103-pc-2.log`, `m7-103-laptop-2.log`.

## What I'll look for
| Check | Lines |
|---|---|
| Version | `version 1.0.3` on both |
| Window | `Coop notes: shown for version 1.0.3` on the first launch |
| X | PC: `Coop notes: closed (X); version 1.0.3 marked as seen`; next launch `Coop notes: not shown (never show=False, last closed=1.0.3 ...)` |
| DON'T SHOW AGAIN | L: `DON'T SHOW AGAIN clicked`; next launch `not shown (never show=True ...)` |
| Co-op | join, LEAVE, rejoin and host-leaves lines as in the 1.0.2 run |
| Errors | no X2TC errors, no `Accessed None` naming X2TC, no crash |

## After the test
If it passes, you upload **1.0.3** to item 3847962847 with the Change Note
from release/update-notes-1.0.3.md, and update the description's "What's
new" block and release/known-issues.md. Then start the game once from the
Workshop copy; I check the log names
`workshop\content\268500\3847962847` and version 1.0.3.
