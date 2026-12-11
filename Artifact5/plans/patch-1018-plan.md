# Patch 1.0.18 plan (approved by Kc, Session 18: "Approve, write it")

From the 1.0.17 run (LOG.md, 2026-12-10; logs local/m8-logs/m8-1017-pc-1.log and
m8-1017-laptop-1.log, screenshots m8-1017-coop-room.JPG and
m8-1017-coop-room-post-mission.JPG). Passed: the room's look and buttons, no challenge
pop-up, Tab order, the pause-menu landing, the room after the mission.

## 1. The camera stops yanking you back to a soldier you've left (Kc: "Tab needs to cancel any camera tug that's in queue")
**Shown:** Kc: a move, then Tab, selects the next soldier, then within a few frames the
camera follows the soldier that moved; waiting about a second first avoids it. Log: the
laptop's "Camera: skip following own moves" switch was off (`smart camera=False`), so the
partner's own moves are followed. The move's camera starts when the host's frame for it
comes back, a moment after the click (the round trip), which is after the Tab.

**Change (X2TC_CoopVisualWatcher):** a move by this PC's own soldier is followed only
while that soldier is still the selected one.
- When its camera would start, it isn't added (or the game's own camera is removed) if
  you have selected another soldier since.
- When you select another soldier (Tab, NEXT SOLDIER, a click) while the camera is
  following one of your own soldiers, that camera is removed at once.
- The partner's soldiers, enemies, and your own moving attacks are followed as before.

This covers both PCs (the host's own soldiers too). Log line: `camera: own move of unit N
not followed (unit M selected)`.

## 2. The room's turning image goes (Kc: "Just get rid of the spinning element for now")
The turning shield Kc wants is the game's Bink movie `Movies\CIN_XP_UI_LogoSpin.bk2`,
which the game plays full screen while loading (`XENGINE.PlayMovie(true,
"CIN_XP_UI_LogoSpin.bk2")`, X2TacticalGameRuleset.uc L2740-2741; XGStrategy.uc
L1189-1192). The engine plays such movies over the whole screen, not inside a panel;
showing one in the room would need a movie texture made in the editor, which is too much
for now. So: no image and no turning in the room; the click test aid goes too. The
compact panel closes up the gap (header, status text, buttons).

## 3. No "disconnected" message after a finished mission
**Shown:** after the mission summary opened, the laptop got `CO-OP: disconnected from the
host` (the host closing the finished session, 1144.8 s), and clicks on the summary gave
`click ignored: it isn't XCOM's turn` (1146-1155 s). Change (X2TC_CoopSession,
X2TC_CoopInput): once the mission has ended, neither line is shown (they're still logged).

## Not changed
- The Gatekeeper's kill showed on the laptop a few seconds before the PC (Kc). A guess:
  the partner gets each result the moment the host's game decides it, and plays it as soon
  as it arrives (with skip-ahead when far behind, e.g. 362.8 s: 10.2 s behind, jumped 6
  frames), while the host's own screen first plays every animation before it. Not a fault;
  noted.

## Also
- Version 1.0.18; syntax and CRLF checks; checklists/patch-1018.md; LOG.md; README.
- No class overrides, no config edits.
