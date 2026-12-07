# 1.0.8 run: two instances (PC host + laptop partner)

Everything in checklists/patch-108.md (the original checks and the
Session 16 additions), plus regression checks for what changed since 1.0.5
(the last version that passed and is on the Workshop), in one run order.
Steps marked **(R)** are regression checks: things that worked in 1.0.5 and
sit on code changed since. Verbose is on by default now. I record the game
build ID from appmanifest_268500.acf when I read the logs.

## Setup (once)
1. `python -I tools\check_unrealscript.py` → `problems: 0`.
2. Build (VS Code: Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
3. Package: `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.8`,
   copy the zip to the laptop and unzip it over the old X2TacticalCoop
   folder in the laptop's Mods folder.
4. On **both**: your normal mod list **plus the 50 dummy mods** (as in the
   m7-103-5 run). Fair Lost Targeting **off** on both for now.
5. Launch both clean through the launcher (no `-allowConsole`).
6. **(R)** Main menu on both: the update notes window shows the 1.0.8 notes
   once; close it with X. CO-OP is still in the main menu row.

## Instance 1: Skirmish (everything except the mismatch and the old save)
Use a Skirmish with a Specialist (for a hack) and a Ranger if you can, and
give P2 at least one soldier with a grenade (or a SPARK with its rocket).

**1. Join with 50 mods**
- PC: start the Skirmish. The Co-op dropdown shows `CO-OP: FOLLOW CAM [ON]`
  inside it (no floating checkbox). HOST BY IP; give 3 soldiers to P2.
- Laptop: JOIN BY IP.
- Pass: joins normally. No floating FOLLOW CAM and no END TURN (READY)
  button on the laptop; FOLLOW CAM is in its Co-op dropdown. Version shows
  1.0.8.

**2. Camera**
- Move your own soldiers on both PCs: each camera follows its own moves,
  the partner's moves, and VIP moves.
- Laptop: start a long move and press **Tab** right away (once with 2 P2
  soldiers ready, once with 1): Tab breaks the follow and you can act.
- Co-op → FOLLOW CAM to `[OFF]`: allied moves stop moving the camera, enemy
  moves still do. Back to `[ON]`.

**3. Parallel moves and pending orders**
- Laptop: move P2 soldier A. Its movement line disappears as it starts.
- While A walks: click a new tile for A → refused (no second move, A never
  snaps back). Then Tab to soldier B and move it → A and B walk together.
- While A walks, move a P1 soldier on the PC → it moves too.
- After A stops, A can move again.
- PC: move a P1 soldier while the laptop is idle; on the laptop try to click
  during that move → nothing happens, and input comes back when it ends.

**4. (R) Partner actions other than moves**
- Laptop, one at a time with nothing else moving: P2 shoots an enemy,
  reloads, sets overwatch. If you have them: a Ranger slash at a tile you
  pick, and a Specialist hack (hack screen, pick a reward, result shows).
- Pass: each one plays on both PCs, the action points go down on the
  laptop, and the next P2 soldier can act afterwards.
- Then: start a move with P2 soldier A and, while A walks, have P2 soldier
  B shoot. Pass: B's shot plays after A, or is refused with a message; the
  laptop isn't left stuck on "waiting" (if refused, B can shoot after A
  stops).

**5. Host view-only clicks**
- PC: select a P2 soldier standing next to a loot drop or door, left-click
  the loot/door → nothing happens. Click one of your own soldiers → it is
  selected. HUD buttons still work.
- **(R)** With one of **your own** soldiers next to loot or a door, click it
  → it loots/opens as normal.

**6. Grenade/rocket and the mouse wheel**
- Laptop, P2 soldier with a grenade or rocket:
  - (a) aim at an enemy, click once, then roll the wheel right away.
    Pass: the blast lands where you clicked.
  - (b) next turn (or another soldier): aim, roll the wheel one notch,
    then click. Note how far the aim jumped and where it lands.
- Tell me which enemy you aimed at in each and what got hit.

**7. Switch off**
- EXPERIMENTAL FIXES → turn "Partner: simultaneous soldier moves" off.
  Move two P2 soldiers one after the other: both moves play, the second
  waits for the first (as in 1.0.6). Turn it back on.

**8. (R) End turn and the alien turn**
- PC: END TURN while a P2 soldier still has actions → the "partner has
  remaining actions" prompt appears and works.
- During the alien turn: both cameras follow the enemy moves (the class
  override that used to do this is gone). The laptop keeps up or catches up
  (a "caught up" status is fine).
- XCOM's next turn: the laptop's input comes back by itself and lands on a
  P2 soldier that can act. Tab and H both cycle P2 soldiers. After a P2
  soldier spends its last action, the laptop moves to the next one that can
  act.

**9. (R) Leave and rejoin mid-mission**
- Laptop: Co-op → LEAVE. Then JOIN BY IP again (the PC keeps hosting; host
  again if it says it isn't).
- Pass: the laptop replays from the start and catches up with no crash;
  P2 still owns the same soldiers and can move one.

**10. Mission end**
- Finish or evac: the PC finishes as normal; the laptop shows the mission
  summary with MAIN MENU, which goes to the main menu.

**Save logs:** `local\m7-logs\m7-108-pc-1.log` and `m7-108-laptop-1.log`
(close the game first).

## Instance 2: mod mismatch, then the old Skirmish save
**11. 50-mod mismatch**
- Laptop: turn on **Fair Lost Targeting** (1123260291), launch.
- PC: load the older Skirmish save (`Plot_CTY_Extract_LgObj_Plaza`),
  HOST BY IP. Laptop: JOIN BY IP.
- Pass: laptop shows CO-OP: DIFFERENT MODS OR DLC naming Fair Lost
  Targeting. No disconnect before the dialog.
- Laptop: quit. Save its log as `m7-108-laptop-2-mismatch.log` **before**
  relaunching.

**12. Old save replay (DoNoiseAlert)**
- Laptop: turn Fair Lost Targeting off, launch. PC: if it no longer says it
  is waiting for the partner, HOST BY IP again.
- Laptop: JOIN BY IP.
- Pass: the laptop replays past the alien turn (frame 310, DoNoiseAlert)
  with no crash. Move one P2 soldier once to confirm play goes on.

**Save logs:** `m7-108-pc-2.log` and `m7-108-laptop-2.log`.

## Optional
- A Workshop mod with an accented or non-Latin name enabled on both, then
  join: should join as in step 1.

## Not in this run (before the 1.1 upload)
- A Steam-invite join with a friend on 1.0.8 or later: the handshake
  changed since the 1.0.5 friend run (paced mod-list pieces).

## What I'll check in the logs (no need to read them yourself)
- Both: `verbose=True` on the Coop fixes line; log sizes (Verbose is on
  now, so I'll note how big they get).
- Step 1: `sending 10 content part(s)`, `mods and DLC match`, no
  `bunch overflowed` or `REFUSED`.
- Step 4: `guest ability ... applied` or `refused` for each action, no
  order stuck past 13 s.
- Step 6: the laptop's `Coop aim (guest): sent` tile against the PC's
  `Coop aim (host): applied` tile; `Coop wheel (guest)` lines for each
  floor step.
- Steps 3, 4 and 6: `Coop click (guest)` and `not sent` lines for dropped
  clicks.
- Step 9: a second history request and `guest is following` on the PC.
- Step 11: `CONTENT MISMATCH` on the PC, no overflow.
- Step 12: no `BuildVisualizationForNoiseAlert` error.
