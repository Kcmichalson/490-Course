# Co-op room plan (goal 14a), Session 17, 2026-12-07

Kc approved R1 and gave the room's design: "okay move the spinner so that it spins at
the default rate above the coop interface, if that's possible. 'Leave', sure. And go
ahead. Create the probe. I will test it once I get home". Background, decisions and the
SDK lines: plans/stretch-roadmap.md, goal 14. Development builds only; no Workshop
update until 1.1. Game build 8270065.

## Decisions (Kc, 2026-12-07)
- A room, entered and left from CO-OP. The partner lands in it at every session end
  (lost connection, stage change, mission end).
- While it's open, an invite from the last host joins by itself; with no host known,
  any XCOM 2 invite. Outside the room, invites work as now. No IP retrying.
- Layout (Kc's mock-ups): over the main menu, a spinner at the top centre, above the
  room's panel, spinning at the game's default rate; "Waiting for X's Invite"; the last
  mission's end-of-mission screen, identical to the game's, centred; a LEAVE button
  below it.

## R1, the probe (1.0.12; approved, written this session)
Logging only, on both PCs, in X2TC_InviteListener (registered where the accepted-invite
callback already is):
- `Invite probe: invite RECEIVED (not yet accepted) from <name>`: the engine's
  "invite received" callback (OnReceivedGameInvite, SDK Engine OnlinePlayerInterface.uc
  L832-848). It gives only the inviter's name.
- `Invite probe: a Steam friend message arrived (N chars...)`: the friend-message
  callback (L897-913), in case Steam delivers an invite as a chat message. The text and
  the sender are not logged (other people's chats).
- `Invite probe: the invite's host is <name> (Steam ID present=...)` for each accepted
  invite: OwningPlayerName / OwningPlayerId (Engine OnlineGameSettings.uc L61, L64). The
  ID itself is not logged.
- All three behind Verbose (on by default in development builds; off for 1.1).
- What decides R2: if the RECEIVED line appears when the host invites, before the
  partner clicks Accept, the room can join by itself (JoinFriendGame with the host's ID,
  OnlinePlayerInterface.uc L858). If not, the room saves every click but Steam's own
  Accept.

## R2, the room (plan details before code)
- A CO-OP ROOM screen (built like X2TC_CoopJoinScreen): the spinner, "Waiting for
  <host>'s invite" (or "Waiting for an invite"), LEAVE.
- The spinner: an animation the game already has, centred above the panel, at its
  default rate; to find at plan time (fallback: animated dots).
- Landing: LeaveAsGuest and the mission summary's MAIN MENU set a flag that is never
  saved; the main menu opens the room when it's set.
- Auto-join: from R1's result.

## R3, the last mission (plan details before code)
- Captured at mission end on the partner from the open UIMissionSummary (the 19 values
  it sends its Flash panel), kept for the launch only.
- Shown with a UIMissionSummary subclass using the same Flash panel, centred under the
  room's text; only when a mission has been played in this launch.
