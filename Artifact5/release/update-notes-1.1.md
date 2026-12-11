# Fireteam: Networked Co-Op 1.1: update notes (draft)

These are the changes since the last Workshop version (1.0.5). Every item below was seen
working in a test run (LOG.md, 1.0.7-1.1.0, game build 8270065), including the 1.1.0 Steam
friend run on 2026-12-11 (the room, the Steam join, parallel moves on both PCs, the mission
end).

## 1. Steam change note (paste into the uploader's change-note field)

**1.1**

New:
- **Co-op room.** CO-OP on the main menu opens a room for the partner: JOIN (STEAM), JOIN
  BY IP, and REJOIN LAST HOST. It stays open while you connect (you can cancel). You come
  back to it after a mission or after leaving, with the last mission's results.
- **Move soldiers in parallel.** The partner can switch to another soldier (Tab, H or a
  click) and give it an order while the first one is still walking, as in single player.
  The camera follows the soldier you have selected.

Also:
- The host's squad split is remembered for the same campaign, even after a restart.
- Joining or rejoining mid-mission is much faster: the partner skips the animations of
  everything that already happened.
- At the end of a mission, the partner sees the game's own mission summary, then returns
  to the co-op room.
- CO-OP: FOLLOW CAM in the Co-op menu turns the follow camera on or off; Tab stops a
  follow mid-move.
- No class overrides: the mod now uses only the game's extension points.
- If the host leaves mid-mission, the partner gets a clear message and returns to the room.
  The game's leftover multiplayer "OPPONENT LEFT" message no longer appears.
- Fixed: a challenge-mode score screen could pop up on the partner's screen.
- The Verbose log is now off by default. Tick it on CO-OP: EXPERIMENTAL FIXES before
  playing if you want to send a bug report.

## 2. "What's new" block (top of the Workshop description)
> **What's new in 1.1:**
> - **Co-op room:** CO-OP on the main menu opens a room to join by Steam or IP, rejoin
>   your last host, and see the last mission's results.
> - **Move soldiers in parallel:** order your next soldier while the first one is still
>   walking (Tab, H or click).
> - Faster mid-mission joins, the mission summary for the partner, and many fixes. Full
>   list: Change Notes.

## 3. In-game "what's new" window
Version 1.1.0: "New co-op room", "Move soldiers in parallel".

## Left out (not shown in a test yet)
- COPY LIST for a mod-list difference (1.0.11).
- The host can no longer loot or use objects with the partner's soldier while viewing it (1.0.8).
- Long mod lists sent a few pieces at a time (1.0.8).
These are in the build. Add them to the notes after a test shows them working.
