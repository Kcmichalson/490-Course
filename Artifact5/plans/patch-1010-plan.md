# Patch 1.0.10 plan (Session 17, 2026-12-07): assignments that stick

Approved by Kc: "Looks good. [...] you can save that plan. If you believe you can
write the code accurately you can go for it". Goals 15a and 15b in
plans/stretch-roadmap.md ("After 1.1: players' requests"). Development build only; no
Workshop update until 1.1. Game build 8270065.

Kc on the cap: "should probably add a cap of say, 100 kb, just incase someone does a
lot of games with it, deleting the oldest entries first. Or the last 3 campaigns also
works, whichever is easier to code." The last 3 campaigns: script can't read a file's
size, so a 100 KB cap would mean estimating it from string lengths.

## 1. Owner memory survives a restart (15a)
- Problem (test-backed, 1.0.3 logs, LOG.md 2026-12-01): owner memory starts at 0
  entries at every launch.
- Cause (strong guess): the mod ships Config\XComX2TacticalCoopOwners.ini, and the game
  rebuilds the player's copy from it at launch. 1.0.3 fixed the same problem for the
  update window by saving to X2TacticalCoop_NullConfig, a file the mod doesn't ship
  (test-backed, 1.0.3 rebuild 2).
- Change: X2TC_CoopOwnerMemory saves to `config(X2TacticalCoop_NullConfig)`, in its own
  section (guess: each class saves only its own section; the checklist checks the
  update window's setting still holds).
- Kc deletes mod/X2TacticalCoop/Config/XComX2TacticalCoopOwners.ini (not created by
  this session). Players' old copies are left unused; their lists were empty at each
  launch anyway.
- mod/README.md: the file name and explanation.

## 2. P2 soldiers only
- A soldier with no entry is P1. Giving a soldier back to P1 deletes its line.

## 3. The last 3 campaigns
- The list's order is the recency: the newest campaign's lines are at the end.
- New `UseCampaign()`: moves this campaign's lines to the end, removes the lines of
  every campaign older than the 3 most recent, saves only if something changed, and
  logs `Coop memory: pruned N entries from M old campaigns`.
- Called once from X2TC_CoopSession.HostRecallOwners (hosting a campaign counts as
  using it) and as part of each Remember.
- `const MAX_CAMPAIGNS = 3`.

## 4. Version and checklist
- X2TC_VERSION 1.0.10.
- checklists/patch-1010.md: restart, back to P1, the update window's setting, the cap,
  and 15b (Lost and Abandoned stage 2 gives P2's soldier back by itself; whether
  soldiers keep their object IDs between stages is a guess the test decides).
- Syntax check, CRLF.

## Not included
- A partner ID (owners stay per campaign, not per friend).
- Skirmish memory (probably no campaign key; unchanged).
- Removing dead soldiers (the cap bounds the file).

## Open
- Testing the cap needs 4 campaigns. Proposed: a one-off test build with
  MAX_CAMPAIGNS = 1 and two existing campaigns; otherwise it stays checked by code
  reading only. Kc to choose at test time.
