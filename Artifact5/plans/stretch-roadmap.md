# Stretch roadmap: after 1.0.1 (draft, 2026-11-30)

**Kc (2026-11-30):** "Also, not currently but for after the 1.0.1 patch is
tested and released: plan the stretch goals. Research and planning only,
no code. [...] Save the result as plans/stretch-roadmap.md." Added
mid-task: Mr.Fear's Enemy Within lead (Kc's screenshot of their Steam
chat, 2026-11-22), and "make selecting a spent soldier more like vanilla"
(goal 12).

**Status:** research and planning only. Saved on Kc's request; **not
approved**. Each goal still needs its own plan before any code
(CLAUDE.md).

**Version note (Kc, 2026-12-01):** 1.0.2 is the stale-connection fix only
(plans/patch-102-plan.md). Every item below marked "1.0.2" moves to
**1.0.3**.

**Current focus (Kc, 2026-11-30): tactical co-op fixes and polish.**
Kc: "Don't worry about avenger CoOp yet".
- **On hold until Kc says otherwise:**
  - goal 3 (viewing the Avenger);
  - goal 4 (Avenger management);
  - goal 5b (the partner picks soldiers at squad select);
  - goal 10 (the shared campaign);
  - the campaign side of goal 8 (pools).
- Their sections stay as notes.
- **The work that counts now:**
  - the tactical goals: 12, 11a-b, 11d, S2, 1, and the third-connection
    test in 7 (13 shipped in 1.0.3; 1.0.4 shipped chunked mod-list handshake + size guard).
  - *(Updated 2026-12-04, Kc: 11c controller support, 11e split turns, 5a squad tags, and S7 spectator mode / map reveal are deferred / moved off the active roadmap as potential future updates; 11d detection tiles stays in the current phase.)*

**Updated the same day with Kc's answers** (the "Kc decided" lines
below):
- No auto-invite; repeat invites can be accepted automatically.
- Both players can select every soldier.
- Character pools: yes, plus an out-of-battle share.
- The replay mod moves to the far reach.
- A third player can be found.
- Controllers: PS5 and Xbox One.
- Update notes for every version.
- Parallel campaigns become one host-saved campaign.
- Most suggested goals move to the far reach.

**How to read it:**
- **Found** = read in source, with a path and line. Source alone proves
  nothing about behaviour.
- **Guess** = inference; a test decides.
- **Web** = a web page read by a research agent on 2026-11-30. Reddit,
  Nexus forums and ModDB were blocked, so player opinion is from Steam
  pages and news sites only.
- **SDK** = `...\XCOM 2 War of the Chosen SDK\Development\SrcOrig\XComGame\Classes\`.
- **CHL** = the Highlander copy in `local\refs\X2WOTCCommunityHighlander\Src\XComGame\Classes\`.
- **Mod** = `mod\X2TacticalCoop\Src\X2TacticalCoop\Classes\`.
- **Effort** (guess, for one developer with Claude, tests included): S = a
  day or less, M = 2-5 days, L = 1-3 weeks, XL = a month or more.

Three research agents did the deep reading: the strategy layer, the
network/replay/input code, and the web. I checked their key citations in
source before using them.

## At a glance
| # | Goal | Feasibility | Effort | Needs | Unlocks |
|---|---|---|---|---|---|
| 12 | Inspect a spent soldier (vanilla selection) | Likely | S | — | — |
| 13 | Update notes for players (Workshop + once-per-version popup) | Likely | S | — | — |
| 11a | Saves without the mod | Likely | S-M | — | — |
| 11b | Camera override removed | Likely | S | regression Match 2 | no class overrides |
| 11d | Detection tiles on the partner | Likely | S-M | — | — |
| 11e | Split-turn option (by owner) — *off roadmap (potential future update, 2026-12-04)* | Likely | S-M | — | — |
| 11c | Controller for the partner — *off roadmap (potential future update, 2026-12-04)* | Likely | M | a gamepad to test | — |
| 11f | Enemy Within netcode lead | Research only | S | an EW install | informs 1 |
| 1 | Lag fix: new frames, third try | Uncertain | M-L | — | 2, 3, 7, 10 |
| 2 | Stay together between missions (2a auto-accept parked) | Likely (auto-accept); uncertain (one connection throughout) | M / L | — | 3, 4, 5b, 8, 10 |
| 5 | Choosing soldiers | Deferred (`5a` parked 2026-12-04; `5b` on hold after 2) | S / M | 2 for 5b | 10 |
| 6 | Covert Infiltration / LWOTC (LWOTC: **post-1.1, players' request**) | Likely (CI); uncertain (LWOTC) | S / M | LWOTC's authors | — |
| 14 | Co-op room: a waiting room in CO-OP (**post-1.1, players' request**; Kc chose 14a) | Likely (guess); auto-accept in Steam unchecked | M | — | 15d |
| 15 | Soldier assignments that stick across restarts and stages (**post-1.1, players' request**; Kc: 15a-15b) | Likely (guess) | S-M | — | — |
| 3 | Partner views the Avenger | Likely (dashboard); uncertain (real Avenger) | M / L | 2 | 4 |
| 8 | Character pool sharing (**after 1.2**) | Likely | M | a session | 10 |
| 9 | Replay export (separate mod), **far reach** | Likely (replay control); uncertain (screenshots); impossible (in-game video) | M | — | — |
| 7 | More than two players (**after 1.2**) | Uncertain (3-4); advise against 10+ | test S-M; full XL | a third PC; 1 | spectators |
| 4 | Avenger co-op management | Uncertain | L-XL | 2, 3 | — |
| 10 | Shared campaign, host-saved (Kc's model) | Uncertain (likely for the early phases) | L-XL | 2, 3, 4 | — |
| S2 | Mission results for the partner | Likely (guess) | S-M | — | — |
| S7 | SPECTATE button (no soldiers), map revealed — *off roadmap (potential future update, 2026-12-04)* | Uncertain | M | — | 7 |

---

## After 1.1: players' requests (Kc, 2026-12-07)
Kc: "we've now had multiple requests for a lobby system and a better system
for reserving soldiers for each player between levels/stages as well as
LWOTC compatibility. Add those both into the post 1.1 doc please"

All three are for after the 1.1 Workshop upload. Research and planning
only; each needs its own plan before any code. Who asked isn't recorded.

**Kc decided (2026-12-07):** "All three of them ideally" (the lobby, the
assignments, LWOTC), with no order between them.

### Goal 14: a co-op lobby
**Today (found):**
- The partner joins a mission already loaded: the host hosts on the
  tactical map (HOST BY IP or HOST (STEAM)) and the partner joins from its
  main menu (JOIN BY IP or a Steam invite), at every mission and every
  stage of a multi-part mission (release/known-issues.md).
- The session ends when the map closes (goal 2).
- The game ships a multiplayer lobby screen (`UIMPShell_Lobby.uc`, SDK)
  and Steam lobby calls (`CreateLobby` / `JoinLobby` / `SetLobbyServer`,
  `OnlineGameInterfaceXCom.uc` L298, L426, L909; goal 8).

**Possible versions (guesses):**
- **14a, a waiting room on the partner's side:** a CO-OP LOBBY screen in the
  partner's main menu. It holds the host's Steam ID or IP, shows the host's
  state when known ("connected", "waiting for the mission"), and joins by
  itself when the host hosts. Close to 2a (auto-accept, parked); no new
  network code if it retries the existing join. Effort: M.
- **14b, a real lobby before the mission:** both players connected before
  the mission loads (in the Avenger or at squad select), with ready checks,
  then the mission loads for both. Needs goal 2b (one connection kept
  through a map change). Feasibility: uncertain. Effort: L.
- **14c, the stock lobby screen:** reuse `UIMPShell_Lobby` for co-op. Guess:
  it's built around a PvP squad and points budget, so likely more work to
  bend than 14a. Read it before choosing.

**Kc decided (2026-12-07): a waiting room (14a), as a co-op room.** Kc: "I
think they want a waiting room so that they don't get kicked back to the
main menu every time. Maybe add a enterable/exitable room in the coop
button that players get booted to if they lose connection and only in that
room it will automatically join a game when invited. I think that's a fair
compromise with my earlier concern."
- **The room:** entered and left from the main-menu CO-OP button.
- **Where the partner lands:** in the room, not the main menu, at every
  session end: a lost connection, a stage change in a multi-part mission,
  and the mission end (Kc, 2026-12-07: "Yes, all session ends"). The
  mission summary's MAIN MENU button would lead to the room too (to settle
  in the plan).
- **Auto-join:** only while in the room, a co-op invite joins by itself.
  Outside the room, invites work as now (a click). This is the compromise
  with Kc's 2026-11-30 rule (no auto-invite; auto-accept only behind an
  easy toggle, goal 2a): entering the room is the toggle, and leaving it
  turns auto-join off. The host still invites by hand.
- **Guess, to check first:** whether the game can accept a Steam invite
  without the player clicking it in Steam's notification (goal 2a). If it
  can't, the room can only skip the steps after Steam's own accept, and a
  JOIN BY IP retry from the room may be the fallback.
- 14b and 14c stay as notes; 14b would still need goal 2b.

**Kc decided (2026-12-07, later):** the room is the priority. No IP retrying ("too
small an amount of players use that"). Auto-join "Ideally the host if possible,
otherwise any XCOM 2 invite." Wanted, or a stretch if too much: "the prior mission
details shown on the side [...] along with the health/names of each soldier in the
typical xcom UI".

**Stages (draft; each needs its plan approved before code):**
- **R1, a probe (log only):** register the game's "invite received" callback
  (`OnReceivedGameInvite`, SDK OnlinePlayerInterface.uc L832; it gives only the
  inviter's name) and log whether it fires for a Steam overlay invite on the partner's
  main menu. Also log the host's name and ID from each accepted invite
  (`OwningPlayerName` / `OwningPlayerId`, Engine OnlineGameSettings.uc L61, L64). One
  Steam invite decides R2's join route.
- **R2, the room:** a CO-OP ROOM screen (built like X2TC_CoopJoinScreen) with "Waiting
  for <host>'s invite" and LEAVE ROOM; the partner lands in it at every session end (a
  flag that is never saved). While it's open, an invite from the last host joins by
  itself (through `JoinFriendGame`, L858, with the host's saved ID, if R1 shows the
  callback fires); with no host known yet, any XCOM 2 invite. If the callback doesn't
  fire, the room still saves every menu click, and Steam's own Accept is the one click
  left.
- **R3, last mission beside the room (Kc's idea):** at mission end the partner's
  history holds the whole mission, so it can keep a short summary: operation name,
  result, and for each soldier the name, rank, class, health, kills and status
  (`GetFullName` L4575, `GetRank` L3393, `GetSoldierClassTemplateName` L706,
  `GetNumKills` L6589 in XComGameState_Unit.uc). The room shows it as a side panel with
  the game's rank and class icons (`UIUtilities_Image.GetRankIcon` L185). The
  strategy screens' soldier rows need a loaded campaign, so the rows would be the mod's
  own in the game's style (guess: the icon images load on the main menu; to check).
  Kept for the launch only unless Kc wants it saved. Effort: M.
- **Kc's mock-up (2026-12-07):** "keep the last mission lobby thing identical to the
  one that currently shows at the end of a level if possible". Over the main menu: a
  spinner ("spinning xcom logo or something") and "Waiting for X's Invite" at the top,
  the end-of-mission screen (enemy kills, turns, soldiers wounded/killed, rating)
  centred, and a "Disconnect" button below it.
- **How "identical" can work (found, SDK UIMissionSummary.uc):**
  - The screen's Flash panel (`/ package/gfxMissionSummary/MissionSummary`, L812) is
    filled by one call, `SetMissionInfo`, with a status number, 17 strings and two
    numbers (L571-617). OnInit computes them from the battle and the history
    (L90-190), with the screen's own getters (GetEnemiesKilled L397, GetTurnsValue
    L291, GetMissionRating L332, GetSoldiersInjured L517, GetSoldiersKilled L459...).
  - **Capture:** at mission end, while the partner's history still holds the mission,
    X2TC_CoopSummaryListener calls those same getters on the open screen and keeps the
    19 values (launch only, never saved).
  - **Show:** a new screen class that extends UIMissionSummary (a subclass, not a
    class override) with the same Flash panel. It skips the parent's InitScreen and
    OnInit, which read the battle and would fail on the main menu (`BATTLE()` L566,
    CheckForAllSoldiersDead), and calls SetMissionInfo with the kept values. Same panel,
    same layout. No photo button or CONTINUE.
  - **The room on top:** the waiting text, the spinner and the button as a small screen
    of the mod's own over it. With no mission yet in this launch, only the room shows.
  - **To check at plan time:** that the summary's Flash package loads on the main menu
    (guess: yes, screens load their package when opened); a spinner the game already
    has (otherwise animated dots); the button's label ("Disconnect" in the mock-up;
    nothing is connected while waiting, so maybe LEAVE ROOM; Kc decides).

**First step:** the auto-accept check above (one invite test with Verbose
on), then a plan for the room.

### Goal 15: reserving soldiers per player across missions and stages
**Today (found):**
- Each soldier's owner is a unit value (`X2TC_Owner`, X2TC_CoopOwnership.uc
  header) that the game clears when the next mission starts.
- Owner memory (X2TC_CoopOwnerMemory.uc) keeps, on the host's PC, the list
  of soldiers given to the partner, per campaign, and gives them back at
  the next co-op mission. Missions without a campaign key (maybe Skirmish,
  per the class header) aren't remembered.
- **Test-backed (LOG.md, 1.0.3):** the list starts at 0 entries at every
  launch, so it lasts only until the game closes. Strong guess at the cause:
  the shipped default `Config\XComX2TacticalCoopOwners.ini`, the same
  cause as the update notes, which 1.0.3 fixed by moving to a config file
  the mod doesn't ship (`X2TacticalCoop_NullConfig`). Owner memory wasn't
  changed (Kc's call at the time).
- Multi-part missions close the session between stages; the partner
  rejoins on the next stage (release/known-issues.md). Whether its soldiers
  come back by themselves on stage 2 isn't recorded.

**Possible versions:**
- **15a, memory that survives a restart:** move owner memory to a config
  file the mod doesn't ship, as the notes did. Effort: S (plus a test across
  a restart).
- **15b, stage to stage:** test a multi-part mission (Lost and Abandoned)
  and check that the partner's soldiers come back on stage 2 without the
  host giving them again; fix what the test shows. Effort: S-M.
- **15c, reserve at squad select:** the host marks soldiers P1 or P2 on
  the squad screen or in the Avenger, and the marks are kept for the
  campaign (5a, parked 2026-12-04, comes back here). Effort: S-M.
- **15d, the partner reserves its own soldiers:** needs the partner
  connected outside the mission (14b or 2b) and goal 5b. Effort: M.

**Kc decided (2026-12-07):** "I just mean the assignments sticking." So
the request is 15a and 15b. 15c and 15d stay as notes, not part of it.

**First step:** 15a and the 15b test; both are small and need no lobby.

### LWOTC (goal 6, 6b)
- Moved to after 1.1 as a players' request. Goal 6 below has what's known.
- Its first step is still the research task from 2026-11-30 (LOG.md,
  "A research task for the PC session: what exactly LWOTC does"), not yet
  run: LWOTC's multiplayer checks, what makes them true in co-op, and
  workarounds on our side.
- Kc's earlier decisions stand: no code from LWOTC (no license file found
  in the M4 audit; re-check), and a message to its authors only if nothing
  works, held until Fireteam has a following.
- Note: LWOTC lists bring many mods; the paced mod-list handshake passed
  with 53 mods in the 1.0.8 run (8 parts, LOG.md).
- **Research done (2026-12-07): research/lwotc.md.** One check matters: units
  created after HOST skip LWOTC's ability setup (infiltration modifier, weapon
  binding). No clean fix on our side; the ask is a one-line change in LWOTC
  (check `BattleData.IsMultiplayer()` instead). Kc (2026-12-07): "Ted [LWOTC
  dev] is open to adding more hooks and stuff" (a Discord exchange Kc was shown).

---

## Goal 12: inspect a spent soldier, as in vanilla (Kc, 2026-11-30)
**What vanilla does (found):**
- **Clicking selects a soldier with no actions left.** Firaxis commented
  out the action check in `Visualizer_SelectUnit`, with the note "allow
  free form clicks to select units with no moves remaining" (SDK
  `XComTacticalController.uc` L223-233).
- **Tab and Shift+Tab skip spent soldiers.** `Visualizer_CycleToNextAvailableUnit`
  checks `UnitHasActionsAvailable` (L568-583).
- **The automatic switch happens once per action.** When a visualization
  block finishes, `OnVisualizationIdle` moves to the next unit only if
  the selected one has no input actions left (L621-682). It runs once per
  block, not every frame, and it skips when the replay manager's
  `bInTutorial` is on (L661).

**Why the partner differs (found):**
- The game's switch runs in the ruleset's UnitActions state, which the
  partner never enters (mod comment, `X2TC_CoopReplayMgr.uc` L715-716).
- So the mod added `SkipUnitWithoutActions` (L717-768). It runs **every
  tick** while the partner's input is on (L334-337).
- Any spent soldier, or any host soldier, is therefore moved off within a
  frame of being clicked. That's why Kc can't inspect one.

**Proposed fix:**
- Make the skip happen **on a change, not on every tick**. It runs only
  when the selected soldier *goes from* able to act *to* unable (its own
  action just finished), and the visualizer is idle, as in vanilla.
- A click or a CO-OP: NEXT SOLDIER choice of a spent soldier stays. Tab
  still skips them, as in vanilla.
- **Kc decided (2026-11-30):** "Both players should be able to select
  both soldiers, but still maintain that a soldier can only act with
  their assigned soldiers unless soldier assignment is disabled."
  - **Partner:** stop moving off the host's soldiers (L727-728). The host
    already refuses the partner's orders for soldiers it doesn't own, so
    the soldier can be looked at but not used.
  - **Host:** today, selecting a P2 soldier locks the host's input
    (`X2TC_CoopSession.uc` L1170-1212). That lock exists because the host's
    own actions are submitted locally, so nothing else stops the host
    using a P2 soldier.
    - It needs a different guard: let the host select the soldier, and
      refuse its *actions*.
    - That means finding where a local ability or move can be stopped.
      Look for a Highlander event at plan time (a guess that one fits).
    - Otherwise, grey out the HUD's ability buttons for that soldier.
  - **Assignment off** (owners off on SQUAD): either player may act with
    any soldier, as today.
- Behind the existing switch "Partner: Tab skips soldiers that can't act",
  or a new one.
- **Guess:** the host already behaves like vanilla for its own soldiers
  (the game's path runs there). The 1.0.1 regression run can check: click
  a spent P1 soldier on the PC.

**Risks:**
- The old loop also stopped the camera snapping back when no soldier
  could act (L736-748). Keep that guard.
- Orders from a spent soldier are refused by the host anyway.

**First step:** the change-only skip, one test: the laptop clicks its
spent soldier and stays on it; its next action still moves to the next
soldier. **Effort:** S.

---

## Goal 13: telling players what changed (Kc, 2026-11-30)
**Kc:** announce "everything fixed/tweaked after every update". Options
asked about: the Workshop description, the first image on the page, or
a title-screen pop-up shown once per player with a close button.

**How XCOM 2 mods do it (Web, 2026-11-30; Steam rate-limited some
pages):**
- **Steam's Change Notes are the norm.** Each upload's note shows under
  the item's "Change Notes" link, dated, and players can comment on it.
  - The Highlander, Covert Infiltration and RPGO use them.
  - The Highlander and LWOTC also link GitHub releases.
  - The Steamworks API takes the note with each upload
    (`SubmitItemUpdate`, `pchChangeNote`). **Guess:** the Alternative Mod
    Uploader Kc used has a field for it; Kc checks.
- **Change Notes are passive.** No Steam doc says subscribers get
  notified. A 2024-2025 Steam forum thread complains that mod updates
  aren't explained, and players miss the tab.
- **A "Latest update" block in the description is also common.** Mod
  Config Menu does it, with a link to the full history.
- **The first image as a news banner:** no example found. It also
  replaces the image that sells the mod in Workshop lists.
- **Pinned discussions** are used for bug reports and known issues, not
  changelogs.
- **In-game pop-ups:**
  - Found for XCOM 2 only as warnings: the Highlander's required and
    incompatible mods popup. No mod with a "what's new" pop-up was found.
  - Elsewhere, players accept them **once per version, closable, with an
    off switch**. Pop-ups shown at every launch are what people complain
    about (an Age of Empires IV request, 2026; an Android library issue).
  - Foundry VTT's lib-changelogs is a good model: once per version, a
    button to replay, levels you can turn off.
  - Two cited pages were third-party mirrors of the r/xcom2mods wiki, so
    they're not authoritative.

**Recommendation (three layers):**
1. **Every update: the Change Note** on the Workshop upload, with the full
   list of fixes and tweaks. It's the permanent record.
2. **The description:** a short "What's new in 1.0.x" block (3-5
   bullets) near the top, linking to Change Notes. Older versions move
   out. Replace the last block; don't add to it.
3. **In game, once per version (a mod change, Phase A):**
   - **What:** a small "FIRETEAM 1.0.x: WHAT'S NEW" screen on the main
     menu, the first time a new version starts.
   - **Buttons:** CLOSE, and "Don't show update notes".
   - **Reopen:** a WHAT'S NEW button on the CO-OP screen.
   - **How (found):** built like X2TC_CoopJoinScreen. The last version
     seen is saved in the mod's own settings file, the way owner memory
     already saves (`X2TC_CoopOwnerMemory.uc` L25, `StaticSaveConfig`
     L115).
   - **The text** goes in the localization file, so it ships with each
     build. I draft it from LOG.md for each release.
   - **Co-op bonus (guess):** it can say "both players need 1.0.x", the
     most common failure in multiplayer mods.
   - **Kc's call:** whether the pop-up shows for every update or only for
     ones players must act on (same version for both, save changes). The
     research favours "only when it matters" plus the off switch.

**Kc decided (2026-11-30):** "Every update with a 'Dont show again'
button. Maybe a small 'updates' button directly above the coop button in
the title to reopen it. It should just be a small window (that doesn't
obstruct the rest of the menu or impede action) listing a few bullets of
the top changes and a 'read more' button linking to the steam workshop."
- **The design:**
  - **The window:** a small panel off to one side of the main menu. It
    isn't a full screen, so the menu stays usable while it's open (it
    doesn't take input focus).
  - **Content:** "FIRETEAM 1.0.x", 3-5 bullets, and three buttons: READ
    MORE, DON'T SHOW AGAIN, CLOSE.
  - **When it shows:** every new version, at launch.
  - **DON'T SHOW AGAIN** (Kc, corrected later the same day): it **never
    pops up again**, for any version, while the player keeps that saved
    setting.
    - The mod saves a flag, and checks that it isn't set before showing
      the window.
    - **CLOSE** only hides it until the next launch.
  - **No reopen button** (Kc's final call; the Workshop page has the
    notes).
- **READ MORE (found):**
  - The script has no call to open a web page. The Steam overlay calls
    open fixed pages only: friends, profile, invites, store
    (`OnlineSubsystemSteamworks.uc` L3114-4309).
  - **Guess:** `ShowProfileUI` with a sub-URL may reach the Workshop
    page; untested.
  - **Fallback:** copy the Workshop link to the clipboard
    (`PlayerController.CopyToClipboard`, Engine `PlayerController.uc`
    L509) and show "Link copied". A test decides which.
- **The saved settings:** two values in the mod's own file, like owner
  memory:
  - the last version shown;
  - the DON'T SHOW AGAIN flag, which is never cleared by the mod.

**Kc's layout (mock-up on a title-screen picture, 2026-11-30):**
- **Where:** directly **above the main-menu CO-OP button**, its left and
  right edges lined up with CO-OP's, and a little wider than it.
- **Look:** the **same colours and style as the CO-OP button** (the
  mock-up draws both as dark boxes with white text).
- **Inside, top to bottom:**
  1. the title "Update 1.x.x";
  2. 3-5 bullet lines of the top changes;
  3. a row of three buttons along the bottom edge: **Don't show again**,
     **Close**, **Read more**.
- **Small:** it covers nothing else on the menu and takes no input
  focus, so every other menu item still works while it's open.
- **No UPDATES button** (Kc, later the same day): "they can just go to
  the workshop page if they want the latest update notes". Once closed or
  turned off, the window isn't reachable in game. The Workshop page and
  its Change Notes hold the history.

**Kc decided:**
- **DON'T SHOW AGAIN is permanent.** Kc: "Once the player clicks it, the
  thing just stops popping up while they have the config. Set a flag or
  something and check that the flag isn't set before showing it."
  - **The rule:** show the window at launch only if the flag
    `bNeverShowUpdates` is **not** set **and** this version hasn't been
    shown yet.
  - Deleting the mod's settings file resets the flag.
- The saved file is fine. **Found:** owner memory already saves to the
  mod's own file (`config(X2TacticalCoopOwners)`,
  `X2TC_CoopOwnerMemory.uc` L25). **Guess:** a second class can save into
  that same file under its own section, so no new file is needed. Check
  at plan time.

**Kc's second mock-up and text format (2026-12-01):**
- A small box just above the main-menu row, centred over CO-OP and wider
  than it; an X at the top right; "don't show again..." and "read more"
  along the bottom. It mustn't interrupt the menu.
- **Text:** "Version 1.0.x", then two bullets of 2-4 words for the two
  biggest changes or fixes, then "...", then the two buttons.
- **No "both players must update"** in the window or the notes: "that's
  implicit" (Kc).
- **Decided (Kc, 2026-12-01):** it ships in **1.0.3** (Kc uploads 1.0.3,
  not 1.0.2), in **the game's colours**. Plan: plans/patch-103-plan.md.

**Skip:** the first image as a banner.

**Check for Kc:**
- **The saved file:** CLAUDE.md says to keep shared state in "config
  variables that are never saved"; owner memory is the approved
  exception. A "last version seen" value would be a second one, in its
  own file.
- **Multiplayer compatibility (guess):** Mr.Fear's warning is about
  edited configs; this is the mod's own new file, like owner memory,
  which hasn't caused trouble so far.

**Effort:** S (the screen and the saved value), plus a few minutes of
text per release.
**First step:** 1.0.2 ships the screen with its own notes.

---

## Goal 1: lag fix, "new frames", third try
**Why:**
- Every update the host sends is a partial history, diffed natively
  against a single baseline (`BaseHistoryData`, SDK
  `XComGameStateNetworkManager.uc` L74).
- The size grows with the whole mission, not with what changed: 20 KB at
  the start, 409 KB by frame 2345 (research/history-sync.md).
- Skip-ahead (0.9.6) hides the symptom but drops animations.

**What was tried (found, LOG.md):**
- **8.1:** frames sent with `SendGameState` arrived but were never added
  to the partner's history. The native receive only deserializes
  (plans/m4-plan.md, "0.8.8 as built").
- **0.8.8:** the partner added them itself with `AddGameStateToHistory`.
  In 0.9.1 the host switched to it automatically, and the friend's game
  logged "Game State Added to History Without Known Creation" 101 times,
  then crashed (LOG.md L6549-6554).
- **0.9.2:** turned off. **1.0.1:** removed.

**Mr.Fear's lead (his words, from Kc's screenshot of their Steam chat,
2026-11-22):**
- Firaxis's peer-to-peer history transfer is "poorly optimized".
- Enemy Within's netcode had no freezes "even after 2–3 hours of play";
  look at it as a reference.
- **Guess:** Enemy Within sent players' actions, not growing history
  snapshots. That is our old "option 5" (send actions, not states),
  judged too large in M4.
- **Guess:** there's no Enemy Within SDK, so its netcode can only be
  observed from outside (goal 11f).
- **Web:** no Enemy Unknown or Enemy Within co-op or netcode research
  found.

**Routes, best first:**
1. **Merge states** (`SendMergeGameState` / `OnReceiveMergeGameState`,
   SDK `XComGameStateNetworkManager.uc` L347-350).
   - Found: the only stock use is the multiplayer lobby, against a start
     state (`UIMPShell_Lobby.uc` L764-783).
   - Guess: the native receive merges the objects into the receiver's
     history itself, so no script `AddGameStateToHistory` and no "without
     known creation" redscreen.
   - The WOTC Co-op Campaign prototype claims this works with batching,
     one merge in flight, an acknowledgment, a 5 s resend, and padding
     the receiver's history so frames line up (research/prior-art.md;
     their README, not tested by us).
2. **Contexts instead of states.** Found: `SendGameStateContext` (L356),
   and a received context is submitted to the tactical ruleset
   (L295-305). The partner would rebuild each state from the host's
   input. **Guess, high risk:** the results must come out identical on
   both PCs (same random seed and order). This is the Enemy Within-style
   route.
3. **Smaller histories** (archiving old frames mid-mission). Guess; it
   touches saves and replay. Not recommended.

**Unlocks:** long missions without skip-ahead (the Lost, retaliations),
faster rejoins, and the bandwidth for more players (7), spectators, and
strategy sync (3, 4, 10).

**Risks:** desync (the partner's history drifting from the host's),
crashes (seen in 0.9.1), and the event manager drifting without partial
histories (0.8.8 guess).

**First step (time-boxed, one day):** a test build where the host sends
one merge state per batch of new frames, behind a switch. The partner
logs its frame count before and after, and whether the replay plays
them. Pass: frames land at the right index, no "without known creation"
line, no crash in 10 turns. Fail: stop; route 2 needs its own research.

**Effort:** M if route 1 works; L or more for route 2.
**Feasibility:** uncertain.

---

## Goal 2: stay together between missions
**Today (found):**
- The session ends when the map closes (`TearDown("map closing")`,
  `X2TC_CoopSession.uc` L2695).
- The partner goes back to its main menu; the host hosts again at each
  mission.
- Owner memory gives the partner its soldiers back.
- LOG.md records Kc's earlier rule: **no auto-invite** (L5972-5977). This
  goal changes that, so it's Kc's decision.

**Two versions:**
- **2a, auto-rejoin (recommended first):**
  - A host setting: "host automatically at turn 1" (by IP, or the Steam
    session kept up).
  - The partner's main menu: "WAIT FOR MY HOST". It retries JOIN BY IP
    every few seconds, or accepts the next co-op invite from that friend
    (the existing "Steam: a co-op invite joins directly").
  - It needs no new network code. The connection is made fresh each time,
    which is already tested.
  - Feasibility: likely. Effort: M.
  - **Kc decided (2026-11-30):** "Don't automatically invite people, but
    maybe the recipient can automatically accept invites if they accepted
    the invite from that ID previously in that session, but it should be
    an easily accessible toggle."
    - So: no auto-invite and no IP retrying. The host still invites each
      mission by hand.
    - The partner's game remembers the Steam ID of the host whose invite
      it accepted, for that game session only. It isn't saved, so it
      clears when the game closes.
    - A later invite from that same ID joins without a click.
    - **The toggle:** "Auto-accept my host's next invites" on the
      main-menu CO-OP screen, where it's easy to reach. Off by default
      (my suggestion).
    - **Found:** the existing "a co-op invite joins directly" switch
      already skips clicking CO-OP. This adds "skip accepting in the Steam
      notification".
    - **Guess:** whether an invite can be accepted without the player
      clicking it in Steam needs checking. If not, the toggle can only
      skip the steps after Steam's own accept.
    - **Kc (later, 2026-11-30):** "push the auto accept for a later
      iteration". **Parked**; the design above stays for then.
- **2b, one connection throughout:**
  - The partner stays connected through the host's mission end, the
    Avenger and the next launch.
  - Found: M2 showed a `steamsockets` connection surviving a map change
    (research/steam-connection.md).
  - Found: the mod must release the network manager's data before a map
    unloads, or it crashes (the "clean up when leaving a map" switch).
  - Guess: the connection itself can survive with its data released.
  - It only pays off together with goal 3. Feasibility: uncertain.
    Effort: L.

**Unlocks:** 3, 4, 5b, 8 and 10 all need both players present outside a
mission.

**Risks:** stale connections, the partner stuck on a hidden menu (the M2
lobby-exit bug), and Steam session cleanup.

**First step (2b only):** at mission end, skip the disconnect, and log
whether the connection reports closed during the Avenger load. One run.

---

## Goal 3: the partner views the Avenger (read only)
**Found:**
- **No strategy replay mode exists.** The replay manager is tactical
  only (`Core\Globals.uci` L192).
- **Nothing blocks writes.** `X2StrategyGameRuleset` doesn't override
  `AddNewStatesAllowed`, so nothing refuses submits.
- **Many writers:** about 64 strategy screens submit game states, and so
  do the geoscape tick and some direct history writes (`XGGeoscape.uc`
  L488-492; `XGStrategy.uc` L238, L545).
- **Time can be frozen:** the Highlander's event `PreventGeoscapeTick`
  (Issue #425, CHL `XGGeoscape.uc` L263-278).
- **Contexts can't carry it:** contexts received over the network go to
  the tactical ruleset only (`XComGameStateNetworkManager.uc` L295-305).

**Two versions:**
- **3a, an "Avenger dashboard" (recommended):**
  - The host sends a summary over the existing command channel: the
    roster with ranks, classes, wounds, gear and abilities; research;
    facilities; resources; the next missions.
  - The partner shows it on its own read-only screen from the main menu
    or during a mission.
  - It touches no strategy history on the partner, so it carries no
    desync risk.
  - Feasibility: likely. Effort: M.
- **3b, the real Avenger:**
  - The partner loads the host's strategy history (the prototype claims
    the load path works) and freezes its own time.
  - It closes or blocks screens that write, by a whitelist, and throws
    away any local frames. Found: `ObliterateGameStatesFromHistory`
    (`XComGameStateHistory.uc` L310); guess that it's safe here.
  - It gets the host's updates as partial histories or merges (goal 1).
  - Feasibility: uncertain. Effort: L.

**Risks:**
- 3b: a missed writer causes a desync, and a partner's save would corrupt
  its own campaign (block saving).
- 3a: low.

**First step:** 3a with the roster only (one command, one screen).

---

## Goal 4: Avenger co-op management (shared actions)
**Found:**
- **ObjectIDs are per history.** They come from the history's private,
  native counter (`XComGameStateHistory.uc` L18, `GetNextObjectID`
  L431).
- **Script can't change them.** `ObjectID` is `privatewrite`
  (`XComGameState_BaseObject.uc` L13).
- **So two PCs creating objects collide.** The prototype says the same.

**The prototype's "baton" (MIT; Web: still MIT on 2026-11-30):**
- One player at a time may change the campaign. Only the baton holder
  creates objects, and its frames go to the other as merges.
- It's strategy-only, "not playable as a campaign yet", tested on one PC
  over 127.0.0.1.
- We may reuse its code under MIT, keeping its copyright notice, with a
  plan first.

**Our alternative, host-authoritative requests:**
- The partner's screens don't submit anything. They send a request ("put
  this item on my soldier", "pick this ability on promotion", "start this
  research") and the host applies it.
- That's the same model as tactical co-op today: no ID collisions, no
  baton.
- The cost is one handler per action. So start with the actions players
  care about most: **their own soldiers' loadout and promotions**.

**Recommendation:**
- Requests for a short list of actions, not shared screens.
- Use the baton only if a whole-Avenger mode is ever wanted.

**Risks:** desync (with the baton), screens popping up for one player
only (a prototype issue), and save conflicts (only the host saves).

**First step:** the partner promotes its own soldier through a request,
after 3a and 2a. **Effort:** L for the short list, XL for whole screens.
**Feasibility:** uncertain.

**Separate mod?** Kc already floated a separate strategy mod (LOG.md
2026-11-29). See "New mod or this one" below.

---

## Goal 5: players choose their soldiers in squad select
**Found:**
- The Highlander's squad-select hooks are thin: the events `EnterSquadSelect`
  (CHL `UISquadSelect.uc` L149) and `UISquadSelect_NavHelpUpdate` (Issue
  #420, L912-925), with no slot events.
- The squad is just `XComHQ.Squad`, changed by `ChangeSlot` (L1322-1375).

**Two versions:**
- **5a, the host tags owners at squad select (quick win):**
  - A screen listener adds "P1 / P2" toggles to each slot.
  - It writes the same owner value the mod already uses, so the partner
    finds its soldiers ready when it joins.
  - No network needed. The Parsec mod does the same ("CO-OP TEAMS").
  - Feasibility: likely. Effort: S.
- **5b, the partner picks its own soldiers:**
  - It needs the partner connected at squad select (2a or 2b) and the
    roster on its screen (3a).
  - The partner sends "slot N: this soldier" requests, and the host
    applies them.
  - Feasibility: likely after 2 and 3a. Effort: M.

**Risks:** low; mods that override UISquadSelect (check at plan time).

---

## Goal 6: Covert Infiltration first, then LWOTC
**Found (plans/m4-plan.md, "Audit results", 2026-11-21):**
- **Covert Infiltration** (MIT):
  - Its tactical logic runs as host game states the partner replays, and
    it makes no multiplayer-flag checks.
  - Guess: its Supply Extraction dropship may show at the wrong time on
    the partner.
  - Web: low activity (last changelog 2021-2022; a crash report from May
    2024).
- **LWOTC:**
  - Its `FinalizeUnitAbilitiesForInit` returns early in multiplayer
    (LWOTC `X2DownloadableContentInfo_LongWarOfTheChosen.uc` L3024-3034).
  - So units created after HOST (reinforcements, spawned units) would
    miss LWOTC's per-unit abilities.
  - It overrides 16 classes, and no license file was found.
  - Web: no statement on co-op from its developers.

**Plan:**
- **6a:** a Covert Infiltration test mission with reinforcements, plus a
  Supply Extraction (the checklist is in m4-plan.md). Feasibility: likely.
  Effort: S (a test).
- **6b:** ask LWOTC's authors whether that check could skip our session
  (for example, a config flag or a check for an `X2TC` object). Nothing in
  our mod can change their check. Without them: uncertain, "possible but
  not exact". Effort: M, plus their time.

**Risks:** class-override conflicts (both mods override
`UIStrategyMapItem_Mission`, so they conflict with each other, not with
us); balance; mod-list mismatches.

**First step:** 6a.

**Kc decided (2026-11-30), for 6b:**
- First research exactly what LWOTC's multiplayer check skips, and look
  for workarounds on our side (the next session's task on the PC).
- A message to LWOTC's authors only if nothing works. Draft it then, and
  hold it until Fireteam has a following.

---

## Goal 7: more than two players
**What limits it now (found unless marked):**
1. **Steam session:**
   - The mod creates 2 private connections (`X2TC_CoopSession.uc` L614).
   - Firaxis hardcodes 2 everywhere (for example
     `XComOnlineGameSettingsDeathmatch.uc` L19-20).
   - Changeable for a test.
2. **The network manager:**
   - It *has* a connection list (`XComGameStateNetworkManager.uc` L128),
     per-connection native code (L162-179), and a per-connection history
     mirror.
   - Every script send goes to all connections, with no index (L311-356).
   - Received commands don't say who sent them: the script delegates drop
     the connection index (L313). So each command needs a sender ID.
   - **Guess, the likely "hardcoded to two" spot (Mr.Fear's warning):**
     partial histories are diffed against **one** baseline
     (`BaseHistoryData`, L74), not one per connection. A player who joins
     later may get a wrong diff.
3. **Our mod:** about 25 single-partner variables (the history-sent and
   following flags, pending moves and abilities, the owners P1/P2, the
   ready flags, the hack state; `X2TC_CoopSession.uc` L216-344;
   `X2TC_CoopOwnership.uc` L26-27).
4. **History:** Web: the 2016 Tactical Co-Op mod advertised 12 players
   pending Firaxis code changes that never came.

**First test of a third connection (designed, not built):**
- **Machines:** PC host, laptop, and a third PC (a friend's) on direct IP
  (a LAN, or a forwarded port).
- **Test build changes:**
  - 3 private connections;
  - log the connection index on every accept and close, and the
    connection-list length;
  - a sender ID in every command.
- **Steps:**
  1. Both clients connect. Do two accepts get logged?
  2. One ping. Do both pong?
  3. Send the history with both connected. Do both load the mission?
  4. One partial history. Compare frame counts on all three PCs.
  5. Repeat with the third player joining **after** the first partial
     history. This tests the single baseline.
- **Pass:** all three stay in step for 3 turns, with the third player
  only watching.
- **The step after a pass:** a **spectator mode** (read-only third
  player), then a third commander.

**Feasibility:**
- 3-4 players: uncertain. Goal 1 helps, since merges avoid the shared
  diff baseline (a guess).
- **10 or more: advise against.** Bandwidth (about 210 KB/s per update
  measured in M4, multiplied per peer), UI, turn pacing (Web: players
  complain about waiting idle), and all the single-partner state.

**Effort:** the test S-M; full 3-4 players XL.

**Kc (2026-11-30):** a third person is possible within a few days. Or
the PC, the laptop and one friend.

---

## Goal 8: character pool sharing
**Found:**
- **A pool entry holds looks and identity only:** names, class, template,
  appearance, country, bio (`CharacterPoolManager.uc` L25-38). No stats,
  ranks or items.
- **A mod can make its own pool file:** `new class'CharacterPoolManager'`,
  set `PoolFileName`, then `LoadCharacterPool` / `SaveCharacterPool`
  (CHL `UICharacterPool_ListPools.uc` L481-489, L657-673; Issue #1118).
- **The game's own pool is** `CharacterPool\DefaultCharacterPool.bin`;
  importable pools go in `CharacterPool\Importable` (SDK L511-513).
- **New soldiers draw from the pool** at random (`CreateCharacter`,
  L314-458).

**Design:**
1. During a session, the partner picks pool entries to share. They go as
   field-by-field commands (small).
2. The host's mod saves them into **its own new file**, for example
   `CharacterPool\Importable\Fireteam_Partner.bin`. Nobody's existing
   pool is overwritten.
3. The host then either imports them with the game's own screen, or a mod
   option recruits them directly (create a unit from the class template
   and copy the looks, as `CreateCharacter` does).

**Honest note:** players can already share pools by sending the .bin file
(the game's import folder). The value here is doing it in the game, with
the partner's own looks showing up in the host's campaign.

**CLAUDE.md check for Kc:** this writes a new file in the player's
My Games folder (game data, not config). It's normal game output, but
it's a file the mod creates, so Kc decides.

**Risks:**
- Appearance parts from mods the host lacks. The session's content check
  helps.
- Pool version differences (guess).

**Feasibility:** likely. **Effort:** M.
**First step:** one entry sent, saved to the mod's file, and seen in the
game's import screen.

**Kc decided (2026-11-30):**
- The mod may handle character pools.
- In-campaign sharing is mostly a campaign co-op feature (goal 10).
- **Also wanted, out of battle:** EXPORT and IMPORT buttons in the CO-OP
  menu. Export shows a random code with instructions. The other player
  types that code into Import. While both have the menu open, the pool
  transfers.

**Three ways to build the out-of-battle share:**
1. **A rendezvous code (Kc's design):**
   - The exporter's game opens a short-lived connection on the main menu,
     and the code tells the importer's game how to find it.
   - Over Steam, the code could stand for a Steam lobby: found,
     `CreateLobby` / `JoinLobby` / `SetLobbyServer`
     (`OnlineGameInterfaceXCom.uc` L298, L426, L909). A lobby ID is about
     13 characters in base 32.
   - Then the entries go as commands, as in the in-mission version.
   - **Guesses:**
     - The main menu disconnects the network manager when it opens
       (`UIShell.uc` L97-99), so the connection must start after that.
     - Whether a server works from the main menu at all is an open
       question from Stage 7 (research/steam-connection.md).
   - Effort: M-L.
2. **A paste code (simplest, no connection):**
   - Export turns the chosen characters into a text code and copies it to
     the clipboard. Found: `CopyToClipboard` / `PasteFromClipboard`,
     Engine `PlayerController.uc` L509-510.
   - The player sends it over Discord or Steam chat. The other player
     clicks Import, which pastes it, and the characters go into the mod's
     pool file.
   - **Guess:** a character is a few hundred characters of code. A few
     soldiers fit; a 50-character pool may be too long for some chat
     apps.
   - Effort: M. Both players don't need to be online.
3. **The file:** the game already imports `.bin` pools from
   `CharacterPool\Importable`. The players send the file and use the
   game's own import screen. No code; for whole pools.

**Recommendation:**
- **Paste code first.** It's the smallest step that proves the encoding,
  and players can share at any time.
- **Then the rendezvous version** if Kc wants the "both in the menu"
  flow, reusing the same encoding.
- **Mention the file route** in friend-setup for whole pools.

---

## Goal 9: replay export (a separate, non-multiplayer mod): far reach
**Kc (2026-11-30):** "Push off the replay tool and mod. It's not
something I'm super into if it's not an easy thing." It isn't easy (video
needs an outside tool), so it's parked. The notes below stay for later.
**What exists:**
- Web: a built-in Replay mode for tactical saves (UIReplay), and zx64's
  "Replay Mode" mod, which adds autoplay and hide-UI buttons.
- No GIF or video export was found anywhere.
- Found: the retail main menu has no "load as replay" entry. The
  developer shell's "Special" does it in 3 lines (SDK `UIShell.uc`
  L370-373: set `bInitiateReplayAfterLoad`, open the load screen).

**What script can do (found unless marked):**
- **Playback:**
  - step frames, jump to a frame, step all (SDK `XComReplayMgr.uc`
    L104-309);
  - speed (`SetGameSpeedMultiplier`, `UIReplay.uc` L231, L247).
- **A clean picture:**
  - hide the HUD (`SetCinematicMode`, `XComTacticalController.uc` L1881;
    `HideUIForCinematics`) and the pathing (`bHidePathingPawn`);
  - drive the camera (replay input state, `XComTacticalInput.uc`
    L493-887; X2Camera classes, as our follow camera does).
- **Text files:** write them (`FileWriter`, Engine; logs and user folders
  only). A sidecar of frame numbers and timestamps.
- **Guess:** `ConsoleCommand("shot")` may save a screenshot per frame. A
  test decides.

**What it can't do:**
- **Encode video** (no encoder in script).
- **Read pixels back** from a render target.
- **Movie capture:** no command appears anywhere in script. Guess: it's
  stripped from the shipping game.

**So the realistic version:**
- **In-game "director mode":**
  - a main-menu LOAD AS REPLAY button;
  - autoplay at a chosen speed;
  - hidden UI;
  - camera presets that follow the acting unit;
  - an optional marker log.
- **Capture with OBS** (or the screenshot sequence if `shot` works).
- **A small companion tool** (outside the game; ffmpeg) that cuts the
  recording into clips or GIFs using the marker log's timestamps.
  - Its own repo and license.
  - Kc decides the language; Python fits the existing tools.

**Linked:** replaying a save that holds a Highlander noise-alert frame
may hit the issue Kc reported (X2WOTCCommunityHighlander #1640). Our
1.0.1 scrub could be reused.

**Feasibility:** likely for replay control; uncertain for screenshots;
impossible in-game for video.
**Effort:** M (the mod), S-M (the tool).
**First step:** the LOAD AS REPLAY button on one tactical save. Does it
play? Does hiding the UI work? Try `shot` once.

---

## Goal 10: a shared campaign, saved by the host (Kc's model)
**Kc decided (2026-11-30):** "a system of the host running everything
and the client either being able to issue commands to the sole avenger,
or having a proxy avenger that is saved by the host. So the coop partner
would not have a save of their own campaign, it would be saved to the
host's campaign."

**Why this is much more doable than two campaigns:**
- **One history, one save.** No merging of two histories, no ObjectID
  collisions, and no second set of results to bring back.
- **No time sync.** One geoscape, one calendar.
- **No mission regeneration.** The host's mission is the mission, as
  today.
- **The partner's soldiers are ordinary units** in the host's campaign,
  with an owner value, as today. They level up, get wounded and die in the
  host's save.
- What's left is goals 2, 3 and 4: being together outside missions,
  seeing the Avenger, and acting on it.

**Two options:**
- **A. Commands to the one Avenger:**
  - The partner sends requests (equip, promote, research, build, buy,
    choose a mission) and the host's game applies them.
  - This is goal 4's "host-authoritative requests".
  - **Who may do what:** I asked whether some partner actions should need
    the host's OK. Kc: "actions are fine as they are I think".
    - So: no approval step. The partner may send any action on the list,
      and the host's game applies it.
    - Revisit only if a playtest shows a problem.
  - Effort: L-XL, built one action at a time.
- **B. A "proxy Avenger" for the partner, saved in the host's
  campaign:**
  - A mod object in the host's history holds the partner's share: its
    soldiers (by owner), its own supplies (a split of mission rewards),
    and perhaps its own small research or projects.
  - The partner sees it on its own screens (the goal 3a dashboard grown
    up) and acts on it through requests.
  - **Guess:** the game's screens all assume one XComHQ. So the proxy's
    screens are the mod's own, kept simple (roster, loadout, a budget),
    not a second real Avenger.
  - Effort: XL.
- **Recommendation:** start with A, for the partner's own soldiers only
  (loadout, promotions, appearance). That's most of what a co-op partner
  wants. Grow toward B only if a separate budget or progression proves
  wanted (it's also a balance question).

**Phases:**
- **P0: prerequisites:** 2a (auto-accept), 3a (dashboard), 12 (select
  any soldier).
- **P1:** the partner equips and promotes its own soldiers through
  requests, between missions.
  - **First provable step:** one request, "equip item X on my soldier Y".
    The host applies it; it shows on both screens; the host saves.
- **P2:** the partner picks its own soldiers at squad select (5b).
- **P3:** more shared actions (research, build, mission choice) with the
  host's OK.
- **P4 (optional):** the proxy Avenger (B): its own budget and a share of
  rewards, with a rebalance.

**Risks:**
- Desync if a request is applied differently than shown (the host is the
  only writer, so low).
- Saves: the host's only. The partner never saves; say so in the UI.
- Mods that change strategy screens.

**Feasibility:** likely for P1-P2; uncertain for P3-P4.

---
### Kept for reference: the first reading (two separate campaigns)
Kc's model above replaces this; it shows why separate saves were hard.

**The fundamental blockers (found unless marked):**
1. **Two histories can't be merged.**
   - ObjectIDs are per history, native, `privatewrite`, with no
     remapping (goal 4).
   - Units point to their items, controlling player and (guess) bonds by
     plain ID numbers.
2. **Soldiers can be copied in, not merged.**
   - The multiplayer lobby already rebuilds each unit as a new object
     from a separate state: template instance plus copied appearance,
     class, ranks and stats (`X2MPShellManager.uc` L764-791; used at
     `UIMPShell_Lobby.uc` L2069-2081).
   - The Highlander's `OnPreMission` hook runs on the host's start state
     before it enters the history (Issue #212, CHL `XGStrategy.uc`
     L538-546).
   - So the partner's soldiers can join the host's mission **as new
     units**.
3. **Results don't come back by themselves.**
   - Only objects created in strategy return from tactical. Firaxis's
     comment says new tactical objects would need "additional logic"
     (SDK `XComGameStateContext_StrategyGameRule.uc` L271-273).
   - So the copies vanish from the host's campaign (good). The partner
     must apply XP, rank, abilities, wounds, will, items and death to
     **its own** unit, field by field. There is no copy function for
     that (a guess).
4. **Missions aren't generated the same on both PCs.**
   - Plots, sitreps and pods use the engine's random numbers and card
     decks that live in each player's **profile**
     (`XComTacticalMissionManager.uc` L150-224;
     `XComOnlineProfileSettings.uc` L48, L60).
   - A fixed level seed exists (`XComGameState_MissionSite.uc` L274,
     `LevelSeedOverride`), but it's not enough on its own.
   - **Design around it:** the host's mission is the mission. The partner
     never generates it; it follows, as today.
5. **Time sync:**
   - `PreventGeoscapeTick` (Issue #425) lets each game hold its clock
     until both are ready.
   - But two independent geoscapes still roll their own events. "Time
     passes only when all pass time" works as a gate, not as identical
     worlds.
6. **Saves:**
   - Each player saves only their own campaign.
   - Guess: a crash between the mission's end and the partner applying
     its results loses those results. A pending-results file is needed.

**Phases (each one provable, and useful on its own):**
- **P0: prerequisites:** 2a (together between missions), 1 (lag), 5a.
- **P1: guest soldiers, one way.**
  - In a running co-op mission, the partner sends one of its own campaign
    soldiers (class, rank, abilities, looks, gear names).
  - The host spawns it as a new unit, the way reinforcements are added
    (the exact spawn call is to be found).
  - Results thrown away: an "exhibition".
  - **This is the first provable step.** It uses only today's session.
- **P2: results back.**
  - The host sends that unit's outcome (XP, kills, wounds, death).
  - The partner applies it to its own soldier in its own campaign and
    saves.
  - This proves the round trip.
- **P3: joint operations.**
  - Each player keeps their own campaign. Both open the same kind of
    mission; the host's is played with both squads.
  - The partner's campaign gets the result and its own reward copies
    (rewards created from templates in its own history).
  - The partner's geoscape is held during the mission.
- **P4: time gate.** "Ready to pass time" from both players, using #425.
- **P5: shared map:**
  - the other player's Avenger as a local, cosmetic map marker;
  - shared events decided by the host and sent as commands.
- **P6: balance** (double squads, reward economy, doom).

**Recommendation:**
- Aim for **P1-P3 ("joint operations")**. That's the version players ask
  for (Web: separate Avengers with shared missions came up in 2016 and
  2022 threads).
- **Advise against** a lockstep shared world (identical calendars,
  shared resistance network across campaigns). Two independent
  simulations can be gated, not made identical, without native changes.

**Feasibility:** P1-P2 uncertain, leaning possible; P3 uncertain; the
full vision as described probably impossible.
**Effort:** XL.
**Risks:** saves, desync between campaigns, balance, and mod
compatibility (every soldier mod's data on copied units).

---

## Goal 11: smaller items
**11g. Catch-up progress on the status line (Kc, 2026-12-11).** Kc: "Maybe add an
indicator for how much the friend has to catch up when loading a save game to the white
status thing in the future." The partner's status line shows "connected; receiving the
mission..." with no progress. Idea: show the frames received and replayed while it loads.
Not planned yet.

**11h. A join refused for a mod difference left the partner's session open (1.1.0
friend run).** The next invite was ignored ("co-op invite again while joining or
connected") until CO-OP cancelled the old join. Fix idea: reset the guest session when
the connection closes before the mission loads. Needs a plan.

**11a. Saves that don't need the mod (planned for 1.0.2; audit finding 2).**
- Today the co-op passive is added to every character template at
  start-up, so every tactical save needs the mod.
- **Plan:** grant it only at HOST, to the units in play
  (`X2TacticalGameRuleset.InitAbilityForUnit`). For units created later,
  use the Highlander's `FinalizeUnitAbilitiesForInit` hook, only while a
  session runs.
- **Retest:** flanking and suppression.
- Feasibility: likely. Effort: S-M.

**11b. Remove the camera override (audit finding 6; regression plan
Match 2 decides).** If the watcher camera follows everything, delete
`X2TC_Action_CameraFollowUnit`; the mod then has no class overrides.
Kc's 1.0.2 camera idea (don't follow moves and non-damaging abilities;
do follow shots and damaging abilities) fits there. Feasibility: likely.
Effort: S.

**11c. Controller for the partner.**
- **What blocks it (found):**
  - **Soldier cycling.** The game refuses cycling while the replay
    manager is the tutorial kind (SDK `XComTacticalController.uc`
    L540-544), and the follower is one (Mod `X2TC_CoopReplayMgr.uc`
    L51).
  - **End turn.** The Back button returns early for the same reason
    (`XComTacticalInput.uc` L2420-2421).
  - **Input off.** The replay input state swallows the pad buttons
    (L514-705).
  - **Our input code.** `X2TC_CoopInput` ignores pad keys (Mod L72).
- **Plan:**
  - map the bumpers to next/previous soldier;
  - map Back to CO-OP: END TURN;
  - map Start to the pause menu;
  - test A (move) and the trigger and bumper targeting. Guess: those go
    through the captured submit path and may already work.
- **Web:** the Parsec mod's partners all play on pads, so there's demand.
- Feasibility: likely. Effort: M.
- **Kc (2026-11-30):** has a PS5 and an Xbox One controller.
  - **Guess:** XCOM 2 reads Xbox pads natively (XInput), and a PS5 pad
    through Steam Input.
  - Test both, the PS5 one with Steam Input on.

**11d. Detection tiles on the partner.**
- **How they work (found):**
  - The tiles are computed natively and drawn by components in
    `XComPathingPawn`, which the Highlander makes non-private (CHL
    L172-175).
  - Firaxis left `MarkAllConcealmentCachesDirty` callable "for
    replay/tutorial purposes" (L220).
- **Likely reasons they don't show:**
  - the partner's cached turn team is stale;
  - our own hiding of the pathing pawn;
  - the cache events don't fire for replayed states (a guess).
- **Fix idea (guess):** when input comes on and after each catch-up, mark
  the caches dirty, update the tiles' visibility, and show the component.
- **Plan-time check:** which of these calls compile against SrcOrig (the
  mod builds against it); building against the Highlander would be a
  toolchain change.
- Feasibility: likely. Effort: S-M.

**11e. Optional split turns.**
- **How turns work (found):**
  - The turn order is per team, then per AI group (SDK
    `X2TacticalGameRuleset.uc` L1030-1062).
  - A group's phase ends when no unit in that group can act
    (L4606-4688).
- **Options:**
  - **(A) A second XCOM player:** advise against. Much of the code
    assumes one XCOM player (squad concealment, `ControllingPlayer`, End
    Turn).
  - **(B) A second XCOM group (P1 group, P2 group, then the aliens):**
    uncertain, but it uses the game's own phases.
  - **(C, recommended) In the mod:**
    - an "owner phase" flag: P1 acts, then READY hands over to P2, then
      the aliens;
    - built from the ownership, host lock and cycling code that already
      exists.
- Web: the Parsec mod defaults to split turns; Jagged Alliance 3 uses a
  "both ready" end turn.
- Feasibility: likely (C). Effort: S-M.

**11f. The Enemy Within lead (research only).**
- **How:** watch the traffic of a long Enemy Within multiplayer match,
  with Windows' own network counters or Wireshark on Kc's own machines.
  Does each update stay a constant size (actions) or grow (state)?
- No decompiling, and nothing from that game in the repo (same rule as
  CLAUDE.md).
- **Needs:** an Enemy Within install and a second player.
- Value: it decides between goal 1's routes.
- Effort: S.

---

## Goals not on Kc's list (suggestions)
**Kc (2026-11-30):** most of these move to the **far reach**. Two stay
in, redesigned.

**S2. Mission results for the partner (kept).**
- **Kc:** "if just to see aliens killed, mostly"; the game's own screen
  is better than a custom one.
- **Found:** the game's end-of-mission summary is
  `XComPresentationLayer.UIMissionSummaryScreen` (SDK L861-889). It pushes
  `UIMissionSummary`, the screen with kills and the squad.
- **Guess:** the partner already has the whole mission in its history, so
  it could open the same screen when the replay reaches the end, before
  CO-OP: MISSION OVER takes it to the menu. Its buttons (continue, photo)
  would need to lead to the menu instead of the Avenger.
- **Fallback:** a small custom screen with kills and the squad's status.
- Feasibility: likely (guess). Effort: S-M.
- **First step:** open the stock screen on the partner at mission end and
  see what it shows.

**S7. Automatic spectator with the map revealed (kept, Kc's design).**
- **Kc:** a partner with no soldiers assigned is a spectator, and the
  whole map is revealed to it.
- **Found:**
  - The developer command `SetFOW` turns the fog off by setting
    `XWORLD.bDebugEnableFOW` and the fog post-process
    (`XComCheatManager.uc` L1555-1570).
  - A mod can do the same without the console. It's local to that PC, so
    the host's game is unaffected.
- **Guess:** units the partner's side "can't see" may still be hidden.
  Showing them is a separate visibility setting (see `ToggleUnitVis`,
  `XComTacticalCheatManager.uc` L1423).
- **Kc decided (2026-11-30):**
  - **Not on automatically.** A SPECTATE button near the END TURN button
    is shown to the partner only while it has no soldiers assigned.
    Clicking it turns the reveal on, and clicking again turns it off.
  - **A setting in the co-op menu, "Enable Spectator for Client",** on by
    default. With it off, the button never shows.
  - **Assigning the partner a soldier** turns the reveal off and hides the
    button.
  - **The setting belongs to the host** (Kc confirmed). It's a host rule
    sent to the partner, like the other session settings.
- **Fairness:** a spectator who then gets a soldier has seen the whole
  map. The setting lets the host forbid it.
- Feasibility: uncertain (the unit visibility). Effort: M.
- **Links to goal 7:** a third player joining as a spectator is the
  natural first step past two players.

**Far reach (parked, Kc 2026-11-30):** the replay mod (9), and the
suggestions below except S2 and S7.

From the research (Web marks player wishes seen):
1. **Resync button (host).**
   - Resends the whole mission to the partner. Rejoining already does
     this, so it's cheap.
   - Jagged Alliance 3 has one (Web).
   - Effort: S.
2. **Mission results for the partner.** A short after-action summary
   (kills, XP, promotions, wounds) before it returns to the menu.
   - Web: the old Tactical Co-Op mod's top complaint was the guest's
     progress not syncing.
   - LOG.md idea (L6047-6051).
   - Effort: S-M.
3. **Map pings.** Mark a tile or enemy so the other player sees a
   marker. Standard in co-op tactics games. Effort: S-M.
4. **Mod-list helper.** The mismatch message gives the Workshop links of
   the missing mods.
   - Web: mismatched mod lists broke every XCOM 2 multiplayer project
     seen.
   - Effort: S.
5. **Ironman campaigns.** Untested. Tactical Co-Op never supported them
   (Web). A test first: does co-op work, and does the host's Ironman save
   behave? Effort: S (a test).
6. **Join from the Steam friends list** ("Join game" on the host,
   through Steam presence; the stock settings allow it,
   research/steam-connection.md). Effort: S-M.
7. **Spectator mode.** The first step of goal 7, and useful for streams
   and the show and tell. Effort: M after the third-connection test.
8. **Other languages** for the mod's text. Effort: S-M per language.
9. **Inspect the partner's soldiers** (read-only selection). Goal 12's
   second step.

Not suggested: in-game chat (Steam's overlay covers it), and turn timers
(mission timers already tick per round).

---

## New mod or this one?
**Make it a separate mod when:**
- it's useful without co-op (players who'd never install co-op would
  want it);
- it touches a different layer, so keeping it apart keeps Fireteam's
  conflict surface and test load small;
- it has its own release cadence, risk or license question;
- or it would need a class override that Fireteam doesn't need.

**Keep it in Fireteam when:**
- it needs the co-op session (the connection, commands, owners);
- splitting would mean one mod calling into another's classes. That's a
  build-time dependency, like the Highlander's, which is a guess to
  check.

**Applied:**
| Idea | Where | Why |
|---|---|---|
| Replay director + export tool (9) | **New mod + separate tool** | No multiplayer; a different audience |
| Strategy co-op (3b, 4) | **New mod, "Fireteam: Avenger"** (depends on Fireteam) | Kc's own idea (LOG.md 2026-11-29); touches about 64 strategy screens; high risk; may reuse the MIT prototype |
| Avenger dashboard (3a), squad tags (5a), pool sharing (8) | Fireteam | Small; need the session |
| Shared campaign (10, Kc's host-saved model) | Fireteam: Avenger (the strategy mod above), or Fireteam while it's only the partner's own soldiers | Needs the session; its strategy screens are what make it a separate mod |
| Spectators / 3-4 players (7) | Fireteam | Core session code |
| LWOTC support (6b) | Fireteam (plus LWOTC's change) | Compatibility, not a feature |

---

## Proposed order
**Phase A: quick wins (1.0.2-1.0.4).** All small, all independent:
- **12:** inspect a spent soldier;
- **13:** update notes: the Change Note and description from 1.0.1 on;
  the once-per-version screen in 1.0.2;
- **11a:** saves without the mod;
- **11b:** the camera override (already planned for 1.0.2);
- **11d:** detection tiles;
- **S2:** mission results on the partner (the game's own screen);
- **6a and suggestion 5:** the Covert Infiltration and Ironman tests,
  during normal play.

**Phase B: foundations.**
- **1:** merge-state test, time-boxed.
- **11f:** the Enemy Within observation, if route 1 fails.
- (**8**, the pool paste code: moved to after 1.2, Kc 2026-12-07.)
- (**2a**, auto-accept, is parked for a later iteration.)

**Phase C: tactical, needs a third player.** Moved to after 1.2 (Kc,
2026-12-07: "Push goals 7 and 8 to post 1.2").
- **7:** the third-connection test, as soon as a third player is free (Kc
  can find one in a few days). If it passes, a spectator as the third
  player.

**On hold (Avenger co-op; Kc: "Don't worry about avenger CoOp yet"):**
- **3a:** dashboard;
- **5b:** partner picks;
- **8:** the rendezvous version, if wanted.

**Phase D, also on hold: the shared campaign (Kc's model, goal 10):**
- **P1** the partner equips and promotes its own soldiers by request;
- **P2** squad picks;
- **P3** shared actions with the host's OK;
- **P4** the proxy Avenger, optional.

Goal 4 becomes part of this, as requests, not the baton.

**Phase E: moonshots:**
- **7:** a third commander (if the test and goal 1 pass).

**Far reach / potential future updates (not on roadmap):**
- **5a:** host squad-select tags (deferred 2026-12-04);
- **S7:** SPECTATE button and map reveal (parked 2026-12-04);
- **11c:** controller for the partner (parked 2026-12-04);
- **11e(C):** split-turn option (parked 2026-12-04);
- **9:** the replay mod and tool;
- **the other suggestions:** resync, map pings, Ironman test,
  friends-list join, languages. (The mod-list helper moved up, Kc
  2026-12-07.)

**Phase F: on others' time.** **6b**, LWOTC, after their reply.

**After 1.1: players' requests (Kc, 2026-12-07: "All three of them
ideally"):**
- **15a and the 15b test:** assignments that stick across restarts and
  stages (small, no room needed);
- **14a:** the co-op room (the auto-accept check first);
- **6b research:** LWOTC's multiplayer checks (the 2026-11-30 task).
- Listed smallest first; Kc set no order.

**Update (Kc, 2026-12-07):** "Mod list helper could be good, yeah. Coop room
is a priority. Push goals 7 and 8 to post 1.2".
- 15a written as 1.0.10 (plans/patch-1010-plan.md; not built). 6b research
  done (research/lwotc.md).
- **Next, in order:** 14a, the co-op room (priority); suggestion 4, the
  mod-list helper.
- **After 1.2:** goal 7 (third player) and goal 8 (character pools).

**Advise against:**
- **10 or more players** (native single baseline, bandwidth, pacing).
- **Two separate saved campaigns** (no longer planned: Kc chose one
  host-saved campaign).
- **Split turns by a second XCOM player** (option A).
- **The baton across whole strategy screens** before host requests have
  been tried.
- **Changing net-rate settings** through config or `set` (CLAUDE.md;
  Mr.Fear's warning).
- **Encoding video in UnrealScript** (impossible).
- **LWOTC support without its authors' change** (it can't be exact).

## Questions for Kc
**Answered 2026-11-30:**
1. **Goal 2:** no auto-invite. Repeat invites from the same host are
   accepted automatically, with an easy toggle.
2. **Goal 12:** both players can select every soldier; they act only with
   their own unless assignment is off.
3. **Goal 8:** the mod may handle pools. Add an out-of-battle share.
4. **Goal 9:** parked.
5. **Goal 7:** a third person in a few days, or PC + laptop + a friend.
6. **Goal 11c:** a PS5 and an Xbox One controller.
7. **Goal 6b:** Kc asked for an explanation first (given in chat,
   2026-11-30).
8. **Goal 13:** every update, with DON'T SHOW AGAIN, an UPDATES button
   above CO-OP, and a small window with READ MORE.

**Answered later on 2026-11-30:**
- **Goal 13:** DON'T SHOW AGAIN is permanent (a saved flag); the saved
  file is fine; the layout follows Kc's mock-up.
- **Goal 2a:** parked for a later iteration.
- **Goal 10:** no approval step for partner actions.
- **S7:** a SPECTATE button, plus the "Enable Spectator for Client"
  setting, on by default.

**Answered last (2026-11-30):**
- **S7:** "Enable Spectator for Client" is a host setting.
- **Goal 13:** no UPDATES button.
- **Goal 6b:**
  - First research exactly what LWOTC does and look for workarounds (next
    session, on the PC, which has the LWOTC clone).
  - If there's no workaround, draft the message, but **don't send it
    until Fireteam is more popular**. Kc: LWOTC's authors "won't change a
    big part of their mod for an unproven mod".

**Answered 2026-12-07 (players' requests):**
1. **Goal 14:** a waiting room: a co-op room entered and left from CO-OP;
   the partner lands there on a lost connection; invites auto-join only
   while in it.
2. **Goal 15:** the assignments sticking (15a-15b).
3. **Order:** "All three of them ideally."

4. **Goal 14 (later the same day):** every session end sends the partner
   to the room: "Yes, all session ends".

**Still open:** none.
