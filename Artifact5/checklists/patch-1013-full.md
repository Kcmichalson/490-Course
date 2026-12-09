# 1.0.13 full run: two runs covering 1.0.9 to 1.0.13

One build (1.0.13) and two runs that cover what checklists/patch-109.md, patch-1010.md,
patch-1011.md, patch-1012.md and patch-1013.md ask for, plus the 1.0.8 items not reached yet.
Run 1 is one campaign mission over a Steam invite. Run 2 is relaunches: owner memory, the
mod mismatch, and the old save. The item IDs (1.3, 2.4 ...) match the report sheet at the end.

**How to report:** for every item give a result (**Pass**, **Fail**, **Partial** or **Not
run**). For anything other than Pass, add one line on what you saw. Where an item asks for
a time, read it from the Windows clock to the second. Describe what you **saw**, not what
you think it means. I read the logs and record the game build ID.

**Words used below:**
- **Follows:** the camera moves on its own to keep the walking soldier on screen.
- **Stays:** the camera doesn't move by itself (the soldier may walk off screen).
- **Pans once:** the camera moves to the soldier one time when the move starts, then stays.
- **Status line:** the white `CO-OP: ...` text at the top right.

## Setup (both PCs)
S1. `python -I tools\check_unrealscript.py` → `problems: 0`.
S2. Build (VS Code: Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
S3. Package: `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.13`,
    copy the zip to the laptop, unzip it over the old X2TacticalCoop folder.
S4. Delete `mod\X2TacticalCoop\Config\XComX2TacticalCoopOwners.ini` if it's still there
    (nothing reads it since 1.0.10).
S5. Same mod list on both: as the 1.0.8 run (the 50 dummy mods; Fair Lost Targeting **off**).
S6. Laptop **plugged in** (it fell 29.5 s behind on battery in the 1.0.8 run).
S7. **IP route (no second Steam account):** skip 1.1. In 1.2, PC: HOST BY IP, laptop:
    JOIN BY IP (no times to report). In 1.20, the laptop rejoins with JOIN BY IP (no times).
    Everything else is the same. With two Steam accounts online, use the invite steps as
    written.
S8. Host PC: a campaign save **at the start of a mission that begins concealed**, with a
    squad of at least 5 that includes a Specialist and a soldier with a grenade (or a SPARK
    with its rocket); a Ranger too if you have one. If the mission loads straight in, save
    once in the mission before hosting, as **1013-start**. Run 2 reloads it.

## Run 1: a campaign mission over a Steam invite

**Launch**
1.0. Launch both clean through the launcher. On the main menu: the version shows **1.0.13**
     on both. Note whether the update notes window appears on each PC; close it with **X**
     on the PC (leave the laptop's DON'T SHOW AGAIN as it is).

**Invite probe (1.0.12)**
1.1. Laptop on the main menu (don't click CO-OP). From the PC's Steam account, send the
     laptop's account one Steam chat message. **Report:** the time you sent it.
1.2. PC: load **1013-start**, Co-op → HOST (STEAM), invite the laptop. Laptop: when the
     invite shows in Steam, note the time, **wait 10 seconds**, note the time again, click
     Accept. **Report:** both times; whether the laptop joined; the version shown.

**Ownership (1.0.10, first half)**
1.3. Squad screen: give **3** soldiers to P2. **Report:** the three names.

**Battle flag (1.0.13 A)**: nothing to do; it's in the logs from 1.2.

**Cameras while concealed (1.0.9 A, 1.0.13 C).** Do 1.4 to 1.7 on XCOM's first turn,
before anyone shoots or is seen. Use a different soldier for each move. Note for each:
follows / stays / pans once.
1.4. Both PCs: FOLLOW CAM `[ON]`, EXPERIMENTAL FIXES → "Camera: skip following own moves"
     **off**. Move one own soldier on each PC. **Report** for each PC: own move, partner's
     move.
1.5. Both PCs: FOLLOW CAM `[OFF]`. Move one own soldier on each PC. **Report** for each PC:
     own move, partner's move.
1.6. Both PCs: FOLLOW CAM `[ON]`, "Camera: skip following own moves" **on**. Move one own
     soldier on each PC. **Report** for each PC: own move, partner's move.
1.7. Still concealed? **Report:** yes/no at the end of 1.6 (if concealment broke earlier,
     say at which step).

**Dropped clicks (1.0.13 B, laptop).** Report the exact status line text for each.
1.8. Order a P2 soldier to move; **while it's still walking**, click a new tile for it.
     Expected: `unit N is still moving: order not sent` or `waiting for the host on unit N`.
     **Report:** the text, and whether the soldier changed course or snapped back.
1.9. Open the pause menu (Esc) and click on the map behind it. Expected: no new status line.

**After the reveal (1.0.9 A, 1.0.13 C)**
1.10. Once the squad is revealed, with "skip following own moves" still on: move one own
      soldier on each PC. **Report:** follows / stays for own move and partner move. Then a
      shot by an own soldier on each PC (and a Ranger Slash if you have one): **Report:**
      whether the camera frames the shooter and target.
1.11. Both PCs: FOLLOW CAM `[OFF]`. One own move on each PC, and watch the next enemy move.
      **Report:** own move, partner's move, enemy move. Then FOLLOW CAM back to `[ON]`.

**Partner actions (1.0.8/1.0.9 leftovers)**
1.12. Laptop: spend a P2 soldier's **last** action on a move (1.0.9 B).
      - If another P2 soldier can act: **Report:** did the laptop switch to it, and does it
        show a yellow path?
      - When no P2 soldier can act: **Report:** after the move ends, is a yellow path or a
        blue tile marker visible (yes/no); does clicking the ground move anyone (yes/no)?
      - Next XCOM turn: **Report:** path and marker back on a P2 soldier (yes/no).
1.13. Hacks: the PC hacks with a P1 Specialist; if a Specialist is P2, the laptop hacks too.
      **Report** for each: did the hack screen open, could a reward be picked, did the result
      show, did either PC freeze (and for how long).
1.14. PC: with one of **your own** soldiers next to loot or a door, click it. **Report:** did
      it loot / open.
1.15. Laptop, P2 grenade or rocket:
      (a) aim at an enemy, click once, then roll the mouse wheel right away;
      (b) later (another soldier or turn): aim, roll the wheel one notch, then click.
      **Report** for each: which enemy you aimed at, where the blast landed, who was hit.
1.16. During an **enemy turn**, left-click a tile on the laptop. Expected:
      `click ignored: it isn't XCOM's turn`. **Report:** the text. If the laptop is ever
      behind (a long host action playing), click once and report that text too (expected:
      `click ignored: still playing the host's last actions`).
1.17. EXPERIMENTAL FIXES → "Partner: simultaneous soldier moves" **off**. Move two P2
      soldiers one right after the other. **Report:** did both moves play; did the second
      start only after the first ended? Then turn the switch back on.
1.18. PC: END TURN while a P2 soldier still has actions. **Report:** did a prompt or status
      about the partner's remaining actions appear (quote it), and what happened when you
      answered.
1.19. XCOM's next turn: **Report:** did the laptop's controls come back by themselves on a
      P2 soldier that can act; do Tab and H cycle P2 soldiers only?

**Leave and rejoin by a second invite (1.0.9 C, 1.0.12 C)**
1.20. Laptop: Co-op → LEAVE. PC: invite the laptop again from the same mission (if the
      PC says it isn't hosting, HOST (STEAM) again first; report which).
      Laptop: note the time the invite shows, wait 10 s, Accept. **Report:** both
      times; did it replay and catch up; did any crash or hang happen; do the same 3
      soldiers belong to P2; can one of them move?

**Mission end (1.0.9 C, 1.0.13 D)**
1.21. Finish the mission (win, or evac everyone). On the **laptop's** mission summary,
      **take a screenshot** (or write down: operation name, objective, turns, enemies
      killed, soldiers wounded, soldiers killed, rating). Click MAIN MENU. **Report:** did
      the summary show; did MAIN MENU go to the main menu.
1.22. PC: finish as normal, back at the Avenger, and save.

Quit both games. **Save logs:** `local\m7-logs\m7-1013-pc-1.log`,
`m7-1013-laptop-1.log` (or `-friend-1`), and the screenshot as
`local\m7-logs\m7-1013-summary.png`.

## Run 2: relaunches (owner memory, mismatch, old save)

**Update window (1.0.10 C)**
2.1. Laptop: turn **Fair Lost Targeting on** (1123260291). Launch both. **Report:** did the
     update notes window appear on either PC (expected: no on both).

**Mod mismatch (1.0.11, 1.0.8 step 11)**
2.2. PC: load **1013-start**, HOST BY IP. Laptop: JOIN BY IP. **Report** for each PC: the
     dialog's title, whether Fair Lost Targeting is named, its buttons, and whether the
     laptop disconnected before the dialog showed.
2.3. On each PC: click COPY LIST, paste into Notepad, save as
     `local\m7-logs\m7-1013-copy-pc.txt` / `m7-1013-copy-laptop.txt`. **Report:** did the
     status line say `mod list copied`?
2.4. Join again with the mismatch (laptop JOIN BY IP) and this time click **OK** on each PC.
     **Report:** did the dialog close; did the clipboard keep the earlier text (paste to see)?
2.5. Laptop: quit. Save its log as `m7-1013-laptop-2-mismatch.log` **before** relaunching.

**Owner memory (1.0.10 A, B)**
2.6. Laptop: Fair Lost Targeting **off**, launch. PC: if it no longer says it's waiting,
     HOST BY IP again. Laptop: JOIN BY IP. **Don't open the squad screen first.**
     **Report:** which soldiers are P2 (expected: the 3 from 1.3), and whether a mod
     dialog appeared (expected: none).
2.7. Squad screen: give **one** of the three back to P1. **Report:** the name.
2.8. Laptop LEAVE. PC: quit the game completely, relaunch, load **1013-start**, HOST BY IP;
     laptop joins. **Report:** which soldiers are P2 (expected: the other two only).

**Old save replay (1.0.8 step 12)**
2.9. Laptop LEAVE. PC: load the older Skirmish save (`Plot_CTY_Extract_LgObj_Plaza`),
     HOST BY IP. Laptop: JOIN BY IP. **Report:** did the replay pass the first alien turn
     without a crash; can a P2 soldier move once?

Quit both. **Save logs:** `m7-1013-pc-2.log` (the PC's launch for 2.1-2.7; save it before
the relaunch in 2.8), `m7-1013-pc-3.log` (2.8-2.9), `m7-1013-laptop-2.log` (2.6-2.9).

## Not in these runs
- 1.0.10 D (multi-part mission) and E (the 3-campaign cap): need a Lost and Abandoned-style
  mission or a one-off test build. Say if you want either in a third run.

## What I'll check in the logs
The "What I'll check" sections of checklists/patch-109.md, patch-1010.md, patch-1011.md,
patch-1012.md and patch-1013.md, against your report. No need to read the logs yourself.

## Report sheet (copy and fill in)
```
Machines: PC host / laptop (or friend: ___)   Join route Run 1: Steam / IP (S7)
1.0  version PC ___ laptop ___ | notes window PC y/n laptop y/n
1.1  chat sent at __:__:__
1.2  invite shown __:__:__  accepted __:__:__  joined y/n
1.3  P2 soldiers: ___, ___, ___
1.4  PC own ___ partner ___ | laptop own ___ partner ___
1.5  PC own ___ partner ___ | laptop own ___ partner ___
1.6  PC own ___ partner ___ | laptop own ___ partner ___
1.7  concealed at end y/n (broke at step ___)
1.8  status "___"  course changed/snapped back y/n
1.9  new status line y/n
1.10 PC own ___ partner ___ | laptop own ___ partner ___ | shots framed PC y/n laptop y/n | slash y/n/NA
1.11 PC own ___ partner ___ enemy ___ | laptop own ___ partner ___ enemy ___
1.12 switched y/n path y/n | none left: path y/n marker y/n click moves y/n | next turn back y/n
1.13 PC hack: screen y/n reward y/n result y/n freeze ___ | laptop hack: same / NA
1.14 own loot/door works y/n
1.15 (a) aimed ___ landed ___ hit ___ | (b) aimed ___ landed ___ hit ___
1.16 enemy-turn status "___" | behind status "___" / NA
1.17 both played y/n  second waited y/n
1.18 prompt "___"  result ___
1.19 controls back y/n  Tab/H P2 only y/n
1.20 re-hosted y/n  shown __:__:__ accepted __:__:__ caught up y/n crash y/n same P2 y/n can move y/n
1.21 summary y/n  main menu y/n  screenshot y/n
2.1  notes window PC y/n laptop y/n
2.2  PC: title ___ FLT named y/n buttons ___ | laptop: same | early disconnect y/n
2.3  copied status PC y/n laptop y/n  files saved y/n
2.4  OK closed y/n  clipboard unchanged y/n
2.6  P2 soldiers ___  mod dialog y/n
2.7  given back: ___
2.8  P2 soldiers ___
2.9  past alien turn y/n  P2 moved y/n
Anything else odd (time, what you saw):
```
