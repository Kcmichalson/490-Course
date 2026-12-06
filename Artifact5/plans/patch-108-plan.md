# Patch 1.0.8 Plan (Follow-Cam Dropdown + SP Camera + Simultaneous Moves Polish)

Approved 2026-12-04 (`LOG.md` Session 15 Prompt 35+1).

## Scope
1. **Follow Cam in Co-op Dropdown & Hide Guest End Turn Button:**
   - Remove floating top-right `FOLLOW CAM` checkbox (`X2TC_CoopListener.AddCameraCheckbox`) and stop spawning `X2TC_CoopGuestEndTurn` (`CO-OP: END TURN (READY)`) on the guest HUD. Host still ends turn cleanly anytime (prompting if P2 has remaining actions).
   - Restore `StatusText` to `Y = 56` and `X2TC_CoopMenu.DRAWER_Y` to `92`.
   - Add `SetItemLabel` to `X2TC_CoopMenu.uc` and add `CO-OP: FOLLOW CAM [ON]` / `[OFF]` inside the `Co-op` dropdown on both host and guest (always visible in the dropdown, synced with `FIX_WATCHER_CAMERA`).
2. **Vanilla SP Camera + `Tab` Break + P1 Action Lock:**
   - Default `FIX_SMART_CAMERA` to OFF (`SMART_CAMERA_DEFAULT = false`, `bSmartCameraFlipped`) so when `FOLLOW CAM` is ON, both Host and Client follow own moves, partner moves, and XCOM VIPs (`WatchCamera`), while still keeping `"Camera: smart follow (skip own moves)"` available in `EXPERIMENTAL FIXES`. When `FOLLOW CAM` is OFF, allied follow cameras are skipped while enemy moves still follow (`X2Action_CameraLookAt`).
   - In `X2TC_CoopReplayMgr.SelectGuestUnit` and `SelectUnitUnderCursor`, set `TacticalController.bManuallySwitchedUnitsWhileVisualizerBusy = true` when `VisualizerBusy()` before `Visualizer_SelectUnit` (matching vanilla `XComTacticalInput` L2120/L2848). If `Tab`/`H` is pressed with a moving follow camera active (`MovementFramingCamera`) and no other ready P2 unit is selectable, remove `MovementFramingCamera` and call `HandleNewUnitSelection()` so `Tab` always breaks follow cam and unlocks panning mid-move.
   - Add `IsVisualizingPartnerAction()` to `X2TC_CoopReplayMgr.uc` (checks incomplete `X2Action`s in `VisualizationTree` and next `<= 4` queued frames for non-guest `eTeam_XCom` ability/move contexts) and lock `bGuestInputOn = false` while P1 is acting/yanking the camera.
3. **Simultaneous Client Moves Polish (Immediate Line Hide & Per-Unit Move Lock):**
   - In `X2TC_CoopReplayMgr.UpdateTutorialControls`, keep `bIsTutorialAllowingControls = false` whenever the active unit has `m_bIsMoving`, `VisMgr.IsActorBeingVisualized(UnitVis)`, `Session.IsGuestUnitPending(ActiveUnitID)`, or `IsInspectingOtherSoldier()`, and hide pathing UI immediately inside `HandleSubmittedGameStateContext` when a move/ability is sent (stopping `XComTacticalInput` L1910 from keeping the movement line visible mid-walk).
   - In `X2TC_CoopSession.uc`, keep `GuestOrderUnitIDs` active until `Follower.CurrentHistoryFrame > GuestOrderFrames[i]` (or timeout / refused), and in `CMD_MOVE_RESULT` only call `ClearMovingMark` immediately when `Number != 1` (refused), letting `X2Action_MoveEnd` (`L190`) clear `m_bIsMoving` naturally once the move finishes animating. Also check `IsActorBeingVisualized` in `SendGuestMove` and `SendGuestAbility` so P2 cannot double-queue on the same walking unit while still switching freely to idle soldiers.
4. **Hardened `ScrubReplayVisuals` for `DoNoiseAlert` (`BuildVisualizationForNoiseAlert`):**
   - In `X2TC_CoopSession.ScrubReplayVisuals`, clear `PreBuildVisualizationFn`, `PostBuildVisualizationFn`, and assign a zero-initialized local `delegate<XComGameStateContext.BuildVisualizationDelegate>` whenever `IsUnbuildableVisual(ChangeContext.ChangeInfo)` matches (without skipping if `BuildVisualizationFn == none`).
5. **Version, Docs & Checks:**
   - Bump `X2TC_VERSION` to `"1.0.8"` in `X2DownloadableContentInfo_X2TacticalCoop.uc`.
   - Update `X2TC_CoopUpdateNotice.uc`, `mod/README.md`, `release/known-issues.md`, `release/update-notes-1.0.8.md`, `checklists/patch-108.md`, and run `python tools\check_unrealscript.py` + CRLF/trailing-whitespace checks.

## Claude review fixes (Session 16, 2026-12-06)
Kc: "Look over everything it did and any fixes you might need." The 1.0.4
adjustments are from Kc's approval text (pasted 2026-12-06). Stays 1.0.8 (not
published yet).
1. **Mod-list handshake (Kc's 1.0.4 adjustments):** pieces of 180 characters
   (was 300); queued and sent 3 per FastSend tick (0.2 s); the 10 s timeout
   restarts with each new piece; a piece that can't be sent ends the attempt
   at once with CO-OP: MOD CHECK FAILED (the other PC times out cleanly).
2. **Pending partner orders:**
   - Poll no longer empties every pending order when one click is dropped
     (only that unit's moving mark is cleared).
   - An order counts as played only when a replayed frame is that unit's
     own ability or move (ReplayedUnitAction), not any new frame.
   - The guest's pending timeout is 13 s (was 8 s), longer than the host's
     10 s move retry.
   - With "Partner: simultaneous soldier moves" off, an applied result clears the
     moving mark again (the pre-1.0.7 behaviour the switch promises).
   - The two early exits in SendGuestMove (same move within 3 s, move too
     large) let the next poll clear the moving mark.
   - The per-tick visualizer checks no longer pass the debug flag.
3. **View-only inspection:** the host's left-click while viewing the
   partner's soldier no longer reaches the game (it could loot or use an
   object with that soldier). Clicks on the HUD pass; a click on another XCOM
   soldier selects it.
4. **Camera:** smart follow follows every XCOM soldier when ownership is off
   (it skipped the wrong ones); the FOLLOW CAM label shows the switch and
   says SAFE MODE when safe mode is on.
Not changed (noted for Kc): partner abilities still use one host slot and may
be refused more often during parallel moves; the guest summary screen's
MAIN MENU label drops the controller icon.

## Verbose logging and default (Session 16, 2026-12-06)
Kc: "Please just include absolutely anything you think would be helpful in
the verbose logs, as long as it doesn't consume too many tokens to analyze
in the future. And you should probably enable it by default until I ask you
to prep a version for steam release. Honestly I think we can just work
until 1.1 currently without a new steam update"

- `VERBOSE_DEFAULT = true` (X2TC_CoopFixes.uc). Flip it back when Kc asks
  for a Steam release (release/release-checklist.md).
- New Verbose lines, one per event (none per frame), each with a prefix
  grep can find:
  - `Coop aim (guest): sent` / `dropped`: the ability, the unit, the aim
    point and its tile, the units the partner's aiming showed, and how
    current their screen was (view behind, oldest playing frame, replay
    frame, input on, aiming).
  - `Coop aim (guest): move`: a move's destination tile and the same
    screen details.
  - `Coop aim (host): applied`: the point the host fired at, the units in
    its area, and how long the order waited.
  - `Coop wheel (guest): floor up/down (aiming=...)`: every floor step
    (before, only the first 6 wheel events were logged).
  - `Coop click (guest): left-click while input is off`: why a click did
    nothing.
- Classes: X2TC_CoopFixes, X2TC_CoopSession (AimText, GuestViewText),
  X2TC_CoopInput, X2TC_CoopTurnUI (IsAiming). Logging only; no behavior
  change.
- Version stays 1.0.8 (not built). No Workshop update until 1.1.
