# Fireteam: Networked Co-Op 1.0.4: update notes (draft)

Drafts for Kc, 2026-12-03, from the approved `plans/patch-104-plan.md` (not yet
tested in game — hold publishing until `checklists/patch-104.md` passes).

## 1. Steam Change Note (paste into the uploader's change-note field)

**1.0.4**

Fixes:
- Fixed a disconnect right after joining when more than ~41 mods were active
  (the mod/DLC list no longer overflows a single network bunch; it is now sent
  in 300-character pieces after the version check, with a 10 s timeout if
  pieces go missing).

Changes:
- When mods or DLC differ, the in-game mismatch dialog now shows up to 5
  differences plus `"and N more"`, while `Launch.log` still records the full
  list.
- Added a single-bunch size guard on every remote command send (logs byte sizes
  when Verbose log is on, and refuses to send oversized commands cleanly).
- Keeping the version check first in ping/pong so 1.0.3 peers with small mod
  lists still see the version-mismatch dialog.

Please report any trouble with a Verbose log (see the setup guide).

## 2. "What's new" block (top of the Workshop description)
Replace any earlier block; don't add to it.

> **What's new in 1.0.4:**
> - Fixed: joining with 42+ active mods no longer overflows the network handshake
>   and disconnects.
> - Mod-mismatch dialog capped at 5 differences (full diff in `Launch.log`).
> - Full list: Change Notes.

## 3. Known-issues changes (`release/known-issues.md`, for Kc)
- Update header date/version when 1.0.4 passes testing (`checklists/patch-104.md`).
- Add under "Fixed" once verified in game:
  - Fixed joining with 42+ active mods (chunked mod-list handshake and remote-command size guard, 1.0.4).

## 4. In-game window text (in `X2TC_CoopUpdateNotice`, 1.0.4)
```
           Version 1.0.4            [X]
        - Large mod lists fixed
       - Mod diff dialog capped
                ...
[DON'T SHOW AGAIN]
```
