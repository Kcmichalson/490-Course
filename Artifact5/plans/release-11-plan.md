# 1.1 Workshop release plan (approved by Kc, Session 18: "Alright, fine. Let's just get this shippable as-is. Prep it for release")

Kc (Session 18): "We'll make the next steam release 1.1 with the main changes going to be
tab-movement (whatever is best to call it) and a lobby screen. I'll have a steam friend to
test it with tonight." The Workshop copy is 1.0.5 (item 3847962847). Game build 8270065.

## 1. Code (small, before tonight's test)
- `X2DownloadableContentInfo_X2TacticalCoop.uc`: `X2TC_VERSION = "1.1.0"`.
- `X2TC_CoopFixes.uc`: `VERBOSE_DEFAULT = false` (release-checklist item; Kc, 2026-12-06:
  on "until I ask you to prep a version for steam release"). Players can still turn it on
  in FIXES.
- `X2TC_CoopUpdateNotice.uc`: the two bullets (2-4 words, Kc's format). Proposed:
  - `BULLET_1 = "New co-op room"`. This is the lobby screen: CO-OP opens it, and it has join by
    IP or Steam, rejoin, and the last mission's results.
  - `BULLET_2 = "Move soldiers in parallel"`. This is "tab-movement": Tab to the next soldier and
    order it while the first one is still moving.
  - Kc picks the final words; alternatives are "Co-op lobby" and "Tab between moving
    soldiers".
- Syntax and CRLF checks. No other code changes.

## 2. Docs (written while Kc tests; Kc checks them before the upload)
- `release/update-notes-1.1.md`: what changed since 1.0.5, in player words. The two headline
  items come first, then the rest: the follow camera, the partner's mission summary, quick
  mid-mission joins, the lost-host box, and the end-of-mission fixes.
- `release/known-issues.md`: refreshed from 1.0.7 to 1.1, using only test-backed lines from
  LOG.md.
- `release/workshop-description.md`: the version and the new items.
- `release/release-checklist.md`: a 1.1 section (Verbose off, version, test, upload).

## 3. Tonight's test: checklists/release-11-friend.md
- Solo with the laptop by IP first: the release build loads, Verbose is off, and the room works.
- With the friend over Steam: install, the room, joining by invite and by JOIN (STEAM),
  parallel moves, leave and rejoin, mission end and the room after it, no OPPONENT LEFT box.
- The first Steam join since 0.9.8 is the main risk this test answers.

## 4. Upload (Kc)
Only after the test passes: the Alternative Mod Uploader, the same item ID (SteamPublishID
is already in the x2proj), the Workshop text from release/, then a check that the
Workshop copy loads.

## Ambiguities
- The final bullet wording (above).
- Before the release, the friend has the Workshop 1.0.5. To test 1.1 they must unsubscribe
  (or untick it in the launcher) and unzip 1.1 into Mods, so only one copy loads. After the
  upload: delete the local folder and subscribe again.
