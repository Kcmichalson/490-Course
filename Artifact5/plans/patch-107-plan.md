# Patch 1.0.7 Plan (`Goal 11b` + `Goal S2` + Smart Camera + Simultaneous Client Moves)

Approved 2026-12-04 (`LOG.md` Session 15 Prompt 31).

## Scope
1. **Goal `11b` — Remove `X2TC_Action_CameraFollowUnit` override (`0 class overrides`) + Smart Follow + Top-Right Checkbox:**
   - Delete `mod/X2TacticalCoop/Src/X2TacticalCoop/Classes/X2TC_Action_CameraFollowUnit.uc`.
   - Remove `[Engine.Engine]` / `+ModClassOverrides=(BaseGameClass="X2Action_CameraFollowUnit", ModClass="X2TC_Action_CameraFollowUnit")` from `mod/X2TacticalCoop/Config/XComEngine.ini`.
   - Retire `FIX_CAMERA` (`bCameraOff`) and `bCameraOverrideRan` / `MarkCameraOverrideRan()` / `CameraOverrideRan()` from `X2TC_CoopFixes.uc`, `X2TC_CoopFixesScreen.uc`, and `X2TC_CoopSession.uc`.
   - Rename `FIX_WATCHER_CAMERA` label to `"Camera: follow moves"` and add `FIX_SMART_CAMERA` (`"Camera: smart follow (skip own moves)"`, on by default).
   - Add a top-right HUD `UICheckbox` (`FOLLOW CAM`) in `X2TC_CoopListener.uc` synced with `FIX_WATCHER_CAMERA` (`X2TC_CoopTurnUI.SyncCameraCheckbox()`).
   - Update `X2TC_CoopVisualWatcher.WatchCamera()` to frame `CameraAction` without relying solely on `CameraSeenWaiting` (using `!bMoveOver && HandledCameras`), and when `FIX_SMART_CAMERA` is on, skip follow camera for the local player's own unit's non-attack moves while following partner moves, moving melee attacks, and enemies. Respect `FIX_WATCHER_CAMERA` in `HostLookAtPartnerAbility`.
2. **Goal `S2` — Vanilla `UIMissionSummary` on guest (`0 class overrides`):**
   - Add `X2TC_CoopSummaryListener extends UIScreenListener` (`ScreenClass = class'UIMissionSummary'`).
   - In `X2TC_CoopSession.OnGuestMissionEnd`, open `Pres.UIMissionSummaryScreen()` (keeping `ShowGuestLeaveDialog` as fallback if `Pres == none || Pres.m_kMissionSummary == none`).
   - In `X2TC_CoopSummaryListener`: ignore host / solo (`FindGuestSession()` check). On guest `OnInit`, set `bUserPhotoTaken = true` (skips photobooth + black fade cleanly when closing via button or `Enter`/`Space`), hide `m_PosterButton`, and relabel `NavHelp.ContinueButton` to `"MAIN MENU"`. On guest `OnRemoved`, call `Session.LeaveAsGuest()`.
3. **Simultaneous Client Moves:**
   - `X2TC_CoopReplayMgr.uc`: use `!VisualizerBlockingAbilityActivation(true)` instead of `!VisualizerBusy()` in `UpdateGuestInput` (matching vanilla `XComTacticalInput.IsManualUnitSwitchAllowed`), avoid dropping `bGuestInputOn` for small non-blocking move-frame catch-ups during `bInputPhase`, and skip currently moving/visualizing units in `KeepPathingVisible` and `Tab`/`H` cycling.
   - `X2TC_CoopSession.uc`: replace single-unit `LastOwnActionTime` block in `GuestOrderPending` with per-unit pending move tracking; include `UnitID` in `CMD_MOVE_RESULT` so `ClearMovingMark(UnitID)` clears only that soldier; replace host single-slot `bMovePending` with a FIFO `PendingGuestMoves` queue checked against `VisualizerBlockingAbilityActivation(true)` (`HostMoveBusyReason()`).
4. **Version, Docs & Checks:**
   - Bump `X2TC_VERSION` to `"1.0.7"` in `X2DownloadableContentInfo_X2TacticalCoop.uc`.
   - Update `X2TC_CoopUpdateNotice.uc` bullets (`"Mission results + smart cam"`, `"Simultaneous soldier moves"`).
   - Update `mod/README.md`, `release/known-issues.md`, write `release/update-notes-1.0.7.md`, and write `checklists/patch-107.md`.
   - Run `python tools\check_unrealscript.py` + CRLF/trailing-whitespace checks before handoff.
