# Workshop description (1.1.0, paste-ready)

Paste everything between the two `BBCODE` lines into the Workshop page's
description (Steam formats it with BBCode; about 5,000 characters, under
Steam's 8,000 limit). Title: **Fireteam: Networked Co-Op**. Required item:
**[WOTC] Community Highlander**.

Before pasting: make the Workshop bug-report discussion, so the "Bug
reports" line points at something.

----- BBCODE START -----
[h1]Fireteam: Networked Co-Op[/h1]
Two players, one XCOM squad. Fireteam adds networked two-player co-op to XCOM 2: War of the Chosen tactical missions, over Steam or a direct IP connection. No screen sharing or Parsec: each player plays on their own PC, with their own camera, and both of you can act during the same XCOM turn.

[b]Free and unofficial. Not affiliated with, endorsed by, or supported by Firaxis Games or 2K.[/b]

[h2]What's new in 1.1[/h2]
[list]
[*][b]Co-op room:[/b] CO-OP on the main menu opens a room to join by Steam or IP, rejoin your last host, and see the last mission's results.
[*][b]Move soldiers in parallel:[/b] order your next soldier while the first one is still walking (Tab, H or click).
[*]Faster mid-mission joins, the mission summary for the partner, and many fixes. Full list: Change Notes.
[/list]

[h2]What it does[/h2]
[list]
[*]The host plays a normal campaign or Skirmish mission and invites a friend from inside the mission.
[*]The host splits the squad on the CO-OP: SQUAD screen. Each player commands their own soldiers, in the same turn; a FRIENDLY ACTION banner shows while the other player acts.
[*]The host's game decides every roll and the partner's game follows it, so both stay in step. On the partner's own hacks, the meter shows the host's roll.
[*]The Chosen's arrivals, cutscenes and taunts play on both screens.
[*]If the partner falls behind on a long enemy turn, their screen catches up by itself.
[*]The partner can leave and rejoin a mission; their soldiers come back to them.
[*]Squad assignments are remembered for the next mission, and the results (XP, wounds, deaths, loot) stay in the host's campaign.
[/list]

[h2]How to play[/h2]
[b]Host[/b]
[list]
[*]Load into any tactical mission (campaign or Skirmish).
[*]Click the Co-op icon at the top right, then HOST (STEAM), and invite your partner from the Steam overlay. On the same network, HOST BY IP works too.
[*]When your partner has joined, open CO-OP: SQUAD from the Co-op icon and give them soldiers.
[/list]
[b]Partner[/b]
[list]
[*]Start the game. The main menu's bottom row shows CO-OP (v1.1.0); the version must match the host's.
[*]Click CO-OP to open the co-op room, then accept the host's Steam invite (or click JOIN (STEAM)). The mission loads and your screen catches up with the host's.
[*]By IP instead: in the co-op room, click JOIN BY IP and type the host's address. REJOIN LAST HOST reconnects to the last address.
[*]Click a tile to move (or press M / right-click to move to the cursor); Tab and H cycle your soldiers, and you can order the next one while the first is still walking.
[*]After a mission, or if you leave, you return to the co-op room.
[/list]

[h2]Requirements[/h2]
[list]
[*]XCOM 2: War of the Chosen, current Steam build (no beta branch).
[*][WOTC] Community Highlander (required). If you own Alien Hunters, also the [WOTC] Alien Hunters Community Highlander.
[*]Both players need the same mods and DLC. The mod checks this when the partner joins and names any difference.
[*]Exactly two players.
[*]No developer console (-allowConsole) and no hand-edited config files: they break the game's network code.
[/list]

[h2]Compatibility[/h2]
[list]
[*]Zero class overrides: everything uses the game's own extension points (screen listeners, event listeners, templates, and the Community Highlander).
[*]Add or remove the mod between missions (on the Avenger), not mid-mission. Solo saves made while enabled still show XCOM 2's missing-mod prompt if you untick the mod later, and load cleanly on LOAD ANYWAY; tactical saves made during a connected co-op mission keep co-op session state.
[*]If something misbehaves, CO-OP: EXPERIMENTAL FIXES on the tactical screen turns individual fixes off, or all of them at once with SAFE MODE.
[/list]

[h2]Tips[/h2]
[list]
[*]Both players should turn on zip mode (fast animations) in the game's options: it shortens enemy turns on the partner's screen.
[*]Over the internet, use Steam. Joining by IP over the internet needs port forwarding on the host's router.
[/list]

[h2]Known issues[/h2]
[list]
[*]On big enemy turns and late in long missions, the partner's screen falls behind; it then skips ahead to catch up, so some animations are skipped.
[*]After a skip-ahead or a mid-mission join, the partner may see a unit in an old spot until it moves again (visual only).
[*]VIPs, civilians and hacked or mind-controlled enemies always belong to the host.
[*]The host's hack closes on the partner's screen without showing the roll (the result applies normally).
[*]For the partner, Ctrl+right-click waypoints don't work, and doors open from the hotbar but not with a click.
[*]The ADVENT crate airlift and some loot markers look wrong on the partner's screen.
[*]The host can't save while the partner's action is playing; quicksave and quickload are off while connected.
[*]If a join was refused for a mod difference, click CO-OP on the main menu before accepting the next invite.
[*]Start the game before accepting an invite; an invite accepted while the game is closed doesn't join.
[/list]

[h2]Bug reports[/h2]
[list]
[*]Before playing, both players tick [b]Verbose log[/b] (off by default) on CO-OP: EXPERIMENTAL FIXES. After the game closes, send Documents\My Games\XCOM2 War of the Chosen\XComGame\Logs\Launch.log from both PCs, with roughly when it happened and what you saw.
[*]Post it in the Bug reports discussion on this page, or on the [url=https://discord.gg/YCNnvj2XuV]XCOM 2 modding Discord[/url] (search for "Fireteam" in the mod threads).
[/list]

[h2]Credits[/h2]
[list]
[*]Source code: [url=https://github.com/Kcmichalson/X2TacticalCoop]github.com/Kcmichalson/X2TacticalCoop[/url]
[*]Thanks to the Community Highlander team; this mod depends on their work.
[/list]
----- BBCODE END -----

## Media (recommended order)
- **Preview image:** `local/release/ModPreview.jpg` (512x512, from
  `assets/icon.png`). Copy it into the mod project's root as
  `ModPreview.jpg` only for the upload.
- **YouTube videos** (Workshop pages take YouTube links, not mp4 files;
  upload them unlisted or public, link your YouTube account in Steam,
  then "Add/edit images & videos"):
  1. `local/videos/showcase/v3/video5-side-by-side.mp4`: both screens at
     once (the hand-over and the Chosen's arrival). The clearest proof
     it's co-op.
  2. `local/videos/showcase/final/video4-ally.mp4`: the partner's moves
     across four missions, with voices.
  3. `local/videos/showcase/final/video1-teamwork.mp4`: teamwork talk and
     the Hunter kill (one swear, fine per Kc).
- **Gallery images:**
  1. `local/videos/showcase/final/ally-gif3-iron-storm-reaper.gif`: the
     partner's turn view, a Reaper in Shadow.
  2. Instead of `ally-gif6-city-prototype.gif` (footage from a months-old
     prototype build, with an older UI): `local/videos/showcase/gif4-partner-kills-hunter.gif`
     (2.7 MB) or `local/videos/showcase/v2/ally-gif5-horde-hunter.gif`.
  3. Two or three screenshots taken while testing 1.0: CO-OP: SQUAD,
     FRIENDLY ACTION on one screen, the hack meter.

  The picked GIFs are 12-14 MB. If Steam refuses one, use a `-small`
  version from `local/videos/showcase/`.
- **Don't use:** `MomentsclipfromNov282026.mp4` 1:05-1:37 (a desktop and
  another app on screen) or the friend's full recording after 35:15
  (Discord notices with a name).
