# 1.0.19 run: no "OPPONENT LEFT" box, no "disconnected" line at mission end (PC host + laptop partner, by IP)

plans/patch-1019-plan.md. Use your hard save. Report each item **Pass / Fail / Not run**, plus
one line for anything not Pass.

## Setup
1. Build in VS Code (Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
   Then package, from the Artifact5 folder:
   `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.19`
2. Copy `local\release\X2TacticalCoop-1.0.19.zip` to the laptop and unzip it over the old
   X2TacticalCoop folder. (The .sha256.txt is optional; `--force` repackages the same version.)
3. Same mods on both, launch both clean. Version shows 1.0.19 on both.

## A. Mission end (laptop)
1. PC: load the hard save, HOST BY IP. Laptop: JOIN BY IP. Finish the mission.
   → No "disconnected from the host" line at any point near the end (y/n).
2. Summary → MAIN MENU. → The room with the mission panel, and **no** "OPPONENT LEFT" box
   (y/n). LEAVE → plain main menu, still no box (y/n).

## B. Host lost mid-mission (laptop)
1. Join again. PC: quit the game during the mission.
2. Laptop: the mod's own "CO-OP: HOST DISCONNECTED" box shows (y/n) → its button →
   the room, and **no** "OPPONENT LEFT" box (y/n).

## C. Partner leaves (PC)
1. Relaunch the PC, host again; laptop joins, then Co-op → LEAVE.
2. PC: finish or quit to the main menu. → No "OPPONENT LEFT" box on the PC (y/n).

## Report
- Item results.
- Logs: `local\m8-logs\m8-1019-pc-1.log` (save before relaunching in B), `m8-1019-pc-2.log`,
  and `m8-1019-laptop.log`.

## What I'll check in the logs
- `Coop cleanup: the game's "OPPONENT LEFT" message removed (...)` at each session end
  where one had been queued.
- A1: `connection closed` with no `Coop status: disconnected from the host` after
  `the replay passed the end-of-battle frame`.
- No script warnings or Accessed None.
