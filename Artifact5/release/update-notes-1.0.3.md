# Fireteam: Networked Co-Op 1.0.3: update notes (draft)

Drafts for Kc, 2026-12-01. 1.0.3 is the first upload since 1.0.0, so it
includes 1.0.1 and 1.0.2 (neither uploaded). No line says both players
must update (Kc: "that's implicit"). The fixes come from the 1.0.1
regression run and the 1.0.2 run (LOG.md, Session 12), game build
8270065; the window line is a guess until the 1.0.3 run. Kc edits and
posts them.

## 1. Steam Change Note (paste into the uploader's change-note field)

**1.0.3**

Fixes:
- A partner who stayed on the HOST DISCONNECTED message while the host
  started the next mission could be dropped from that mission about a
  minute later, though still connected. Fixed on both sides.
- Rejoining after the partner's game closed while it was still loading
  the mission was refused for the rest of that mission. Fixed.
- No HOST DISCONNECTED message when the partner leaves on purpose (LEAVE,
  or Exit to main menu).

Changes:
- A small "what's new" window above CO-OP on the main menu, once per
  version, with DON'T SHOW AGAIN.
- The main menu's CO-OP button opens a small screen: JOIN (STEAM), JOIN BY
  IP, CANCEL. Escape or right-click closes it.
- The version-mismatch message names the mod: "This PC runs Fireteam
  1.0.3 and the host runs 1.0.0."
- A new switch in CO-OP: EXPERIMENTAL FIXES, "Stability: partner drops the
  link when the host is lost" (on by default).
- Smaller log files unless Verbose log is ticked, and cleanup under the
  hood.

Tested on two PCs over direct IP; Steam joins weren't retested for this
update. Please report any trouble with a Verbose log (see the setup
guide).

## 2. "What's new" block (top of the Workshop description)
Replace any earlier block; don't add to it.

> **What's new in 1.0.3:**
> - Fixed: a partner could be dropped from the host's next mission after
>   the host left the previous one.
> - Fixed: rejoining after a drop while the mission was loading.
> - New CO-OP join screen and a small "what's new" window on the main
>   menu.
> - Full list: Change Notes.

## 3. Known-issues changes (release/known-issues.md, for Kc)
- **Header:** "Status as of 1.0.3 (2026-12-01, game build 8270065). Tested
  in the 1.0.1 regression run and the 1.0.2 and 1.0.3 runs, PC host plus
  laptop partner over direct IP. Steam joins were last tested with 0.9.8
  (2026-11-28)."
- **New rows (test-backed, 1.0.1 regression run):**

| Issue | Notes / workaround |
|---|---|
| Partner: the flashbang's "Blinded!" text doesn't show | The effect applies and shows on the unit |
| Partner: after a reload, the ammo bar can stay empty | Visual only; the weapon is reloaded |
| Host: Backspace opens the co-op end-turn question over the pause menu; partner: Tab changes the selected soldier behind the pause menu | Close the pause menu first |
| The host's soldier assignments are remembered only until the game is closed | Give the partner its soldiers again on CO-OP: SQUAD after a restart (found 2026-12-01; a fix is planned) |

- **Change the host's-hack row to:** "Partner: the host's hack meter doesn't
  move on the partner's screen, and a failed hack just closes there" (the
  result applies normally).
- **New section "Fixed in 1.0.1-1.0.3":** the three fixes in the Change
  Note above.

## 4. In-game window text (in X2TC_CoopUpdateNotice, 1.0.3)
Kc's format: "Version" and the number, two bullets of 2-4 words for the
two biggest changes, then "...", all centred; a square X; DON'T SHOW
AGAIN bottom left (READ MORE dropped: no way to open a web page).
```
           Version 1.0.3            [X]
         - Partner drop fixed
      - Rejoin while loading fixed
                ...
[DON'T SHOW AGAIN]
```
