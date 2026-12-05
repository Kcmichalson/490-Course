# Fireteam: Networked Co-Op 1.0.5: update notes (draft)

Drafts for Kc, 2026-12-04, from the approved `plans/patch-105-plan.md` (*Lost and Abandoned* Stage 1→2,
Skirmish Goal 12/11d/11a, pause guard, and solo-save `LOAD ANYWAY` tested in `m7-105`; do one quick
Skirmish build + check for the final Goal 12 border/`view-only` polish before publishing).

## 1. Steam Change Note (paste into the uploader's change-note field)

**1.0.5**

Fixes:
- Fixed multi-part missions (verified in *Lost and Abandoned* Stage 1→2; same `TransferToNewMission` path used by *Shen's Last Gift*, Chosen Strongholds, and Operation Leviathan): when rejoining on Stage 2 or Stage 3, the partner now loads the current segment's map (`PlotMapName`) instead of Stage 1's map. *(Players still disconnect on level transition and rejoin at the start of the new segment.)*
- Fixed hotkeys (`Backspace`, `End`, `Tab`, `H`, clicks) firing behind the pause menu or modal dialogs.
- Solo tactical saves made while the mod is enabled no longer embed the mod's passive ability (`X2TC_CoopRules`) onto soldiers, so clicking `LOAD ANYWAY` loads cleanly if `X2TacticalCoop` is disabled later.

Changes:
- Both players can now click and inspect spent soldiers and the other player's soldiers (view-only with abilities visible and greyed out, movement/borders and actions disabled, and `"Viewing partner's soldier (view-only)."` status notice). `Tab`/`H` still cycle actionable own soldiers.
- Added concealment/detection tile refresh on the partner during XCOM's turn.
- Code cleanup: retired legacy M2 trace/menu test listeners and consolidated main-menu hooks into `X2TC_CoopListener`.

Please report any trouble with a Verbose log (see the setup guide).

## 2. "What's new" block (top of the Workshop description)
Replace any earlier block; don't add to it.

> **What's new in 1.0.5:**
> - Fixed: rejoining Stage 2/3 of multi-part missions (*Lost and Abandoned*, *Shen's Last Gift*, Strongholds, Leviathan) now loads the right map.
> - Inspect spent soldiers and your partner's soldiers view-only (abilities visible and greyed out).
> - Solo tactical saves no longer embed `X2TC_CoopRules`; added partner detection tiles and pause-menu hotkey guard.
> - Full list: Change Notes.

## 3. Known-issues changes (`release/known-issues.md`, already drafted)
- Updated header and open-issues rows for `1.0.5` pending `checklists/patch-105.md` verification.

## 4. In-game window text (in `X2TC_CoopUpdateNotice`, 1.0.5)
```
           Version 1.0.5            [X]
         - Multi-part maps fixed
         - Inspect spent soldiers
                ...
[DON'T SHOW AGAIN]
```
