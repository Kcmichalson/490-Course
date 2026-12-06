# Fireteam: Networked Co-Op 1.0.7: update notes (draft)

Drafts for Kc, 2026-12-04, from `plans/patch-107-plan.md` (not yet tested in game — hold
publishing until `checklists/patch-107.md` passes).

## 1. Steam Change Note (paste into the uploader's change-note field)

**1.0.7**

Features & Changes:
- **Zero class overrides (Goal 11b):** Removed the last class override (`X2Action_CameraFollowUnit`); the non-override visual watcher now handles follow cameras directly, eliminating class-override conflicts with other mods.
- **Smart follow camera + HUD checkbox:** Added a top-right `FOLLOW CAM` checkbox on the tactical HUD, plus smart selective auto-follow (skips your own soldiers' plain non-attack moves while still following partner moves, moving melee attacks, and visible enemy moves; toggleable in `CO-OP: EXPERIMENTAL FIXES`).
- **Partner mission summary screen (Goal S2):** At mission end, the partner now sees XCOM 2's vanilla post-mission summary screen (stats, rating, kills/wounds) with a `MAIN MENU` button (no photobooth/Avenger hang), while the host's screen is unchanged.
- **Simultaneous client moves:** The partner can now switch (`Tab`/`H` or click) and move a second soldier while an earlier soldier is still walking, matching single-player behavior (blocks automatically on combat, overwatch, pod reveals, or interrupts).

Please report any trouble with a Verbose log (see the setup guide).

## 2. "What's new" block (top of the Workshop description)
> **What's new in 1.0.7:**
> - **Zero class overrides:** Removed `X2Action_CameraFollowUnit` override for full mod compatibility.
> - **Smart camera + HUD checkbox:** Top-right `FOLLOW CAM` toggle and smart auto-follow (no constant yanking on your own moves).
> - **Partner mission results + simultaneous moves:** Vanilla post-mission summary screen (`MAIN MENU`) for the partner, and moving multiple client soldiers at once like single-player.
> - Full list: Change Notes.
