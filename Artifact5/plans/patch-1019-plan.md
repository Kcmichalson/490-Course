# Patch 1.0.19 plan (approved by Kc, Session 18: "Approve, write it")

From the 1.0.18 run (LOG.md, 2026-12-10; logs local/m8-logs/m8-1018-pc-1.log,
m8-1018-laptop-1.log; screenshots m8-1018-pregame-lobby.JPG, m8-1018-postgame-lobby.JPG).
Passed (Kc: "Y to all"): the camera no longer pulls back after Tab, the room without the
image, the end-of-mission panel in the room.

## 1. No "OPPONENT LEFT" box on the main menu after co-op
**Shown:** Kc: on the main menu after the mission, a box "Opponent Left" with Cancel and
Accept that both do the same thing. It is the game's own multiplayer message number 12:
title "OPPONENT LEFT", text "Opponent Left. Connection to the session has been lost."
(XComGame.int L8570-8571; SystemMessage_QuitReasonOpponentDisconnected,
Engine\Classes\OnlineEventMgr.uc L39).
**Cause (from the SDK; the log has no line for it):** when the connection drops, the game's
lost-connection code queues that message whenever the engine reports a multiplayer game
(XComTacticalController.uc L2532-2546, L2688-2693). The mod turns that flag on during co-op,
so the host closing the finished session (laptop 342.4 s) queued it. The main menu shows
queued messages when it loads (XComShellPresentationLayer.uc L1008).
**Change (X2TC_CoopSession):** whenever a co-op session ends (TearDown: LEAVE, the end of
the mission, a lost host, the map closing), take that message out of the queue
(OnlineEventMgr.RemoveAllSystemMessagesOfType, L916). Log `Coop cleanup: the game's
"OPPONENT LEFT" message removed` when one was queued. The mod's own lost-host box ("CO-OP:
HOST DISCONNECTED", mid-mission only) stays. The one-button request is answered by the box
not appearing at all.

## 2. No "disconnected from the host" line at the end of a mission (finishing 1.0.18)
**Shown:** laptop 342.39 s: `Coop status: disconnected from the host`. The host closed the
session after the end-of-battle frame but 2 s before the summary opened, and 1.0.18 only
hid the line once the summary was open. **Change:** also hidden once the partner's replay
has passed the end-of-battle frame (the same check the log line next to it already uses,
X2TC_CoopSession.OnConnectionClosed).

## Also
- Version 1.0.19; syntax and CRLF checks; checklists/patch-1019.md; LOG.md; README.
- No class overrides, no config edits.
