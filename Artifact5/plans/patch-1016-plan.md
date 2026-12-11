# Patch 1.0.16 plan (approved by Kc, Session 18: "Approve, write it")

From the 1.0.15 run (LOG.md, 2026-12-10): the join froze the laptop twice, and Kc's
requests for the room's look and for staying in the room while joining.

## 1. Join skip, redone (fixes the freeze)
**Shown in the test:** both joins (laptop logs m7-1015-laptop-1 and -2) logged
`join catch-up: skipping animations up to frame 266`, then the stock replay start took 8.3
and 8.7 s (it was instant before), then the game wrote nothing more: not even the poll
timer's lines, which run every 0.2 s. The laptop froze both times; the host timed the
connection out after 60 s.

**Cause (from the SDK; the freeze itself is shown, this reading of it is a strong
guess):** with bVisualizationSkip on, every frame is built as a "replay sync"
(XComGameStateVisualizationMgr.uc L237, L255-261), and each one takes a full copy of the
game state and adds a sync action for every visualized object on the map plus a whole-map
sync (XComGameStateContext_TacticalGameRule.uc L650-690). 266 of those were queued at once.

**Change (X2TC_CoopReplayMgr):** turn bVisualizationSkip off again. Instead, before the
stock start steps the joined history, put every frame after the start frame up to the
second-to-last in the game's own "skip visualization" list (SkipVisualization,
XComGameStateVisualizationMgr.uc L497-500: those frames get an empty block,
L266-274). Then, once the replay reaches the last frame received at JOIN, build **one**
replay sync for that frame (BuildVisualizationFrame with bReplaySkip, as the stock start
does for frame 0, XComReplayMgr.uc L58-59, and as the skip-ahead jump does, L299-300). So:
one sync, not 266. Same switch, same log lines.

## 2. The room's look (Kc's requests)
- **A full pop-up:** the whole screen darkened behind it, and a panel about the central
  third of the screen wide, like the game's other pop-ups.
- **The XCOM shield instead of the current icon**, bigger, still turning around its centre.
  The pause menu's shield is drawn inside that menu's own Flash file and has no image name
  that script can use (none in the SDK; the package is compressed). Proposed: the game's
  default save-slot image, `img:///UILibrary_Common.Xcom_default`
  (UISaveLoadGameListItem.uc L304). Guess: it's the XCOM logo; if not, I'll list other
  options with a screenshot of each.
- **The status text inside the panel**, in the game's title (XCOM) font, under the last
  mission's panel: X2TC_CoopStatus shows its text in the room when the room is on top,
  instead of the top-right line.
- Layering: a backdrop screen (darkening and the panel) under the last mission's panel,
  and the room's own screen (shield, text, buttons; no background) on top, so the summary
  panel shows inside the room's panel.

## 3. Stay in the room while joining
- JOIN BY IP, REJOIN and JOIN (STEAM) keep the room open; its status text shows the join
  steps (connecting, receiving the mission). The room goes away when the mission loads.
- While connecting, the join buttons are disabled and LEAVE becomes CANCEL (the existing
  CancelGuestConnect).

## Also
- Version 1.0.16. Syntax and CRLF checks, checklists/patch-1016.md, LOG.md, mod/README.md.
- No class overrides, no config file edits.

## Open points (answered: the proposals as written)
1. The shield image: try Xcom_default first, as above?
2. While joining, should Esc still leave the room (and cancel the join)? Proposed yes.
