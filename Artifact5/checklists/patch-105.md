# Patch 1.0.5 Test Checklist (PC host + laptop partner, 2 instances)

**Before building:**
1. Confirm `python tools\check_unrealscript.py` passes with `problems: 0`.
2. Build in VS Code (`Terminal → Run Task → Build`) and confirm `X2TacticalCoop ready to run.`
3. Zip/copy the built `1.0.5` `X2TacticalCoop` folder to the laptop (`python tools\package_mod.py --mods-dir "<game>\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.5`).
4. Launch both PC and laptop **clean** via AML (`-allowConsole` off, same mod/DLC list).

---

## Instance 1: Skirmish (Goal 12, Goal 11d, Goal 11a, Pause Guard, Update Notice)
Pick any concealed **Skirmish** on PC (or any quick concealed mission with 4+ soldiers and enemies nearby, e.g. Grenadier + Specialist/Ranger) and connect via `HOST BY IP` / `JOIN BY IP`. Turn **Verbose log ON** in `CO-OP: EXPERIMENTAL FIXES` on both PCs right after joining.

1. **Main menu (`1.0.5` notice & C6 move check):**
   - Title bar / `CO-OP` button shows `1.0.5`. (If `"DON'T SHOW AGAIN"` wasn't clicked in `1.0.3`/`1.0.4`, confirm the `Version 1.0.5` window appears with `- Multi-part maps fixed` and `- Inspect spent soldiers`.)
2. **Goal 11d (Detection tiles on the partner):**
   - On `CO-OP: SQUAD`, give **2 soldiers** to P2.
   - On the **laptop**, while concealed, select a P2 soldier and hover/move the cursor near an unactivated enemy pod: confirm **red detection tiles** show on the laptop matching the PC, disappear once concealment breaks, and hide on the alien turn.
3. **Goal 12 (Inspect spent & partner soldiers):**
   - **Laptop:** spend all actions on one P2 soldier (confirm it auto-advances to your 2nd P2 soldier). Now click the **spent P2 soldier** (stays selected!), then click a **P1 soldier** (stays selected, abilities visible & **greyed out**, no move path, right-click/`1–0`/`M` do nothing). Press `Tab` (cycles back to your actionable P2 soldier).
   - **PC:** click a **P2 soldier** (stays selected, abilities visible & **greyed out**, no move path, status shows `"Viewing partner's soldier (view-only)."`, right-click/ability clicks/`1–0` do nothing). Click/press `Tab` back to P1. Spend all P1 soldiers while P2 still has actions, then click a P2 soldier: status shows `"Your partner has remaining actions."` and abilities stay visible & greyed out.
4. **Pause-menu key guard:**
   - **PC:** press `Escape` (pause menu opens) → press `Backspace` (Co-op End Turn prompt does **not** open behind it) → `Escape` to close.
   - **Laptop:** press `Escape` (pause menu opens) → press `Tab` (does **not** switch soldiers behind it) → `Escape` to close.
5. **Goal 11a (Flanking & Suppression with session-only rules):**
   - Break concealment, confirm **Flanking** shot (`FLANKING (CO-OP)` in Shot HUD) and **Suppression** work normally.
6. End/quit the Skirmish back to the main menu on both PCs (no need to restart XCOM 2 yet).

---

## Instance 2: Multi-part mission (*Lost and Abandoned*, Stage 1 → Stage 2)
*(Same XCOM 2 launch as Instance 1 if you want—just save a backup copy of Instance 1's `Launch.log` first if convenient, or Verbose keeps everything in one continuous log.)*

1. On **PC**, load your **Lost and Abandoned** Stage 1 save (or near the Stage 1 evac zone). `HOST BY IP` on PC, `JOIN BY IP` on laptop, and finish Stage 1 evac.
   - Confirm Stage 1 disconnects cleanly (`CO-OP: HOST DISCONNECTED` on laptop) as PC transitions to Stage 2 (`Plot_ABN_LostAndAbandonedB`).
2. On **PC**, once **Stage 2** (`Plot_ABN_LostAndAbandonedB`) loads, click **`HOST BY IP`** and **`JOIN BY IP`** from the laptop.
3. Assign the **Skirmisher** to P2 on `CO-OP: SQUAD`:
   - **Pass:** Laptop loads **`Plot_ABN_LostAndAbandonedB`** (not `LostAndAbandonedA`), does **not** crash when Skirmisher is assigned/selected, and laptop can move/act with the Skirmisher.
   - *(Optional)* Finish Stage 2 → rejoin Stage 3 (`Plot_ABN_LostAndAbandonedC`) to verify Stage 3 too.
4. Quit both games and save both `Launch.log` files (`local\m7-logs\m7-105-pc-1.log`, `m7-105-laptop-1.log`).

---

## Quick Solo Save Check (Goal 11a, 2 minutes after Instance 2)
1. *(During Instance 2, or right after with `1.0.5` enabled, before disconnecting/hosting)*: start any non-co-op tactical mission on PC, make a manual save (`"105-solo-check"`), and quit PC.
2. In AML, **untick `X2TacticalCoop`** (leave CHL on), launch PC, and load `"105-solo-check"`.
   - **Pass:** No missing-mod warning for `X2TacticalCoop`, and soldiers act normally. (Re-tick `X2TacticalCoop` afterward.)
