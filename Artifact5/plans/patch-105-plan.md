# 1.0.5: multi-part map load, inspect spent/partner soldiers, detection tiles, session-only rules, pause guard, & C6 cleanup (approved by Kc, 2026-12-04)

**Kc:** approved the 1.0.5 plan after verifying `SHOW_TEST_BUTTONS` is only the obsolete M2 main-menu test buttons (not Experimental Fixes), confirming the 4 C6 cleanup files have no remaining callers, and requesting:
- **Goal 12:** keep greyed-out abilities visible when inspecting the other player's soldier while disabling movement and new actions.
- **Goal 11a:** grant `'X2TC_CoopRules'` only at `HOST` and mid-session spawns (do not strip mid-mission after connecting).
- **Shen's Last Gift check:** verified `LastGiftA`/`B`/`C` use the same `TransferToNewMission` flow (`PlotMapName` updated, `m_strMapCommand` left stale), so the `PlotMapName` fix covers it too.
- **Update notice (`1.0.5`):** `"- Multi-part maps fixed"` and `"- Inspect spent soldiers"`.
- **Testing:** a 1–2-instance comprehensive test checklist (`checklists/patch-105.md`).

## Changes

### 1. Multi-part mission Stage 2/3 map load (`X2TC_CoopSession.uc`)
- In `OnReceiveHistory`, build the guest's map load command from `BattleData.MapData.PlotMapName` (`"open " $ PlotName $ "?game=XComGame.XComTacticalGame"`), matching `XComTacticalGame.GetSavedGameCommand()`, validated so `PlotName` is non-empty and contains no whitespace, `|`, or `?`. Fall back to validated `BattleData.m_strMapCommand` only when `PlotMapName == ""`.
- Log when `PlotMapName` overrides a different `BattleData.m_strMapCommand` (e.g., Stage 2/3 of *Lost and Abandoned*, *Shen's Last Gift*, *Chosen Strongholds*, *Operation Leviathan*, or `"servertravel"` URLs).

### 2. Goal 12 — Inspect spent soldiers & other player's soldiers
- **Partner (`X2TC_CoopReplayMgr.uc`, `X2TC_CoopInput.uc`, `X2TC_CoopVisualWatcher.uc`):**
  - Change `SkipUnitWithoutActions` to trigger **only on transition** (when the same guest-controlled active unit transitions from `UnitCanAct == true` to `false` once `!bBehind && !VisualizerBusy()`, plus a one-time initial advance when `bInputPhase` begins on a P1 soldier if a P2 soldier can act). Clicking any spent soldier or P1 soldier stays selected; `Tab`/`H` still skip spent soldiers; keep the `GuestHasSoldierThatCanAct()` camera-snap guard.
  - Allow `SelectUnitUnderCursor` to select P1 soldiers too so left-clicking either player's soldiers works consistently.
- **Host (`X2TC_CoopSession.uc`, `X2TC_CoopInput.uc`, `X2TC_CoopVisualWatcher.uc`):**
  - Stop `KeepHostSelectionOwn()` from yanking selection off P2 soldiers every poll or locking into `Multiplayer_Inactive`; advance off a P2 unit only once on turn-start / transition when a P1 unit just finished its action and another P1 unit can act. Keep `HostOwnsCycleKeys()` working so `Tab`/`H` cycles back to P1's actionable soldiers.
- **Read-only inspection guard on both PCs (when inspecting the other player's soldier with ownership on):**
  - Keep the normal HUD visible, grey out every ability icon (`UITacticalHUD_Ability.SetAvailable(false)`), set `m_arrAbilities[i].AvailableCode = 'AA_NotPlayerTurn'` (so `ConfirmAbility` refuses activation), cancel any targeting state (`CancelTargetingAction()`), hide/clear `m_kPathingPawn`, and block move/ability inputs (`RightMouseButton`, `M`, `1–0`, `Enter`, `Space`, reload/overwatch/hunker hotkeys) in `X2TC_CoopInput` while keeping camera controls, `Tab`/`H`, `Backspace`/`End`, and unit clicking active.
  - Host shows status `"Viewing partner's soldier (read-only)."` or `"Your partner has remaining actions."` when a P2 unit is selected.

### 3. Goal 11d — Detection / concealment tiles on the partner (`X2TC_CoopReplayMgr.uc`)
- Use only public `SrcOrig\XComPathingPawn.uc` methods (`MarkAllConcealmentCachesDirty()`, `UpdateConcealmentTiles()`, `UpdateConcealmentTilesVisibility(false)` — never private `ConcealmentRenderingComponent`) when guest input starts, after catch-up (`RefreshPathing`), and on active unit change (only while controlling a P2 soldier or ownership is off).
- Log `Rules.GetUnitActionTeam()` and `bConcealmentTilesNeedUpdate` under `Verbose()` when `RefreshPathing` runs so any stale `UnitActionTeam` in `PerformingReplay` is visible in `Launch.log`.

### 4. Goal 11a — Session-only rules (`X2TC_CoopRulesAbility.uc`, `X2DownloadableContentInfo_X2TacticalCoop.uc`, `X2TC_CoopSession.uc`)
- Stop calling `X2TC_CoopRulesAbility.AddToCharacters()` in `OnPostTemplatesCreated()` (keep `CreateTemplates()` so `'X2TC_CoopRules'` is registered without polluting solo templates or solo saves).
- Grant `'X2TC_CoopRules'` at `HOST` (`GrantToUnitsInPlay`) to all living non-cosmetic units via `X2TacticalGameRuleset.InitAbilityForUnit` + `SubmitGameState`.
- Override `FinalizeUnitAbilitiesForInit` in `X2DownloadableContentInfo_X2TacticalCoop` (`SrcOrig\XComGame\Classes\X2DownloadableContentInfo.uc` L227) gated on `IsSessionActive()` so mid-mission spawns (reinforcements, Lost, Shadowbind) receive it while connected. Never strip mid-mission after connecting.

### 5. Pause-menu & modal input guard (`X2TC_CoopInput.uc`)
- Guard `BackSpace`, `End`, `Tab`, `H`, `LeftMouseButton`, `RightMouseButton`, `M`, and read-only hotkeys against `Pres.IsPauseMenuRaised()` and `Pres.ScreenStack.IsInputBlocked` so hotkeys pass through to the pause menu instead of triggering End Turn or cycling soldiers behind it.

### 6. C6 cleanup, version bump, & docs (`patch-101-plan.md` C6 + D)
- Move `ClearMcpCallback("main menu")` and `"Main menu listener loaded"` from `X2TC_MainMenuListener.uc` into `X2TC_CoopListener.uc`'s main-menu branch.
- Remove `RELEASE_UI` from `X2TC_CoopListener.uc` and the `SHOW_TEST_BUTTONS` check (`--allow-test-build`) from `tools/package_mod.py`.
- Delete `X2TC_MPTraceListener.uc`, `X2TC_MatchTraceListener.uc`, `X2TC_MainMenuListener.uc`, and `tools/preflight_compare.py`.
- Bump `X2TC_VERSION` to `"1.0.5"`, update `X2TC_CoopUpdateNotice.uc` bullets (`"Multi-part maps fixed"`, `"Inspect spent soldiers"`), update `X2DownloadableContentInfo_X2TacticalCoop.uc` header, `mod/README.md`, `checklists/host.md`, and `release/known-issues.md`; draft `release/update-notes-1.0.5.md` and `checklists/patch-105.md`.

## Static verification & test
- `python tools/check_unrealscript.py` over all `.uc` files (`problems: 0`), CRLF/tab checks, and zero remaining references to the 4 deleted files.
- Comprehensive 2-part test (`checklists/patch-105.md`): Instance 1 = solo mod-free save check + Skirmish/Tactical co-op covering Goal 12, Goal 11d concealment tiles, Goal 11a flanking/suppression, pause-menu keys, and Update Notice; Instance 2 = *Lost and Abandoned* Stage 1 → Stage 2 (`Plot_ABN_LostAndAbandonedB`, Skirmisher assigned to P2).
