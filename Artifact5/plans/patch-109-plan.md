# Patch 1.0.9 plan (Session 16, 2026-12-06)

Approved by Kc: "Yes, as 1.0.9" (after the 1.0.8 instance 1 read, LOG.md
"1.0.8 run, instance 1 read"). Development build only; no Workshop update until
1.1. Game build 8270065.

## 1. FOLLOW CAM OFF also stops the game's own follow camera
- Problem (Kc, 1.0.8 run): with FOLLOW CAM OFF the camera still followed most
  moves, then "seems to start working partway".
- Cause (code and log timing, not yet tested): in multiplayer the game's
  X2Action_CameraFollowUnit still makes its own follow camera for a friendly
  soldier who is concealed (X2Action_CameraFollowUnit.uc L47-61). FOLLOW CAM only
  switches the watcher's camera. The squad was concealed until turn 3.
- Change (X2TC_CoopVisualWatcher): while FOLLOW CAM is OFF, a follow action for an
  XCOM soldier's move that made its own camera has that camera removed from the
  camera stack once the action has completed and while its move hasn't ended.
  Not before it completes: the action waits for its camera to arrive on moves
  that aren't the local player's (L77-80), and removing the camera from outside
  doesn't mark it arrived (X2Camera_FollowMovingUnit.uc L68-72; only its own
  removal does, L244-248).
- Limit: on a partner's move the camera may still pan to the soldier once (that
  wait) before it stops following. Enemy moves are untouched.

## 2. No path or tile marker on a soldier who can't act
- Problem (Kc, shown in the log): after a partner's soldier spends its last
  action on a move, the blue tile marker and yellow path come back on it.
- Cause: X2TC_CoopReplayMgr.RefreshPathing re-activates the pathing pawn, and
  KeepPathingVisible re-shows it, without checking that the soldier can act.
- Change (X2TC_CoopReplayMgr): KeepPathingVisible doesn't show the pawn for a
  soldier who can't act (X2TC_CoopOwnership.UnitCanAct); RefreshPathingIfNeeded
  hides the path UI (HidePathingUI, same switch "Partner screen: hide the path
  while moving") instead of refreshing it for such a soldier.

## 3. Smaller Verbose log
- The half-second `Coop follower: move state` line was 3,232 of the laptop's
  5,132 mod lines. Log it only when it changes, and drop the cursor fields
  (cursor, cursor reachable, closest), which changed with every mouse move and
  served the 1.0.1 path problem, since fixed.

## Other
- Version 1.0.9 (X2DownloadableContentInfo_X2TacticalCoop.X2TC_VERSION). The
  update notes bullets stay as they are (they describe the changes since 1.0.5,
  for the 1.1 upload).
- Checklist: checklists/patch-109.md, the three fixes plus what the 1.0.8 run
  didn't reach.
- Syntax check over the changed classes.
