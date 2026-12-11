# 1.0.18 run: camera stays on your selection, room without the image (PC host + laptop partner, by IP)

plans/patch-1018-plan.md. Use your hard save. Report each item **Pass / Fail / Not run**, plus
one line for anything not Pass.

## Setup
1. Build in VS Code (Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
   Then package, from the Artifact5 folder:
   `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.18`
2. Copy `local\release\X2TacticalCoop-1.0.18.zip` to the laptop and unzip it over the old
   X2TacticalCoop folder. (The .sha256.txt is optional; `--force` repackages the same version.)
3. Same mods on both, launch both clean. Version shows 1.0.18 on both.
4. Keep the laptop's Co-op → FIXES → "Camera: skip following own moves" **off**, as in the
   last run (it showed the tug).

## A. Room (laptop)
1. CO-OP. → No image; header, "Waiting for the host", buttons in a shorter panel; nothing
   overlapping (y/n). Screenshot it.

## B. Camera (laptop, your soldiers)
1. PC: load the hard save, HOST BY IP. Laptop: JOIN BY IP.
2. Move a soldier, then press Tab **at once**. → The camera stays on the new soldier; no
   pull back to the moving one (y/n). Repeat 3 times (y/n each).
3. Move a soldier and **wait** for the camera to start following, then Tab.
   → The camera stops following and goes to the new soldier (y/n).
4. Move a soldier and don't Tab. → The camera follows it as before (y/n).
5. PC moves one of its soldiers. → The laptop's camera still follows the PC's move (y/n).
6. Laptop: a moving attack if you have one (e.g. a sword strike). → Followed as before (y/n).
7. PC (host), its own soldiers: move one, then Tab at once. → No pull back on the PC either (y/n).

## C. Mission end (laptop)
1. Finish the mission. On the summary, click around a few times.
   → No "disconnected from the host" and no "click ignored" line on the screen (y/n).
2. MAIN MENU → the room with the mission panel, as in 1.0.17 (y/n).

## Report
- Item results; screenshot `local\m8-logs\m8-1018-room.png` (A1).
- Logs: `local\m8-logs\m8-1018-pc.log` and `m8-1018-laptop.log` (save each right after quitting).

## What I'll check in the logs
- B2: `camera: own move of unit N not followed (unit M selected)`.
- B3: `camera: stopped following unit N (unit M selected)`.
- C1: `connection closed` logged, but no `Coop status: disconnected from the host` after
  `Coop mission end (guest): shown`.
- No script warnings or Accessed None.
