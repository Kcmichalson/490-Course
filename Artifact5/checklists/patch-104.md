# 1.0.4 checklist: >41-mod handshake fix and size guard (PC + laptop)

Plan: `plans/patch-104-plan.md` (approved 2026-12-03).
Logs: `local\m7-logs\m7-104-<pc|laptop>-<n>.log`; copy `Launch.log` after every quit.

## Part 0: build and install
1. **PC, static check** (cmd, from `Artifact5`):
   ```
   python tools\check_unrealscript.py
   ```
   Confirm `checked 37 files; problems: 0`.
2. **PC, build** (cmd, from `Artifact5`):
   ```
   powershell.exe -NonInteractive -ExecutionPolicy Unrestricted -File "mod\.scripts\build.ps1" -srcDirectory "%CD%\mod" -sdkPath "D:\SteamLibrary\steamapps\common\XCOM 2 War of the Chosen SDK" -gamePath "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen" -config default
   ```
   Confirm `*** SUCCESS! ... ***` and `X2TacticalCoop ready to run.`.
3. **Package:**
   ```
   python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.4
   ```
4. **Laptop:** delete its `Mods\X2TacticalCoop`, unzip the `1.0.4` zip (keep a copy of `1.0.3` first for Test 4's version-mismatch check!).

## Part 1: matching 50-mod join (Verbose briefly on)
1. Enable **X2TacticalCoop** + all 50 dummy mods (`X2TC_DummyMod_Test_01`..`50`) on **both** PC and laptop in AML (ensure `1123260291` is **off** on both).
2. **PC:** start a Skirmish, open **CO-OP -> EXPERIMENTAL FIXES**, tick **Verbose log** ON briefly, then close fixes and click **HOST BY IP**.
3. **Laptop:** launch, open **CO-OP -> JOIN BY IP** and connect to the PC.
4. **Check:** no disconnect (`Error: XCom channel bunch overflowed` must NOT appear); the laptop receives the mission, loads into tactical, and both players can see the squad. On **PC**, untick **Verbose log** in **CO-OP -> EXPERIMENTAL FIXES**.
5. **Quit both.** Save logs as `m7-104-pc-1.log` and `m7-104-laptop-1.log`.

## Part 2: 1-mod mismatch (with `1123260291`)
1. Keep all 50 dummy mods on both PCs, and also enable Workshop mod **`1123260291`** on the **laptop only**.
2. **PC:** start a Skirmish and click **HOST BY IP**.
3. **Laptop:** click **CO-OP -> JOIN BY IP** and connect to the PC.
4. **Check:** the laptop stays connected long enough to finish the mod check, then shows **`CO-OP: DIFFERENT MODS OR DLC`** naming `mod:1123260291` (`This PC only: mod:1123260291.`), and does not load the mission.
5. **Quit both.** Save logs as `m7-104-pc-2.log` and `m7-104-laptop-2.log`.

## Part 3: many-mod mismatch (41–50 removed + keeping `1123260291`)
1. On the **PC**: keep all 50 dummy mods (`01`..`50`). On the **laptop**: disable dummy mods **`41`–`50`** (leaving `01`..`40`) and keep **`1123260291`** enabled.
2. **PC:** start a Skirmish and click **HOST BY IP**.
3. **Laptop:** click **CO-OP -> JOIN BY IP** and connect to the PC.
4. **Check:** the laptop shows **`CO-OP: DIFFERENT MODS OR DLC`** capped at **5 differences + `"and N more"`** (4 Host-only mods + `"and 6 more"`, plus `This PC only: mod:1123260291`), while **both** `Launch.log` files record the full 11-item `CONTENT MISMATCH` diff.
5. **Quit both.** Save logs as `m7-104-pc-3.log` and `m7-104-laptop-3.log`.

## Part 4: normal small-mod regression + 1.0.3 vs 1.0.4 version mismatch
1. **Small-mod regression (1.0.4 on both):** disable the 50 dummy mods and `1123260291` on both PCs (only **X2TacticalCoop** active).
   - **PC:** start a Skirmish, **HOST BY IP**. **Laptop:** **JOIN BY IP**, load in, move one soldier each, test **LEAVE** and rejoin once, then **PC** quits to main menu (`HOST DISCONNECTED` on laptop).
   - **Quit both.** Save logs as `m7-104-pc-4a.log` and `m7-104-laptop-4a.log`.
2. **Version mismatch (1.0.3 vs 1.0.4):** put the saved **1.0.3** build back on the **laptop** (keeping **1.0.4** on the **PC**), small mod list only.
   - **PC:** start a Skirmish, **HOST BY IP**. **Laptop:** **JOIN BY IP**.
   - **Check:** the 1.0.3 laptop shows **`CO-OP: VERSION MISMATCH`** (`This PC runs Fireteam 1.0.3 and the host runs 1.0.4...`) and the 1.0.4 PC logs `VERSION MISMATCH` without sending `X2TC_ContentPart` pieces.
   - **Quit both.** Save logs as `m7-104-pc-4b.log` and `m7-104-laptop-4b.log`. Restore **1.0.4** on the laptop afterwards.
