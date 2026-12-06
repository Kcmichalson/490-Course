# Fireteam: Networked Co-Op 1.0.8: update notes (draft)

Combined release notes for `1.0.7` + `1.0.8` (`1.0.7` was tested locally on LAN and not published separately; hold publishing `1.0.8` until `checklists/patch-108.md` passes).

## 1. Steam Change Note (paste into the uploader's change-note field)

**1.0.8**

Features & Changes:
- **Zero class overrides:** Removed the last class override (`X2Action_CameraFollowUnit`); the non-override visual watcher handles follow cameras directly for full mod compatibility.
- **Follow Cam toggle in Co-op menu:** Added `CO-OP: FOLLOW CAM [ON/OFF]` inside the `Co-op` dropdown (both players follow their own moves, partner moves, and XCOM VIPs when ON; disabling it skips allied follow cameras while visible enemy moves still pan). Pressing `Tab` breaks camera follow and unlocks panning mid-move, matching single-player behavior.
- **Partner mission summary screen:** At mission end, the partner now sees XCOM 2's vanilla post-mission summary screen (stats, rating, kills/wounds) with a `MAIN MENU` button (no photobooth/Avenger hang), while the host's screen is unchanged.
- **Simultaneous client moves:** The partner can now switch (`Tab`/`H` or click) and move a second soldier while an earlier soldier is still walking, with immediate path cleanup on move start, per-unit move lock until walking finishes, and automatic pause while following the host's actions.
- **HUD & Stability:** Hid the unused partner `CO-OP: END TURN (READY)` button and hardened replay visualization scrubbing for `DoNoiseAlert`.

Please report any trouble with a Verbose log (see the setup guide).

## 2. "What's new" block (top of the Workshop description)
> **What's new in 1.0.8:**
> - **Zero class overrides:** Removed `X2Action_CameraFollowUnit` override for full mod compatibility.
> - **Follow Cam in Co-op menu:** Toggle allied follow cameras (`CO-OP: FOLLOW CAM [ON/OFF]`), press `Tab` to break follow mid-move, and keep enemy action cameras active.
> - **Partner mission results + simultaneous moves:** Vanilla post-mission summary screen (`MAIN MENU`) for the partner, and moving multiple client soldiers at once cleanly.
> - Full list: Change Notes.

## Added after review (not in the notes above yet)
- Long mod lists are sent in smaller pieces, a few at a time; the mod-check
  timeout waits while pieces keep arriving.
- Fixed: the host could loot or use objects with the partner's soldier while
  viewing it.
- Fixed: simultaneous partner moves could release a soldier early and send a
  second move from its old tile.
