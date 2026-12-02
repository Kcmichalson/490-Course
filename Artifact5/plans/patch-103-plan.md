# 1.0.3: update window on the main menu (approved by Kc, 2026-12-01)

**Kc:** [second mock-up: a small box over the main-menu row] "just a small
window like this that doesn't interrupt the usage of the menu"; "don't
say both players must update, that's implicit. just say 'Version 0.X.X'
followed by two bullets with 2-4 word summaries of the two biggest
changes/fixes, and then ... under that, with the two buttons."; answers to
the plan's questions: "we'll do 1.0.3 and then I'll upload that. And use
the game's colors". 1.0.3 = 1.0.2 (tested) + this window. Kc uploads 1.0.3,
not 1.0.2.

Design notes: plans/stretch-roadmap.md, goal 13.

**Revised after Kc's first look (2026-12-01, m7-103-notice.png):** "The
text should be centered. the X should be a square in the top right. Make
the text a bit smaller if you can. Don't show agian should take about a
third horizontally left-alignted, and then replaced Read More with '...'
with a hyperlink to the steam workshop page. If you can't hyperlink,
remove the button." No hyperlink is possible (the SDK has no URL or
browser call; the Steam overlay calls open fixed pages only), so READ MORE
and the clipboard copy are gone; "..." stays as plain text. The X and
DON'T SHOW AGAIN are now the game's UIBGBox with centred text on top (a
UIButton sizes itself to its label: the first X stuck out of the panel).
Text: title 24, body 18 (the game's 32 and 22). The sections below are
the first version; the class header describes the current one.

**Rebuild 2 (Kc, 2026-12-01, m7-103-pc-1/2, laptop-1/2):** X and DON'T
SHOW AGAIN didn't survive a restart (test-backed). The saved file now has
no shipped default (X2TacticalCoop_NullConfig, the Highlander's pattern);
Config\XComX2TacticalCoopNotes.ini deleted. Kc: "You can just make it so
it only shows up in the initial main menu load, and it doesn't need to
load afterwards" (it also jumped when the join screen opened and sat at
the left edge after quitting to the menu): it now shows only on the first
main menu of a launch, hidden until the CO-OP button has settled, then
placed once.

**Revised again (Kc, 2026-12-01, marked-up m7-103-notice-2.png):**
"Center the dont show again button, and about decrease the horizontal
size by about 40%". Width 400 -> 240; DON'T SHOW AGAIN (140 wide) centred
along the bottom; the X stays in the (new) top-right corner, which puts
it beside the title as Kc's mark-up shows.

## What it does
- **Where:** a small panel on the retail main menu, just above the
  bottom row, centred over the CO-OP button and wider than it. It follows
  the button when the shell rebuilds the row.
- **Look:** the game's own panel background (UIBGBox, as the CO-OP join
  screen uses) and the game's buttons and text.
- **Inside:**
  ```
  Version 1.0.3                      [X]
  - <2-4 words>
  - <2-4 words>
  ...
  [DON'T SHOW AGAIN]        [READ MORE]
  ```
- **Not a screen:** a plain panel, so the menu keeps working while it's
  open (guess until tested). No navigation focus.
- **When:** on the main menu, if DON'T SHOW AGAIN was never clicked **and**
  this version's notes haven't been closed yet.
- **X:** closes it and marks this version as seen (saved), so it doesn't
  come back until the next version.
- **DON'T SHOW AGAIN:** saves a permanent flag; the window never appears
  again while the player keeps that settings file.
- **READ MORE:** no script call opens a web page, so it copies the
  Workshop link (`PlayerController.CopyToClipboard`, Engine
  PlayerController.uc L509) and the "..." line reads "Workshop link
  copied". (The Steam overlay route is an untested guess; left out.)
- **Not shown** on the guest's return from a co-op mission? It shows on
  any main menu until closed; that's fine (Kc's rule is per version).

## Saved settings
- A new config file, `config(X2TacticalCoopNotes)`, with a shipped
  `Config\XComX2TacticalCoopNotes.ini` holding only the section header
  (like the owners file). Two values: the last version closed, and the
  DON'T SHOW AGAIN flag. Saved with `StaticSaveConfig`, as owner memory
  does (X2TC_CoopOwnerMemory.uc L115; test-backed: its entries persisted
  across launches).
- Separate from the owners file, whose shipped default must not change.
- CLAUDE.md keeps shared state in never-saved config; this is a second
  approved saved file (Kc: "the saved file is fine", 2026-11-30).

## Text
- Constants in the new class (the mod's strings are all in code today),
  changed for each release. For 1.0.3:
  - "Version 1.0.3"
  - "- Partner drop fixed"
  - "- Rejoin while loading fixed"

## Scope
- New class X2TC_CoopUpdateNotice (a UIPanel); X2TC_CoopMenuBar adds it
  next to the CO-OP button; the new config file; version 1.0.3;
  mod/README.md class list. No class override.
- 1.0.2's code unchanged. The other deferred items stay in 1.0.3+ plans
  (not this build).
- The syntax check over every changed class.

## Test (Kc, PC + laptop; checklists/patch-103.md)
No file is deleted to reset it (CLAUDE.md: no hand-edited config files),
so each PC tests one way of closing it:
1. Both: the window shows above CO-OP; the menu works while it's up
   (Options opens and closes; LOAD GAME opens and back).
2. READ MORE on either: paste into a browser; the Workshop page opens.
3. PC: X; restart: it doesn't come back.
4. Laptop: DON'T SHOW AGAIN; restart: it doesn't come back.
5. A short co-op join to confirm 1.0.3 still joins and plays.
