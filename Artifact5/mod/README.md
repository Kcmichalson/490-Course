# mod/

Source of the X2TacticalCoop mod, built with VS Code and X2ModBuildCommon
(plans/m0-toolchain-plan.md). Log lines use the tag `X2TC`.

Only our own code lives here, plus X2ModBuildCommon (MIT, with its
LICENSE) in `.scripts/X2ModBuildCommon/`. No files copied from the game or
the SDK.

## Layout
```
.vscode/tasks.json                 Build, Build debug, Clean, Full rebuild
.scripts/build.ps1                 build entry point
.scripts/X2ModBuildCommon/         community build scripts (MIT)
X2TacticalCoop/X2TacticalCoop.x2proj        title and description
X2TacticalCoop/Config/                      declares and loads the script package; DLCIdentifier;
                                            the Community Highlander as a required mod
X2TacticalCoop/Localization/                localization (.int) files
X2TacticalCoop/Src/X2TacticalCoop/Classes/  UnrealScript classes (34):
  Connection and session
    X2TC_CoopSession                          the co-op session: direct IP or Steam connection, history
                                              sends, partner orders, shared turn, hacks, mission end,
                                              rejoin, teardown (1.0.19: clears the game's OPPONENT LEFT message)
    X2TC_CoopMapCleanup                       tells the session when a co-op map is cleaned up
    X2TC_CoopPacer                            keeps the host's outgoing queue at 100 bunches or fewer
    X2TC_CoopLagLog                           times each update; its "behind" measure drives catch-up
                                              and skip-ahead
    X2TC_CoopNarrativeSync                    Chosen cinematics and taunts on the partner
    X2TC_InviteListener                       an accepted Steam co-op invite joins from the main menu
  The partner's screen
    X2TC_CoopReplayMgr                        the partner's replay manager: follows the host's history,
                                              captures the partner's orders, switches its input; skips
                                              the animations of the history it joins with (1.0.14)
    X2TC_CoopCatchUp                          the game's fast mode on the partner while it's behind
    X2TC_CoopSkipAhead                        jumps the partner's replay to the present when it's more
                                              than 10 s behind
    X2TC_CoopVisualWatcher                    fog reveal and the follow camera as in single player (1.0.18: own
                                              moves followed only while selected); drives
                                              the partner's lag samples
  Ownership and rules
    X2TC_CoopOwnership                        who owns each soldier (P1 host, P2 partner); can-act checks
    X2TC_CoopOwnerMemory                      the host's per-campaign list of soldiers given to the partner,
                                              saved in X2TacticalCoop_NullConfig.ini in the player's
                                              config folder (no shipped default; P2 soldiers only;
                                              the last 3 campaigns hosted), not in the save
    X2TC_CoopMindControlGroup                 moves a hacked or mind-controlled unit out of its old AI group
    X2TC_CoopSPRules                          units created mid-mission keep their single-player abilities
    X2TC_CoopRulesAbility, X2TC_CoopRulesEffect  hidden passive: flanking crit and suppression as in
                                              single player (session-only; solo saves stay clean)
    X2TC_CoopStasisLanceCalc                  Skulljack and Skullmine chance as in single player
  Screens and input
    X2TC_CoopListener                         the co-op controls on the main menu and the tactical HUD;
                                              closes the stock replay screen on the partner
    X2TC_CoopMenuBar                          the CO-OP button in the retail main menu's bottom row
    X2TC_CoopRoom                             the co-op room CO-OP opens and the partner lands in after a
                                              mission: REJOIN LAST HOST, JOIN BY IP, JOIN (STEAM), LEAVE (1.0.15);
                                              1.0.16: status inside, stays open while joining; 1.0.18: no image
    X2TC_CoopRoomBackdrop                     the room's panel, styled like the game's pop-ups (1.0.16; 1.0.17)
    X2TC_CoopRoomState                        the room's launch-only values: land in the room, last address
    X2TC_CoopLastMissionScreen                the last mission's summary panel under the room (1.0.15)
    X2TC_CoopJoinScreen                       JOIN (STEAM), JOIN BY IP and CANCEL (1.0.1; unused from 1.0.15)
    X2TC_CoopUpdateNotice                     the main menu's "what's new" window above CO-OP (1.0.3)
    X2TC_CoopMenu                             the Co-op icon and its panel on the tactical HUD (incl. FOLLOW CAM)
    X2TC_CoopSquadScreen                      the owner of each soldier and the session's settings
    X2TC_CoopFixesScreen                      CO-OP: EXPERIMENTAL FIXES: SAFE MODE, one switch per fix,
                                              the Verbose log switch
    X2TC_CoopFixes                            the fix switches (all on at every launch, never saved) and
                                              Verbose
    X2TC_CoopTurnUI                           FRIENDLY ACTION banner, status line, End Turn icon state
    X2TC_CoopStatus                           the one-line connection status at the top right
    X2TC_CoopInput                            keys and clicks: M, right-click, left-click select, Tab/H,
                                              Backspace/End (co-op End Turn), Escape (an Interaction in
                                              the game viewport)
    X2TC_CoopHackListener                     the hack screen only on the hacking player's PC; the other
                                              player watches
    X2TC_CoopPauseListener                    the pause menu pauses as in single player
    X2TC_CoopSummaryListener                  partner post-mission UIMissionSummary -> MAIN MENU (1.0.7)
    X2TC_LastMission                          keeps the partner's last summary values for this launch,
                                              for the co-op room (1.0.13; shown in the room from 1.0.15)
  Start-up and diagnostics
    X2DownloadableContentInfo_X2TacticalCoop  the version (X2TC_VERSION); after templates are created:
                                              the loaded and version lines, Skulljack calc, and session-only rules
    X2TC_CoopObjectLink                       Verbose only: map objects against their states, the hack probe
    X2TC_CoopShotProbe                        Verbose only: greyed-out targets on the partner
```

## Launching
The 2K launcher doesn't list local mods. Use the Alternative Mod Launcher
(AML, research/resources.md): tick X2TacticalCoop and launch War of the
Chosen. Leave `-allowConsole` off.

## Building
0. Before every build handoff, run the static checks from the `Artifact5`
   folder (brackets and strings, locals at the top of functions, and
   run-time `default.` assignments, which compile only on config
   variables):

   ```
   python tools\check_unrealscript.py
   ```

   It must end with `problems: 0`. It doesn't replace the compiler.
1. In VS Code's user settings (per machine, not committed), set
   `xcom.highlander.sdkroot` to the SDK folder and
   `xcom.highlander.gameroot` to the game's `XCom2-WarOfTheChosen` folder.
2. Open this `mod` folder in VS Code.
3. Terminal → Run Task → Build. A good build ends with
   `*** SUCCESS! ... ***` and `X2TacticalCoop ready to run.`

The build writes into the SDK (`Development\Src`, `XComGame\Script`,
`XComGame\Mods\X2TacticalCoop`) and the game (`XComGame\Mods\X2TacticalCoop`);
that's the build's normal output.
