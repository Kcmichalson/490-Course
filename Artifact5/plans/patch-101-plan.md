# 1.0.1: minor fixes, cleanup, format (approved by Kc, 2026-11-29)

**Kc:** "Yes, draft every minor fix you deem suitable for 1.0.1, also in that
plan include code cleanup and format adherance." Answers to the plan's
questions:
1. "Option A" (a small CO-OP screen with JOIN (STEAM), JOIN BY IP and
   CANCEL).
2. "Delete them only after you can absolutely prove what their oriignal
   purpose is, what version they were made redundant, what handles their
   work now, and that nothing refers to it."
3. "Don't worry about wraps, A."
4. "Yes, that is fine, 1.0.1 will include gameplay fixes as well as text
   tweaks."
5. "Leave for later [...] How about make it so the camera doesn't follow
   when a soldier moves or uses a non-damaging ability (Overdrive, Shadow,
   Stimulant), but it follows whenever it takes a shot or uses a damaging
   ability. If that's possible, but that can wait till 1.0.2".

Source: research/code-audit-1.0.md. Version 1.0.1, Verbose still off.

**Version note (Kc, 2026-12-01):** 1.0.2 is the stale-connection fix only
(plans/patch-102-plan.md). Everything below marked "1.0.2" (the C6
deletions, the camera idea, the rest of "Later") moves to **1.0.3**.

## A. Docs (no rebuild)
1. release/friend-setup.md L33: only CO-OP: END TURN and Backspace/End
   ask first; the game's End Turn icon is disabled while the partner can
   act. L42: replace the "go back and click CO-OP" fallback with "restart
   the game, start it before accepting, then accept again".
2. release/showcase-guide.md: evac fixed in 0.9.10, not 0.9.7; fill or
   remove the leftover `{{...}}` placeholders.
3. .gitignore: `__pycache__/` and `*.pyc`. Kc checks in GitHub Desktop
   whether tools/__pycache__ is already committed.
4. mod/README.md: current class list, no M2 buttons.
5. release/release-checklist.md: publish items ticked; after the test, a
   1.0.1 line in the known issues, the Workshop change note and the README
   text.

## B. Small fixes (code)
1. **Rejoin after an early drop:** the host resets its per-partner state
   on any disconnect, not only once the partner was following.
2. **Map-command check:** the client runs the host's map command only if
   it starts with `open ` and has no `|`.
3. **Main-menu CO-OP choice:** a small screen with JOIN (STEAM), JOIN BY
   IP and CANCEL, so Escape cancels (option a).
4. The version-mismatch dialog says "Fireteam".
5. No "HOST DISCONNECTED" dialog after the partner's own LEAVE or
   pause-menu quit.
6. **Session cleanup:**
   - clear the Poll and FastSend timers when a session ends;
   - reset what ResetSession misses (HackWatchLockedName, LastTurnTeam,
     PendingJoinInvite, the counters);
   - one teardown helper instead of four copies.
7. The hack log line ("submitted StandardMove (roll 0)") made accurate.
8. Both compiler warnings fixed (`NextY`, `Empty`).
9. **Diagnostics behind Verbose:** CheckObjects, LogHackAvailability,
   LogMoveState, LogSquadState's string building, the interrupt and
   turn-start walks, the pacer's "holding" lines. Not the lag sampling
   (catch-up and skip-ahead depend on it).

## C. Cleanup (behaviour unchanged)
1. **Remove the "new frames" sync:**
   - the receive delegate (the path that crashed in 0.9.1), its handler,
     the setting and its hidden squad-screen row;
   - the unused setting in CMD_SETTINGS. That's a protocol change; the
     version check already blocks 1.0.0 against 1.0.1.
2. **ReplayMgr:** Fix A/B/C (Fix A inlined), ToggleFix, LogMoveChecks and
   their helpers.
3. **X2TC_CoopListener:** the old button column, the MOVE TO CURSOR button
   and the `RELEASE_UI` switch; the live drawer menu stays.
   - Built: the dead branches are gone. The `RELEASE_UI` const stays
     until 1.0.2, because X2TC_MainMenuListener still reads it.
4. **Unused functions:** Pacer CountBefore/IsHolding, LagLog drain
   statistics and LogNetSettings, CoopMenu FindMenu.
5. **Small helpers:** tile packing, the replay-manager lookup, and the
   shared checks before applying a partner move or ability.
6. **Deletion proofs (1.0.1); deletions in 1.0.2:** X2TC_MainMenuListener,
   X2TC_MPTraceListener, X2TC_MatchTraceListener, tools/package_mod.py,
   tools/preflight_compare.py.
   - Kc (mid-task, 2026-11-29): "Also do not delete the files yet until I
     test the other fixes, I want you to prove the deletion of each file
     is justified in 1.0.1, the deletion will happen in 1.0.2."
   - Each proof, below, covers:
     - its original purpose;
     - the version that made it redundant;
     - what handles its work now;
     - that nothing refers to it.
   - Kc's condition allows these deletions despite the "only files you
     created in this session" rule. A file whose proof fails stays.
   - Result: three proven (the two trace listeners, preflight_compare.py);
     X2TC_MainMenuListener not yet (two live lines, three references);
     package_mod.py fails (still in use).
7. Kept, behind Verbose: X2TC_CoopObjectLink, X2TC_CoopShotProbe.
8. tools/check_unrealscript.py: the `default.` check also catches `+=`,
   `-=`, `++`, `--` and `.AddItem`/`.Remove`.

## D. Format adherence
1. **Comments explain why, not history:** rewrite the test-run citations
   and the references to unshipped files (plans/, research/, milestone
   names). The "-- Kc" quotes stay.
2. **Accurate headers:**
   - LagLog and VisualWatcher say they drive catch-up and skip-ahead;
   - the CatchUp and SkipAhead rate is 4×/s;
   - stale headers fixed (CoopListener, CoopFixesScreen, CoopInput);
   - switch names in comments match their FixName labels;
   - the orphaned and misplaced comments and variable moved.
3. **Line length:** no rewrapping (Kc: option a).
4. **Kept:** tabs, no trailing spaces, CRLF, the X2TC tag, header blocks,
   the syntax check over every changed class, no Claude mentions.

## Test (Kc, PC + laptop)
1. Both menus show CO-OP (v1.0.1). The main-menu CO-OP screen: Escape
   closes it; JOIN BY IP and JOIN (STEAM) work.
2. Join (Steam if possible), split the squad, both act for a turn.
3. A partner hack (meter), a watched host hack, a MEC Haywire, a Ranger
   slash to a picked tile.
4. Partner LEAVE (no HOST DISCONNECTED) and rejoin. Then close the
   partner's game while it receives the mission, and rejoin.
5. Evac or win, "mission over" on both, back to the menu.
6. One short check with Verbose on (the gated diagnostics still log).
7. Both logs to Claude; then re-upload to item 3847962847 with a change
   note.

## Later
- **1.0.2, Kc's camera idea:** don't follow moves or non-damaging
  abilities (Overdrive, Shadow, Stimulant); follow shots and damaging
  abilities. Ideally this removes the override class.
- Session-only rules (clean single-player saves).
- Smaller updates for lag growth; re-syncing unit models after a
  skip-ahead.
- Splitting the session class.
- The feature list in LOG.md.

## C6 deletion proofs
Written 2026-11-29 for 1.0.1; nothing is deleted until 1.0.2.

"References" is a grep of the whole Artifact5 folder (tool-log and .git
left out) for each name. Two kinds of hit are left out of the count:

- history: LOG.md, plans/, research/, finished checklists;
- file lists of old zips: local/release/*.sha256.txt.

The x2proj lists no source files (X2ModBuildCommon compiles the whole
Src folder), so it names none of these. Nothing registers the mod's
screen listeners: the game finds UIScreenListener subclasses itself.
X2TC_CoopListener isn't registered anywhere either and runs in every
test.

### X2TC_MPTraceListener.uc: proven
- **Purpose:** M2 diagnostics (LOG.md L1437-1440). It logged:
  - an X2TC line for every screen;
  - the multiplayer shell's two connectivity flags;
  - on the multiplayer main menu, the "MP criteria" hashes and the mod
    and DLC names, which tools/preflight_compare.py compared between
    two PCs.
- **Redundant since 0.3.0:**
  - M2 closed on 2026-11-12 (LOG.md L2431). From M3 (0.3.0), co-op
    joins from a single-player mission and never opens the
    multiplayer shell.
  - Since 0.8.4 the mod adds no MULTIPLAYER button (LOG.md L5566-5568).
  - Every line it writes now needs Verbose log on (its L37, L60, L64,
    L81-92). The 1.0.0 test log has none of them (LOG.md L9086).
- **Its work now:** the two games are checked when they connect, in
  X2TC_CoopSession's ping and pong (OnRemoteCommand):
  - the mod version, since 0.3.8 (LOG.md L3571-3586);
  - the mods and DLC by name, since 0.6.2 (LOG.md L4252-4253).
  - X2TC_CoopListener logs the screens co-op uses (main menu, Avenger,
    tactical HUD, replay screen).
- **References:** none in code or config. The only live hit is
  mod/README.md's class list.
- **1.0.2:** delete it and its README line, together with
  tools/preflight_compare.py (its only reader).

### X2TC_MatchTraceListener.uc: proven
- **Purpose:** M2 diagnostics (LOG.md L1950, L2063). Polled once a
  second, it logged:
  - the multiplayer lobby's state (players, opponent joined,
    connections, can start);
  - in a multiplayer match (XComMPTacticalGame), each turn change;
  - a "Tactical HUD opened" line.
- **Redundant since 0.3.0:** co-op uses neither the multiplayer lobby
  nor XComMPTacticalGame.
  - Its timers start only on a multiplayer lobby or match (its
    L60-66, L149-156), so they never start in co-op.
  - Its other lines need Verbose log on.
- **Its work now:** X2TC_CoopSession's own lines:
  - player-turn starts with their frames on both PCs (LogTurnBegins,
    in X2TC_CoopSession);
  - connection accepted and closed (OnAcceptedConnection,
    OnConnectionClosed);
  - the turn tracking in its poll.
- **References:** none in code or config. The only live hit is
  mod/README.md's class list.
- **1.0.2:** delete it and its README line.

### X2TC_MainMenuListener.uc: not proven yet
- **Purpose:** M1-M2 (plans/m2-plan.md):
  - the hello-world "Main menu listener loaded" line;
  - a MULTIPLAYER button that loads the multiplayer shell with
    ClientTravel (the stock item loads nothing on build 8270065);
  - the lobby-exit fix (ReturnToMPMenuIfAsked);
  - MP TEST buttons (SHOW_TEST_BUTTONS, false).
- **Redundant since 0.8.4, but only in part:** with
  `X2TC_CoopListener.RELEASE_UI` (always true) it returns at L65-68.
  Its L70-315 (the button, the test buttons, the lobby fix) never run.
- **Still live:**
  - L59, `ClearMcpCallback("main menu")` on every main menu open,
    since 0.8.7 (LOG.md L6296-6298). It clears the game's pending
    online-check callback. That callback is a guess for a crash of the
    partner after a drop (0.8.5 run; the comment on
    X2TC_CoopSession.ClearMcpCallback).
    ResetSession clears it too, but only when a session resets.
  - L60, the "Main menu listener loaded" line, which
    X2DownloadableContentInfo_X2TacticalCoop.uc L6 cites to tell "the
    mod didn't load" apart from other failures.
  - Nothing else does either of these today.
- **References:**
  - X2TC_CoopListener's `RELEASE_UI` const, which this file reads at
    L65;
  - tools/package_mod.py L40, L44 and L74-79: it reads
    SHOW_TEST_BUTTONS from this file and stops when the file is
    missing;
  - the X2DownloadableContentInfo comment (L6);
  - mod/README.md.
- **1.0.2, in this order:**
  1. move L59-60 into X2TC_CoopListener's main-menu branch;
  2. drop package_mod.py's SHOW_TEST_BUTTONS check;
  3. remove `RELEASE_UI`;
  4. fix the DLC-info comment and the README;
  5. delete the file, then test that the main menu still logs the
     "loaded" line and "online-check callback cleared (main menu)".

### tools/package_mod.py: fails, keep
- **Purpose:** from M2 (LOG.md L2068-2069). It zips the built mod
  folder, with SHA-256s, into local/release for the other PC, after
  checking the version and that the build matches the source.
- **Not redundant:**
  - local/release holds a zip and hash list for every test build from
    0.2.0 to 1.0.0. The 1.0.0 zip was written on 2026-11-29 at 03:54.
  - 1.0.1 is tested on the laptop before the Workshop re-upload. The
    Workshop only replaces the zip for released versions.
- **1.0.2:** keep the file. Only its SHOW_TEST_BUTTONS check (L40, L44,
  L74-79) goes, with X2TC_MainMenuListener.

### tools/preflight_compare.py: proven
- **Purpose:** from M2 (LOG.md L2073). It compared two Launch.logs
  before a session:
  - the engine build lines;
  - the mod version;
  - the MP criteria hashes and the mod and DLC names;
  - the developer-console flag.
- **Redundant since 0.3.8 (version), fully since 0.6.2 (mods and DLC):**
  - Last run in M3 Stage 4 (LOG.md L3265).
  - Kc skipped it from Stage 5 Run 5 on 2026-11-14 (LOG.md L3662). The
    0.3.8 version check covers its main risk (LOG.md L3672-3673).
  - Its input lines ("X2TC: MP criteria") come only from
    X2TC_MPTraceListener, with Verbose on, after clicking the stock
    MULTIPLAYER. A normal 1.0 game never writes them.
- **Its work now:**
  - mod version and mods and DLC: the connect check (see
    X2TC_MPTraceListener above);
  - the game build: recorded with every test from appmanifest_268500.acf
    (CLAUDE.md);
  - the developer console: not checked by the mod. Tests use a clean
    game with no console (CLAUDE.md; release/friend-setup.md step 4).
- **References:** no code or tool imports it. checklists/host.md L53
  still shows the command. That checklist is from M2; it needs a note
  or an edit in 1.0.2.
- **1.0.2:** delete it with X2TC_MPTraceListener.
