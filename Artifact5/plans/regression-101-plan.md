# 1.0.1 regression run: every open question (draft, 2026-11-30)

**Kc (2026-11-30, on the laptop):** "construct an incredibly comprehensive
testing series to resolve every open question/answer, and treat this as a
full regression run. You may request up to five seperate matches though I
would prefer to only play through two to completion at most. Save it to a
plan so the PC can reference it later"

**Status:** saved on Kc's request. **Kc answered the five questions and
asked for the full checklist (2026-11-30, Session 12, on the PC)**, taken
as approval; answers under "Questions for Kc". Run sheet:
checklists/regression-101.md (friend: checklists/regression-101-friend.md).
**Run 2026-11-30 to 12-01 (logs in local\m7-logs\, m7-101-*); results in
LOG.md, "Session 12 (continued): 1.0.1 regression run read".** Match 4
(Steam) not run yet. Plan error found in the run: step M1.6 "Laptop: End
asks first" is wrong; Backspace/End are host-only by design
(X2TC_CoopInput.uc L94-97). Nothing here changes code. Every result is a **guess** until a step below
shows it.

**Sources:**
- plans/patch-101-plan.md (what 1.0.1 changed, its "Test" section);
- research/code-audit-1.0.md (findings 1-13);
- release/known-issues.md;
- a sweep of LOG.md for open items (2026-11-30, Session 11; LOG.md line
  numbers in brackets, spot-checked).

## Shape of the run
| # | Match | Length | Setup | Verbose | Main purpose |
|---|---|---|---|---|---|
| 1 | Campaign mission | **Full** | PC host, laptop partner, direct IP | ON | Everything a player does; same-turn check; campaign results |
| 2 | Skirmish stress | **Full** | PC host, laptop partner, direct IP | OFF | Release settings; Lost and MECs; lag, skip-ahead; camera override off |
| 3 | Skirmish, small | Short (~4 turns) | PC host, laptop partner, direct IP | OFF | Every leave and rejoin path; SAFE MODE |
| 4 | Steam (optional) | Short (~3 turns) | PC host, friend over Steam | OFF | The Steam path, untested since 0.9.8 |
| 5 | Mismatch | Join only | PC on Workshop 1.0.0, laptop on 1.0.1 | OFF | Version dialog; protocol split |

Two full matches (1, 2), as Kc prefers. Match 4 needs a second Steam
account (question 1). Without one, the Steam path stays untested and is
reported that way.

**Symbols:** ⏱ note the clock time. 📷 screenshot (Win+Shift+S) into
`local\m4-logs\` with the name given. **[Q]** = the open question this
step closes (table at the end).

**Logs:** `local\m4-logs\m4-101-<pc|laptop|friend>-<match>.log`, e.g.
`m4-101-pc-1.log`, the convention used up to 1.0.0. If the game is
restarted within a match, add a letter: `m4-101-laptop-3b.log`. Copy
Launch.log after **each** quit, because the next launch overwrites it.

## Part 0: setup (both PCs, no match)
**Paths:**
- PC: game `D:\SteamLibrary\steamapps\common\XCOM 2`; SDK
  `D:\SteamLibrary\steamapps\common\XCOM 2 War of the Chosen SDK`.
- Laptop: game `C:\Program Files (x86)\Steam\steamapps\common\XCOM 2`;
  SDK `C:\Program Files (x86)\Steam\steamapps\common\XCOM 2 War of the
  Chosen SDK`.

1. **Build ID** on both, from `steamapps\appmanifest_268500.acf`. The
   laptop read 8270065 on 2026-11-30. If either differs, stop and tell
   me: every earlier result is on 8270065.
2. **Build 1.0.1** with the build task (PC, from `Artifact5`), then
   package it:
   ```
   python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.0.1
   ```
   **Laptop:** install the zip from `local\release\` as in the 0.9.x runs,
   or build there with the laptop paths (question 2). If a build fails,
   paste me the output and stop.
3. **Local copy, not the Workshop copy (both PCs):** in AML, untick the
   Workshop "Fireteam: Networked Co-Op" entry and turn the game's
   `XComGame\Mods` directory back on (it was turned off for the Workshop
   test, LOG.md L8874). Exactly one Fireteam entry ticked, plus the
   Highlander. Don't unsubscribe: Match 5 uses the Workshop copy.
4. **Same mods and DLC on both** as in every earlier run (DLC 1-3, TLE,
   the Highlander). No developer console, no edited configs.
5. **Start the game on both.** Main menu:
   - the CO-OP button reads **CO-OP (v1.0.1)**; 📷 `m4-101-menu.png`
     (PC);
   - the launcher shows "Fireteam: Networked Co-Op".
6. **New CO-OP screen (B3), on the laptop.** Click CO-OP each time:
   - a small screen with JOIN (STEAM), JOIN BY IP and CANCEL; 📷
     `m4-101-joinscreen.png`;
   - **Escape** closes it, and nothing else opens ⏱;
   - **right-click** closes it;
   - **CANCEL** closes it;
   - a controller's **B**, only if one is plugged in;
   - **JOIN BY IP** opens the address box; cancel that box;
   - **JOIN (STEAM)** starts a Steam join and the button reads CO-OP:
     CANCEL (or it says no invite); cancel it.
   - After all that, the main menu still works (open Options and back).
7. **Quit both games** and keep these two logs as `m4-101-pc-0.log` and
   `m4-101-laptop-0.log` (load path and join-screen lines).

## Match 1 (FULL): a campaign mission, Verbose ON
**Why a campaign:** campaign results were last checked in 0.8.0b
(LOG.md L4615). Bonds, regained actions and owner memory only exist
there. Pick a mission where the partner can take a Specialist, a Ranger
or a Reaper, and ideally a Grenadier or Support with Suppression
(question 3). A Chosen is welcome, not required.

**Before the mission:** note your squad's XP, ranks, health, and the
Avenger's supplies, intel and loot counts. 📷 the squad screen and the
resource bar (`m4-101-before-*.png`).

**Join**
1. **Both:** at turn 1, open CO-OP: EXPERIMENTAL FIXES and tick
   **Verbose log** (it resets every launch). The PC's log should say
   `verbose=True`.
2. **PC:** HOST BY IP. **Laptop:** main menu, CO-OP, JOIN BY IP, the
   PC's address. ⏱
   - The laptop loads the mission. If it stays on a loading screen
     for more than 2 minutes, 📷 and note it **[map command, B2]**.
3. **Owner memory [Q-owner]:** before you change anything on SQUAD, note
   whether the soldiers the laptop had in a 1.0.0 game of this campaign
   are already the laptop's.
4. **PC:** SQUAD: give the laptop 2-3 soldiers: the Specialist, the
   Ranger or Reaper, and one more.

**Shared turn: the SPEC M4 same-turn check (5 turns)**
5. For **5 XCOM turns** in a row, **both** act in the same turn: at
   least one move and one other action each. Now and then click at about
   the same moment, to test the "one action at a time" rule. ⏱ at the
   start of each turn.
   - Note any action that didn't go through, a double move, or a
     FRIENDLY ACTION banner that stayed up **[shared checks, C5]**.
6. **End turn [Q-endturn]** (once each, on different turns):
   - **Host:** the game's own End Turn icon is greyed while the laptop
     can act;
   - **Host:** Backspace asks first; say No;
   - **Laptop:** End asks first; say No;
   - **Laptop:** CO-OP: END TURN, Yes: the host gets the "partner is
     ready" message;
   - the turn ends by itself once nobody can act.
7. **Keys over the game's menus [Q-keys, audit 11, guess]:**
   - **PC**, during XCOM's turn: Escape (pause menu), then press
     **Backspace**. Does a co-op end-turn prompt open over the pause
     menu? 📷 if so. Close it all.
   - **Laptop:** the same with **End**, and with **Tab**: does the
     selected soldier change behind the menu?
8. **Status line and READY [Q-overlap, audit 11, guess]:** after the
   laptop's END TURN, while it waits: do the status line and the
   END TURN (READY) button overlap? 📷 `m4-101-ready.png` (laptop).

**Abilities and orders (the laptop, unless marked)**
9. **Melee to a picked tile [Q-melee, C5]:** a Ranger slash, picking an
   attack tile that isn't the nearest. The Ranger goes to that tile on
   both screens.
10. **Reaper sword [Q-reaper, LOG.md L6739]:** if a Reaper is in the
    squad, the same with its sword.
11. **Heal [Q-heal]:** the laptop's Specialist heals a PC soldier (known:
    no highlight). Does the heal apply?
12. **Grenade or other area ability:** works; the extra move line is
    known.
13. **Suppression [Q-suppr]:** a Grenadier or Support Suppresses an
    enemy (either PC). Note whether the enemy's shot at that soldier
    showed a lower aim. Log line: `Suppression (co-op)`.
14. **Flank [Q-flank]:** a flanking shot from each PC. Does the shot's
    crit chance on screen match what single player shows for that
    soldier? 📷 `m4-101-flank.png`.
15. **Bonds and regained actions [Q-bond]:** if a bonded pair is in the
    squad, use Teamwork to give the laptop's soldier an action back. Can
    the laptop use it? Is the banner right (not "out of moves")?
16. **Mouse wheel [Q-wheel]:** if the laptop has a USB mouse, does the
    wheel change floors? (The touchpad never sent wheel events.)
17. **Waypoints, doors (known issues, re-check only):** Ctrl+right-click
    a move; left-click a door. Still broken? The hotbar's Open still
    works?

**Hacks**
18. **Laptop's hack [Q-hack, B7]:** the Specialist hacks something
    (objective or tower). The meter shows the host's roll; the reward
    applies. ⏱
19. **Host's hack, watched [Q-hackwatch]:** the PC hacks while the
    laptop watches. The laptop's copy closes; its cursor works after.
    ⏱
20. **A failed hack (if it happens):** what the laptop sees (known: no
    penalty shown).

**Saving and pause**
21. **Host save during co-op [Q-save]:**
    - the PC saves from the pause menu **between** actions: it works;
    - the PC tries to save **while** a laptop action plays: note what
      happens (known: can't).
    - Quicksave and quickload do nothing while connected.
22. **Laptop's pause menu** during the alien turn: opens and closes;
    Options shows Zip Mode as the laptop has it.

**Lag**
23. From turn 6, **both turn Zip Mode on.** Note any alien turn that
    looks stuck **[Q-zip]**, and how far the laptop falls behind on big
    turns.
24. Note any unit in the wrong place, the turn countdown off by one, or
    a loot marker that stays **[Q-visual]**.

**Chosen (if one shows up) [Q-chosen]:** the reveal, name card and
taunts play on both screens.

**End**
25. **Evac [Q-evac]:** evac at least one laptop soldier, ideally one
    with 0 actions left (EVAC is free). No FRIENDLY ACTION on the
    laptop; no tutorial movie.
26. **Mission end:** win or evac all. The laptop gets CO-OP: MISSION
    OVER and returns to the main menu; no crash for 1 minute after.
    ⏱
27. **Campaign results [Q-campaign, SPEC M5]:** on the PC's Avenger,
    compare with your notes and screenshots: XP and promotions, wounds
    and recovery times, deaths, loot and resources. 📷
    `m4-101-after-*.png`. Note anything that looks wrong.
28. **Quit both.** Logs `m4-101-pc-1.log`, `m4-101-laptop-1.log`.

## Match 2 (FULL): Skirmish stress, Verbose OFF (release settings)
**Setup (PC, Skirmish):** a large map; enemies including **the Lost**
and **ADVENT MECs**; a Chosen if Skirmish offers one. Six soldiers: a
high-rank **Specialist** for each PC (Haywire), and a Grenadier ranked
high enough to have **Suppression** (added 2026-11-30: Match 1's campaign
squad may not have it). Verbose stays **off** on both, so this match shows
what players get. The Grenadier Suppresses an enemy once **[Q-suppr]**.

1. **Join** as in Match 1, steps 2 and 4. The laptop takes 3 soldiers,
   one of them a Specialist.
2. **Haywire from each PC [Q-mc]:** each Specialist Haywire-controls a
   MEC, then end the turn.
   - The alien turn doesn't wait on the MECs. ⏱
   - On the next XCOM turn, the **PC** can select and move both MECs
     (they're the host's).
   - Kill a controlled MEC, or let control run out: no hang.
3. **Lost turns [Q-lost, Q-lag]:** play at least **10 turns**, including
   big Lost turns.
   - The laptop: sped-up alien turns (fast mode), and does the screen
     jump ahead when far behind? ⏱ at each jump.
   - After a jump: units in place? A soldier running on? Lights off?
     **[Q-visual]**
   - Any freeze longer than 30 s: ⏱ and 📷.
4. **Camera override off [Q-camera, audit 6]:** from turn 4, on **both**
   PCs, untick only **Camera: follow moves (override)** on EXPERIMENTAL
   FIXES. Keep **Camera: follow moves (watcher)** ticked.
   - Do both cameras still follow your partner's moves and the enemies'
     moves? ⏱
   - Any enemy that moves before the camera gets there? (That is the one
     difference the audit expects.)
   - This decides whether 1.0.2 can drop the game's only class override.
5. **Zip Mode:** the PC on, the laptop **off** for 3 turns, then on.
   Does the laptop fall further behind with it off? **[Q-zip]**
6. **Moving two soldiers [known]:** the laptop moves a second soldier
   while the first is still moving: still refused?
7. **Mission end** as in Match 1, step 26.
8. **Quit both.** Logs `m4-101-pc-2.log`, `m4-101-laptop-2.log`.

## Match 3 (short): every leave and rejoin path
**Setup:** a small Skirmish, 4 soldiers, Verbose off. PC HOST BY IP; the
laptop joins and gets 2 soldiers. Play one turn. Wait about 10 s between
steps. ⏱ every step.

1. **LEAVE [Q-leave, B5]:** the laptop clicks LEAVE.
   - Laptop: back to the main menu with **no** HOST DISCONNECTED dialog.
   - PC: plays on alone; the PC can select every soldier and save.
2. **Rejoin by IP:** the laptop joins again: its two soldiers come back.
   Play one action each.
3. **Pause-menu quit [B5]:** the laptop: Escape, Exit to main menu.
   Again no HOST DISCONNECTED. Rejoin.
4. **Early drop [Q-earlydrop, B1, audit 1]:** the laptop starts a JOIN
   BY IP, and while it shows "receiving the mission", **close the
   laptop's game** (Alt+F4, or Task Manager, End task). ⏱
   - Copy the laptop's Launch.log now (`m4-101-laptop-3a.log`).
   - Restart the laptop's game and rejoin. **Expected (1.0.1): it
     joins.** In 1.0.0 every rejoin after this was refused.
5. **Partner vanishes mid-turn [Q-vanish, 0.8.7 item 6]:** while one of
   the laptop's actions plays, end the laptop's game with Task Manager.
   ⏱
   - PC: within about 60 s, FRIENDLY ACTION goes away, End Turn works,
     the PC can save. Note how long it took.
   - Copy the laptop's log (`m4-101-laptop-3b.log`), restart, rejoin
     once more.
6. **SAFE MODE [Q-safe]**, on the PC, mid-turn: EXPERIMENTAL FIXES,
   tick SAFE MODE, close the screen, move one soldier, open the screen
   again, untick SAFE MODE. Nothing breaks? The same once on the laptop.
7. **Verbose switched mid-session [Q-verbose, B9]:** tick Verbose on
   both, play one action each, untick it.
8. **Host leaves [Q-hostleave, LOG.md L68-69]:** last, the **PC** quits
   to the main menu mid-turn.
   - Laptop: **HOST DISCONNECTED** must still appear (1.0.1 hides it
     only after the laptop's own leave), then the main menu.
   - No crash on either for 1 minute. ⏱
9. **Quit both.** Logs `m4-101-pc-3.log`, `m4-101-laptop-3c.log` (plus
   3a and 3b from above).

## Match 4 (short, optional): the Steam path
Only with a friend, or a second Steam account on the laptop
(question 1). The friend installs the 1.0.1 zip, not the Workshop copy.

1. **Friend:** start the game and stay on the main menu.
2. **PC:** a small Skirmish, HOST (STEAM), invite the friend. ⏱
3. **Friend:** accept from Steam. The mission loads with no other click
   **[Q-steam]**. ⏱ If a lobby or a box appears, 📷 and note the words.
4. Squad split; both act for 2 turns.
5. **Steam rejoin [Q-steamrejoin]:** the friend clicks LEAVE, then
   rejoins from the same invite (or CO-OP, JOIN (STEAM)). ⏱
6. **Optional:** the friend quits the game; the PC invites again; the
   friend accepts with the game closed. Expected to fail (known issue,
   "start the game first"). Note what happens.
7. **Friend's build ID** from their appmanifest (missing since M2).
8. Logs `m4-101-pc-4.log`, `m4-101-friend-4.log`. The friend's log holds
   their Windows user name and IPs; it stays in `local\`.

## Match 5 (join only): the version check
Checks the new dialog text (B4) and that 1.0.0 and 1.0.1 can't play
together (the CMD_SETTINGS change, C1).

1. **PC:** in AML, untick the local copy and tick the Workshop copy
   (1.0.0). The PC's log should name `workshop\content\268500\3847962847`.
2. **Laptop:** keeps the local 1.0.1.
3. **PC:** a small Skirmish, HOST BY IP. **Laptop:** JOIN BY IP. ⏱
   - Laptop: **CO-OP: VERSION MISMATCH**, saying "This PC runs
     **Fireteam** 1.0.1 and the host runs 1.0.0". 📷
     `m4-101-mismatch.png`.
   - PC: no history sent; it plays on.
4. **Swap back (optional):** the PC on local 1.0.1, the laptop on the
   Workshop 1.0.0, and join again. The 1.0.0 laptop's dialog still
   says "X2TacticalCoop" (the old text). That just confirms both
   directions refuse.
5. **Mods mismatch (optional, question 4):** tick one extra mod you
   trust on one PC only; join; the mismatch message names it. Untick it
   afterwards.
6. **Put both back on local 1.0.1** until the re-upload. Logs
   `m4-101-pc-5.log`, `m4-101-laptop-5.log`.

## Part 6: checks without a match
1. **Avenger save without the mod [Q-nomod, LOG.md L8056-8058]:** after
   Match 1, save on the Avenger. Untick Fireteam in AML, load that save,
   look around the Avenger and start nothing. Then quit and tick it
   again. Expected from source: no missing-mod warning. Note any warning
   word for word. Log `m4-101-pc-6.log`.
2. **Optional, Skirmisher [LOG.md L8048-8053, guess]:** a single-player
   mission with the mod on and no co-op: a Skirmisher conceals, then
   tries to act. Acts normally? (Tells whether the mod's passive is
   involved.)

## Part 7: after the test
I read every log and report it in LOG.md. If it passes:
1. Kc updates release/known-issues.md (I draft it), the Workshop
   change note, and re-uploads item 3847962847.
2. Both PCs: back to the Workshop copy (as on 2026-11-29). Start the
   game once: the log names `workshop\content\268500\3847962847` and the
   button reads CO-OP (v1.0.1). No match needed.

## What I'll look for
| Area | Lines (PC = host, L = laptop) |
|---|---|
| Start-up | `version 1.0.1`; `Checking DLC installation for ...\XComGame\Mods\X2TacticalCoop`; fixes line `verbose=False`; `Main menu listener loaded`; `online-check callback cleared (main menu)` |
| Join screen | L: `CO-OP join screen closed (Esc, B or right-click)`, `CO-OP join screen cancelled` |
| Join | PC: `sending history, frames=`; L: no `isn't a plain "open" command` line; mods and DLC matched |
| Same turn | `Coop sync (...): turn begin` identical on both (Verbose, Match 1); partner abilities and moves applied in order; no refusals |
| Melee | PC: `melee path of N tiles used` |
| Hacks | L: the host's roll shown; `holding the hack screen`; the hack log line names the hack, not `StandardMove (roll 0)` |
| Rules | `Flanking (co-op)`; `Suppression (co-op)` |
| Mind control | PC: `joined the group of its controller` |
| Lag | `Coop catch-up: fast mode ON/OFF`; `Coop skip-ahead:` and `after the jump` |
| Camera | `Coop fixes: Camera: follow moves (override) switched OFF` |
| Leave | L: `connection closed by this PC (leaving)`, no `host disconnected during the mission`; PC: `the partner is gone (it was following)`, `a rejoin will get the whole mission again` |
| Early drop | PC: `the partner is gone (before its replay started)`; on the rejoin `sending history`, never `history already sent` |
| Host leaves | L: `WARNING: the host disconnected during the mission` and the dialog |
| Version | L: `VERSION MISMATCH: the host runs 1.0.0`; PC: `the history will not be sent` |
| Errors | any redscreen, `Accessed None` naming X2TC, crash, or AI-group warning |

## Open questions this run closes
| Tag | Question | Step | Closed when |
|---|---|---|---|
| B1-B9, C1-C5 | Does each 1.0.1 change work and break nothing? | all | Every row above as expected |
| Q-earlydrop | Rejoin after a drop while receiving the mission (audit 1) | M3.4 | The rejoin joins |
| Q-leave | No HOST DISCONNECTED after the partner's own leave | M3.1, M3.3 | No dialog, both ways |
| Q-hostleave | The partner when the host leaves mid-mission (carried over since M3 Stage 6) | M3.8 | Dialog, menu, no crash |
| Q-vanish | The host is never stuck by a vanished partner (0.8.7 item 6, never built) | M3.5 | Unlocked within ~60 s |
| Q-steam, Q-steamrejoin | Steam join and rejoin on 1.0.x (last 0.9.8; rejoin never) | M4 | Both work |
| Q-campaign | Campaign results (last checked 0.8.0b) | M1.27 | Match the notes |
| Q-owner | Owner memory after a mod update (guess) | M1.3 | Remembered, or not |
| Q-endturn | Backspace/End and the greyed icon (friend-setup step 10) | M1.6 | As written in friend-setup |
| Q-keys, Q-overlap | Audit 11 guesses | M1.7, M1.8 | Seen or not |
| Q-melee, Q-reaper | Melee paths after the tile-packing change; the Reaper's sword | M1.9-10 | Picked tile on both |
| Q-suppr, Q-flank | Single-player rules in co-op (never seen on screen) | M1.13-14 | Lines and the shot UI agree |
| Q-bond | Regained actions and bonds (untested) | M1.15 | The laptop can act |
| Q-wheel | Mouse wheel with a real mouse (never tested) | M1.16 | Floors change, or not |
| Q-hack, Q-hackwatch | Hacks after the cleanup | M1.18-19 | Roll shown; cursor free |
| Q-save | Host save between and during partner actions | M1.21 | Between works; during noted |
| Q-zip | Zip Mode and stuck alien turns (one unconfirmed report) | M1.23, M2.5 | Seen or not |
| Q-visual | Misplaced units, countdown, loot after jumps (known) | M1.24, M2.3 | Still seen or not |
| Q-chosen | Chosen on both screens (last 0.9.3) | M1, M2 | If one shows up |
| Q-evac | Evac at 0 actions after 0.9.11 (not retested) | M1.25 | No banner, no movie |
| Q-mc | Haywire from both PCs after the cleanup | M2.2 | No hang; the host moves the MECs |
| Q-lost, Q-lag | The Lost since 0.9.3; skip-ahead with Verbose off | M2.3 | No hang; jumps logged |
| Q-camera | Can the class override go (audit 6)? | M2.4 | Cameras follow without it |
| Q-safe, Q-verbose | SAFE MODE (last 0.8.4b); Verbose-gated diagnostics | M3.6-7 | No breakage; lines only with Verbose |
| B4, C1 | Version dialog text; 1.0.0 against 1.0.1 | M5 | Refused, "Fireteam" |
| Q-nomod | Avenger save without the mod | P6.1 | Loads; warning noted |

## Not covered by this run (and why)
- **Needs new code first (1.0.2 or later):** lag growth's cause,
  Ctrl+right-click waypoints, doors, the crate airlift, the AoE move
  line, the host's hack result on the partner, hacker-owned units,
  moving two soldiers at once, the session-only passive (audit 2), the
  camera idea for 1.0.2. This run only re-observes them.
- **Can't be forced:** the 0.9.3 crash after a join, enemy health bars in
  the fog, the stuck cursor after a hack (never reproduced). If one
  happens, ⏱ 📷 and keep the log.
- **Not reachable in two full matches:** Avenger Defense, Chosen
  Stronghold, the final missions, retaliation. They stay "not tested".
- **Out of scope:** more than two players (needs a third PC and code),
  LWOTC and other overhauls, a game without DLC, the deferred file
  deletions (1.0.2, after this run).
- **Not test items:** the Workshop page, the GitHub README, the show and
  tell.

## Questions for Kc
1. **Steam (Match 4):** is a friend or a second Steam account available
   before the re-upload? If not, Match 4 is skipped and the Steam path
   stays "last tested 0.9.8".
2. **The laptop's build:** install the PC's zip (as before) or build on
   the laptop with its own SDK?
3. **Match 1's mission:** which campaign save and mission? Ideally a
   Specialist, a Ranger or Reaper, a Grenadier or Support, and a
   bonded pair.
4. **Match 5, step 5:** is there a mod you'd tick on one PC only for the
   mismatch check, or skip it?
5. **Task Manager (Match 3, steps 4-5):** OK to end the laptop's game
   that way? Only the host saves, so the laptop loses nothing.

**Kc's answers (2026-11-30, Session 12):**
1. "I could potentially get a friend to help with m4." Match 4 stays
   optional; the friend uses checklists/regression-101-friend.md.
2. "all dev builds will be built by PC and I will share the zip." The
   laptop (and the friend) install the PC's zip.
3. "I will load an existing level to test the majority of those, though I
   might not be able to check suppression as it is a mid grenadier
   ability." Match 1 uses an existing save. **Change:** Suppression is
   also checked in Match 2 (a Skirmish Grenadier ranked high enough), so
   Q-suppr doesn't depend on the campaign squad.
4. "I can test with an extra mod, sure." Match 5 step 5 is in; Kc picks
   the mod.
5. "Yeah killing with task manager is fine."
