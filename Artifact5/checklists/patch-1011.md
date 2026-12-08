# 1.0.11 run: mod-list helper (PC host + laptop partner)

plans/patch-1011-plan.md. 1.0.11 includes 1.0.9 and 1.0.10, so checklists/patch-109.md
and checklists/patch-1010.md can be run on this build too. I record the game build ID
when I read the logs.

## Setup
1. `python -I tools\check_unrealscript.py` → `problems: 0`.
2. Build, package with `--version 1.0.11`, copy to the laptop.
3. Laptop only: enable one extra small mod the PC doesn't have (or turn one off).

## A. The mismatch message on both PCs
1. PC: a mission, HOST BY IP. Laptop: JOIN BY IP.
   - Laptop: "CO-OP: DIFFERENT MODS OR DLC" with the differing mods and two buttons,
     OK and COPY LIST.
   - PC: the same title, "Your partner's mods and DLC differ from this PC's", OK and
     COPY LIST (new: before, the host saw nothing).
2. On each PC click COPY LIST, then paste into Notepad.
   - Pass: "Fireteam 1.0.11 mod check..." then "Host only:" / "This PC (partner)
     only:" (laptop) or "This PC (host) only:" / "Partner only:" (PC), one item per
     line, "- (none)" for an empty side. The status line says "mod list copied".
3. Also try OK on one PC: the dialog closes and nothing is copied.
4. Put the laptop's mods back to match and join normally (no dialog).

**Save logs:** `local\m7-logs\m7-1011-pc-1.log` and `m7-1011-laptop-1.log`.

## What I'll check in the logs
- `CONTENT MISMATCH` on both, and `Coop: mod difference copied to the clipboard (N chars)`
  for each COPY LIST.
