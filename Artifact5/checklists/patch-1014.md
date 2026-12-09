# 1.0.14 run: rejoin without old animations (PC host + laptop partner)

plans/patch-1014-plan.md. Join by IP. Report each item Pass / Fail / Not run, plus one
line for anything not Pass. I record the game build ID when I read the logs.

## Setup
1. Syntax check → `problems: 0`. Build. Package with `--version 1.0.14`, copy to the laptop.
2. Same mods on both, launch both clean. Version shows 1.0.14 on both.
3. Same Skirmish setup as 1.0.13 (one Specialist each side, a Grenadier on P2).

## Steps
1. PC: HOST BY IP, 3 soldiers to P2. Laptop: JOIN BY IP.
   → Laptop reaches the mission with controls (y/n).
2. Play **at least 3 full turns** with fights, a pod reveal and a hack if possible.
3. Laptop, P2 grenade (missed last time): aim, click, then roll the wheel. → Aimed at ___,
   landed ___, hit ___.
4. Laptop: LEAVE, then JOIN BY IP. Time it.
   - → Seconds from JOIN to controls back: ___
   - → Any old animations or old hack screens played (y/n)?
   - → Do units stand where the PC shows them (y/n)? Any wrong cover, walls or fog (describe)?
   - → Same 3 soldiers P2, and one can move (y/n)?
5. After the rejoin, play 1 more full turn. → Moves, shots and the enemy turn play
   normally on the laptop (y/n).
6. Laptop: during a P2 move's reaction fire, click a tile. → Status text: "___"
   (expected `Command ignored, actions still pending`).
7. Finish the mission. → Laptop shows the summary with MAIN MENU (y/n); screenshot it.
8. **Comparison (optional):** new Skirmish; laptop EXPERIMENTAL FIXES → "Partner: skip old
   animations when joining" **off**; play 2 turns, LEAVE, JOIN. → Old animations play
   (y/n), seconds to controls ___.

**Save logs:** `local\m8-logs\m7-1014-pc-1.log`, `m7-1014-laptop-1.log`, screenshot
`m7-1014-summary.png`.

## What I'll check in the logs
- `Coop follower: join catch-up: animations skipped for N frames` on each join.
- After the rejoin: `input on`, no `oldest playing frame` stuck at one frame.
- No `Coop hack (guest): hack screen opened` during the rejoin catch-up.
- Mission end: `Coop mission end (guest): shown (idle=True ...)`; `Coop last mission:
  captured` matching the screenshot.
- No script warnings or Accessed None.
