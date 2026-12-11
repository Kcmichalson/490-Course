# 1.0.16 run: everything since 1.0.13 in one session (PC host + laptop partner, by IP)

Covers plans patch-1014 (rejoin without old animations), patch-1015 (the co-op room) and
patch-1016 (join freeze fix, room as a pop-up, stays open while joining). Use your hard
save (the 267-frame Skirmish). Report each item **Pass / Fail / Not run**, plus one line for
anything not Pass. Fill in the blanks (___).

**Safety:** if the laptop shows no change for 60 s after the mission map appears on any
join, Alt+F4 it straight away (don't wait for a full freeze), and send the logs.

## Setup
1. Build in VS Code (Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
   Then package, from the Artifact5 folder:
   `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.16`
2. Copy `local\release\X2TacticalCoop-1.0.16.zip` to the laptop and unzip it over the old
   X2TacticalCoop folder. (The .sha256.txt is optional; `--force` repackages the same version.)
3. Same mods on both, laptop on its charger, launch both clean. Version shows 1.0.16 on both.

## A. The room (laptop, fresh launch)
1. Main menu → CO-OP. → Screen darkened around a central panel about a third wide (y/n).
2. → A shield/logo turning at the top (y/n). Screenshot it (the image is a guess).
3. → "Waiting for the host" inside the panel, big title font, dots changing (y/n).
4. → JOIN BY IP, JOIN (STEAM), LEAVE inside the panel; **no** REJOIN, **no** mission panel (y/n).
5. Click a main-menu button behind the room. → Nothing happens (y/n).
6. Esc → plain main menu (y/n). CO-OP again → room again (y/n).

## B. First join (the freeze fix)
1. PC: load the hard save, HOST BY IP, 3 soldiers to P2.
2. Laptop, in the room: JOIN BY IP, type the address, OK.
   - → The room stays open (y/n).
   - → Its text shows the connecting and receiving steps (y/n).
   - → JOIN buttons greyed out, LEAVE reads CANCEL (y/n).
3. → The mission loads with controls. Seconds from OK to controls: ___.
   Any freeze or stutter (y/n, how long)?
4. → Units, cover and fog match the PC (y/n; describe anything wrong).

## C. Play
1. Play **at least 3 full turns** with fights, a pod reveal and a hack if possible.
   → Moves, shots and enemy turns play on both screens (y/n).
2. Laptop, P2 grenade: aim, click, then roll the mouse wheel. → Aimed at ___, landed ___, hit ___.
3. Laptop: during a P2 move's reaction fire, click a tile. → Status text: "___"
   (expected `Command ignored, actions still pending`).

## D. Leave and rejoin
1. Laptop: Co-op → LEAVE. → The main menu opens **straight into the room** (y/n).
2. → REJOIN LAST HOST is shown (y/n). Is your address visible anywhere (should be no)?
3. REJOIN LAST HOST, then press CANCEL before the mission loads.
   → Stays in the room; buttons back; text back to "Waiting for the host" (y/n).
4. REJOIN LAST HOST again and let it load.
   - → Seconds from click to controls: ___
   - → Any old animations or old hack screens played (y/n)?
   - → Units stand where the PC shows them; cover, walls and fog right (y/n; describe)?
   - → Same 3 soldiers P2, and one can move (y/n)?
5. Play 1 more full turn. → Moves, shots and the enemy turn play normally (y/n).

## E. Host lost
1. PC: quit the game during the mission.
2. Laptop: HOST DISCONNECTED → Main menu. → Lands in the room (y/n).

## F. Mission end
1. PC: relaunch, load the hard save, HOST BY IP. Laptop: REJOIN LAST HOST. → Joins (y/n).
2. Finish the mission. → The laptop shows the summary with MAIN MENU (y/n). Screenshot it.
3. Click MAIN MENU. → Lands in the room with the **mission panel** in the panel's centre and
   the status text under it (y/n). Screenshot the room.
4. → The panel's values match the summary screenshot (y/n; list any difference).
5. Click LEAVE. → Plain main menu; the menu's buttons work (y/n).

## G. Comparison (optional)
1. New join: in the mission, laptop Co-op → EXPERIMENTAL FIXES → "Partner: skip old
   animations when joining" **off** (stays off until the game closes). Play 2 turns, LEAVE,
   REJOIN. → Old animations play (y/n); seconds to controls ___.

## Report
- Item results and the blanks.
- Screenshots: `local\m8-logs\m7-1016-room-empty.png` (A2), `m7-1016-summary.png` (F2),
  `m7-1016-room.png` (F3).
- Logs: save each Launch.log right after quitting as `local\m8-logs\m7-1016-pc-1.log` (after
  E's quit, before relaunching), `m7-1016-pc-2.log` (after F), and `m7-1016-laptop.log` (end of the session).
  If the laptop has to be restarted, save its log first as `m7-1016-laptop-1.log`.
- I read the build ID from `D:\SteamLibrary\steamapps\appmanifest_268500.acf` myself.

## What I'll check in the logs
- Each join: `join catch-up: skipping animations for frames A-B`, then `animations skipped
  for N frames (...); one sync at frame F`, then `input on`; no log silence after it.
- Room: `opened (CO-OP clicked ...)` (A), `(landing: left the mission ...)` (D, E),
  `(landing: mission over; last mission=True ...)` (F); `REJOIN clicked`; `connecting
  cancelled (CANCEL in the co-op room)` (D3).
- No `Coop hack (guest): hack screen opened` during a catch-up.
- `Coop last mission: panel shown` after F only.
- No script warnings or Accessed None.
