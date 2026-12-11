# 1.0.17 run: room restyle, shield choice, Tab, challenge pop-up (PC host + laptop partner, by IP)

plans/patch-1017-plan.md. Use your hard save. Report each item **Pass / Fail / Not run**, plus
one line for anything not Pass. Fill in the blanks (___).

## Setup
1. Build in VS Code (Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
   Then package, from the Artifact5 folder:
   `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.17`
2. Copy `local\release\X2TacticalCoop-1.0.17.zip` to the laptop and unzip it over the old
   X2TacticalCoop folder. (The .sha256.txt is optional; `--force` repackages the same version.)
3. Same mods on both, launch both clean. Version shows 1.0.17 on both.

## A. The room, first launch (laptop)
1. Click CO-OP. → No full-screen darkening; a see-through bordered panel in the middle,
   like Select Difficulty (y/n). Screenshot it.
2. → Shield turning in the panel, status text bigger than 1.0.16, buttons in one row,
   nothing overlapping (y/n each).
3. Click the shield twice (3 images in total). → Which one is the right shield: 1, 2, 3 or
   none? Screenshot any that's close.
4. Esc → plain main menu (y/n).

## B. Join and play
1. PC: load the hard save, HOST BY IP, 3 soldiers to P2. Laptop: JOIN BY IP from the room.
   → Joins as in 1.0.16 (y/n). Challenge scoring pop-up (should be no)?
2. Laptop, simultaneous moves: move a soldier, and while it walks press Tab.
   → Goes to the **next** P2 soldier, not back to the first (y/n). Repeat with the 2nd and
   3rd soldiers (y/n each).
3. Play 2 turns. → Nothing unusual (y/n).

## C. Leave and rejoin
1. Laptop: Co-op → LEAVE. → Lands in the room (y/n).
2. REJOIN LAST HOST. → Controls back; no challenge pop-up (y/n).
3. Laptop: Esc → pause menu → exit to the main menu (the game's own exit).
   → The main menu opens **into the room** (y/n).
4. REJOIN LAST HOST again, then finish the mission.

## D. The room after a mission (laptop)
1. Summary → MAIN MENU. → Room with the mission panel; **no** turning shield; the status
   text and one row of buttons **under** the mission panel, nothing overlapping (y/n).
   Screenshot it.
2. LEAVE → plain main menu, buttons work (y/n).

## Report
- Item results, the blanks, the shield choice (A3).
- Screenshots: `local\m8-logs\m8-1017-room-empty.png` (A1), `m8-1017-room-mission.png` (D1),
  plus any shield candidate you liked.
- Logs: `local\m8-logs\m8-1017-pc.log` and `m8-1017-laptop.log` (save each right after
  quitting; if a PC restarts the game mid-run, save its log first as `-1.log`).

## What I'll check in the logs
- `Coop room: shield image N of 3: ...` lines matching your clicks.
- Tab: `Coop follower: selected unit` going 1st → 2nd → 3rd while one is moving.
- No challenge pop-up; if it opened anyway: `Coop guest: challenge result screen closed (not a challenge)`.
- C3: `Coop room: the next main menu opens the room (left the mission another way)`.
- No script warnings or Accessed None.
