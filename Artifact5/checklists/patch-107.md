# Patch 1.0.7 Test Checklist (PC host + laptop partner, 2 instances)

**Before building:**
1. Confirm `python tools\check_unrealscript.py` passes with `problems: 0`.
2. Build in VS Code (`Terminal → Run Task → Build`) and confirm `X2TacticalCoop ready to run.`
3. Package/copy `1.0.7` to the laptop (`python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.7`).
4. Launch both PC and laptop **clean** via AML (`-allowConsole` off, same mod/DLC list).

---

## Instance 1: Skirmish (Simultaneous Moves, Smart Camera + Checkbox, View-Only, Mission Summary)
1. **Version & Notice (`1.0.7`):**
   - Confirm `CO-OP` button / menus show `(v1.0.7)`. (If `XComX2TacticalCoop_NullConfig.ini` was reset, confirm `Version 1.0.7` notice appears with `Mission results + smart cam` and `Simultaneous soldier moves`.)
2. **Host & Client Join:**
   - Start any Skirmish on PC (`HOST BY IP`), assign **2–3 soldiers** to P2, join from laptop (`JOIN BY IP`). Turn **Verbose log ON** on both PCs.
   - Check top-right HUD on **both** PC and laptop: confirm `[x] FOLLOW CAM` checkbox appears cleanly without overlapping `CO-OP: END TURN (READY)` or status text.
3. **Smart Camera & Checkbox (`11b`):**
   - Move a **P1 soldier** on PC and a **P2 soldier** on laptop (plain move): confirm camera does **not** yank back to follow your own soldier's plain walk.
   - Confirm **partner moves** (PC watching P2 move, laptop watching P1 move) and **enemy moves** still follow normally.
   - Uncheck `FOLLOW CAM` in top-right HUD: confirm partner/enemy moves no longer yank the camera; re-check it and confirm it resumes (also verify toggling in `EXPERIMENTAL FIXES` updates the top-right checkbox).
4. **Simultaneous Client Moves:**
   - On **laptop**, click a safe move for **P2 Soldier 1**, then immediately press `Tab` (or click **P2 Soldier 2**) while Soldier 1 is still walking and click a safe move for Soldier 2:
     - **Pass:** Both soldiers walk simultaneously without `"waiting for the host"`, and cursor/borders stay responsive on Soldier 2.
   - Now trigger a **pod reveal / combat** during a move (or shoot/melee): confirm input pauses cleanly while reveals/reactions resolve (`VisualizerBlockingAbilityActivation`), then resumes.
5. **View-Only Spot-Check (`1.0.5` string carry-over):**
   - Click a partner's soldier on both PC and laptop → confirm `"Viewing partner's soldier (view-only)."` shows and no movement borders appear.
6. **Goal S2 (Vanilla `UIMissionSummary` on Guest) — Skirmish:**
   - Finish/win or evac/abort the Skirmish (or complete objective):
     - **Host (PC):** Stock `UIMissionSummary` opens **unchanged** (`Continue` + Poster button normal).
     - **Guest (laptop):** Vanilla **`UIMissionSummary`** opens with animations, kills/wounds/rating, Poster button hidden, and bottom button labeled **`MAIN MENU`**. Click `MAIN MENU` (or press `Enter`) → returns cleanly to main menu with no photobooth hang.

---

## Instance 2: Campaign Mission (verify `UIMissionSummary` with Strategy `XComHQ` + `11b` zero overrides)
1. Load any quick near-end **Campaign** tactical save on PC, `HOST BY IP`, `JOIN BY IP` on laptop, finish/evac the mission:
   - **Host:** Normal Campaign `UIMissionSummary` → `Avenger` works unchanged.
   - **Laptop:** Vanilla `UIMissionSummary` shows full Campaign mission info + stats + `MAIN MENU` button → returns cleanly to main menu.
2. Save both `Launch.log` files (`local\m7-logs\m7-107-pc-1.log`, `local\m7-logs\m7-107-laptop-1.log`) and check `class overrides=0` in `Coop diagnostics`.
