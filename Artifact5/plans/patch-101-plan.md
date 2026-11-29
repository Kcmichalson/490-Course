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
4. **Unused functions:** Pacer CountBefore/IsHolding, LagLog drain
   statistics and LogNetSettings, CoopMenu FindMenu.
5. **Small helpers:** tile packing, the replay-manager lookup, and the
   shared checks before applying a partner move or ability.
6. **Delete:** X2TC_MainMenuListener (its live lines move to
   X2TC_CoopListener), X2TC_MPTraceListener, X2TC_MatchTraceListener,
   tools/package_mod.py, tools/preflight_compare.py.
   - Only after proving, per file:
     - its original purpose;
     - the version that made it redundant;
     - what handles its work now;
     - that nothing refers to it.
   - The proof is recorded below before any deletion (Kc's condition,
     which allows these deletions despite the "only files you created in
     this session" rule).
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
(Filled in before any file is deleted.)
