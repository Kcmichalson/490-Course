# Patch 1.0.17 plan (approved by Kc, Session 18: "Approve, write it")

From the 1.0.16 run (LOG.md, 2026-12-10; logs local/m8-logs/m8-1015-pc-3.log and
m8-1015-laptop-3.log, screenshots m8-*.png). The join fix worked: 0.3-0.5 s per join, three
joins, no freeze.

## 1. The room looks like the game's own pop-ups (Kc: "as similar as possible to the new game interface")
Reference: m8-vanilla-new-game-menu-reference.png (Select Difficulty).
- No full-screen darkening. The panel is a see-through dark box with a thin border and the
  striped header, like that screen; the menu scene stays visible around it.
- **Without a last mission:** a compact panel in the centre (about 800 x 520): header,
  the turning shield, the status text, the buttons in one row.
- **With a last mission:** no shield (the mission panel has its own turning emblem). The
  panel is taller; the mission panel sits under the header; the status text and one row
  of buttons go **under** the mission panel (in the 1.0.16 screenshot they overlapped it).
- Status text bigger (title font, about 30 instead of the default).

## 2. The shield image
`UILibrary_Common.Xcom_default` turned out to be the shield on a grey square
(m8-coop-room-empty.png), not the pause menu's clean shield. That shield is drawn inside
the pause menu's own Flash, with no image name script can use. Proposed: a short test
aid: clicking the shield switches to the next of a few candidate images
(`UILibrary_XPACK_StrategyImages.challenge_Xcom`,
`UILibrary_Common.ChallengeMode.Challenge_XComPoster01`, `Xcom_default`) and logs its name;
you report which looks right, and 1.0.18 keeps that one and removes the clicking. If none
is right, the room shows no image (the header and text alone).

## 3. Tab goes back to the first soldier (bug)
**Shown in the log:** after a P2 move, Tab picks the first P2 soldier instead of the
next one (laptop 307.9-316.7 s: moved 59, Tab → 30 instead of 86; moved 86, Tab → 30,
Tab again → 30). Cause (from the code): with simultaneous moves on, the soldier that is
moving is left out of the Tab list, so the code can't find "the current soldier" and
starts from the top (X2TC_CoopReplayMgr.SelectGuestUnit). Fix: remember where the current
soldier sits among all P2 soldiers, and take the next one after it.

## 4. Challenge scoring pop-up on a rejoin (bug)
**Shown:** the screenshot (2:17 AM, the rejoin at 1340 s); the log has no line for it.
**Cause (a guess from the SDK):** the game's stock replay screen, which the mod closes a
moment after loading, opens the challenge result screen whenever its own "play to the
end" finishes (UIReplay.uc L374-382, UIReplay.uc L250, a click on its Play button).
Fix: when the guest closes that screen, also stop its play timer; and if the challenge
result screen opens on the guest in a co-op mission that isn't a challenge, close it at
once and log `Coop guest: challenge result screen closed (not a challenge)`.

## 5. Leaving through the pause menu lands in the room too
**Shown in the log:** at 1348-1351 s the laptop left the mission through the pause menu;
the main menu opened without the room (that exit closes the map without the mod's LEAVE,
which is what sets the landing). Fix: the guest's map cleanup sets the landing too.

## Not in this patch
- The host's hack: the laptop still sees no hack screen, only the result (as before).
  Showing the host's hack screen to the partner is its own piece of work; I can plan it next.
- The mouse wheel: if the laptop has only a touchpad, F and C change floors the same way.
- "Command ignored" did show (4 times, 493-503 s, while your hack screen was open), so
  it was probably hidden behind the hack screen. No change.

## Also
- Version 1.0.17; syntax and CRLF checks; checklists/patch-1017.md; LOG.md; mod/README.md.
- No class overrides, no config edits.
