# 1.0.12 run: the co-op room's invite probe (Steam, two accounts)

plans/coop-room-plan.md, R1. Logging only; nothing changes on screen. 1.0.12 includes
1.0.9-1.0.11, so checklists/patch-109.md, patch-1010.md and patch-1011.md can all be
run on this build. Needs two Steam accounts online (the laptop on its own account, or
a friend). I record the game build ID when I read the logs.

## Setup
1. `python -I tools\check_unrealscript.py` → `problems: 0`.
2. Build, package with `--version 1.0.12`, copy to the other PC.
3. Both launched clean through the launcher, same mods. Version shows 1.0.12.

## A. Control: does the friend-message callback work at all?
1. Partner PC on the main menu (don't click CO-OP).
2. From the host's Steam account, send the partner one Steam chat message ("test").
   - Note the time.

## B. An invite, accepted late
1. Host PC: load a mission, CO-OP: HOST (STEAM), invite the partner.
2. Partner: **wait about 10 seconds** after the invite shows in Steam, note the time,
   then click Accept.
   - The partner joins as before (the probe changes nothing).
3. Play one move, then LEAVE on the partner.

## C. A second invite from the same host (optional)
1. Partner back on the main menu. Host: invite again from the same mission.
2. Wait 10 seconds, Accept.

**Save logs:** `local\m7-logs\m7-1012-pc-1.log` (host) and `m7-1012-laptop-1.log`
(or `-friend-1`).

## What I'll check in the partner's log
- A: `Invite probe: a Steam friend message arrived` near the chat's time. If it never
  shows, that callback doesn't fire in this game, and the next line can't be trusted
  either way.
- B: `Invite probe: invite RECEIVED (not yet accepted) from <host>` at the time the
  invite arrived, about 10 s **before** `Invite accepted callback`. That's the answer
  R2 needs: the room can join without the Accept click.
- B: `Invite probe: the invite's host is <host> (Steam ID present=True)`.
- `Invite probe: listening for invites...` once per main menu.
