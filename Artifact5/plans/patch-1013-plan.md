# Patch 1.0.13 plan (approved by Kc, Session 17)

Kc: "Can you build other things? I'd like to test a bunch of things at once
but each different so they don't step on eachother. Log can be as large as it
needs to be with verbose on". Kc picked all four items below.

Each item touches different code and has its own checklist part
(checklists/patch-1013.md), so one test run covers all four.

## 1. BattleData flag log (LWOTC research)
- X2TC_CoopSession.LogNetDiagnostics adds the battle's own multiplayer flag,
  `XComGameState_BattleData.IsMultiplayer()` (SDK XComGameState_BattleData.uc
  L870-873), next to the engine's `IsMultiPlayerGame()`.
- It already runs at HOST ("host started") and on the guest after the
  history arrives ("guest follower installed"), so both PCs log it.
- Why: the one-line LWOTC ask (research/lwotc.md) depends on this flag being
  false in co-op. Today that's a guess; this makes it a finding.

## 2. Dropped-click message (partner)
- GuestOrderPending's "still animating" branch shows a status line, like the
  other two branches already do.
- X2TC_CoopInput: a left-click while the partner's input is off shows why
  (catching up, not XCOM's turn, or input off), unless a pause screen,
  dialog or aiming screen is up.
- Nothing changes about which clicks are sent.

## 3. Last-mission capture (co-op room R3, part 1)
- X2TC_CoopSummaryListener.OnInit (partner only, as today) reads the values
  the summary screen shows, using the screen's own getters, and logs them:
  18 strings, the status and enemies killed / total (SetMissionInfo,
  UIMissionSummary.uc L571-592; I'd said 17 and 2 earlier).
- The values are kept in X2TC_LastMission for this launch only (not saved).
- Nothing new on screen. The room screen that shows them is R3 part 2.

## 4. Concealed own-move camera
- X2TC_CoopVisualWatcher.WatchCamera: when FOLLOW CAM is on and "Camera:
  skip following own moves" is on, the game's own follow camera (which it
  still makes for a concealed friendly soldier in multiplayer,
  X2Action_CameraFollowUnit.uc L52-58) is removed for the local player's own
  plain moves, as DropStockFollowCameras already does with FOLLOW CAM off.
- Partner moves, attacks and enemies keep their camera.

## Also
- Version 1.0.13. Syntax check, CRLF check, checklist, LOG.md.
- No class overrides, no config changes. One new class, X2TC_LastMission (item 3:
  the kept values, in config variables that are never saved), so the summary
  listener keeps one purpose.
