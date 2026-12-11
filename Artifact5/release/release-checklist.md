# Release checklist (1.0.0, then 1.1)

Schedule: plans/m4-plan.md. Kc does every upload and every public step.
Updated 2026-11-29 for the 1.0.0 build.

## 1.1 (2026-12-10; plans/release-11-plan.md)
- [x] Version 1.1.0; Verbose off by default; "what's new" bullets "New co-op room" and
      "Move soldiers in parallel".
- [x] Notes: `release/update-notes-1.1.md` (change note and What's new block).
- [x] `release/workshop-description.md` and `release/known-issues.md` updated for 1.1.
- [ ] Kc reads the three files above.
- [x] Build, package `--version 1.1.0`, and send the friend the zip.
- [x] The Steam friend test passed (2026-12-11, LOG.md; Kc confirmed parallel moves on
      both PCs). Part 0 and the mismatch check were left for later (Kc).
- [x] The SDK's built mod is 1.1.0 (the .u has 1.1.0, the new bullets and Verbose off), and
      the .XComMod has publishedFileId=3847962847.
- [ ] Upload with the Alternative Mod Uploader to item 3847962847: paste the change note
      and the description, with the Highlander still listed as required.
- [ ] After the upload: delete the local `Mods\X2TacticalCoop` on both PCs (and the
      friend's), subscribe, and check that the Workshop copy loads with CO-OP (v1.1.0).
- [ ] Record the upload and the build ID in LOG.md.

## Name
- [x] **Release name** (Kc): Fireteam: Networked Co-Op. X2TacticalCoop
      stays the internal name (folder, package, DLCIdentifier, classes,
      the X2TC log tag).
- [x] Name filled in every file in `release/`.
- [x] Launcher title and description set in
      `mod/X2TacticalCoop/X2TacticalCoop.x2proj` (Name, Description), and
      the Highlander's dependency popup name in `Config/XComGame.ini`.

## Build
- [x] Test runs passed through 0.9.14 (LOG.md, build 8270065).
- [x] Fix D removed (0.8.x).
- [x] The M2 MULTIPLAYER button doesn't ship (`SHOW_TEST_BUTTONS = false`).
- [x] Full code audit (plans/m4-plan.md, "Code audit before 1.0"). Run
      after the 1.0.0 release (Kc's release call), read-only:
      research/code-audit-1.0.md (2026-11-29).
- [x] **Save without the mod** (2026-11-29): a tactical save loads after
      the missing-mod warning; some units misbehaved for the rest of that
      mission. Result: "add or remove it between missions". The Avenger
      save wasn't tested (no campaign save at hand).
- [x] Version set to 1.0.0; Verbose log off by default.
- [x] **Before the next Workshop upload (1.1):** set `VERBOSE_DEFAULT =
      false` in X2TC_CoopFixes.uc. Done in 1.1.0 (2026-12-10).
- [x] **Part C (Kc, 2026-11-29):** 1.0.0 built and played (Blacksite,
      join, squad split, 6 partner moves, LEAVE). Version 1.0.0 on both,
      verbose=False on both; the partner's log was 30 KB (0.9.x: 380-890
      KB). Logs: local/m4-logs/m4-100-pc-1.log, m4-100-laptop-1.log.
- [x] Friend playtests (0.9.x, LOG.md).

## Page
- [x] Workshop text: `release/workshop-description.md` (paste-ready
      BBCode, with the media order).
- [x] Workshop link filled in `friend-setup.md` and `github-readme.md`:
      https://steamcommunity.com/sharedfiles/filedetails/?id=3847962847
- [x] Make the Workshop bug-report discussion (Kc). "Bug reports &
      feedback" is listed on the live page (LOG.md, 2026-11-29).
- [x] Free, unofficial, not endorsed: the line is on the page. No
      donation or payment links anywhere.
- [x] Compatibility section names the class override.
- [x] Preview image: `local/release/ModPreview.jpg` from Kc's icon (not
      committed).
- [ ] Update the GitHub README from `release/github-readme.md` (Kc).

## Publish (Kc)
- [x] Upload with the Alternative Mod Uploader (steps in LOG.md and the
      chat); the Highlander listed as a required item. Succeeded
      2026-11-29 (LOG.md, "upload succeeded").
- [x] Put the Workshop item's ID into `SteamPublishID` in the x2proj, so
      later builds keep it (3847962847).
- [x] Subscribed with the local copy removed; the Workshop copy loaded on
      both PCs (2026-11-29, m4-100-*-2 logs). A Steam-invite join on
      1.0.0 is still untested (no second account).
- [x] Record the Workshop link and build ID in LOG.md (item 3847962847,
      build 8270065; Milestone status, M4 and M6).
