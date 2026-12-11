# Patch 1.0.15 plan: the co-op room, testable by IP (approved by Kc, Session 18)

Goal 14a, stages R2 (the room) and R3 part 2 (the last mission panel), built so they can
be tested tonight with JOIN BY IP only. Steam auto-join waits for the R1 probe result
(needs two Steam accounts online). 1.0.15 includes 1.0.14 (plans/patch-1014-plan.md):
the room depends on a rejoin that works. Design from plans/coop-room-plan.md (Kc,
2026-12-07). Kc: "Can't test steam tonight, can you make it testable with IP?"

## What the player sees
- **CO-OP on the main menu opens the room** (it replaces today's small join screen,
  X2TC_CoopJoinScreen).
- **The room**, over the main menu:
  - top centre: a spinner (a game icon turning at a steady rate), above the panel;
  - text: `Waiting for the host` (with the host's name when known: `Waiting for <name>`);
  - centre: the last mission's end-of-mission panel, the game's own, **only if a mission
    was played in this launch** (R3 part 2);
  - buttons: **REJOIN LAST HOST** (only when an address was used in this launch: one
    click joins it again, no typing), **JOIN BY IP** (the address box, as now),
    **JOIN (STEAM)** (as now), **LEAVE** (back to the plain main menu).
  - Esc, B or right-click = LEAVE.
- **Landing in the room:** every time the partner's co-op mission ends (LEAVE in the
  mission, HOST DISCONNECTED, mission over and MAIN MENU on the summary), the main menu
  opens the room by itself, showing the mission that just ended.
- No IP retrying (Kc, 2026-12-07): REJOIN is a click, once.

## Code
1. **X2TC_CoopRoom (new, replaces X2TC_CoopJoinScreen's use):** a UIScreen built like
   X2TC_CoopJoinScreen (UIBGBox, UIX2PanelHeader, UIButtons). Spinner: a UIImage turned
   with SetRotationDegrees on a timer (SDK UIPanel.uc L484); the image is picked from the
   game's own UI images at code time (fallback: animated dots `.` `..` `...`). Buttons call
   the existing X2TC_CoopMenuBar.ChooseIP / ChooseSteam, and StartGuest for REJOIN.
   X2TC_CoopJoinScreen stays in the mod unused for one version, then is deleted.
2. **X2TC_CoopLastMissionScreen (new):** a UIScreen with the summary's own Flash panel
   (Package `/ package/gfxMissionSummary/MissionSummary`, MCName `theMissionSummary`,
   SDK UIMissionSummary.uc L812-813). In OnInit it sends the kept values with the same
   Flash call the game uses (SetMissionInfo: a number, 18 strings, two numbers, L571-617).
   It extends UIScreen, not UIMissionSummary, so none of the summary's battle reads run on
   the main menu (BATTLE(), L566; CheckForAllSoldiersDead, L790). No buttons of its own;
   the room opens it under itself and closes it with itself. Values: X2TC_LastMission
   (1.0.13), unchanged.
3. **Landing flag:** X2TC_CoopSession.LeaveAsGuest (every exit above goes through it:
   X2TC_CoopListener L421, X2TC_CoopSession L3182, L3197, X2TC_CoopSummaryListener L74)
   sets a flag in a never-saved config value (X2TacticalCoop_NullConfig, as
   X2TC_LastMission). X2TC_CoopMenuBar, when it adds the CO-OP button on the new main
   menu, opens the room if the flag is set, then clears it. Not for a mods mismatch
   (the partner gets the mismatch message on the plain main menu, as now).
4. **Last address:** OnAddressAccepted keeps the address in a never-saved config value
   (launch only, never logged or shown on screen).
5. **Logs:** `Coop room: opened (landing=..., last mission=..., rejoin address=yes/no)`,
   `Coop room: REJOIN clicked`, `Coop room: closed (LEAVE)`, `Coop last mission: panel
   shown`.
6. Version 1.0.15, mod/README.md rows, checklists/patch-1015.md, LOG.md.

No class overrides; no config file edits (the never-saved values are the existing
X2TacticalCoop_NullConfig pattern).

## Risks (guesses until tested)
- The summary's Flash package may not load or may look wrong on the main menu (it's a
  tactical screen). Fallback: the room shows the same values as plain text.
- The room over the main menu: the shell's own buttons might stay clickable behind it.
  The room consumes input like the join screen does today, which worked.
- The landing flag survives only within one launch, by design.

## Open points (answered by Kc: "Sounds good to me", the proposals as written)
1. LEAVE in the mission (your own choice to leave) also lands in the room? Proposed yes,
   as "all session ends".
2. REJOIN LAST HOST shows no address on screen (screenshots and streams). OK?
3. Test 1.0.14 and 1.0.15 in one build tonight (one session, two checklists)? Proposed
   yes: 1.0.15 contains 1.0.14.
