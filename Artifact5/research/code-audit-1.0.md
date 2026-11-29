# Code audit of 1.0.0 (2026-11-29)

The audit planned in plans/m4-plan.md ("Code audit before 1.0", Kc,
2026-11-21), run after the 1.0.0 release. It is read-only: no code changed.
Three review agents read every class (session and network; replay and
rules; UI, config, tools and docs). I checked each main finding in the code
before it went in. **Confirmed** means the code proves it; **Guess** means
it's likely but unproven. Build 8270065, mod 1.0.0 (Workshop item
3847962847).

## Checks across all files
- `tools/check_unrealscript.py` over all 35 classes: 0 problems.
- Exactly one class override, `Config/XComEngine.ini` L8:
  X2Action_CameraFollowUnit → X2TC_Action_CameraFollowUnit.
- Every run-time `default.X =` write targets a config variable (CoopFixes,
  CatchUp, SkipAhead, SPRules, InviteListener, OwnerMemory). Only
  OwnerMemory saves, to its own ini.
- Template edits, three in all:
  - X2TC_CoopRulesAbility adds the hidden passive to every character
    template, never undone (see finding 2);
  - X2TC_CoopStasisLanceCalc swaps the Skulljack calc;
  - X2TC_CoopSPRules adds the multiplayer game area at HOST and removes it
    at session end.
- Every log call carries the X2TC tag, and every class header names its SDK
  classes.
- No personal data, game or SDK content, or Claude mentions in the shipped
  files (the pre-release look-through, LOG.md 2026-11-29).
- `{{...}}` placeholders: none in the four release texts; three in
  showcase-guide.md (L20, L90-91).
- `.gitignore` (Artifact5) has no `__pycache__/` or `*.pyc` rule, and
  `tools/__pycache__/` exists. A name starting with "_" breaks the
  project's no-underscore rule. Whether it's already committed can only be
  seen in GitHub Desktop.

## Per-file summary
| Class / file | Purpose | Verdict |
|---|---|---|
| X2TC_CoopSession (4,746 lines) | Connection, join snapshot, partial-history sends, partner commands, shared turn, hacks, mission end, teardown | Works. It carries the dead new-frames path, four copies of the teardown, and duplicated checks (findings 1, 9, 12) |
| X2TC_CoopReplayMgr (1,350) | The partner's replay follower, input phase and order capture | Works. Fix A/B/C and LogMoveChecks are dead; diagnostics run outside Verbose (findings 8, 10) |
| X2TC_CoopLagLog | Clock offset, the "behind" measure, lag lines | **Load-bearing**: it drives catch-up and skip-ahead, but its header says "logging only" (finding 7). The host drain statistics are dead |
| X2TC_CoopPacer | Keeps the outgoing queue at 100 bunches or fewer | Keep. CountBefore and IsHolding are unused |
| X2TC_CoopSkipAhead / CatchUp | Jump ahead / fast mode when the partner falls behind | Keep. Comments give the wrong rate (it's 4×/s, through the watcher's Tick) |
| X2TC_CoopVisualWatcher | Fog reveal, the backup follow camera, the partner's lag clock | Keep. Its camera half is idle while the override is on (finding 6) |
| X2TC_CoopObjectLink | Diagnostics: map objects against history states | Runs every XCOM turn on both PCs with no output when Verbose is off (finding 8) |
| X2TC_CoopShotProbe | Diagnostics: greyed-out targets | Fully Verbose-gated; a deletion candidate |
| X2TC_CoopHackListener | Hack screen ownership and the click blocker | Keep |
| X2TC_CoopMindControlGroup | Hacked units leave their old AI group (host) | Keep; test-backed in 0.9.12 and 0.9.14 |
| X2TC_CoopOwnership / OwnerMemory | Soldier owners (unit values), remembered per campaign | Keep. Memory entries are never pruned (slow growth, harmless) |
| X2TC_CoopRulesAbility / RulesEffect | Single-player flanking crit and suppression while connected | Effect correct. The ability lands in every tactical save (finding 2) |
| X2TC_CoopSPRules / StasisLanceCalc | Single-player ability and Skulljack rules while connected | Keep. SPRules is the good session-scoped pattern |
| X2TC_Action_CameraFollowUnit | The one override: the follow camera while connected | Probably replaceable by the watcher (finding 6) |
| X2TC_CoopListener | Screen hooks: tactical HUD, main menu, replay screen | Works. About 60 lines dead behind `RELEASE_UI = true` (the old button column, MOVE TO CURSOR button) |
| X2TC_CoopMenu / MenuBar | Co-op icon and drawer; main-menu CO-OP item | Works. Escape on the CO-OP box opens JOIN BY IP (finding 4). FindMenu is unused |
| X2TC_CoopFixes / FixesScreen | 29 never-saved switches, SAFE MODE, Verbose | Keep. FIX_CAMERA and FIX_WATCHER_CAMERA are two versions of one fix |
| X2TC_CoopSquadScreen | Owners and session settings | Hidden "SYNC: NEW FRAMES" row is dead |
| X2TC_CoopTurnUI / Status / Input / PauseListener | Banner, status line, keys, pause | Keep. Input may act over the game's own menus (finding 11, Guess) |
| X2TC_InviteListener | Routes accepted Steam invites | Keep |
| X2TC_MainMenuListener (320) | Only 2 live lines (online-check clear, a log line); about 250 lines dead behind RELEASE_UI | Move the 2 lines to CoopListener; delete the class |
| X2TC_MPTraceListener / MatchTraceListener | M2 diagnostics for the stock multiplayer menu and lobby | Dead in practice (Verbose-gated logs, still running timers and hash calls); delete |
| X2TC_CoopNarrativeSync / MapCleanup / DLC info | Chosen cinematics and taunts; map-close hook; load lines and template edits | Keep |
| tools/package_mod.py, preflight_compare.py | M2-era zip and log compare | Obsolete (the Workshop and the in-mod mod/DLC check replaced them); retire |
| tools/check_unrealscript.py | Pre-build checks | Keep. Its `default.` check misses `+=` and `.AddItem` (none exist today) |
| mod/README.md | Layout and build notes | Stale: lists 12 of 35 classes and the M2 buttons |

## Findings, ranked
Fixes need a plan Kc approves; nothing here is changed yet.

**User-facing or correctness**
1. **A partner who drops before its replay starts blocks every rejoin.**
   **Confirmed.**
   - The 0.9.14 reset runs only when the partner was following:
     `if (Role == eCoopRole_Host && bGuestFollowing)` (Session L3430).
   - A drop while the partner is still receiving the mission leaves
     `bHistorySent` true, so each rejoin gets "history already sent"
     (L2548). The pacer also keeps its held bunches.
   - Fix: run the reset on any host-side close. A few lines; test by quitting
     the partner during "receiving the mission".
2. **Every tactical save, co-op or not, needs the mod.** **Confirmed.**
   - X2TC_CoopRulesAbility adds the passive to every character template at
     start-up (called from the DLC info, L31), never undone. That's why a
     save loaded without the mod warned and misbehaved (2026-11-29 save
     test).
   - **Session-only route:** at HOST, grant the ability to the units in
     play (`X2TacticalGameRuleset.InitAbilityForUnit`, SDK L788). For units
     created later, use the Highlander's `FinalizeUnitAbilitiesForInit` DLC
     hook (its X2DownloadableContentInfo.uc L227), only while a session
     runs.
   - Cost: about 60-80 lines and a flanking/suppression retest. Gain:
     single-player games and saves no longer depend on the mod. A save made
     during a co-op mission still would.
3. **friend-setup.md has two wrong instructions.** **Confirmed.**
   - L33 says the game's own End Turn "asks first". While the partner can
     act, the HUD End Turn icon is disabled (Session L1131) and does
     nothing. CO-OP: END TURN and Backspace/End ask.
   - L42's fallback ("go back and click CO-OP") can leave the partner on a
     hidden main menu with no buttons. That's the M2 lobby-exit bug, whose
     mod fix is skipped in release builds (X2TC_MainMenuListener L65-68).
     Safer wording: restart the game, then accept again.
   - Text-only; no rebuild.
4. **Escape on the main-menu CO-OP box opens JOIN BY IP.** **Confirmed.**
   X2TC_CoopMenuBar L163-164 put JOIN BY IP in the Cancel slot, and Escape,
   B and right-click all choose Cancel. Small fix: a CANCEL choice.
5. **The partner runs the host's map command as a console command.**
   **Confirmed source; harm is a guess.**
   - Session L2612-2616 runs `BattleData.m_strMapCommand`. The stock lobby
     does the same (UIMPShell_Lobby.uc L754).
   - Fix: accept it only if it starts with "open " and has no "|". Three
     lines.
6. **The camera override can probably go.** **Confirmed in code; one test
   (0.8.2 Run 3).**
   - With the override on, the stock action makes its own camera and the
     watcher steps aside (VisualWatcher L247-250). With it off, the 0.8.2
     run showed the watcher following moves on both screens.
   - The one difference: the stock action holds an AI move until its camera
     arrives; the watcher can't.
   - Dropping the override leaves the mod with no class overrides, so no
     conflict with other mods. Cost: one test mission watching enemy moves.

**Hidden coupling and wasted work**
7. **LagLog is load-bearing but documented as logging only.**
   **Confirmed.**
   - `Sample()` calls `X2TC_CoopCatchUp.Update` (LagLog L691), which runs
     skip-ahead, and SkipAhead uses `OldestPlayingFrame` (L71, L105).
   - The comments in LagLog L4-8, Session and the watcher say "logging
     only". Gating these "logs" behind Verbose would silently switch off
     catch-up and skip-ahead.
   - Fix: correct the comments; later, move the "behind" meter to its own
     class.
8. **Diagnostics that run with Verbose off.** **Confirmed for
   CheckObjects; the others per the review.**
   - `X2TC_CoopObjectLink.CheckObjects` runs every XCOM turn on both PCs,
     ungated (ReplayMgr L317, Session L1867). It walks all interactive
     actors against all object states, and every line it writes is Verbose.
   - Also: LogHackAvailability (every tick in the input phase),
     LogMoveState (every 0.5 s), LogSquadState's string building, the
     pacer's "holding / all queued" lines.
   - Fix: gate each at its call site.

**Dead code (about 700 lines in all; no behaviour change to remove)**
9. **The removed new-frames sync.** **Confirmed.**
   - It can never turn on: `NEW_FRAMES_AUTO = 0` (Session L151), the
     setting is refused (L1731), and the squad-screen row is hidden.
   - The receive delegate is still registered (L1013 → `OnReceiveGameState`
     L2994). That's the path that crashed the partner in 0.9.1.
   - About 120 lines across Session and SquadScreen.
10. **Other dead code.** **Confirmed by caller greps.**
    - ReplayMgr: `ToggleFix` (L596) and `LogMoveChecks` (L554) have no
      callers, so Fix B and C can't run and Fix A is always on.
    - The old button column and MOVE TO CURSOR button behind `RELEASE_UI`.
    - MainMenuListener L70-315.
    - The two M2 trace listeners.
    - Pacer `CountBefore` and `IsHolding`.
    - LagLog's host drain statistics: about 70 lines. The logs show the
      queue always drains in 1-3 frames.
    - CoopMenu `FindMenu`; JOIN BY IP is written twice (CoopListener and
      CoopMenuBar).

**Lower**
11. **Guesses to test:**
    - X2TC_CoopInput may act on keys over the game's own menus (only the
      mod's screens are excluded).
    - The status line and the partner's END TURN (READY) button may overlap
      (both near y = 60-94).
12. **Housekeeping:**
    - The two timers are never cleared (harmless; every branch checks the
      role).
    - ResetSession misses `HackWatchLockedName` and `LastTurnTeam`.
    - Duplicated checks, tile packing (4×) and teardown (4×).
    - Comments citing plans/, research/ and test-run notes.
    - Stale headers (CoopListener, FixesScreen, CoopInput, mod/README.md).
    - The two compiler warnings (`NextY`, `Empty`).
    - The misleading "submitted StandardMove (roll 0)" hack log line.
    - "This PC runs X2TacticalCoop" in the version-mismatch dialog.
    - The HOST DISCONNECTED dialog after the partner's own LEAVE.
13. **Docs:**
    - showcase-guide.md says evac was fixed in 0.9.7 (it was 0.9.10) and
      keeps three placeholders.
    - Kc's GitHub README says removing the mod between missions is "safe"
      and calls the project "Standard ModBuddy". The Avenger save wasn't
      tested, and ModBuddy can't open the project. Kc's words; for Kc to
      decide.

## If it were rewritten today
- **One `EndSession(Why)` function:** timers, held bunches, network data,
  catch-up, UI, state. It fixes findings 1 and 12 by construction. Cheap,
  and clearly worth it.
- **Scope every rule change to the session**, as SPRules already does
  (finding 2). This is the only structural change with real player value.
- **Delete the experiment layers** (findings 9-10) and pick one camera route
  (finding 6). About 700 fewer lines and no class override; low risk with a
  smoke test.
- **Not worth it now:** splitting X2TC_CoopSession by role, reworking the
  29 switches, or replacing the polling with event listeners. The polls are
  a few integer compares, a send still has to wait for the game, and
  history delegates need unregistering across loads. The pacer and the poll
  design work; changing them needs network tests.
