# 1.0.1 regression run: checklist (PC host + laptop partner)

Plan: plans/regression-101-plan.md (approved 2026-11-30 with Kc's
answers). Everything new in 1.0.1 is a **guess** until this run shows it.

**Symbols:** ⏱ note the clock time. 📷 screenshot (Win+Shift+S) into
`local\m4-logs\` under the name given. **[Q-...]** is the open question
the step closes (plan, last table). If something doesn't come up, write
"didn't come up". Anything that looks wrong: ⏱, 📷, and carry on.

**Logs:** after **every** quit, copy Launch.log right away (the next start
replaces it):
- PC: `C:\Users\Kc\Documents\My Games\XCOM2 War of the Chosen\XComGame\Logs\Launch.log`
- Laptop: the same path under the laptop's Documents.

Name each copy `m4-101-<pc|laptop|friend>-<match>.log` in
`local\m4-logs\` on the PC. A restart within a match adds a letter
(`m4-101-laptop-3b.log`).

**Suggested order:** Part 0, Match 1, Part 6 (right after Match 1),
Match 2, Match 3, Match 4 (if the friend is free), Match 5 last (it
switches the PC to the Workshop copy). Matches can be on different days.

---

## Part 0: setup (no match)
### PC
- [ ] 1. **Build ID:** open `D:\SteamLibrary\steamapps\appmanifest_268500.acf`;
  `buildid` should be **8270065** (it was on 2026-11-30). If not, stop
  and tell me.
- [ ] 2. **Build** (cmd, from `Artifact5`):
  ```
  powershell.exe -NonInteractive -ExecutionPolicy Unrestricted -File "mod\.scripts\build.ps1" -srcDirectory "%CD%\mod" -sdkPath "D:\SteamLibrary\steamapps\common\XCOM 2 War of the Chosen SDK" -gamePath "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen" -config default
  ```
  If it fails, paste me the output and stop.
- [ ] 3. **Package:**
  ```
  python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.1
  ```
  The zip lands in `local\release\`. Copy it to the laptop (and to the
  friend, for Match 4).
- [ ] 4. **AML:** untick the Workshop **Fireteam: Networked Co-Op**; turn
  the game's `XComGame\Mods` directory back on; tick the local Fireteam.
  Exactly one Fireteam ticked, plus the Highlander. **Don't unsubscribe**
  (Match 5 needs the Workshop copy).

### Laptop
- [ ] 5. **Build ID:** `C:\Program Files (x86)\Steam\steamapps\appmanifest_268500.acf`,
  `buildid` **8270065**.
- [ ] 6. **Install the zip:** if
  `C:\Program Files (x86)\Steam\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods\X2TacticalCoop`
  exists, delete it; unzip the PC's 1.0.1 zip into that `Mods` folder.
- [ ] 7. **AML:** same as step 4: Workshop Fireteam unticked (still
  subscribed), the `XComGame\Mods` directory on, the local Fireteam
  ticked.

### Both
- [ ] 8. Same DLC (1-3, TLE) and the same mods as every earlier run. No
  `-allowConsole`, no edited configs.
- [ ] 9. **Start the game on both.** The main menu's bottom row reads
  **CO-OP (v1.0.1)**. 📷 `m4-101-menu.png` (PC). The launcher shows
  "Fireteam: Networked Co-Op".

### New CO-OP screen (laptop)
Click CO-OP before each line:
- [ ] 10. A small screen with **JOIN (STEAM)**, **JOIN BY IP** and
  **CANCEL**. 📷 `m4-101-joinscreen.png`
- [ ] 11. **Escape** closes it, and nothing else opens. ⏱
- [ ] 12. **Right-click** closes it.
- [ ] 13. **CANCEL** closes it.
- [ ] 14. A controller's **B** closes it (only if a pad is plugged in).
- [ ] 15. **JOIN BY IP** opens the address box; cancel the box.
- [ ] 16. **JOIN (STEAM)**: the button reads CO-OP: CANCEL (or a "no
  invite" message); cancel it.
- [ ] 17. The main menu still works: open Options, then back out.
- [ ] 18. **Quit both.** Logs `m4-101-pc-0.log`, `m4-101-laptop-0.log`.

---

## Match 1 (FULL): campaign mission from an existing save, Verbose ON
**Squad, ideally:** a Specialist, a Ranger or Reaper, a bonded pair. A
Grenadier with Suppression is a bonus; if there isn't one, Match 2 covers
it. A Chosen is welcome, not needed.

### Before the mission
- [ ] 1. Note the squad's ranks, XP (soldier screen), health, and the
  Avenger's supplies, intel and loot. 📷 `m4-101-before-squad.png`,
  `m4-101-before-resources.png`.
  - If your save is already **inside** the mission: note each soldier's
    rank and HP in tactical instead, and write down which save you
    loaded. The Avenger numbers come after.

### Join
- [ ] 2. **Both:** start the game, PC loads the save. Once in the mission,
  both open the Co-op icon, **EXPERIMENTAL FIXES**, tick **Verbose log**
  (it resets every launch).
- [ ] 3. **PC:** Co-op icon, **HOST BY IP**. **Laptop:** main menu, CO-OP,
  JOIN BY IP, the PC's address. ⏱
  - If the laptop sits on a loading screen over 2 minutes: 📷 and ⏱
    **[map command]**.
- [ ] 4. **Owner memory [Q-owner]:** before touching SQUAD, are the
  laptop's soldiers from a 1.0.0 game of this campaign already the
  laptop's? (Yes / no / no earlier co-op in this campaign.)
- [ ] 5. **PC:** CO-OP: SQUAD, give the laptop 2-3 soldiers: the
  Specialist, the Ranger or Reaper, one more.

### Shared turn: the same-turn check (5 turns)
- [ ] 6. For **5 XCOM turns** in a row, **both** act in the same turn: at
  least one move and one other action each. Now and then click at about
  the same moment. ⏱ at the start of each turn.
  - Note any action that didn't happen, a double move, or a FRIENDLY
    ACTION banner that stayed up.

### End turn [Q-endturn] (once each, on different turns)
- [ ] 7. **PC:** the game's own End Turn icon is greyed while the laptop
  can act.
- [ ] 8. **PC:** Backspace asks first; say **No**.
- [ ] 9. **Laptop:** End asks first; say **No**.
- [ ] 10. **Laptop:** CO-OP: END TURN, **Yes**: the PC gets the "partner is
  ready" message.
- [ ] 11. A turn ends by itself once nobody can act.

### Keys over menus and the READY button [Q-keys, Q-overlap]
- [ ] 12. **PC**, XCOM's turn: Escape (pause menu), then **Backspace**.
  Does a co-op end-turn prompt open over the pause menu? 📷 if so. Close
  everything.
- [ ] 13. **Laptop:** Escape, then **End**: same question. Then Escape,
  then **Tab**: does the selected soldier change behind the menu?
- [ ] 14. **Laptop**, after its END TURN, while waiting: do the status line
  and **END TURN (READY)** overlap? 📷 `m4-101-ready.png`

### Abilities (the laptop, unless marked)
- [ ] 15. **Melee to a picked tile [Q-melee]:** Ranger slash, picking an
  attack tile that isn't the nearest. Same tile on both screens?
- [ ] 16. **Reaper sword [Q-reaper]:** the same, if a Reaper is in the
  squad.
- [ ] 17. **Heal [Q-heal]:** the laptop's Specialist heals a PC soldier (no
  highlight is known). Does the heal apply?
- [ ] 18. **Grenade or other area ability:** works (the extra move line is
  known).
- [ ] 19. **Suppression [Q-suppr], only if a Grenadier has it:** Suppress
  an enemy. Does that enemy's shot show lower aim? Otherwise "Match 2".
- [ ] 20. **Flank [Q-flank]:** a flanking shot from **each** PC. Does the
  shot's crit chance look like single player's for that soldier? 📷
  `m4-101-flank.png`
- [ ] 21. **Bond [Q-bond]:** with a bonded pair, Teamwork gives the
  laptop's soldier an action back. Can the laptop use it? Banner right
  (not "out of moves")?
- [ ] 22. **Mouse wheel [Q-wheel]:** with a USB mouse on the laptop, does
  the wheel change floors?
- [ ] 23. **Known issues, re-check only:** Ctrl+right-click waypoint move;
  left-click a door. Still broken? Does the hotbar's Open still work?

### Hacks
- [ ] 24. **Laptop's hack [Q-hack]:** the Specialist hacks an objective or
  tower. The meter shows the host's roll; the reward applies. ⏱
- [ ] 25. **PC's hack, watched [Q-hackwatch]:** the PC hacks while the
  laptop watches. The laptop's hack screen closes and its cursor works
  after. ⏱
- [ ] 26. **A failed hack, if one happens:** what the laptop sees (no
  penalty shown is known).

### Saving and pause [Q-save]
- [ ] 27. **PC** saves from the pause menu **between** actions: works.
- [ ] 28. **PC** tries to save **while** a laptop action plays: note what
  happens (can't is known).
- [ ] 29. Quicksave and quickload do nothing while connected.
- [ ] 30. **Laptop's** pause menu during the alien turn opens and closes;
  Options shows Zip Mode as the laptop has it.

### Lag [Q-zip, Q-visual]
- [ ] 31. From turn 6, **both** turn Zip Mode **on**. Note any alien turn
  that looks stuck, and how far the laptop falls behind on big turns. ⏱
- [ ] 32. Note any unit in the wrong place, the turn countdown off by one,
  or a loot marker that stays.
- [ ] 33. **Chosen [Q-chosen], if one shows up:** reveal, name card and
  taunts on both screens.

### End
- [ ] 34. **Evac [Q-evac]:** evac at least one laptop soldier, ideally with
  0 actions left. No FRIENDLY ACTION on the laptop, no tutorial movie.
- [ ] 35. **Mission end** (win or evac all): the laptop gets **CO-OP:
  MISSION OVER** and returns to the main menu; no crash for 1 minute. ⏱
- [ ] 36. **Campaign results [Q-campaign]:** on the PC's Avenger, compare
  with step 1: XP and promotions, wounds and recovery times, deaths, loot
  and resources. 📷 `m4-101-after-squad.png`, `m4-101-after-resources.png`
- [ ] 37. **PC:** save on the Avenger (for Part 6) and name the save.
- [ ] 38. **Quit both.** Logs `m4-101-pc-1.log`, `m4-101-laptop-1.log`.

---

## Part 6: checks without a match (PC alone, after Match 1)
- [ ] 1. **Avenger save without the mod [Q-nomod]:** in AML untick
  Fireteam only; start the game; load the step-37 save; look around the
  Avenger; start nothing. Note any warning **word for word** (none is
  expected). Quit; log `m4-101-pc-6.log`. Tick Fireteam again.
- [ ] 2. **Optional, Skirmisher:** single player, mod on, no co-op: a
  Skirmisher conceals, then acts. Acts normally?

---

## Match 2 (FULL): Skirmish stress, Verbose OFF (release settings)
**Setup (PC, Skirmish):** a large map; enemies including **the Lost** and
**ADVENT MECs**; a Chosen if Skirmish offers one. Six soldiers:
- a high-rank **Specialist** for each PC (Haywire);
- a **Grenadier ranked high enough for Suppression**;
- three more of your choice.

Verbose stays **off** on both.

- [ ] 1. **Join** as in Match 1 (HOST BY IP / JOIN BY IP). The laptop gets
  3 soldiers, one a Specialist. ⏱
- [ ] 2. **Suppression [Q-suppr]:** the Grenadier Suppresses an enemy.
  Does that enemy's next shot at that soldier show lower aim? 📷 if you
  see the aim.
- [ ] 3. **Haywire from each PC [Q-mc]:** each Specialist takes control of
  a MEC; end the turn.
  - The alien turn doesn't wait on the MECs. ⏱
  - Next XCOM turn: the **PC** can select and move both MECs.
  - Kill a controlled MEC, or let control run out: no hang.
- [ ] 4. **Lost turns [Q-lost, Q-lag]:** play at least **10 turns**,
  including big Lost turns.
  - Laptop: are alien turns sped up? Does the screen jump ahead when far
    behind? ⏱ at each jump.
  - After a jump: units in place? A soldier still running? Lights off?
  - Any freeze over 30 s: ⏱ 📷
- [ ] 5. **Camera override off [Q-camera]:** from turn 4, on **both** PCs,
  EXPERIMENTAL FIXES, untick only **Camera: follow moves (override)**.
  Keep **Camera: follow moves (watcher)** ticked.
  - Do both cameras still follow the partner's moves and the enemies'? ⏱
  - Any enemy that moves before the camera gets there?
- [ ] 6. **Zip Mode [Q-zip]:** PC on, laptop **off** for 3 turns, then on.
  Does the laptop fall further behind with it off?
- [ ] 7. **Two soldiers at once (known):** the laptop moves a second
  soldier while the first is still moving: still refused?
- [ ] 8. **Mission end:** CO-OP: MISSION OVER, main menu, no crash for 1
  minute. ⏱
- [ ] 9. **Quit both.** Logs `m4-101-pc-2.log`, `m4-101-laptop-2.log`.

---

## Match 3 (short): every leave and rejoin path
**Setup:** a small Skirmish, 4 soldiers, Verbose off. PC HOST BY IP; the
laptop joins and gets 2 soldiers. Play one turn. About 10 s between
steps. ⏱ **every** step.

- [ ] 1. **LEAVE [Q-leave]:** laptop, Co-op icon, LEAVE.
  - Laptop: main menu with **no** HOST DISCONNECTED dialog.
  - PC: plays on alone; can select every soldier and save.
- [ ] 2. **Rejoin by IP:** the laptop's two soldiers come back. One action
  each.
- [ ] 3. **Pause-menu quit [Q-leave]:** laptop, Escape, Exit to main
  menu. No HOST DISCONNECTED. Rejoin.
- [ ] 4. **Early drop [Q-earlydrop]:** laptop starts JOIN BY IP; while it
  shows "receiving the mission", end the laptop's game in **Task
  Manager** (End task). ⏱
  - Copy the laptop's log now: `m4-101-laptop-3a.log`.
  - Restart the laptop's game and rejoin. **Expected: it joins** (1.0.0
    refused every rejoin after this).
- [ ] 5. **Partner vanishes mid-turn [Q-vanish]:** while a laptop action
  plays, end the laptop's game in Task Manager. ⏱
  - PC: within about 60 s, FRIENDLY ACTION goes away, End Turn works,
    the PC can save. **How long did it take?**
  - Copy the laptop's log: `m4-101-laptop-3b.log`. Restart, rejoin once
    more.
- [ ] 6. **SAFE MODE [Q-safe]**, PC, mid-turn: EXPERIMENTAL FIXES, tick
  SAFE MODE, close, move one soldier, reopen, untick SAFE MODE. Nothing
  breaks? Then the same once on the laptop.
- [ ] 7. **Verbose mid-session [Q-verbose]:** tick Verbose on both, one
  action each, untick it. ⏱ when ticked and unticked.
- [ ] 8. **Host leaves [Q-hostleave]**, last: the **PC** quits to the main
  menu mid-turn.
  - Laptop: **HOST DISCONNECTED** appears, then the main menu.
  - No crash on either for 1 minute. ⏱
- [ ] 9. **Quit both.** Logs `m4-101-pc-3.log`, `m4-101-laptop-3c.log`
  (plus 3a and 3b).

---

## Match 4 (short, optional): the Steam path, with a friend
**Before:** send the friend the 1.0.1 zip, `checklists/regression-101-friend.md`,
your DLC list and your mod list (the invite check compares mods and DLC).

- [ ] 1. **Friend:** game started, waiting on the main menu (their sheet).
- [ ] 2. **PC:** a small Skirmish; Co-op icon, **HOST (STEAM)**; invite the
  friend. ⏱
- [ ] 3. **Friend accepts from Steam [Q-steam]:** the mission loads with no
  other click. ⏱ If a lobby or a box appears, ask them for a 📷 and the
  words.
- [ ] 4. Give the friend 2 soldiers; both act for 2 turns.
- [ ] 5. **Steam rejoin [Q-steamrejoin]:** the friend clicks LEAVE, then
  rejoins from the same invite (or CO-OP, JOIN (STEAM)). ⏱
- [ ] 6. **Optional:** the friend quits the game; you invite again; they
  accept with the game **closed**. Expected to fail (known issue). Note
  what happens.
- [ ] 7. **Friend's build ID** (their sheet tells them where).
- [ ] 8. Logs `m4-101-pc-4.log`, `m4-101-friend-4.log`. The friend's log
  holds their Windows user name and IPs: it stays in `local\`.

---

## Match 5 (join only): version and mods checks
- [ ] 1. **PC:** AML, untick the local Fireteam, tick the **Workshop**
  copy (1.0.0). Start the game: the button reads CO-OP (v1.0.0).
- [ ] 2. **Laptop:** stays on local 1.0.1.
- [ ] 3. **PC:** a small Skirmish, HOST BY IP. **Laptop:** JOIN BY IP. ⏱
  - Laptop: **CO-OP: VERSION MISMATCH**, saying it runs **Fireteam**
    1.0.1 and the host runs 1.0.0. 📷 `m4-101-mismatch.png`
  - PC: plays on; nothing was sent.
- [ ] 4. **Optional, swap:** PC on local 1.0.1, laptop on the Workshop
  1.0.0; join again. The 1.0.0 laptop's dialog still says
  "X2TacticalCoop" (old text). Confirms both directions refuse.
- [ ] 5. **Extra mod:** both on local 1.0.1 again. Tick one extra mod you
  trust on **one** PC only (write down which and where). Join; the
  message should name that mod. ⏱ 📷 `m4-101-modmismatch.png`. Untick it.
- [ ] 6. **Both back on local 1.0.1** until the re-upload. Logs
  `m4-101-pc-5.log`, `m4-101-laptop-5.log`.

---

## After the run
- [ ] Send me the log names (or just tell me they're in `local\m4-logs\`),
  your notes and screenshots. I read every log against the plan's "What
  I'll look for" table and record the results in LOG.md with the build
  IDs.
- [ ] If it passes: I draft the known-issues line, the Workshop Change Note
  and a "What's new in 1.0.1" block; you re-upload item 3847962847.
- [ ] Then both PCs back to the Workshop copy; start once and check the
  button reads CO-OP (v1.0.1). I check the log names
  `workshop\content\268500\3847962847`.
