# 1.0.4: chunked mod-list check and remote-command size guard (approved by Kc, 2026-12-03)

**Kc (approval, Session 15):** approved the Session 13 plan with these answers:
- 300 characters per `X2TC_ContentPart` piece and 10 s timeout: approved as written.
- Fix the stale `"Kept until 1.0.2"` heading in `mod/README.md`: yes, fix it.
- Keep the multi-stage mission wrong-positions report out of 1.0.4 for now (needs a stage-2 reproduction log first).

## The bug (test-backed, Session 13, build 8270065)
- Workshop report (2026-12-02): a partner disconnected right after connecting when more than 41 mods were active.
- Kc's reproduction (`local/m7-logs/m7-103-pc-5.log`, `m7-103-laptop-5.log`, 50 dummy mods `X2TC_DummyMod_Test_01`..`50` + Workshop mod `1123260291` on laptop):
  - `X2TC_Ping` carries `ModVersion()` and `ContentList()` in one `SendRemoteCommand` call (`X2TC_CoopSession.uc` L2007-2010; `X2TC_Pong` at L2239-2241).
  - A normal join's `ContentList()` was 133 characters (`pc-2`, `pc-4`); with 50 dummy mods it is ~1,430 characters.
  - `laptop-5` L281 logged `Error: XCom channel bunch overflowed` and closed the connection immediately before any comparison ran.

## Design
1. **Ping and pong (version first, piece count only):**
   - `X2TC_Ping`: `PingsSent` (int), `ModVersion()` (string), guest `ContentPartCount` (int).
   - `X2TC_Pong`: `Number` (int), `ModVersion()` (string), host `ContentPartCount` (int, `0` on version mismatch).
   - Keeping `ModVersion()` as the first string parameter ensures a 1.0.3 client with a small mod list still reads `OtherVersion` and shows `CO-OP: VERSION MISMATCH`.
   - Both sides run the version check before reading the piece count or sending `X2TC_ContentPart` pieces.
2. **Chunked content list (`X2TC_ContentPart`):**
   - Constants: `CMD_CONTENT_PART = "X2TC_ContentPart"`, `CONTENT_PART_CHARS = 300`, `CONTENT_TIMEOUT_SECONDS = 10`.
   - Each piece sends: `PartIndex` (0-based int), `TotalParts` (int >= 1), and `Mid(List, PartIndex * 300, 300)` (string).
   - After ping/pong with matching versions, both sides send all their pieces, store incoming pieces by index, and reassemble + compare only once all expected pieces have arrived.
   - If the guest finishes first and sends `X2TC_RequestHistory` before the host finishes receiving the guest's parts, the host marks `bPendingHistoryRequest` and calls `SendHistoryToGuest()` as soon as all guest parts arrive and match.
   - `HostPartnerGone()` and `ResetSession()` clear all piece-reassembly and pending-request state.
3. **10 s missing-piece timeout:**
   - Tracked in `Poll()` while `bWaitingForContent` is true (`Seconds - ContentWaitStartSecond >= 10`).
   - Fails cleanly with a `CONTENT TIMEOUT` log line and `CO-OP: MOD CHECK TIMED OUT` dialog; sets `bContentMismatch = true` so history is refused; guest cancels connecting (`CancelGuestConnect`) so JOIN can be retried immediately.
4. **Mismatch handling and capped dialog:**
   - Keep `CONTENT MISMATCH` in `Launch.log` (full diff from `ContentDifference(..., 0)`) and `CO-OP: DIFFERENT MODS OR DLC` on the guest.
   - Cap the dialog diff at 5 items total + `"and N more"` (splitting the 5-item budget if both sides have extra items so neither side is hidden), and point to `Launch.log` for the full list.
5. **Size-guard helper on every `SendRemoteCommand`:**
   - Static helper `SendCoopCommand(Command, Params, optional NetworkMgr)` in `X2TC_CoopSession` routes every remote command send in `X2TC_CoopSession`, `X2TC_CoopNarrativeSync`, and `X2TC_CoopLagLog`.
   - Logs `Params.Length` when `Verbose()` is on; refuses to send and logs an error line if `Params.Length > MAX_REMOTE_COMMAND_BYTES` (`800` bytes).
   - Checked callers:
     - `X2TC_Narrative`: logs `"not sent (size guard)"` if refused.
     - `X2TC_GuestMove`: returns without locking `LastOwnActionTime`/`MovesSent`, clears `m_bIsMoving`, and shows status `"move too large to send"`.
     - `X2TC_GuestAbility`: returns without locking `LastOwnActionTime`/`AbilitiesSent` and shows status `"ability too large to send"`.
     - `X2TC_MoveResult`: if the full reason string is over the cap, logs the refusal and resends a short `"refused (see host log)"` fallback through `SendCoopCommand` so the guest's moving mark/lock still clears.
6. **Version, notice, README, and release notes:**
   - Bump `X2TC_VERSION` to `"1.0.4"` and update `X2TC_CoopUpdateNotice` bullets (`"Large mod lists fixed"`, `"Mod diff dialog capped"`).
   - Fix the stale `"Kept until 1.0.2"` heading (and class count) in `mod/README.md`.
   - Draft `release/update-notes-1.0.4.md` and `checklists/patch-104.md`.

## Scope
- Modified: `X2TC_CoopSession.uc`, `X2TC_CoopNarrativeSync.uc`, `X2TC_CoopLagLog.uc`, `X2DownloadableContentInfo_X2TacticalCoop.uc`, `X2TC_CoopUpdateNotice.uc`, `mod/README.md`.
- Added: `plans/patch-104-plan.md`, `release/update-notes-1.0.4.md`, `checklists/patch-104.md`.
- Excluded: multi-stage mission wrong-positions report (deferred until a stage-2 reproduction log is captured).
- Static check: `python tools/check_unrealscript.py` over all `.uc` files (`problems: 0`).

## Test (Kc, PC + laptop; `checklists/patch-104.md`)
1. Matching 50-mod join with Verbose briefly on (confirm `X2TC_ContentPart` sends/sizes, reassembly, match, and mission load).
2. 1-mod mismatch with Workshop mod `1123260291` (confirm `CONTENT MISMATCH` and `CO-OP: DIFFERENT MODS OR DLC` naming it).
3. Many-mod mismatch removing dummy mods 41–50 on the laptop while keeping `1123260291` (confirm dialog capped at 5 differences + `"and N more"`, full 11-item diff in `Launch.log`).
4. Normal small-mod regression + 1.0.3 vs 1.0.4 version mismatch (confirm `CO-OP: VERSION MISMATCH` still appears cleanly).
