# 1.0.2: stale-connection fix (approved by Kc, 2026-12-01)

**Kc (approval, Session 12):** "Approved: A and B in 1.0.2, B behind its own
switch (on by default) so the test can compare. In the checklist, run the
12:01 case twice: once with B on, once with B off. Keep this build to this
fix only; the other planned 1.0.2 items move to 1.0.3. If 1.0.1 isn't
published, 1.0.2 replaces it on the Workshop with both sets of changes, and
the change note should say both players must update. Save the plan and
write it."

## The bug (test-backed, 1.0.1 regression run, LOG.md Session 12)
- The PC quit a Skirmish at 23:58:04 while the laptop sat on HOST
  DISCONNECTED, still in that map, until 00:00:15.
- The PC hosted a new mission at 00:00:11 and accepted a connection from
  the laptop's **old** port (m7-101-pc-1 L19260); the laptop's real join
  came at 00:00:28 on a new port (L19268, connections=2).
- The old one timed out after 60 s (00:01:14, L19310). OnConnectionClosed
  calls HostPartnerGone on any close (X2TC_CoopSession.uc L3307-3310):
  "partner disconnected", partial sends stopped, network data reset, while
  the real connection stayed open (poll: connections=1, L19319).

**Why one poll later tells them apart (test-backed, m7-101-pc-3):** at
every real leave, the close handler still counts the closing connection
("connections now=True", L490, L1170, L2876) and the next poll reads 0
(L493, L1173, L2880). After the stale close the poll read 1. The poll runs
once a second (X2TC_CoopSession.uc L1046).

## A. Host: decide at the next poll
- On a closed connection the host only notes it (a flag) and logs the
  close.
- At the next poll:
  - **0 connections:** the partner is gone: "partner disconnected" and
    HostPartnerGone, exactly as before.
  - **Still a connection:** log "an extra connection closed; the partner
    is still connected" and change nothing.
- A real leave is seen up to 1 s later. If the real partner leaves while a
  stale connection is still open, the host sees it when the stale one
  times out (60 s at most).
- The guest side of OnConnectionClosed is unchanged except for B.
- Always on (no switch): it only delays the same decision.

## B. Guest: drop the connection when HOST DISCONNECTED shows
- When the guest raises HOST DISCONNECTED, it disconnects at once
  (`XCOMNETMANAGER.Disconnect()`, marked as on purpose), instead of only
  after the player clicks the dialog.
- **Guess:** this stops the old connection reaching the host's next
  mission. The test decides.
- Behind its own EXPERIMENTAL FIXES switch, **on by default**, so the test
  can compare.

## Scope
- X2TC_CoopSession (A and B), X2TC_CoopFixes (B's switch), version 1.0.2.
  The fixes screen picks the switch up from X2TC_CoopFixes if it lists
  switches from there; otherwise its row list too. No class override.
- Nothing else: the planned 1.0.2 items (the C6 deletions, saves without
  the mod, the camera, inspect a spent soldier, the update window, the
  pause-menu keys) move to **1.0.3**.
- The syntax check over every changed class before the build.

## Test (Kc, PC + laptop): checklists/patch-102.md
1. The 12:01 case with **B on**.
2. The same with **B off** (laptop).
3. A short regression: LEAVE and rejoin, a Task Manager kill mid-turn, the
   host leaves.

## Release
- 1.0.1 isn't on the Workshop. If it still isn't when 1.0.2 passes, 1.0.2
  replaces 1.0.0 on item 3847962847 with both sets of changes.
- ~~The change note says both players must update~~ (Kc, later on
  2026-12-01: "don't say both players must update, that's implicit").
  1.0.0, 1.0.1 and 1.0.2 still refuse each other.
