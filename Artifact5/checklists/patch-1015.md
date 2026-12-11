# 1.0.15 run: the co-op room by IP (PC host + laptop partner)

plans/patch-1015-plan.md. Includes 1.0.14, so run checklists/patch-1014.md in the same
session (do its steps 1-5 first; they give the room a mission to show). Report each item
Pass / Fail / Not run, plus one line for anything not Pass.

## Setup
1. Build in VS Code (Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
   Then package, from the Artifact5 folder:
   `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.15`
   Copy `local\release\X2TacticalCoop-1.0.15.zip` to the laptop and unzip it over the old
   X2TacticalCoop folder. (The .sha256.txt next to it is optional; add `--force` to
   repackage the same version.)
2. Same mods on both, launch clean. Version shows 1.0.15 on both.

## Steps (laptop unless noted)
1. Fresh launch, main menu: click CO-OP. → The room opens: spinner turning above the panel,
   "Waiting for the host", JOIN BY IP, JOIN (STEAM), LEAVE; **no** REJOIN, **no** mission
   panel (y/n each).
2. Press Esc. → Back to the plain main menu (y/n). CO-OP again → room again (y/n).
3. PC: HOST BY IP. Laptop: JOIN BY IP from the room. → Joins as before (y/n).
4. In the mission: Co-op → LEAVE. → The main menu opens **straight into the room** (y/n);
   REJOIN LAST HOST shown (y/n); is your address visible anywhere (should be no)?
5. Click REJOIN LAST HOST. → Joins without typing (y/n); seconds to controls ___.
6. PC: quit the game during the mission (host lost). Laptop: HOST DISCONNECTED → Main menu.
   → Lands in the room (y/n).
7. PC: relaunch, host the mission again. Laptop: REJOIN. Finish the mission.
   → Summary with MAIN MENU on the laptop (y/n); screenshot it. Click MAIN MENU.
   → Lands in the room with the **mission panel** in the centre (y/n). Screenshot the room.
   → Panel values match the summary screenshot (y/n; list any difference).
8. Room: click LEAVE. → Plain main menu; the shell's buttons work (y/n).
9. While the room is open, try clicking a main-menu button behind it. → Nothing happens (y/n).

**Save logs:** `local\m8-logs\m7-1015-pc-1.log`, `m7-1015-laptop-1.log`, screenshots
`m7-1015-summary.png`, `m7-1015-room.png`.

## What I'll check in the logs
- `Coop room: opened (landing: left the mission; ...)` after steps 4 and 6, `(landing:
  mission over; last mission=True, ...)` after 7, `(CO-OP clicked; ...)` after 1.
- `Coop follower: join catch-up: animations skipped for N frames` on every join.
- `Coop room: REJOIN clicked` then the normal join lines.
- `Coop last mission: panel shown` after step 7, not after step 1.
- No script warnings or Accessed None.
