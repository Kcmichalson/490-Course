# 1.0.10 run: owner memory (PC host + laptop partner)

plans/patch-1010-plan.md. 1.0.10 includes 1.0.9, so checklists/patch-109.md can be run
on this build too; this list only adds the owner-memory checks. Needs a campaign save
(Skirmish has no campaign ID, so it isn't remembered). I record the game build ID when
I read the logs.

## Setup
1. Delete `mod\X2TacticalCoop\Config\XComX2TacticalCoopOwners.ini` (Kc; nothing reads
   it from 1.0.10).
2. `python -I tools\check_unrealscript.py` → `problems: 0`.
3. Build (VS Code: Terminal → Run Task → Build) → `X2TacticalCoop ready to run.`
4. Package with `--version 1.0.10`, copy to the laptop, unzip over the old folder.
5. Launch both clean through the launcher. Version shows 1.0.10.

## A. Restart (15a)
1. PC: load a campaign mission, HOST BY IP; laptop joins.
2. Squad screen: give two soldiers to P2. Note their names.
3. Laptop LEAVE; PC quits the game completely.
4. Relaunch the PC, load the **next** mission of the same campaign (or the same save),
   HOST; laptop joins.
   - Pass: the two soldiers are P2 without touching the squad screen.

## B. Back to P1
1. In the same mission, give one of them back to P1.
2. Quit, relaunch, host the same campaign again.
   - Pass: only one soldier comes back as P2.

## C. Update window still remembers
- After A and B, the update window doesn't reappear on the PC for 1.0.10 once closed
  with X, and stays off on the laptop (DON'T SHOW AGAIN). Both are saved in the same
  file as the owner list now.

## D. Multi-part mission (15b)
1. Lost and Abandoned stage 1 (or any multi-part mission): give a soldier to P2.
2. Finish stage 1; host stage 2; laptop joins.
   - Pass: that soldier is P2 again without the squad screen.

## E. The 3-campaign cap (choose one)
- **Test build:** I make a one-off build with MAX_CAMPAIGNS = 1. Host campaign 1 and
  give P2 a soldier, then host campaign 2 and give P2 a soldier. Pass: `Coop memory:
  pruned 1 entries from 1 old campaigns`. Then back to the normal build.
- **Or skip:** the cap stays checked by code reading only.

**Save logs:** `local\m7-logs\m7-1010-pc-1.log` and `m7-1010-laptop-1.log` (more as
`-2`, `-3` for each relaunch).

## What I'll check in the logs
- At every HOST: `Coop memory: N entries in the file, M for this campaign`; N > 0 after
  a relaunch (it was 0 at every launch before).
- `Coop memory: unit X -> P2 remembered` when given; `-> P1 remembered` and one fewer
  entry when given back.
- `Coop owners: change requested by memory` for each soldier given back.
- `Coop notes: not shown (...)` on the relaunches.
