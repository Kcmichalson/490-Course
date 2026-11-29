# Proposed README for github.com/Kcmichalson/X2TacticalCoop (1.0.0)

Kc's own README, updated for 1.0.0: the version, the Workshop link, the
current known issues, bug reports and rejoining. The narrative line
("Some narrative events currently only play on the host's machine") is
dropped: the Chosen's cutscenes and taunts play on both screens since
0.8.9 (tested in the 0.9.3 run). Kc pastes the text below into that repo;
nothing here changes it.

----- README START -----
# Fireteam: Networked Co-Op

Networked 2-player tactical co-op for *XCOM 2: War of the Chosen*.

Fireteam lets two players play missions together over the network, without screen sharing or Parsec. Players share one XCOM squad against the AI, and both can act during the same turn, on the current Steam build (no beta branch needed).

> Version 1.0.0. Steam Workshop: https://steamcommunity.com/sharedfiles/filedetails/?id=3847962847

The host runs the strategy layer and launches missions from their campaign (or a Skirmish). The partner joins tactical missions directly, and all results (XP, wounds, deaths, loot) stay in the host's campaign.

## Requirements

* *XCOM 2: War of the Chosen* (current Steam build).
* [X2WOTCCommunityHighlander](https://github.com/X2CommunityCore/X2WOTCCommunityHighlander) (`v1.32.0` or compatible).
* Matching DLC and mod lists on both machines (checked when the partner joins).
* Clean launch arguments: don't enable the developer console (`-allowConsole`), as it breaks XCOM 2's networking.

## How to Play

### Hosting a Mission

1. Load into any tactical mission.
2. Click the Co-op icon in the top-right HUD bar.
3. Click HOST (STEAM) to open a private Steam session and invite your partner via the Steam overlay (or HOST BY IP for LAN).
4. Open the Co-op Squad screen from the Co-op menu to assign soldiers to your partner. Assignments are remembered for the next mission.

### Joining a Mission

1. Launch the game and stay on the Main Menu.
2. Accept your host's Steam invite directly to join.
3. *(For LAN / Direct IP)* Click CO-OP on the main menu bar, choose JOIN BY IP, and enter the host's IPv4 address.
4. If you leave or drop mid-mission, join again the same way while the host is still in the mission; your soldiers come back to you.

## Known Limitations

* Hardcoded engine networking limits prevent more than two players.
* On big enemy turns and late in long missions, the partner's screen falls behind and skips ahead to catch up, so some animations are skipped.
* VIPs, civilians and hacked or mind-controlled enemies always belong to the host.
* For the partner: Ctrl+right-click waypoints don't work, doors open from the hotbar but not with a click, and detection-warning tiles don't show.
* Do not add or remove this mod mid-mission. Adding or removing it between missions on the strategy layer is safe.

## Bug Reports

On CO-OP: EXPERIMENTAL FIXES, tick **Verbose log** before playing (both players), then send `Documents\My Games\XCOM2 War of the Chosen\XComGame\Logs\Launch.log` from both PCs after the game closes. Post it in the Workshop page's bug-report discussion or on the XCOM 2 modding Discord (https://discord.gg/YCNnvj2XuV; search for "Fireteam").

## Building

This repository contains only the mod's UnrealScript source.

* Built with the XCOM 2: War of the Chosen SDK (Unreal Engine 3 / UnrealScript).
* Standard ModBuddy / [X2ModBuildCommon](https://github.com/X2CommunityCore/X2ModBuildCommon) project structure (`X2TacticalCoop.x2proj`).

## Disclaimer

Fireteam (`X2TacticalCoop`) is a free, fan-made mod. It is not official and is not affiliated with, endorsed by, or supported by Firaxis Games or 2K.
----- README END -----
