# Patch 1.0.14 plan (approved by Kc, Session 18)

From the 1.0.13 Run 1 (LOG.md, 2026-12-08). Kc: "Maybe skip animations at the start
if possible when rejoining", and the status line reworded "Command ignored, actions
still pending".

## 1. Skip the animations of the history received at JOIN
**Problem (shown in the test):** on the rejoin the laptop stepped all 2067 frames in 6 s,
then played the whole mission's animations (the host's old hack screens reopened). From
then on the animation for frame 1390 never finished, so the laptop never caught up, never got
its controls back, and the mission summary was opened but never seen. Why frame 1390
gets stuck is a guess (a pod reveal, X2Action_RevealAIBegin, in the first session).

**Change (X2TC_CoopReplayMgr):**
- In StartReplay, before the stock start runs, note the last frame of the history received
  at JOIN (`JoinSkipUntilFrame`) and set the replay's own `bVisualizationSkip` to true.
- While it is true, each frame the replay steps is shown as a "replay sync" (the
  game's own skip: units, fog and world placed where that frame has them, no
  animation) instead of its animations. SDK: XComReplayMgr.uc L21 (`bVisualizationSkip`,
  `protectedwrite`, so a subclass may set it), L181 (StepReplayForward passes it to
  BuildVisualizationFrame); XComGameStateVisualizationMgr.uc L255-261 (bReplaySkip builds an
  eGameRule_ReplaySync context instead of the frame's own).
- When the replay reaches `JoinSkipUntilFrame`, it sets `bVisualizationSkip` back to false
  and logs `Coop follower: join catch-up: animations skipped for N frames (frames A-B)`.
  Everything sent after JOIN plays normally.
- Nothing else changes: StepReplayForward still runs every frame (game state, world tiles,
  visibility, whose turn it is: XComReplayMgr.uc L120-173), so ScanTurnBegins, the
  mission-end check and owner data work as before.
- Applies to the first join too (its history is short, so the effect is small).

**Why not the skip-ahead jump (JumpReplayToFrame):** it doesn't run the per-frame world and
visibility updates or set whose turn it is (XComReplayMgr.uc L282-309), and the code says a
turn start must not be jumped over (X2TC_CoopSkipAhead.uc L80-82).

**Switch:** a new EXPERIMENTAL FIXES item, "Partner: skip old animations when joining",
on by default (X2TC_CoopFixes: FIX_JOIN_SKIP = 31, FIX_COUNT 32, label, config value never
saved like the others). Off = the 1.0.13 behaviour, for comparison.

**Risks (guesses, to be checked by the test):**
- No game script sets `bVisualizationSkip` anywhere (grep of SrcOrig), so a full-mission
  sync replay is untested ground. Possible: a unit or destroyed cover shown wrong, or
  fog wrong until the next move.
- The hack screen hold (GuestCheckHackResult) shouldn't trigger, as no hack animation is
  built; the log will show.

## 2. Status line wording (X2TC_CoopInput.InputOffText, L332-343)
- The last case, `click ignored: your controls are off for now`, becomes
  `Command ignored, actions still pending`. The other two stay. In the test, every one of
  the 14 lines of this kind came while the partner's own move was still replaying.

## Also
- Version 1.0.14. Syntax check, CRLF check, checklists/patch-1014.md, LOG.md,
  mod/README.md if the fixes list is in it.
- No class overrides, no config file changes.

## Not in this patch (suggestions)
- Skip-ahead when the oldest playing frame stays the same after a jump (as frame 1390 did
  14 times): force that frame's animation to finish. Needs SDK reading first.
- The 9,121 engine `NotifyConnectionClosed` lines after the host closed (log size only).

## Open points (answered by Kc: "Sounds good to me", the proposals as written)
1. Keep the old animations for the current turn (from its turn start) instead of skipping
   everything received at JOIN? Simpler and safer to skip everything; proposed as above.
2. The new switch on by default: yes?
