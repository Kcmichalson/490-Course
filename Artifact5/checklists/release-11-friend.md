# 1.1 release test (tonight): solo first, then the Steam friend

plans/release-11-plan.md. Report each item **Pass / Fail / Not run**, with one line for
anything not Pass. Times from the Windows clock are only needed where asked.

## Part 0: before the friend (PC + laptop, by IP, about 15 minutes)
0.1. Build in VS Code (Terminal → Run Task → Build) → `X2TacticalCoop ready to run.` Then
     package:
     `python tools\package_mod.py --mods-dir "D:\SteamLibrary\steamapps\common\XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods" --version 1.1.0`
     Unzip `local\release\X2TacticalCoop-1.1.0.zip` over the laptop's X2TacticalCoop folder.
0.2. Launch both clean. Main menu: **CO-OP (v1.1.0)** (y/n). The "what's new" window shows
     **Version 1.1.0** and the two new bullets (y/n). Close it with **X**.
0.3. Laptop: CO-OP → the room opens. PC: load a mission save, HOST BY IP. Laptop: JOIN BY
     IP → it joins (y/n).
0.4. Laptop: order soldier A, press **Tab** while A walks, order soldier B → both walk, and
     the camera stays on B (y/n).
0.5. Laptop: Co-op → **FIXES**. Is **Verbose log** unticked (y/n)? Leave it as it is.
0.6. Laptop LEAVE → the room. Quit both. Save the logs as `local\m8-logs\m8-110-pc-0.log`
     and `m8-110-laptop-0.log`.
     If 0.2-0.5 fail, stop here and send me the logs before tonight.

## Part 0b: mod mismatch (PC + laptop, by IP, about 15 minutes)
M.1. Laptop: tick **one extra mod** that the PC doesn't have (Fair Lost Targeting, 1123260291,
     as before). Launch both.
M.2. PC: load a mission save, HOST BY IP. Laptop: CO-OP → JOIN BY IP.
     **Report** for each PC: the box's title, whether it names the extra mod, its buttons
     (expected: OK and COPY LIST), and where the laptop ends up (the room or the main menu).
M.3. On each PC: click **COPY LIST**, paste into Notepad, and save as
     `local\m8-logs\m8-110-copy-pc.txt` / `m8-110-copy-laptop.txt`. **Report:** did the
     list paste (y/n)?
M.4. Laptop: JOIN BY IP again, and this time click **OK** on each PC. **Report:** the box
     closes (y/n).
M.5. Quit both. Save the logs as `m8-110-pc-mismatch.log` and `m8-110-laptop-mismatch.log`.
     Then untick the extra mod on the laptop.

## Part 1: the friend's setup (send them this part)
1.1. **Untick or unsubscribe** "Fireteam: Networked Co-Op" on the Workshop (it's the old 1.0.5).
     Then unzip the zip you get into
     `XCOM 2\XCom2-WarOfTheChosen\XComGame\Mods\`.
1.2. In the launcher, only **one** X2TacticalCoop is ticked. Same mods and DLC as the host.
     Launch without `-allowConsole`.
1.3. The main menu reads **CO-OP (v1.1.0)**.

## Part 2: with the friend (Steam)
2.1. **Invite from the main menu:** the friend waits on the main menu without opening
     CO-OP. Host: load a mission save → HOST (STEAM) → invite. The friend accepts → the
     mission loads (y/n). Time from accept to playing: ___ s.
2.2. **Parallel moves:** the friend orders soldier A, presses Tab while A walks, then
     orders B → both walk, and the camera stays on B (y/n). The host moves one of their own
     soldiers at the same time → no stuck or missing move on either screen (y/n).
2.3. **Normal play** for 2-3 turns: shots, overwatch, a grenade, and a hack if there's one. Note anything that looks wrong or stuck (30 s or more).
2.4. **Leave and rejoin:** the friend presses Co-op → LEAVE → lands in the co-op room (y/n).
     Host invites again; the friend accepts from the room → back in the mission within
     about 10 s, with no long animation replay (y/n). Time: ___ s.
2.5. **Join from the room:** the friend presses LEAVE in the room, then CO-OP → JOIN
     (STEAM) (or accepts the invite while the room is open) → joins (y/n).
2.6. **Mission end:** finish the mission. The friend: the mission summary shows → MAIN
     MENU → the room with the mission panel (y/n). No "OPPONENT LEFT" box and no
     "disconnected" line on either PC (y/n).
2.7. **Optional, if there's time:** host a second mission from the Avenger and invite
     again; the friend accepts from the room (y/n).

## Report
- Item results, plus anything the friend said.
- Logs, saved after quitting and before relaunching: yours as `local\m8-logs\m8-110-pc-1.log`, the
  friend's as `m8-110-friend-1.log` (their Launch.log; it stays on your PC, not committed).
- Verbose is off, so the logs are short. If something goes wrong, turn **Verbose log** on
  in FIXES on both PCs and repeat that step.

## What I'll check in the logs
- Version 1.1.0 on both; no script warnings or Accessed None.
- The Steam join, how long it took, and the join catch-up line.
- `the game's "OPPONENT LEFT" message removed` at each session end; no stray dialogs.
