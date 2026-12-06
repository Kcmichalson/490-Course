# Patch 1.0.8 Test Checklist (PC host + laptop partner, 2 instances)

**Before building:**
1. Confirm `python tools\check_unrealscript.py` passes with `problems: 0`.
2. Build in VS Code (`Terminal → Run Task → Build`) and confirm `X2TacticalCoop ready to run.`
3. Package/copy `1.0.8` to the laptop (`python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.8`).
4. Launch both PC and laptop **clean** via AML (`-allowConsole` off, same mod/DLC list).

---

## Instance 1: Skirmish (Dropdown UI, Camera & Tab Break, Simultaneous Moves, VIP, Mission Summary)
1. **Version & Co-op Dropdown UI (`1.0.8`):**
   - Confirm `CO-OP` button / menus show `(v1.0.8)`. Turn **Verbose log ON** on both PCs.
   - Before hosting on PC: open the top-right `Co-op` dropdown and confirm `CO-OP: FOLLOW CAM [ON]` is shown inside the dropdown (no floating top-right checkbox).
   - Host (`HOST BY IP`), give **2–3 soldiers** to P2, and join from laptop (`JOIN BY IP`).
   - On **laptop**: confirm **no** floating `FOLLOW CAM` checkbox and **no** `CO-OP: END TURN (READY)` button on the HUD, and confirm `CO-OP: FOLLOW CAM [ON]` appears inside the `Co-op` dropdown.
2. **SP-Like Camera, VIPs, `Tab` Break & Follow Toggle:**
   - With `CO-OP: FOLLOW CAM [ON]`, move your own soldiers on both PC and laptop: confirm both follow their own moves like SP, follow partner moves, and follow XCOM-controlled VIP moves.
   - Start a long move on **laptop** and immediately press **`Tab`** (first with 2 P2 soldiers ready, then also with only 1 soldier available): confirm `Tab` breaks camera follow and lets you pan/act without waiting for the first soldier to finish.
   - Open `Co-op` → click **`CO-OP: FOLLOW CAM [ON]`** to switch it **`[OFF]`**: confirm unconcealed allied moves no longer yank the camera while visible enemy moves still pan. Switch it back to **`[ON]`**.
3. **Simultaneous Client Moves Polish & P1 Lock:**
   - On **laptop**, click a safe move for **P2 Soldier 1**:
     - Confirm Soldier 1's **movement line disappears immediately** when the move starts.
     - Confirm clicking a tile for **Soldier 1 again while Soldier 1 is still walking** is blocked (no queueing move #2 mid-walk; wait for Soldier 1 to finish walking or test P1 shooting while Soldier 1 walks and confirm Soldier 1 never snaps from its old tile).
     - Immediately press `Tab` (or click **P2 Soldier 2**) while Soldier 1 is walking and move Soldier 2: both walk in parallel.
   - Move a **P1 soldier** on PC while P2 is idle: confirm P2 cannot mis-click its soldiers while P1's action/follow-cam plays (`bGuestInputOn` pauses cleanly), then resumes right after P1 stops moving.
4. **End Turn & `UIMissionSummary`:**
   - End XCOM's turn from PC while a P2 soldier still has actions → confirm `"Partner has remaining actions — end turn anyway?"` prompt appears and works.
   - Finish/evac → confirm Host finishes unchanged and Guest shows vanilla `UIMissionSummary` with **`MAIN MENU`** → returns to main menu.

---

## Instance 2: Older Skirmish Save (`DoNoiseAlert` crash regression check)
1. Load the same older Skirmish save on PC (`Plot_CTY_Extract_LgObj_Plaza`), `HOST BY IP`, and join from laptop (`JOIN BY IP`).
   - **Pass:** Laptop replays past alien turn frame `310` (`DoNoiseAlert`) cleanly with **no** `Failed to find function BuildVisualizationForNoiseAlert` crash.
2. Save both `Launch.log` files (`local\m7-logs\m7-108-pc-1.log`, `local\m7-logs\m7-108-laptop-1.log`, plus `...-2.log` for Instance 2).

---

## Added after Claude's review (Session 16)
Use the same build. Verbose is now on by default (check the Coop fixes line
says verbose=True).
1. **Matching 50-mod join:** the 50 dummy mods on both PCs, JOIN BY IP.
   - Pass: "sending 10 content part(s) (... 3 per tick)" and "sent 10
     content part(s)" on both logs, "mods and DLC match", no "bunch
     overflowed", no "REFUSED".
2. **50-mod mismatch:** add Fair Lost Targeting (1123260291) on the laptop
   only. Pass: CO-OP: DIFFERENT MODS OR DLC on the laptop naming it; host
   logs CONTENT MISMATCH; no overflow.
3. **Non-ASCII name (optional):** if you have a Workshop mod with an accented
   or non-Latin name, enable it on both and join. Pass: as in 1. Note the
   ContentPart byte sizes Verbose logs.
4. **Pending orders:** move P2 soldier A, and while A walks, move P2 soldier
   B and a P1 soldier. Pass: clicking A again mid-walk is refused ("still
   animating" or "still has an order pending"); A never snaps back; after A
   stops, A can move again.
5. **Host view-only clicks:** on PC, select a P2 soldier standing next to a
   loot drop or door, then left-click the loot/door. Pass: nothing happens
   (Verbose: "left-click ignored while viewing the partner's soldier");
   clicking one of your own soldiers selects it; HUD buttons still work.
6. **Switch off:** EXPERIMENTAL FIXES, turn "Partner: simultaneous soldier moves"
   off, then move two P2 soldiers one after the other. Pass: each move
   plays; the second waits for the first, as in 1.0.6.
7. **Rocket and the mouse wheel (friend's report, Session 16):** on the
   laptop, give a P2 soldier a grenade or rocket. (a) Aim at an enemy, click
   once, then roll the wheel right away. (b) Aim, roll the wheel one notch,
   then click. Note where the aiming circle was when you clicked and where
   the blast lands. Pass for (a): the blast lands where you clicked.
   (b) is expected to move the aim up or down a floor before the click
   (the stock F/C keys do the same); note how far it jumps.
   Logs: the laptop's `Coop aim (guest): sent` tile should equal the PC's
   `Coop aim (host): applied` tile; `Coop wheel (guest)` lines show each
   floor step and whether you were aiming.
Save logs as m7-108-pc-3.log / m7-108-laptop-3.log.
