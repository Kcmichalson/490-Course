//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopSession
//
//  What it changes: opens a direct connection between two games with the game's own
//  network manager, outside any multiplayer match. The host creates a server on port
//  7777 from a single-player tactical mission; the guest creates a client to the
//  address it was given and retries the connection a few times. Once connected, the
//  guest sends a ping by remote command and the host answers with a pong. Every step
//  writes an X2TC line to Launch.log. Log lines never contain the address (only its
//  form: dotted, integer or other) or a player name.
//
//  It also registers a connection-closed delegate, because with none registered the
//  game reopens the main menu when a connection closes
//  (XComGameStateNetworkManager.uc L440-445).
//
//  Snapshot: once the guest has its pong it asks for the host's history by remote
//  command; the host sends its whole history (SendHistory). The guest's network manager
//  replaces the guest's history with it (the multiplayer lobby only sets a flag on
//  receipt, UIMPShell_Lobby.uc L820-830), and the guest opens the mission's map from it
//  in the game's own replay mode: bInitiateReplayAfterLoad and the map command with
//  "?LoadingSave", as the debug Challenge Mode screen does (UIDebugChallengeMode.uc
//  L375-383). The guest's ruleset then starts a replay instead of playing
//  (X2TacticalGameRuleset.uc L3063-3077), so it never simulates. When the guest's
//  tactical screens open, the session logs that it survived the map load and restarts
//  its timer.
//
//  Live follow: on the guest it replaces the stock replay manager with
//  X2TC_CoopReplayMgr before the replay starts; when that follower runs, the guest tells
//  the host. From then on the host's poll sends a partial history whenever its history
//  has new frames (one at a time; the guest answers each with its frame count, as stock
//  multiplayer answers "HistoryReceived"), logging frames and the bytes the send queued.
//  Both sides log every player-turn start with its frame ("Coop sync"), so the two logs
//  can be paired.
//
//  Guest moves: the guest's follower captures a move and calls SendGuestMove (unit and
//  path tiles); the host keeps it and applies it with its own
//  XComTacticalController.GameStateMoveUnit once it's XCOM's turn and nothing is busy
//  (up to 10 s), then answers applied or refused. The guest can leave (LeaveAsGuest:
//  disconnect, main menu); the host then stops sending and plays on. Both sides log
//  gaps over 1.5 s between polls, and each send logs the data types it queued.
//
//  Guest abilities go the same way (SendGuestAbility: template, source, primary target,
//  target locations, and since 0.9.13 the aiming's movement path, e.g. a melee attack's
//  tile); the host finds the matching available action and applies it with
//  ActivateAbility (the path as its PathTiles, XComGameStateContext_Ability.uc L1302-1307).
//
//  Shared turn: every soldier belongs to the host until the co-op squad screen
//  (X2TC_CoopSquadScreen) gives it to the partner (X2TC_CoopOwnership); the host
//  refuses guest actions on P1's soldiers while "Soldier ownership" is on. The screen's
//  three settings (ownership, partner may end the turn, partner may edit) are the
//  host's for this session only, sent to the guest by command; the partner's edits,
//  when allowed, go to the host, which applies them. Both sides
//  show FRIENDLY ACTION (X2TC_CoopTurnUI) while the other player's soldier acts. Only the
//  host ends XCOM's turn: the guest's END TURN sends "ready"; the host's End Turn (our
//  button, Backspace) asks first while the guest's soldiers can act and it isn't ready,
//  with the HUD's own End Turn icon disabled meanwhile. The host's selection is kept off
//  P2's soldiers.
//    XComGame\Classes\XComTacticalController.uc (PerformEndTurn L1350, Visualizer_SelectUnit)
//    XComGame\Classes\XGGameData.uc           (EPlayerEndTurnType L605)
//    XComGame\Classes\UIDialogueBox.uc        (TDialogueBoxData, ActionCallback L69)
//
//  The host's input is locked while only P2's soldiers can act; the blue banner also
//  says NO SOLDIERS ASSIGNED on the guest, and FRIENDLY ACTION to a player out of moves;
//  Tab/H on the host cycle only its own soldiers; the guest sees why the host refused an
//  action; at the end of the battle (eGameRule_TacticalGameEnd) the guest gets "mission
//  over" and returns to the main menu, and the host closes the co-op session once the
//  guest has the end frame. A host that loses the guest mid-mission plays on; a guest
//  that loses the host is told and returns to the main menu.
//
//  Per-update lag lines go through X2TC_CoopLagLog (logging only: an info command after
//  each partial history, the partner's time pings); the objects check runs on the host
//  too; NO SOLDIERS ASSIGNED waits for the animations; a JOIN that never connects closes
//  itself 5 s after the last attempt, and CONNECTING (CANCEL) on the main menu cancels
//  it (CancelGuestConnect).
//
//  One session per game: GetSession() looks it up by a fixed name in the transient
//  package and creates it there the first time, the pattern the Highlander uses for its
//  dependency objects (X2WOTCCH_ModDependencies.uc L102-110). A runtime default value
//  can't hold it: UnrealScript only allows that for config variables. The lookup alone
//  doesn't keep it alive: an unreferenced object is garbage collected between frames
//  (same Highlander comment). Once started, the network manager's delegates point at
//  it, and the network manager lives for the whole game, so that is what should keep it
//  across a map load (a second "session object created" line after a map load would
//  mean it was collected). It holds no reference to an actor; its timer runs on the
//  local player controller of the current map.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\XComGameStateNetworkManager.uc (GetGameStateNetworkManager L233,
//        Add/GetCommandParam_Int L236/L240, CreateServer L244, CreateClient L248,
//        ForceConnectionAttempt L251, HasServerConnection/HasClientConnection L257-258,
//        SendRemoteCommand and OnReceiveRemoteCommand L311-314,
//        OnNotifyAcceptedConnection and OnNotifyConnectionClosed L435-438,
//        Connections L128)
//    Core\Globals.uci                     (AddClearDelegates L430, XCOMNETMANAGER L196)
//    XComGame\Classes\UIMPShell_Lobby.uc  (the same CreateServer/CreateClient calls, L502-523)
//    XComGame\Classes\XComShellPresentationLayer.uc (ForceConnectionAttempt after a
//                                                    client is created, L1173-1197)
//    Engine\Classes\Actor.uc              (SetTimer with an object L2164; ConsoleCommand L1699)
//    Engine\Classes\WorldInfo.uc          (GetALocalPlayerController)
//    XComGame\Classes\XComGameStateNetworkManager.uc (SendHistory and OnReceiveHistory
//                                                     L320-323)
//    XComGame\Classes\XComGameStateHistory.uc  (GetNumGameStates)
//    XComGame\Classes\XComGameState_BattleData.uc (m_strMapCommand, MapData.PlotMapName;
//        set by Skirmish as "open <plot>?game=XComGame.XComTacticalGame",
//        UITLE_SkirmishModeMenu.uc L282)
//    XComGame\Classes\XComTacticalGRI.uc      (InitBattle: LoadGame when the history has
//                                              no pending start state, L330-357)
//    XComGame\Classes\XComReplayMgr.uc        (bInReplay, CurrentHistoryFrame L12-14)
//    XComGame\Classes\XComGameStateNetworkManager.uc (SendPartialHistory and
//        OnReceivePartialHistory L329-332; OutGameData L63, PendingGameData L42-61)
//    XComGame\Classes\X2TacticalMPGameRuleset.uc (when stock multiplayer sends partial
//        histories, L348-359 and L1350-1360; the guest's answer, L304-313)
//    XComGame\Classes\X2GameRuleset.uc        (BuildingLatentGameState L108)
//    XComGame\Classes\XComGameStateContext_TacticalGameRule.uc (GameRuleType, PlayerRef
//                                                               L39-40; eGameRule_PlayerTurnBegin)
//    XComGame\Classes\XComTacticalController.uc (GameStateMoveUnit L1249-1345)
//    XComGame\Classes\X2TacticalGameRulesetDataStructures.uc (PathingInputData L211-219)
//    XComGame\Classes\XComGameStateNetworkManager.uc (Disconnect L254; Add/GetCommandParam_String
//                                                     L235/L239)
//    Engine\Classes\PlayerController.uc       (bIgnoreNetworkMessages L214)
//
//  0.9.9: the partner's hack meter shows the host's roll (MuteHackMeter,
//  ShowHostHackRoll), and a "hack UI busy" flag left on is cleared (ReleaseHeldHack's
//  ClearTimer, CheckHackBusy). Relies on (Community Highlander's copy of UIHackingScreen):
//    XComGame\Classes\UIHackingScreen.uc  (OnInit timer L190, StartScaryComputerLoopAkEvent
//        L231-240, GetHackChance L316-340, InitiateHack L585-637, AS_ functions L685-733)
//    XComGame\Classes\XComPresentationLayer.uc (UIIsBusy, SetHackUIBusy L650-660)
//    XComGame\Classes\UITacticalHUD_AbilityContainer.uc (the friendly-fire prompt's flag,
//        L860-894)
//    XComGame\Classes\UIPanel.uc              (MCPath L63)
//
//  0.9.11: the host's Poll calls X2TC_CoopMindControlGroup.FixOne once a second (a hacked
//  unit the game left in its old AI group).
//---------------------------------------------------------------------------------------

class X2TC_CoopSession extends Object dependson(UIDialogueBox, XGGameData, X2MPData_Common, XComGameStateContext);

const COOP_PORT = 7777;

// Remote command names. Other listeners (the game's own) see them too and ignore them.
const CMD_PING = "X2TC_Ping";
const CMD_PONG = "X2TC_Pong";
const CMD_CONTENT_PART = "X2TC_ContentPart";
const CONTENT_PART_CHARS = 180;     // short enough to fit one bunch even if a name needs 2 bytes a character
const CONTENT_PARTS_PER_TICK = 3;   // content pieces sent per FastSend tick (0.2 s)
const CONTENT_TIMEOUT_SECONDS = 10; // no new content piece for this long: give up
const MAX_REMOTE_COMMAND_BYTES = 800;
const CONTENT_DIFF_DIALOG_MAX = 5;
const CMD_REQUEST_HISTORY = "X2TC_RequestHistory";
const CMD_FOLLOWING = "X2TC_Following";              // guest: its follower runs
const CMD_HISTORY_RECEIVED = "X2TC_HistoryReceived"; // guest: a partial history arrived

// Host: a partial history without an answer for this long is logged and given up on.
const PARTIAL_ACK_TIMEOUT_SECONDS = 15;

// Guest moves.
const CMD_GUEST_MOVE = "X2TC_GuestMove";   // guest: unit ID, tile count, then X, Y, Z per tile
const CMD_MOVE_RESULT = "X2TC_MoveResult"; // host: 1 applied / 0 refused, then the reason (moves and abilities)
// Guest abilities: template name, source unit ID, primary target ID, location count, then
// X, Y, Z per location (rounded to whole units).
const CMD_GUEST_ABILITY = "X2TC_GuestAbility";
// The guest is ready to end XCOM's turn (it ends nothing by itself).
const CMD_GUEST_READY = "X2TC_GuestReady";
const BANNER_MIN_SECONDS = 1.5;            // both: the FRIENDLY ACTION banner shows at least this long
// Co-op squad screen (X2TC_CoopSquadScreen). The settings are the host's, for this
// session only, sent to the guest by command.
const CMD_SETTINGS = "X2TC_Settings";          // host: ownership, partner may end turn, partner may edit (0/1 each)
const CMD_SET_OWNER = "X2TC_SetOwner";         // guest: unit ID, owner (when it may edit)
const CMD_SET_SETTING = "X2TC_SetSetting";     // guest: setting index, 0/1 (when it may edit)
const CMD_GUEST_END_TURN = "X2TC_GuestEndTurn"; // guest: end XCOM's turn (when allowed)
const SETTING_OWNERSHIP = 0;
const SETTING_PARTNER_END_TURN = 1;
const SETTING_PARTNER_EDIT = 2;
const OWN_ACTION_SECONDS = 5.0;            // guest, ownership off: its own soldier's frames this soon after its order aren't "friendly"
const REFUSAL_SECONDS = 4.0;               // guest: how long a refusal message stays in the status line
// Mission end: the guest says when its "mission over" dialog is up; the host closes its
// side MISSION_END_DISCONNECT_SECONDS after that, or after MISSION_END_MAX_SECONDS
// whatever happens. Closing a fixed time after the guest had the end frame wasn't
// enough: the guest got "host disconnected" while still playing the last animations.
const CMD_MISSION_END_SHOWN = "X2TC_MissionEndShown";
// The guest's choice on its own hack screen: the reward option (1 or 2), or 0 to
// cancel. The host applies it on its hidden copy of the screen (X2TC_CoopHackListener).
const CMD_HACK_CHOICE = "X2TC_HackChoice";
const HACK_CHOICE_WAIT_SECONDS = 15.0;  // host: longest wait for its hack screen to open
const HACK_RESULT_WAIT_SECONDS = 20.0;  // host: longest wait for the hidden screen's result
const HACK_HOLD_MAX_SECONDS = 180.0;    // guest: longest hold before releasing anyway
const HACK_NUDGE_MAX_SECONDS = 30.0;    // guest: longest the release is repeated
const HACK_METER_DONE_SECONDS = 15.0;   // 0.9.9, guest: the meter showed the host's roll this long ago and never finished: release
const MISSION_END_DISCONNECT_SECONDS = 2;
const MISSION_END_MAX_SECONDS = 60;
const MOVE_RETRY_SECONDS = 10;             // host: how long a move may wait for an idle ruleset
const GUEST_ORDER_TIMEOUT_SECONDS = 13.0;  // guest: a pending order with no result is dropped after this (longer than MOVE_RETRY_SECONDS)
const HITCH_SECONDS = 1.5;                 // both: a poll gap longer than this is logged
const FAST_SEND_SECONDS = 0.2;             // host: how often new frames are checked for sending
// The guest's way back to the main menu (the game uses a shell map with XComShell when a
// connection drops, XComGameStateNetworkManager.uc L441-445).
const LEAVE_MAP_COMMAND = "open XPACK_Shell_Intro?Game=XComGame.XComShell";

// Guest: seconds between connection attempts, and how many.
const CONNECT_RETRY_SECONDS = 5;
const CONNECT_MAX_ATTEMPTS = 6;

// Guest: seconds between pings until a pong arrives, and how many.
const PING_RETRY_SECONDS = 3;
const PING_MAX = 10;

enum ECoopRole
{
	eCoopRole_None,
	eCoopRole_Host,
	eCoopRole_Guest,
};

const MAX_QUEUED_GUEST_MOVES = 8; // 1.0.7: host FIFO queue cap for simultaneous client moves

struct CoopPendingGuestMove
{
	var int UnitID;
	var array<TTile> Tiles;
	var int ReceivedSecond;
};

var ECoopRole Role;
var bool bDelegatesAdded;

// Connection state as last logged, to log only changes.
var bool bLastServer;
var bool bLastClient;
var int LastConnections;

var bool bConnectedLogged;
var bool bPongReceived;
var int Seconds;
var int ConnectAttempts;
var int LastAttemptSecond;
var int PingsSent;
var int LastPingSecond;

// Snapshot.
var bool bHistoryRequested;   // guest: asked the host for its history
var bool bHistorySent;        // host: sent it once
var bool bClosingOnPurpose;   // 1.0.1: this PC is closing the connection itself (no "host disconnected" dialog)
var bool bHostClosePending;   // 1.0.2: host: a connection closed; the next poll decides whether the partner is gone
var bool bGuestDropPending;   // 1.0.2: guest: the host was lost; the next poll disconnects (FIX_DROP_LINK)
var bool bLoadingMission;     // guest: received it and opened the map
var bool bMissionTimerStarted; // guest: poll restarted on the mission map

// Live follow.
var bool bFollowerInstalled;  // guest: X2TC_CoopReplayMgr replaced the stock replay manager
var bool bGuestFollowing;     // host: the guest's follower runs, partial histories may go
var bool bPartialInFlight;    // host: one partial history sent, no answer yet
var int LastSentFrames;       // host: history frames covered by the last send
var int PartialSends;         // host: partial histories sent
var int PartialSentSecond;    // host: Seconds when the one in flight was sent
var int PartialSentFrames;    // host: frames in the one in flight
var int HostTurnScanFrame;    // host: last frame checked for player-turn starts
var int PartialsReceived;     // guest

// Guest moves.
var bool bMovePending;        // host: one or more guest moves waiting to be applied
var array<CoopPendingGuestMove> PendingGuestMoves; // 1.0.7: host FIFO queue for simultaneous moves
var int MovesReceived;         // host
var int MovesSent;             // guest
var int LastGuestMoveUnitID;   // guest: the unit of the last move sent
var TTile LastGuestMoveDest;   // 0.8.8, guest: that move's last tile
var int LastOwnActionFrames;   // 0.9.4, guest: history frames when its last order was sent
var array<int> GuestOrderUnitIDs;  // 1.0.7, guest: units with an order in flight
var array<float> GuestOrderTimes;  // 1.0.7, guest: RealTimeSeconds when each was sent
var array<int> GuestOrderFrames;   // 1.0.7, guest: history frames when each was sent
var int DroppedMoveUnitID;     // 0.9.8, guest: a move the order guard dropped; its moving mark is cleared at the next poll
var OnlineGameSearchResult PendingJoinInvite; // 0.9.8, guest: an invite waiting for the old 'Game' session to close
var bool bJoinAfterDestroy;    // 0.9.8, guest: join PendingJoinInvite once that session is destroyed

// Guest abilities.
var bool bAbilityPending;      // host: a guest ability waiting to be applied
var name PendingAbilityName;
var int PendingAbilitySourceID;
var int PendingAbilityTargetID;
var array<vector> PendingAbilityLocations;
var array<TTile> PendingAbilityPathTiles; // 0.9.13: a melee attack's path from the partner's aiming
var int PendingAbilitySecond;
var int AbilitiesReceived;     // host
var int AbilitiesSent;         // guest
var bool bVersionMismatch;     // both: the other side's mod version differs

// Shared turn.
var bool bOwnersAssigned;      // host: the owners have been logged for this session
var bool bGuestReady;          // host: the guest pressed END TURN this XCOM turn
var bool bReadySent;           // guest: END TURN pressed this XCOM turn
var bool bBannerShown;         // both: the FRIENDLY ACTION banner is up
var float BannerShownTime;     // both: WorldInfo.RealTimeSeconds when it came up
var ETeam LastTurnTeam;        // host: whose turn it was at the last fast tick
var int LastHostSkippedUnitID; // host: last guest-owned unit moved off the host's selection
var bool bEndTurnIconDisabled; // host: we disabled the HUD's End Turn icon
var string ShownBannerText;    // both: the banner text on screen ("" = none)
var bool bHostLocked;          // host: only P2's soldiers can act (or viewing P2 read-only)
var int HostPrevUnitID;        // host: active unit ID at the previous poll (Goal 12 transition skip)
var bool bHostPrevUnitCouldAct; // host: whether HostPrevUnitID could act at the previous poll
var string HostInspectionStatus; // host: status text set by Goal 12 inspection ("" = none)
var string GuestInspectionStatus; // guest: status text set by Goal 12 inspection/ready ("" = none)
var bool bReadOnlyBordersHidden; // both: true while UpdateReadOnlyInspectionUI hid movement borders
var float RefusalShownTime;    // guest: when the refusal message went up (0 = none)
var bool bMissionEnded;        // both: the end-of-battle frame was seen
var int MissionEndFrame;       // both: its frame
var int MissionEndSecond;      // host: Seconds when it was seen
var int MissionEndAckedSecond; // host: Seconds when the guest had it (-1 = not yet)
var bool bMissionDialogShown;  // guest: the "mission over" or "host left" dialog is up
var bool bMissionEndFrameAcked; // host: the guest acknowledged frames past the end frame

// Steam.
var bool bSteamSession;        // both: this session's connection uses steamsockets
var bool bSteamGameCreated;    // both: a Steam 'Game' session was created or joined by us
var bool bSteamInviteArmed;    // guest: the next accepted invite is a co-op invite
var bool bSteamJoinStarted;    // guest: joining the host's Steam session
var float SteamJoinStartTime;  // 0.8.7: RealTimeSeconds when that join started
var bool bStockInviteHandlerOff; // guest: the game's own invite handler is taken off
var bool bContentMismatch;     // both: the other game's mods or DLC differ (by name)
var string ContentCopyText;    // 1.0.11: the whole difference, for the dialog's COPY LIST
var bool bHostHandshakeStarted; // host: ping handshake initialized for this connection
var bool bHostContentPartsSent; // host: X2TC_ContentPart pieces sent for this connection
var bool bGuestContentPartsSent; // guest: X2TC_ContentPart pieces sent
var bool bWaitingForContent;   // both: waiting for X2TC_ContentPart pieces from the other PC
var bool bContentCheckDone;    // both: all expected content pieces arrived and were compared
var bool bPendingHistoryRequest; // host: history request arrived before the guest's last content piece
var int ContentWaitStartSecond; // both: Seconds when content wait began or the last new piece arrived
var string ContentSendList;   // both: this PC's content list, queued for sending in pieces
var int ContentSendNext;      // both: index of the next queued piece to send
var int ContentSendTotal;     // both: number of queued pieces (0 when nothing is queued)
var int ExpectedOtherParts;    // both: total X2TC_ContentPart pieces expected from the other PC
var array<string> OtherContentParts;
var array<int> OtherContentPartSeen;
var int LastEngineMultiplayer; // diagnostics: last logged IsMultiPlayerGame (-1 unknown, 0, 1)
// Hack routing (X2TC_CoopHackListener).
var int PendingHackOption;     // host: the guest's hack choice waiting for the host's hidden hack screen (-1 none, 0 cancel, 1-2 reward)
var float PendingHackTime;     // host: WorldInfo.RealTimeSeconds when it arrived
var bool bHostHackDriven;      // host: InitiateHack ran on the hidden screen; end it when its result shows
var float HostHackDrivenTime;  // host: when
var name HackWatchLockedName;  // the hack screen this PC watches and locked (marked started; X2TC_CoopHackListener)
// Hack hold (guest): the hack screen's "done" callback is held until the hack's result
// frame (FinalizeHack or CancelHack) has been replayed. Cleared on release,
// ResetSession and map cleanup (they point at objects of the map).
var UIHackingScreen HeldHackScreen;
var delegate<UIHackingScreen.HackingCompleteCallback> HeldHackComplete;
var int HeldHackTargetID;
var name HeldHackFinalizeName;
var name HeldHackCancelName;
var int HeldHackScanFrame;     // frames before this one were already checked for the result
var bool bHeldHackMine;        // the guest started it (its screen is the interactive one)
var bool bHeldHackScreenDone;  // the screen finished (its owner pressed a key, or cancelled)
var bool bHeldHackResultSeen;  // the replay passed the result frame
var float HeldHackTime;        // WorldInfo.RealTimeSeconds when the hold began
// After a release, the hack action whose "UI done" is repeated until it completes
// (TickHackNudge), so the guest doesn't soft-lock. Cleared by ResetSession.
var X2Action_Hack NudgeHackAction;
var float NudgeStartTime;
var float NudgeLastTime;
var int NudgeCount;
// 0.9.9, guest: the hack meter waits for the host's roll (switch "Hacks: the partner's
// meter shows the host's roll"). Cleared with the hold (ClearHeldHack).
var UIHackingScreen MutedHackScreen; // its Flash path points nowhere until the next tick
var name MutedHackMCPath;            // that screen's real Flash path
var array<string> HackMeterNames;    // reward names and texts, cached as InitiateHack does
var array<string> HackMeterTexts;
var bool bHackMeterWaiting;          // the guest's own hack: the meter waits for the host's roll
var float HackMeterShownTime;        // RealTimeSeconds when the host's roll was shown (0 = not)
// 0.9.9, both PCs: the "hack UI busy" check (CheckHackBusy).
var int HackBusyChecks;              // checks in a row with the flag on and nothing open (-1: cleared, waiting)
var string LastShotProbe;      // the last shot probe key (X2TC_CoopShotProbe)

// Co-op squad screen settings (host's; the guest keeps a copy from CMD_SETTINGS).
var bool bOwnershipOn;         // owners enforced (default on)
var bool bPartnerMayEndTurn;   // the guest's END TURN ends XCOM's turn (default off)
var bool bPartnerMayEdit;      // the guest may change owners and settings (default off)
var X2TC_CoopPacer Pacer; // 0.9.1: paces the game's outgoing queue (host)
var X2TC_CoopNarrativeSync NarrSync; // 0.8.9: Chosen cinematics and taunts on the partner
// Lag logging and the host's objects check.
var X2TC_CoopLagLog Lag;       // both: per-update timing lines (logging only)
var ETeam HostLastTurnTeam;    // host: the turn team at the last poll (objects check at XCOM's turn)
var int HostObjectChecks;      // host: objects checks so far
var string LastHackProbe;      // the last hack probe text (logged only when it changes)
var array<int> PendingOwnerUnitIDs; // host: owner changes waiting for an idle ruleset
var array<int> PendingOwnerValues;
var int LastOwnActionUnitID;   // guest: the unit of its last order
var float LastOwnActionTime;   // guest: WorldInfo.RealTimeSeconds of that order
var float LastPollRealTime;    // both: WorldInfo.RealTimeSeconds at the last poll
var int GuestExpectedFrames;   // guest: history frames after the last history from the host
var int GuestLastWarnedFrames; // guest: frame count of the last "grew by itself" warning

// The session's object name in the transient package.
const SESSION_OBJECT_NAME = "X2TC_CoopSession_Main";

// The one session of this game: found by name, or created (outer none = the transient
// package) the first time.
static function X2TC_CoopSession GetSession()
{
	local X2TC_CoopSession Session;

	Session = FindSession();
	if (Session == none)
	{
		Session = new(none, SESSION_OBJECT_NAME) class'X2TC_CoopSession';
		`log("Coop: session object created", , 'X2TC');
	}
	return Session;
}

// The session if one exists, without creating it.
static function X2TC_CoopSession FindSession()
{
	return X2TC_CoopSession(FindObject("Transient." $ SESSION_OBJECT_NAME, class'X2TC_CoopSession'));
}

// True if a session exists and has started as host or guest.
static function bool IsSessionActive()
{
	local X2TC_CoopSession Session;

	Session = FindSession();
	return Session != none && Session.IsActive();
}

// The session if it exists and is the guest's, otherwise none.
static function X2TC_CoopSession FindGuestSession()
{
	local X2TC_CoopSession Session;

	Session = FindSession();
	if (Session != none && Session.Role == eCoopRole_Guest)
	{
		return Session;
	}
	return none;
}

function bool IsActive()
{
	return Role != eCoopRole_None;
}

// Host: create a server on COOP_PORT (direct IP). Returns false (and logs why) if it
// couldn't.
function bool StartHost()
{
	if (!PrepareToHost())
	{
		return false;
	}
	return StartHostServer(false);
}

// Host: closes a session left over from an earlier mission; false if hosting can't start.
function bool PrepareToHost()
{
	local XComGameStateNetworkManager NetworkMgr;

	NetworkMgr = `XCOMNETMANAGER;
	// A host session left over from an earlier mission: its poll timer died with that
	// map's controller, so it isn't running here; close it first. (With two HOST buttons,
	// a running timer means this mission is already hosting.)
	if (Role == eCoopRole_Host && IsPollRunning())
	{
		`log("Coop host: already hosting in this mission (steam=" $ bSteamSession $ ")", , 'X2TC');
		return false;
	}
	if (Role == eCoopRole_Host)
	{
		`log("Coop host: a co-op session from an earlier mission was still open (mission ended=" $ bMissionEnded $ ", following=" $ bGuestFollowing $ "); closing it first", , 'X2TC');
		HostEndSession("new HOST in a new mission");
	}
	if (IsActive())
	{
		`log("Coop host: already started as" @ RoleName(), , 'X2TC');
		return false;
	}

	if (NetworkMgr == none)
	{
		`log("Coop host: no network manager", , 'X2TC');
		return false;
	}

	if (NetworkMgr.HasConnections())
	{
		`log("Coop host: the network manager already has a connection; not starting", , 'X2TC');
		return false;
	}
	return true;
}

// Host: the server itself. Direct IP: a port and no options, as the LAN lobby does
// (UIMPShell_Lobby.uc L502-513). Steam: the same plus "steamsockets", as the
// lobby (L510) and the shell's StartNetworkGame (XComShellPresentationLayer.uc L1121-1129)
// do for non-LAN games.
function bool StartHostServer(bool bSteam)
{
	local XComGameStateNetworkManager NetworkMgr;
	local URL ServerURL;
	local string Error;

	NetworkMgr = `XCOMNETMANAGER;
	AddDelegates(NetworkMgr);

	ServerURL.Port = COOP_PORT;
	if (bSteam)
	{
		ServerURL.Op.AddItem("steamsockets");
	}
	NetworkMgr.CreateServer(ServerURL, Error);
	if (Error != "")
	{
		`log("Coop host: server not created (steam=" $ bSteam $ "), error:" @ Error, , 'X2TC');
		return false;
	}

	Role = eCoopRole_Host;
	bSteamSession = bSteam;
	`log("Coop host: server created (port" @ COOP_PORT $ ", steam=" $ bSteam $ ")", , 'X2TC');
	class'X2TC_CoopStatus'.static.Show("hosting; waiting for your partner...");
	// Release the network manager's data before this map unloads; log the switches and
	// the engine's multiplayer flag, for the camera question.
	EnsureMapCleanup();
	class'X2TC_CoopVisualWatcher'.static.EnsureInMap(); // fog reveal, watcher camera
	LogNetDiagnostics("host started");
	class'X2TC_CoopFixes'.static.LogState("HOST");
	class'X2TC_CoopSPRules'.static.BeginSession();
	class'X2TC_CoopRulesAbility'.static.GrantToUnitsInPlay();
	// Backspace on the host goes through the co-op End Turn check.
	class'X2TC_CoopInput'.static.Install();
	// Owners remembered from earlier missions of this campaign (X2TC_CoopOwnerMemory).
	HostRecallOwners();
	StartPoll();
	return true;
}

// Guest: create a client to the given address. Returns false (and logs why) if it couldn't.
function bool StartGuest(string Address)
{
	if (Address == "")
	{
		`log("Coop guest: no address entered", , 'X2TC');
		return false;
	}
	return StartGuestClient(Address, COOP_PORT, false);
}

// Guest: the client itself. Steam: "steamsockets" added, as the shell's
// StartNetworkGame does for the joining player (XComShellPresentationLayer.uc
// L1121-1163). Logs only the address's form, never the address.
function bool StartGuestClient(string Address, int Port, bool bSteam)
{
	local XComGameStateNetworkManager NetworkMgr;
	local URL ClientURL;
	local string Error;

	if (IsActive())
	{
		`log("Coop guest: already started as" @ RoleName(), , 'X2TC');
		return false;
	}

	NetworkMgr = `XCOMNETMANAGER;
	if (NetworkMgr == none)
	{
		`log("Coop guest: no network manager", , 'X2TC');
		return false;
	}

	if (NetworkMgr.HasConnections())
	{
		`log("Coop guest: the network manager already has a connection; not starting", , 'X2TC');
		return false;
	}

	AddDelegates(NetworkMgr);

	// As UIMPShell_Lobby.CreateClient does (L515-523): the host as typed, and the port.
	ClientURL.Host = Address;
	ClientURL.Port = Port;
	if (bSteam)
	{
		ClientURL.Op.AddItem("steamsockets");
	}
	NetworkMgr.CreateClient(ClientURL, Error);
	if (Error != "")
	{
		`log("Coop guest: client not created (address form:" @ AddressForm(Address) $ ", port" @ Port $ ", steam=" $ bSteam $ "), error:" @ Error, , 'X2TC');
		return false;
	}

	Role = eCoopRole_Guest;
	bSteamSession = bSteam;
	`log("Coop guest: client created (address form:" @ AddressForm(Address) $ ", port" @ Port $ ", steam=" $ bSteam $ ")", , 'X2TC');
	StartPoll();
	if (bSteam)
	{
		// Steam P2P takes longer (XComShellPresentationLayer.uc L1994-1997): try at once
		// and more often than over a LAN.
		LastAttemptSecond = -CONNECT_RETRY_SECONDS;
	}
	return true;
}

// ---- The connection over Steam ----

static function OnlineSubsystem GetOnlineSub()
{
	return class'GameEngine'.static.GetOnlineSubsystem();
}

static function byte LocalUserNum()
{
	if (`ONLINEEVENTMGR != none)
	{
		return byte(`ONLINEEVENTMGR.LocalUserIndex);
	}
	return 0;
}

// Host: CO-OP: HOST (STEAM). Creates a private Steam game session the way the
// multiplayer shell does for a Private lobby (XComShellPresentationLayer.uc L1209-1226,
// settings L1286-1358: 0 public / 2 private connections, the version hashes the guest's
// invite check compares, XComOnlineEventMgr.uc L3547), then (OnSteamGameCreated) the
// server with "steamsockets", then the Steam invite overlay.
function bool StartHostSteam()
{
	local OnlineSubsystem OnlineSub;
	local XComOnlineGameSettings Settings;

	if (!PrepareToHost())
	{
		return false;
	}
	OnlineSub = GetOnlineSub();
	if (OnlineSub == none || OnlineSub.GameInterface == none)
	{
		`log("Coop steam host: no online subsystem; not started", , 'X2TC');
		return false;
	}
	if (OnlineSub.GameInterface.GetGameSettings('Game') != none)
	{
		// A session from an earlier match or co-op run; the shell destroys it the same way
		// (UIMPShell_Lobby.uc L999).
		`log("Coop steam host: a 'Game' session already exists; destroying it first (click again in a few seconds)", , 'X2TC');
		OnlineSub.GameInterface.DestroyOnlineGame('Game');
		return false;
	}

	Settings = new class'XComOnlineGameSettingsDeathmatchUnranked';
	Settings.SetIsRanked(false);
	Settings.SetNetworkType(eMPNetworkType_Private);
	Settings.SetGameType(eMPGameType_Deathmatch);
	Settings.NumPublicConnections = 0;
	Settings.NumPrivateConnections = 2;
	Settings.bIsLanMatch = false;
	Settings.SetMPDataINIVersion(0);
	Settings.SetByteCodeHash(class'Helpers'.static.NetGetVerifyPackageHashes());
	Settings.SetIsAutomatch(false);
	Settings.SetInstalledDLCHash(class'Helpers'.static.NetGetInstalledMPFriendlyDLCHash());
	Settings.SetInstalledModsHash(class'Helpers'.static.NetGetInstalledModsHash());
	Settings.SetINIHash(class'Helpers'.static.NetGetMPINIHash());
	Settings.SetIsDevConsoleEnabled(class'Helpers'.static.IsDevConsoleEnabled());
	// The co-op marker, so the partner's game knows this invite is a co-op one
	// without CO-OP, JOIN (STEAM) first (X2TC_InviteListener.IsCoopInvite). Stock matches
	// set the squad cost from their own lists, never this value.
	Settings.SetMaxSquadCost(class'X2TC_InviteListener'.const.COOP_INVITE_MARKER);

	OnlineSub.GameInterface.AddCreateOnlineGameCompleteDelegate(OnSteamGameCreated);
	if (!OnlineSub.GameInterface.CreateOnlineGame(LocalUserNum(), 'Game', Settings))
	{
		OnlineSub.GameInterface.ClearCreateOnlineGameCompleteDelegate(OnSteamGameCreated);
		`log("Coop steam host: CreateOnlineGame refused to start", , 'X2TC');
		return false;
	}
	bSteamGameCreated = true;
	`log("Coop steam host: creating a private Steam game session (invites=" $ Settings.bAllowInvites @ "presence=" $ Settings.bUsesPresence $ ")", , 'X2TC');
	return true;
}

function OnSteamGameCreated(name SessionName, bool bWasSuccessful)
{
	GetOnlineSub().GameInterface.ClearCreateOnlineGameCompleteDelegate(OnSteamGameCreated);
	`log("Coop steam host: Steam game session" @ SessionName @ "created=" $ bWasSuccessful, , 'X2TC');
	if (!bWasSuccessful)
	{
		bSteamGameCreated = false;
		ShowGuestMessage("CO-OP: STEAM", "The Steam game session could not be created. Check that Steam is online, then try again.");
		return;
	}
	if (!StartHostServer(true))
	{
		ShowGuestMessage("CO-OP: STEAM", "The co-op server could not start over Steam. See Launch.log (X2TC lines).");
		DestroySteamGame("server failed");
		return;
	}
	ShowSteamInvite();
}

// Host: the Steam overlay's invite list (as the lobby's Invite button,
// UIMPShell_Lobby.uc L897). Can be opened again from the same button.
function ShowSteamInvite()
{
	local OnlineSubsystem OnlineSub;
	local bool bShown;

	OnlineSub = GetOnlineSub();
	if (OnlineSub == none || OnlineSub.PlayerInterfaceEx == none)
	{
		`log("Coop steam host: no PlayerInterfaceEx; invite overlay not shown", , 'X2TC');
		return;
	}
	bShown = OnlineSub.PlayerInterfaceEx.ShowInviteUI(LocalUserNum());
	`log("Coop steam host: Steam invite overlay shown=" $ bShown, , 'X2TC');
}

// Both: end the Steam game session, if this game made or joined one.
function DestroySteamGame(string Why)
{
	local OnlineSubsystem OnlineSub;

	if (!bSteamGameCreated)
	{
		return;
	}
	bSteamGameCreated = false;
	OnlineSub = GetOnlineSub();
	if (OnlineSub != none && OnlineSub.GameInterface != none)
	{
		`log("Coop steam: destroying the Steam game session (" $ Why $ "), started=" $ OnlineSub.GameInterface.DestroyOnlineGame('Game'), , 'X2TC');
	}
}

// Guest: CO-OP: JOIN (STEAM) on the main menu. The next accepted Steam invite is
// a co-op invite: X2TC_InviteListener hands it to OnSteamInviteAccepted instead of taking
// the game to the multiplayer menu. Normal multiplayer invites are untouched while not
// armed.
function ArmSteamInvite()
{
	if (IsActive())
	{
		`log("Coop steam guest: already started as" @ RoleName() $ "; not armed", , 'X2TC');
		return;
	}
	// The network manager's delegates keep this object alive. Without them it was garbage
	// collected on the main menu between the click and the invite ("session object
	// created" at each click, and no armed hand-over), so the game's own invite handling
	// took over.
	if (`XCOMNETMANAGER != none)
	{
		AddDelegates(`XCOMNETMANAGER);
	}
	// The game's own invite handler refuses an invite when the two
	// games' mod load orders differ (its mods hash, XComOnlineEventMgr.uc L3593-3614), and
	// the load order can't be set by the player (AML tick order didn't change it). While
	// armed, the game's handler is taken off; the co-op ping/pong compares the two games'
	// mods and DLC by name instead, ignoring order.
	SuspendStockInviteHandler();
	bSteamInviteArmed = true;
	`log("Coop steam guest: waiting for a Steam invite (armed; delegates added=" $ bDelegatesAdded $ ")", , 'X2TC');
	ShowGuestMessage("CO-OP: JOIN (STEAM)", "Accept the host's invite through Steam.");
}

// Guest: take the game's own invite handler off (it registers for user 0,
// Engine\Classes\OnlineEventMgr.uc L133) while a co-op invite is expected.
function SuspendStockInviteHandler()
{
	local OnlineSubsystem OnlineSub;
	local XComOnlineEventMgr OnlineMgr;

	OnlineSub = GetOnlineSub();
	OnlineMgr = `ONLINEEVENTMGR;
	if (bStockInviteHandlerOff || OnlineSub == none || OnlineSub.GameInterface == none || OnlineMgr == none)
	{
		return;
	}
	OnlineSub.GameInterface.ClearGameInviteAcceptedDelegate(0, OnlineMgr.OnGameInviteAccepted);
	bStockInviteHandlerOff = true;
	`log("Coop steam guest: the game's own invite handler is off while waiting for a co-op invite", , 'X2TC');
}

// Guest: put the game's own invite handler back (after the co-op join, a failure,
// or leaving), so normal multiplayer invites work as before.
function RestoreStockInviteHandler(string Why)
{
	local OnlineSubsystem OnlineSub;
	local XComOnlineEventMgr OnlineMgr;

	if (!bStockInviteHandlerOff)
	{
		return;
	}
	bStockInviteHandlerOff = false;
	OnlineSub = GetOnlineSub();
	OnlineMgr = `ONLINEEVENTMGR;
	if (OnlineSub == none || OnlineSub.GameInterface == none || OnlineMgr == none)
	{
		return;
	}
	OnlineSub.GameInterface.ClearGameInviteAcceptedDelegate(0, OnlineMgr.OnGameInviteAccepted); // never twice
	OnlineSub.GameInterface.AddGameInviteAcceptedDelegate(0, OnlineMgr.OnGameInviteAccepted);
	`log("Coop steam guest: the game's own invite handler is back (" $ Why $ ")", , 'X2TC');
}

// Guest: restore it a second later, outside the invite callback (adding a handler
// while the game is still calling this invite's handlers might call it for this invite).
function RestoreStockInviteHandlerLater()
{
	local PlayerController PC;

	PC = class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController();
	if (PC != none)
	{
		PC.SetTimer(1.0, false, nameof(RestoreStockInviteHandlerNow), self);
	}
	else
	{
		RestoreStockInviteHandler("no controller for the timer");
	}
}

function RestoreStockInviteHandlerNow()
{
	RestoreStockInviteHandler("after the co-op invite");
}

// Guest: a co-op invite (with the co-op marker) accepted on the main menu without
// CO-OP, JOIN (STEAM) first (X2TC_InviteListener). Joins as the armed path does. Returns
// false if a session is already joining or running (the invite callback comes more than
// once).
function bool JoinFromInvite(const out OnlineGameSearchResult InviteResult, bool bWasSuccessful)
{
	// 0.8.7: a join that never reached the mission no longer blocks
	// a newer invite. Within 5 s it's a repeat of the same callback, so it's ignored.
	if (bSteamJoinStarted && !IsActive() && class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds - SteamJoinStartTime > 5.0)
	{
		`log("Coop steam guest: the earlier join never connected; replacing it with the new invite", , 'X2TC');
		GetOnlineSub().GameInterface.ClearJoinOnlineGameCompleteDelegate(OnSteamJoinComplete);
		bSteamJoinStarted = false;
		ResetSession(); // OnSteamInviteAccepted closes the old 'Game' session first
	}
	if (IsActive() || bSteamJoinStarted)
	{
		`log("Coop steam guest: co-op invite again while joining or connected; ignored", , 'X2TC');
		return false;
	}
	// As in ArmSteamInvite: the network manager's delegates keep this object alive.
	if (`XCOMNETMANAGER != none)
	{
		AddDelegates(`XCOMNETMANAGER);
	}
	`log("Coop steam guest: co-op invite accepted without JOIN (STEAM); joining directly", , 'X2TC');
	OnSteamInviteAccepted(InviteResult, bWasSuccessful);
	return true;
}

// 0.9.8, guest: the old 'Game' session is gone; join the invite that waited for it.
function OnOldGameDestroyed(name SessionName, bool bWasSuccessful)
{
	GetOnlineSub().GameInterface.ClearDestroyOnlineGameCompleteDelegate(OnOldGameDestroyed);
	`log("Coop steam guest: old session" @ SessionName @ "destroyed=" $ bWasSuccessful $ "; joining=" $ bJoinAfterDestroy, , 'X2TC');
	if (bJoinAfterDestroy && !bWasSuccessful)
	{
		bJoinAfterDestroy = false; // no retry loop: the player restarts or tries again
		ShowGuestMessage("CO-OP: STEAM", "The old Steam session couldn't be closed. Restart the game, then accept the invite again.");
		return;
	}
	if (bJoinAfterDestroy)
	{
		bJoinAfterDestroy = false;
		OnSteamInviteAccepted(PendingJoinInvite, true);
	}
}

// 0.9.8: the co-op status line (X2TC_CoopStatus).
function ShowStatus(string Text, optional bool bDone)
{
	class'X2TC_CoopStatus'.static.Show(Text, bDone);
}

// 0.9.3, guest: forget an earlier Steam join and leave its 'Game' session, if any.
function ClearOldSteamGame(string Why)
{
	GetOnlineSub().GameInterface.ClearJoinOnlineGameCompleteDelegate(OnSteamJoinComplete);
	bSteamJoinStarted = false;
	if (GetOnlineSub().GameInterface.GetGameSettings('Game') != none)
	{
		`log("Coop steam guest: leaving the old Steam game session (" $ Why $ ")", , 'X2TC');
		GetOnlineSub().GameInterface.DestroyOnlineGame('Game');
	}
}

// Guest: called by X2TC_InviteListener when an invite is accepted while armed.
// Joins the host's Steam session (JoinOnlineGame, as an accepted invite does,
// XComPlayerController.uc L219-282); OnSteamJoinComplete connects.
function OnSteamInviteAccepted(const out OnlineGameSearchResult InviteResult, bool bWasSuccessful)
{
	local OnlineSubsystem OnlineSub;

	bSteamInviteArmed = false;
	RestoreStockInviteHandlerLater();
	// 0.9.3: JOIN (STEAM) after a cancelled or stuck join (the game logged "JoinOnlineGame
	// refused to start"): drop the old join and Steam game session first.
	// 0.9.8: DestroyOnlineGame finishes later (OnlineGameInterfaceImpl.uc L220-229), so the
	// join waits for it instead of following at once.
	if (!IsActive() && bWasSuccessful && GetOnlineSub().GameInterface.GetGameSettings('Game') != none)
	{
		PendingJoinInvite = InviteResult;
		bJoinAfterDestroy = true;
		GetOnlineSub().GameInterface.AddDestroyOnlineGameCompleteDelegate(OnOldGameDestroyed);
		ClearOldSteamGame("before a new join");
		ShowStatus("closing the old session...");
		return;
	}
	if (!IsActive())
	{
		ClearOldSteamGame("before a new join");
	}
	`log("Coop steam guest: invite accepted, success=" $ bWasSuccessful @ "has game settings=" $ (InviteResult.GameSettings != none), , 'X2TC');
	if (!bWasSuccessful || InviteResult.GameSettings == none)
	{
		ShowGuestMessage("CO-OP: STEAM", "The invite is expired or invalid.");
		return;
	}
	OnlineSub = GetOnlineSub();
	OnlineSub.GameInterface.AddJoinOnlineGameCompleteDelegate(OnSteamJoinComplete);
	if (!OnlineSub.GameInterface.JoinOnlineGame(LocalUserNum(), 'Game', InviteResult))
	{
		OnlineSub.GameInterface.ClearJoinOnlineGameCompleteDelegate(OnSteamJoinComplete);
		`log("Coop steam guest: JoinOnlineGame refused to start", , 'X2TC');
		ShowGuestMessage("CO-OP: STEAM", "Joining the host's Steam session failed to start. See Launch.log (X2TC lines).");
		return;
	}
	bSteamJoinStarted = true;
	SteamJoinStartTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	`log("Coop steam guest: joining the host's Steam session", , 'X2TC');
	class'X2TC_CoopStatus'.static.Show("joining the host...");
}

function OnSteamJoinComplete(name SessionName, bool bWasSuccessful)
{
	local OnlineSubsystem OnlineSub;
	local string Resolved, Host;
	local int Port, Index;

	OnlineSub = GetOnlineSub();
	OnlineSub.GameInterface.ClearJoinOnlineGameCompleteDelegate(OnSteamJoinComplete);
	`log("Coop steam guest: Steam session" @ SessionName @ "joined=" $ bWasSuccessful, , 'X2TC');
	ClearStockInvite();
	if (!bWasSuccessful)
	{
		bSteamJoinStarted = false;
		ShowGuestMessage("CO-OP: STEAM", "The invite is expired or invalid.");
		return;
	}
	bSteamGameCreated = true; // joined: destroyed again when leaving
	if (!OnlineSub.GameInterface.GetResolvedConnectString(SessionName, Resolved) || Resolved == "")
	{
		`log("Coop steam guest: no connect string for the host's session", , 'X2TC');
		ShowGuestMessage("CO-OP: STEAM", "Steam gave no address for the host. See Launch.log (X2TC lines).");
		return;
	}
	// Split as the shell does (XComShellPresentationLayer.uc L1142-1159): host[:port][?...].
	Host = Resolved;
	Port = COOP_PORT;
	Index = InStr(Host, ":");
	if (Index != -1)
	{
		Port = int(Mid(Host, Index + 1));
		Host = Left(Host, Index);
	}
	Index = InStr(Host, "?");
	if (Index != -1)
	{
		Host = Left(Host, Index);
	}
	if (Port <= 0)
	{
		Port = COOP_PORT;
	}
	`log("Coop steam guest: host address resolved (form:" @ AddressForm(Host) $ ", length" @ Len(Host) $ ", port" @ Port $ "); connecting with steamsockets", , 'X2TC');
	StartGuestClient(Host, Port, true);
}

// Guest: the game's own invite handler also ran (XComOnlineEventMgr.uc
// L3554-3559): it stored the invite and set the "go to the multiplayer invite screen"
// shuttle. Clear both, so the main menu doesn't act on this invite later.
function ClearStockInvite()
{
	local XComOnlineEventMgr OnlineMgr;

	OnlineMgr = `ONLINEEVENTMGR;
	if (OnlineMgr == none)
	{
		return;
	}
	`log("Coop steam guest: clearing the game's stored invite (had invites=" $ OnlineMgr.HasAcceptedInvites() @ "shuttle to invite loadout=" $ OnlineMgr.GetShuttleToMPInviteLoadout() $ ")", , 'X2TC');
	OnlineMgr.ClearAcceptedInvites();
	OnlineMgr.ClearShuttleToScreen();
	OnlineMgr.bAcceptedInviteDuringGameplay = false;
}

// "dotted" (has a dot), "integer" (digits only) or "other". Never the address itself.
static function string AddressForm(string Address)
{
	local int i;
	local string C;
	local bool bDigitsOnly;

	if (InStr(Address, ".") != -1)
	{
		return "dotted";
	}

	bDigitsOnly = (Len(Address) > 0);
	for (i = 0; i < Len(Address); i++)
	{
		C = Mid(Address, i, 1);
		if (C < "0" || C > "9")
		{
			bDigitsOnly = false;
			break;
		}
	}
	return bDigitsOnly ? "integer" : "other";
}

function string RoleName()
{
	switch (Role)
	{
		case eCoopRole_Host: return "host";
		case eCoopRole_Guest: return "guest";
	}
	return "none";
}

function AddDelegates(XComGameStateNetworkManager NetworkMgr)
{
	if (bDelegatesAdded)
	{
		return;
	}
	NetworkMgr.AddReceiveRemoteCommandDelegate(OnRemoteCommand);
	NetworkMgr.AddNotifyAcceptedConnectionDelegate(OnAcceptedConnection);
	NetworkMgr.AddNotifyConnectionClosedDelegate(OnConnectionClosed);
	NetworkMgr.AddReceiveHistoryDelegate(OnReceiveHistory);
	NetworkMgr.AddReceivePartialHistoryDelegate(OnReceivePartialHistory);
	bDelegatesAdded = true;
}

function StartPoll()
{
	Seconds = 0;
	ConnectAttempts = 0;
	LastAttemptSecond = 0;
	PingsSent = 0;
	LastPingSecond = -PING_RETRY_SECONDS;
	bConnectedLogged = false;
	bPongReceived = false;
	bLastServer = false;
	bLastClient = false;
	LastConnections = -1;

	StartTimer();
}

// Starts the once-a-second poll on the current map. The timer runs on the local player
// controller: WorldInfo is a static actor and refuses timers ("SetTimer() called on
// bStatic Actor WorldInfo"). The controller belongs to the current map, so
// the timer ends with it; OnGuestMissionScreen starts it again after a map load.
function StartTimer()
{
	local WorldInfo World;
	local PlayerController TimerOwner;

	World = class'WorldInfo'.static.GetWorldInfo();
	if (World != none)
	{
		TimerOwner = World.GetALocalPlayerController();
	}
	if (TimerOwner == none)
	{
		`log("Coop" @ RoleName() $ ": no local player controller for the poll timer", , 'X2TC');
		return;
	}
	TimerOwner.SetTimer(1.0, true, nameof(Poll), self);
	// The host also checks for new frames five times a second, so a change reaches the
	// guest sooner (with only this poll, about 2 s passed from the guest's order to its
	// screen, up to 1 s of it waiting here).
	TimerOwner.SetTimer(FAST_SEND_SECONDS, true, nameof(FastSend), self);
	`log("Coop" @ RoleName() $ ": poll timer started (fast send every" @ FAST_SEND_SECONDS $ "s)", , 'X2TC');
	Poll();
}

// True if this session's poll timer runs on the current map's local controller.
function bool IsPollRunning()
{
	local PlayerController PC;

	PC = class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController();
	return PC != none && PC.IsTimerActive(nameof(Poll), self);
}

// Timer function: the host sends new frames to a following guest without
// waiting for the one-second poll; the in-flight and latent checks still apply.
function FastSend()
{
	// Queued mod-list pieces, a few per tick.
	if (Role != eCoopRole_None && ContentSendNext < ContentSendTotal)
	{
		SendQueuedContentParts();
	}
	if (Role == eCoopRole_Host)
	{
		GetPacer().Feed(`XCOMNETMANAGER); // 0.9.1
	}
	if (Role == eCoopRole_Host && PendingOwnerUnitIDs.Length > 0)
	{
		HostApplyPendingOwners();
	}
	// The guest's hack choice, on the host's hidden hack screen.
	if (Role == eCoopRole_Host && (PendingHackOption >= 0 || bHostHackDriven))
	{
		HostDriveHack();
	}
	if (Role == eCoopRole_Host && bGuestFollowing)
	{
		HostMaybeSendPartial(`XCOMNETMANAGER);
		HostTurnUI();
	}
	else if (Role == eCoopRole_Guest && bFollowerInstalled)
	{
		GuestTurnUI();
	}
}

// Host, five times a second: reset "ready" when the turn changes, keep the
// End Turn icon disabled only while the host should be asked first, show the status
// line, hide the banner when the guest's action is done, and keep the host's selection
// off the guest's soldiers.
function HostTurnUI()
{
	local ETeam TurnTeam;

	// After the battle the game owns the screen and input; nothing more here.
	if (bMissionEnded)
	{
		return;
	}
	TurnTeam = CurrentTurnTeam();
	if (TurnTeam != LastTurnTeam)
	{
		LastTurnTeam = TurnTeam;
		HostPrevUnitID = 0;
		bHostPrevUnitCouldAct = false;
		HostInspectionStatus = "";
		bReadOnlyBordersHidden = false;
		if (TurnTeam == eTeam_XCom)
		{
			class'X2TC_CoopOwnership'.static.LogSquadState("XCOM turn starts");
		}
		if (bGuestReady)
		{
			bGuestReady = false;
			`log("Coop turn: new turn (team" @ int(TurnTeam) $ "); the partner's \"ready\" is cleared", , 'X2TC');
		}
		class'X2TC_CoopTurnUI'.static.SetStatusText("");
	}

	// Only touch the icon to disable it, and to put back what we disabled; the game keeps
	// managing it otherwise.
	if (HostShouldAskBeforeEndTurn())
	{
		if (class'X2TC_CoopTurnUI'.static.SetEndTurnIconEnabled(false))
		{
			bEndTurnIconDisabled = true;
		}
	}
	else if (bEndTurnIconDisabled)
	{
		bEndTurnIconDisabled = false;
		class'X2TC_CoopTurnUI'.static.SetEndTurnIconEnabled(true);
	}
	MaybeHideBanner();
	if (TurnTeam == eTeam_XCom)
	{
		if (OwnershipOn())
		{
			KeepHostSelectionOwn();
		}
		else if (bHostLocked)
		{
			UnlockHost("soldier ownership is off");
		}
	}
	UpdateBanner(); // the locked host's banner comes and goes with the lock
}

// Host: true while ending XCOM's turn should first ask: the guest's soldiers can still
// act and the guest hasn't pressed END TURN this turn.
function bool HostShouldAskBeforeEndTurn()
{
	return OwnershipOn() && CurrentTurnTeam() == eTeam_XCom && !bGuestReady && class'X2TC_CoopOwnership'.static.GuestHasActions();
}

// Host: let the host select and inspect any soldier (P1 or P2, spent or active),
// auto-advancing to an actionable P1 soldier only on turn start or when the selected
// P1 soldier just spent its last action. Never locks into Multiplayer_Inactive so the
// ability bar remains visible (greyed out and read-only on P2 soldiers).
function KeepHostSelectionOwn()
{
	local XComTacticalController TacticalController;
	local XComGameState_Unit ActiveUnit, UnitState;
	local int ActiveID;
	local bool bCanAct, bIsGuestUnit, bShouldAutoAdvance, bHostHasActions;
	local string WantedStatus;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none || class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
	{
		return;
	}
	ActiveUnit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
	ActiveID = ActiveUnit != none ? ActiveUnit.ObjectID : 0;
	bCanAct = ActiveUnit != none && class'X2TC_CoopOwnership'.static.UnitCanAct(ActiveUnit);
	bIsGuestUnit = ActiveUnit != none && class'X2TC_CoopOwnership'.static.GetOwner(ActiveUnit) == class'X2TC_CoopOwnership'.const.OWNER_GUEST;
	bHostHasActions = HostHasActionableUnit();

	bShouldAutoAdvance = false;
	if (HostPrevUnitID <= 0 && bIsGuestUnit && bHostHasActions)
	{
		bShouldAutoAdvance = true; // turn started on a P2 soldier while P1 can act
	}
	else if (ActiveID > 0 && ActiveID == HostPrevUnitID && bHostPrevUnitCouldAct && !bCanAct && !bIsGuestUnit && bHostHasActions)
	{
		bShouldAutoAdvance = true; // P1 soldier just spent its last action
	}

	if (bShouldAutoAdvance)
	{
		foreach `XCOMHISTORY.IterateByClassType(class'XComGameState_Unit', UnitState)
		{
			if (((class'X2TC_CoopOwnership'.static.IsOwnableSoldier(UnitState)
					&& class'X2TC_CoopOwnership'.static.GetOwner(UnitState) == class'X2TC_CoopOwnership'.const.OWNER_HOST)
					|| class'X2TC_CoopOwnership'.static.IsHostOnlyUnit(UnitState))
				&& class'X2TC_CoopOwnership'.static.UnitCanAct(UnitState) && TacticalController.Visualizer_SelectUnit(UnitState))
			{
				HostPrevUnitID = UnitState.ObjectID;
				bHostPrevUnitCouldAct = true;
				if (LastHostSkippedUnitID != ActiveID)
				{
					LastHostSkippedUnitID = ActiveID;
					`log("Coop owners: host selection advanced off unit" @ ActiveID @ "to P1's unit" @ UnitState.ObjectID, , 'X2TC');
				}
				ActiveUnit = UnitState;
				ActiveID = UnitState.ObjectID;
				bCanAct = true;
				bIsGuestUnit = false;
				break;
			}
		}
	}

	HostPrevUnitID = ActiveID;
	bHostPrevUnitCouldAct = bCanAct;

	if (!bHostHasActions && bIsGuestUnit)
	{
		if (!bHostLocked)
		{
			bHostLocked = true;
			`log("Coop owners: host out of actions while viewing P2 unit" @ ActiveID @ "(read-only HUD kept)", , 'X2TC');
			class'X2TC_CoopOwnership'.static.LogSquadState("host out of actions");
		}
		WantedStatus = "Your partner has remaining actions.";
	}
	else
	{
		if (bHostLocked)
		{
			UnlockHost("P1 can act or P1 unit selected");
		}
		WantedStatus = bIsGuestUnit ? "Viewing partner's soldier (view-only)." : (bGuestReady ? "Partner is ready to end the turn" : "");
	}

	if (WantedStatus != HostInspectionStatus)
	{
		HostInspectionStatus = WantedStatus;
		class'X2TC_CoopTurnUI'.static.SetStatusText(WantedStatus);
	}
}

// True if any P1-owned soldier or host-only unit still has actions this turn.
static function bool HostHasActionableUnit()
{
	local XComGameState_Unit UnitState;

	foreach `XCOMHISTORY.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (((class'X2TC_CoopOwnership'.static.IsOwnableSoldier(UnitState)
				&& class'X2TC_CoopOwnership'.static.GetOwner(UnitState) == class'X2TC_CoopOwnership'.const.OWNER_HOST)
				|| class'X2TC_CoopOwnership'.static.IsHostOnlyUnit(UnitState))
			&& class'X2TC_CoopOwnership'.static.UnitCanAct(UnitState))
		{
			return true;
		}
	}
	return false;
}

// True when a co-op session is on XCOM's turn with ownership enabled and the local
// player currently has a soldier owned by the other player selected (read-only view).
static function bool IsInspectingOtherSoldier()
{
	local X2TC_CoopSession Session;
	local XComTacticalController TacticalController;
	local XComGameState_Unit ActiveUnit;
	local X2TC_CoopReplayMgr Follower;
	local int OwnerValue;

	Session = FindSession();
	if (Session == none || !Session.IsActive() || Session.bMissionEnded || !Session.OwnershipOn())
	{
		return false;
	}
	if (Session.Role == eCoopRole_Host && !Session.bGuestFollowing)
	{
		return false;
	}
	if (Session.Role == eCoopRole_Guest)
	{
		Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
		if (Follower == none || !Follower.bInputPhase)
		{
			return false;
		}
	}
	if (Session.CurrentTurnTeam() != eTeam_XCom)
	{
		return false;
	}
	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none)
	{
		return false;
	}
	ActiveUnit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
	if (ActiveUnit == none || ActiveUnit.GetTeam() != eTeam_XCom || ActiveUnit.GetMyTemplate() == none || ActiveUnit.GetMyTemplate().bIsCosmetic)
	{
		return false;
	}
	OwnerValue = class'X2TC_CoopOwnership'.static.GetOwner(ActiveUnit);
	if (Session.Role == eCoopRole_Host)
	{
		return OwnerValue == class'X2TC_CoopOwnership'.const.OWNER_GUEST;
	}
	if (Session.Role == eCoopRole_Guest)
	{
		return OwnerValue != class'X2TC_CoopOwnership'.const.OWNER_GUEST;
	}
	return false;
}

// Called every frame from X2TC_CoopVisualWatcher.Tick while a co-op session is active.
// Keeps the other player's unit read-only while letting the player inspect greyed-out
// abilities and tooltips: hides the movement path, marks ability icons unavailable, and
// cancels any targeting state if opened.
static function UpdateReadOnlyInspectionUI()
{
	local X2TC_CoopSession Session;
	local XComTacticalController TacticalController;
	local XComWorldData WorldData;
	local XComPresentationLayer Pres;
	local UITacticalHUD HUD;
	local UITacticalHUD_AbilityContainer AbilityHUD;
	local int i;

	Session = FindSession();
	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	WorldData = class'XComWorldData'.static.GetWorldData();
	Pres = `PRES;

	if (!IsInspectingOtherSoldier())
	{
		if (Session != none && Session.bReadOnlyBordersHidden)
		{
			Session.bReadOnlyBordersHidden = false;
			if (Session.IsActive() && !Session.bMissionEnded && Session.CurrentTurnTeam() == eTeam_XCom
				&& TacticalController != none && TacticalController.PlayerInput != none
				&& TacticalController.PlayerInput.IsInState('ActiveUnit_Moving'))
			{
				if (WorldData != none && WorldData.Volume != none)
				{
					WorldData.Volume.BorderComponent.SetUIHidden(false);
					WorldData.Volume.BorderComponentDashing.SetUIHidden(false);
				}
				if (Pres != none)
				{
					if (Pres.GetLevelBorderMgr() != none)
					{
						Pres.GetLevelBorderMgr().ShowBorder(true);
					}
					if (Pres.GetActionIconMgr() != none)
					{
						Pres.GetActionIconMgr().ShowIcons(true);
					}
				}
			}
		}
		return;
	}
	if (TacticalController != none && TacticalController.m_kPathingPawn != none)
	{
		if (!TacticalController.m_kPathingPawn.bHidden)
		{
			TacticalController.m_kPathingPawn.SetVisible(false);
		}
	}
	if (WorldData != none && WorldData.Volume != none)
	{
		WorldData.Volume.BorderComponent.SetUIHidden(true);
		WorldData.Volume.BorderComponentDashing.SetUIHidden(true);
	}
	if (Pres != none)
	{
		if (Pres.GetLevelBorderMgr() != none)
		{
			Pres.GetLevelBorderMgr().ShowBorder(false);
		}
		if (Pres.GetActionIconMgr() != none)
		{
			Pres.GetActionIconMgr().ShowIcons(false);
		}
	}
	if (Session != none)
	{
		Session.bReadOnlyBordersHidden = true;
	}
	if (Pres == none)
	{
		return;
	}
	HUD = Pres.GetTacticalHUD();
	if (HUD == none)
	{
		return;
	}
	AbilityHUD = HUD.m_kAbilityHUD;
	if (AbilityHUD == none)
	{
		return;
	}
	if (AbilityHUD.TargetingMethod != none || HUD.IsMenuRaised())
	{
		HUD.CancelTargetingAction();
	}
	for (i = 0; i < AbilityHUD.m_arrAbilities.Length; i++)
	{
		AbilityHUD.m_arrAbilities[i].AvailableCode = 'AA_NotPlayerTurn';
	}
	for (i = 0; i < AbilityHUD.m_arrUIAbilities.Length; i++)
	{
		if (AbilityHUD.m_arrUIAbilities[i] != none)
		{
			if (AbilityHUD.m_arrUIAbilities[i].IsAvailable)
			{
				AbilityHUD.m_arrUIAbilities[i].SetAvailable(false);
			}
			if (AbilityHUD.m_arrUIAbilities[i].bIsShiney)
			{
				AbilityHUD.m_arrUIAbilities[i].HideShine();
			}
		}
	}
}

// Host: true while Tab and H are the co-op cycling keys on the host.
function bool HostOwnsCycleKeys()
{
	return Role == eCoopRole_Host && bGuestFollowing && !bMissionEnded && OwnershipOn()
		&& CurrentTurnTeam() == eTeam_XCom;
}

// Host: Tab (Direction 1) and H (-1) cycle only through the host's own soldiers that
// can act (the game's own Tab landed on the partner's, then was pushed back). True if the key belongs to us now (ownership on, XCOM's turn, not locked).
function bool HostCycleOwnSoldier(int Direction)
{
	local XComTacticalController TacticalController;
	local array<XComGameState_Unit> Squad, Own;
	local XComGameState_Unit UnitState;
	local int i, Start, Index, ActiveID;

	if (!HostOwnsCycleKeys())
	{
		return false;
	}
	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none)
	{
		return false;
	}
	class'X2TC_CoopOwnership'.static.GetSquad(Squad);
	for (i = 0; i < Squad.Length; i++)
	{
		if (class'X2TC_CoopOwnership'.static.UnitCanAct(Squad[i])
			&& class'X2TC_CoopOwnership'.static.GetOwner(Squad[i]) == class'X2TC_CoopOwnership'.const.OWNER_HOST)
		{
			Own.AddItem(Squad[i]);
		}
	}
	// VIPs, civilians and other non-soldiers the host controls, after its soldiers.
	foreach `XCOMHISTORY.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (class'X2TC_CoopOwnership'.static.IsHostOnlyUnit(UnitState) && class'X2TC_CoopOwnership'.static.UnitCanAct(UnitState))
		{
			Own.AddItem(UnitState);
		}
	}
	if (Own.Length == 0)
	{
		return true; // nothing of the host's can act; keep the key from the game
	}
	ActiveID = TacticalController.GetActiveUnitStateRef().ObjectID;
	Start = 0;
	for (i = 0; i < Own.Length; i++)
	{
		if (Own[i].ObjectID == ActiveID)
		{
			Start = i + Direction;
			break;
		}
	}
	for (i = 0; i < Own.Length; i++)
	{
		Index = ((Start + i * Direction) % Own.Length + Own.Length) % Own.Length;
		if (TacticalController.Visualizer_SelectUnit(Own[Index]))
		{
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop owners: host cycled to its unit" @ Own[Index].ObjectID @ "(direction" @ Direction $ ")", , 'X2TC');
			return true;
		}
	}
	return true;
}

// Host: give the input back (only during XCOM's turn; at other times the game
// sets the input state itself at the next turn).
function UnlockHost(string Why)
{
	local XComTacticalController TacticalController;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none)
	{
		return;
	}
	bHostLocked = false;
	if (TacticalController.GetInputState() == 'Multiplayer_Inactive')
	{
		TacticalController.SetInputState('ActiveUnit_Moving');
	}
	`log("Coop owners: host input unlocked (" $ Why $ "; input state" @ TacticalController.GetInputState() $ ")", , 'X2TC');
	HostInspectionStatus = "";
	class'X2TC_CoopTurnUI'.static.SetStatusText("");
}

// Guest, five times a second: hide the banner when the partner's action is done,
// and show NO SOLDIERS ASSIGNED while the guest has none to control.
function GuestTurnUI()
{
	local string WantedStatus;

	RestoreHackMeterPath(); // 0.9.9: InitiateHack has finished by now
	// 0.9.10: the check otherwise runs only after a replay step; a result already replayed
	// when the screen opened waited for the next update (as long as 30 s).
	if (HeldHackScreen != none && !bHeldHackResultSeen)
	{
		CheckHeldHackResult();
	}
	MaybeReleaseHeldHack(); // the hold's time limit
	TickHackNudge();
	MaybeHideBanner();
	UpdateBanner();
	// The refusal message goes after REFUSAL_SECONDS.
	if (RefusalShownTime > 0)
	{
		if (class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds - RefusalShownTime <= REFUSAL_SECONDS)
		{
			return;
		}
		RefusalShownTime = 0;
	}
	if (class'X2TC_CoopSession'.static.IsInspectingOtherSoldier())
	{
		WantedStatus = "Viewing partner's soldier (view-only).";
	}
	else if (bReadySent)
	{
		WantedStatus = "Waiting for the host to end the turn";
	}
	else
	{
		WantedStatus = "";
	}
	if (WantedStatus != GuestInspectionStatus)
	{
		GuestInspectionStatus = WantedStatus;
		class'X2TC_CoopTurnUI'.static.SetStatusText(WantedStatus);
	}
}

// Guest: the host refused an action; say so in the status line for a few seconds.
function ShowRefusal(string Reason)
{
	local string Text;

	if (InStr(Reason, "belongs to P1") != -1)
	{
		Text = "Refused: that soldier belongs to the host";
	}
	else if (InStr(Reason, "not XCOM's turn") != -1)
	{
		Text = "Refused: it isn't XCOM's turn";
	}
	else if (InStr(Reason, "busy") != -1 || InStr(Reason, "still waiting") != -1)
	{
		Text = "Refused: the host was busy; try again";
	}
	else
	{
		Text = "Refused by the host:" @ Reason;
	}
	RefusalShownTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	GuestInspectionStatus = "";
	class'X2TC_CoopTurnUI'.static.SetStatusText(Text);
}

// Both: show the FRIENDLY ACTION banner.
function ShowBanner(string Why)
{
	BannerShownTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	if (!bBannerShown)
	{
		bBannerShown = true;
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop UI: FRIENDLY ACTION (" $ Why $ ")", , 'X2TC');
	}
	UpdateBanner();
}

// Both: the one banner on screen. FRIENDLY ACTION first; otherwise, on the guest during
// XCOM's input phase with no soldier it may control, NO SOLDIERS ASSIGNED; otherwise
// none. Changes the overlay only when the wanted text changes.
// The "out of moves" banner waits until the player's last action has played (the
// visualizer is idle); otherwise it came up during that action, as soon as its action
// points hit 0. Fix switch: "Partner screen: banners wait for the last action".
function bool LastActionStillPlaying()
{
	return class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_BANNER_IDLE)
		&& class'XComGameStateVisualizationMgr'.static.VisualizerBusy();
}

function UpdateBanner()
{
	local X2TC_CoopReplayMgr Follower;
	local string Wanted;

	if (bMissionEnded)
	{
		Wanted = ""; // no co-op banner after the battle
	}
	else if (bBannerShown)
	{
		Wanted = class'X2TC_CoopTurnUI'.const.FRIENDLY_TEXT;
	}
	else if (Role == eCoopRole_Host && bGuestFollowing && OwnershipOn() && CurrentTurnTeam() == eTeam_XCom
		&& !class'X2TC_CoopOwnership'.static.PlayerHasActions(class'X2TC_CoopOwnership'.const.OWNER_HOST)
		&& !LastActionStillPlaying())
	{
		// A player out of moves keeps the banner until its soldiers
		// have actions again (a new turn, or e.g. Teamwork).
		Wanted = class'X2TC_CoopTurnUI'.const.FRIENDLY_TEXT;
	}
	else if (Role == eCoopRole_Guest)
	{
		Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
		if (Follower != none && Follower.bInputPhase && !Follower.bBehind)
		{
			if (!Follower.HasControllableSoldier())
			{
				// Only once the animations have finished (otherwise it showed while the
				// alien turn still played on this screen).
				if (!LastActionStillPlaying())
				{
					Wanted = class'X2TC_CoopTurnUI'.const.NO_SOLDIERS_TEXT;
				}
			}
			else if (OwnershipOn() && !class'X2TC_CoopOwnership'.static.PlayerHasActions(class'X2TC_CoopOwnership'.const.OWNER_GUEST)
				&& !LastActionStillPlaying())
			{
				// The guest out of moves, as on the host.
				Wanted = class'X2TC_CoopTurnUI'.const.FRIENDLY_TEXT;
			}
		}
	}
	if (Wanted == ShownBannerText)
	{
		return;
	}
	ShownBannerText = Wanted;
	if (Wanted == "")
	{
		class'X2TC_CoopTurnUI'.static.HideBanner();
	}
	else
	{
		class'X2TC_CoopTurnUI'.static.ShowBanner(Wanted);
	}
}

// Both: hide it once it has shown long enough and nothing is animating (on the guest,
// also once its replay has caught up).
function MaybeHideBanner()
{
	local X2TC_CoopReplayMgr Follower;

	if (!bBannerShown)
	{
		return;
	}
	if (class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds - BannerShownTime < BANNER_MIN_SECONDS
		|| class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
	{
		return;
	}
	if (Role == eCoopRole_Guest)
	{
		Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
		if (Follower != none && Follower.bBehind)
		{
			return;
		}
	}
	bBannerShown = false;
	UpdateBanner();
}

// Host: our END TURN button and Backspace come here. Asks first while the
// guest's soldiers can still act and the guest isn't ready; otherwise ends the turn the
// way the HUD's own icon does (XComTacticalController.PerformEndTurn L1350).
function HostEndTurnRequested(string Source)
{
	local XComPlayerController PC;
	local TDialogueBoxData DialogData;

	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (PC == none)
	{
		return;
	}
	if (!HostShouldAskBeforeEndTurn())
	{
		`log("Coop turn: host ends XCOM's turn (" $ Source $ ", partner ready=" $ bGuestReady $ ")", , 'X2TC');
		XComTacticalController(PC).PerformEndTurn(ePlayerEndTurnType_PlayerInput);
		return;
	}
	`log("Coop turn: host End Turn (" $ Source $ ") while the partner's soldiers can act; asking", , 'X2TC');
	DialogData.eType = eDialog_Normal;
	DialogData.strTitle = "CO-OP: END TURN?";
	DialogData.strText = "Your partner's soldiers can still act. End the turn anyway?";
	DialogData.strAccept = "End turn";
	DialogData.strCancel = "Cancel";
	DialogData.fnCallback = OnEndTurnDialog;
	PC.Pres.UIRaiseDialog(DialogData);
}

function OnEndTurnDialog(name eAction)
{
	local XComTacticalController TacticalController;

	if (eAction != 'eUIAction_Accept')
	{
		`log("Coop turn: host chose not to end the turn", , 'X2TC');
		return;
	}
	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController != none)
	{
		`log("Coop turn: host ends XCOM's turn anyway (the partner's soldiers could still act)", , 'X2TC');
		TacticalController.PerformEndTurn(ePlayerEndTurnType_PlayerInput);
	}
}

// Host: a further guest action clears "ready".
function ClearGuestReady(string Why)
{
	if (!bGuestReady)
	{
		return;
	}
	bGuestReady = false;
	`log("Coop turn: the partner's \"ready\" is cleared (" $ Why $ ")", , 'X2TC');
	HostInspectionStatus = "";
	class'X2TC_CoopTurnUI'.static.SetStatusText("");
}

// Guest: its own action clears its "ready" (the host clears its copy when the
// action arrives).
function ClearReadySent()
{
	if (!bReadySent)
	{
		return;
	}
	bReadySent = false;
	`log("Coop turn: guest acted again; no longer ready to end the turn", , 'X2TC');
	GuestInspectionStatus = "";
	class'X2TC_CoopTurnUI'.static.SetStatusText("");
}

// Guest: its END TURN button: tell the host it's ready; it ends nothing.
function GuestEndTurnPressed()
{
	local array<byte> NoParams;

	if (Role != eCoopRole_Guest)
	{
		return;
	}
	if (!GuestCanSignalReady())
	{
		`log("Coop turn: guest END TURN ignored (not XCOM's input phase)", , 'X2TC');
		return;
	}
	NoParams.Length = 0;
	if (bPartnerMayEndTurn)
	{
		// Squad screen setting: the partner ends XCOM's turn itself.
		SendCoopCommand(CMD_GUEST_END_TURN, NoParams);
		`log("Coop turn: guest asked the host to end XCOM's turn (Partner may end the turn is on)", , 'X2TC');
		return;
	}
	SendCoopCommand(CMD_GUEST_READY, NoParams);
	bReadySent = true;
	`log("Coop turn: guest is ready to end the turn (told the host)", , 'X2TC');
	GuestInspectionStatus = "Waiting for the host to end the turn";
	class'X2TC_CoopTurnUI'.static.SetStatusText("Waiting for the host to end the turn");
}

// Guest: the follower's XCOM input phase began or ended; "ready" is per turn.
function OnGuestInputPhase(bool bBegins)
{
	bReadySent = false;
	GuestInspectionStatus = "";
	class'X2TC_CoopTurnUI'.static.SetStatusText("");
}

// ---- Co-op squad screen ----

function bool IsHost()
{
	return Role == eCoopRole_Host;
}

// Owners count only while the host's "Soldier ownership" setting is on.
// 0.9.8: on the host, only while a partner follows. After the partner leaves, the host
// controls every soldier (otherwise its input stayed locked behind FRIENDLY ACTION).
function bool OwnershipOn()
{
	return bOwnershipOn && (Role != eCoopRole_Host || bGuestFollowing);
}

// The host always edits; the guest only with "Partner may edit".
function bool CanEdit()
{
	return Role == eCoopRole_Host || (Role == eCoopRole_Guest && bPartnerMayEdit);
}

function bool GetSetting(int Index)
{
	switch (Index)
	{
		case SETTING_OWNERSHIP: return bOwnershipOn;
		case SETTING_PARTNER_END_TURN: return bPartnerMayEndTurn;
		case SETTING_PARTNER_EDIT: return bPartnerMayEdit;
	}
	return false;
}

function string SettingsText()
{
	return "ownership=" $ bOwnershipOn @ "partner may end turn=" $ bPartnerMayEndTurn @ "partner may edit=" $ bPartnerMayEdit;
}

// The squad screen's owner change. Host: queued and applied when idle. Guest: sent to the
// host when it may edit.
function RequestOwner(int UnitID, int Owner, string Who)
{
	local array<byte> Params;

	if (Role == eCoopRole_Guest)
	{
		if (!bPartnerMayEdit)
		{
			return;
		}
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(UnitID, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Owner, Params);
		SendCoopCommand(CMD_SET_OWNER, Params);
		`log("Coop owners: asked the host to give unit" @ UnitID @ "to" @ class'X2TC_CoopOwnership'.static.OwnerText(Owner), , 'X2TC');
		return;
	}
	if (Role != eCoopRole_Host)
	{
		return;
	}
	`log("Coop owners: change requested by" @ Who $ ": unit" @ UnitID @ "->" @ class'X2TC_CoopOwnership'.static.OwnerText(Owner), , 'X2TC');
	PendingOwnerUnitIDs.AddItem(UnitID);
	PendingOwnerValues.AddItem(Owner);
	HostApplyPendingOwners();
}

// Host: soldiers remembered as the partner's in earlier missions of this campaign go back
// to the partner. Everyone else stays the host's.
function HostRecallOwners()
{
	local array<XComGameState_Unit> Squad;
	local int i, Remembered;

	class'X2TC_CoopOwnerMemory'.static.UseCampaign(); // 1.0.10: newest campaign last, last 3 kept
	class'X2TC_CoopOwnerMemory'.static.LogSummary();
	class'X2TC_CoopOwnership'.static.GetSquad(Squad);
	for (i = 0; i < Squad.Length; i++)
	{
		Remembered = class'X2TC_CoopOwnerMemory'.static.Recall(Squad[i].ObjectID);
		if (Remembered == class'X2TC_CoopOwnership'.const.OWNER_GUEST
			&& class'X2TC_CoopOwnership'.static.GetOwner(Squad[i]) != Remembered)
		{
			RequestOwner(Squad[i].ObjectID, Remembered, "memory");
		}
	}
}

// Host: applies queued owner changes once nothing is building or animating (owners may
// change mid-turn, but only while nothing acts).
function HostApplyPendingOwners()
{
	local X2TacticalGameRuleset Rules;

	Rules = `TACTICALRULES;
	if (Rules == none || Rules.BuildingLatentGameState || class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
	{
		return;
	}
	while (PendingOwnerUnitIDs.Length > 0)
	{
		if (class'X2TC_CoopOwnership'.static.SetOwner(PendingOwnerUnitIDs[0], PendingOwnerValues[0]))
		{
			// Kept for later missions of this campaign, outside the save.
			class'X2TC_CoopOwnerMemory'.static.Remember(PendingOwnerUnitIDs[0], PendingOwnerValues[0]);
		}
		PendingOwnerUnitIDs.Remove(0, 1);
		PendingOwnerValues.Remove(0, 1);
	}
	RefreshSquadScreen();
	if (bGuestFollowing)
	{
		HostMaybeSendPartial(`XCOMNETMANAGER);
	}
}

// The squad screen's checkbox change. Host: applied and sent. Guest: sent to the host
// when it may edit.
function RequestSetting(int Index, bool bValue, string Who)
{
	local array<byte> Params;

	if (Role == eCoopRole_Guest)
	{
		if (!bPartnerMayEdit)
		{
			return;
		}
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Index, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(bValue ? 1 : 0, Params);
		SendCoopCommand(CMD_SET_SETTING, Params);
		`log("Coop settings: asked the host to set" @ Index @ "to" @ bValue, , 'X2TC');
		return;
	}
	if (Role != eCoopRole_Host)
	{
		return;
	}
	if (Who == "partner" && Index == SETTING_PARTNER_EDIT)
	{
		`log("Coop settings: refused: only the host changes setting" @ Index, , 'X2TC');
		SendSettings();
		return;
	}
	switch (Index)
	{
		case SETTING_OWNERSHIP: bOwnershipOn = bValue; break;
		case SETTING_PARTNER_END_TURN: bPartnerMayEndTurn = bValue; break;
		case SETTING_PARTNER_EDIT: bPartnerMayEdit = bValue; break;
		default: return;
	}
	`log("Coop settings: changed by" @ Who $ ":" @ SettingsText(), , 'X2TC');
	SendSettings();
	RefreshSquadScreen();
}

// Host: the settings to the guest (when it follows; after each change).
function SendSettings()
{
	local array<byte> Params;

	if (Role != eCoopRole_Host || !bGuestFollowing)
	{
		return;
	}
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(bOwnershipOn ? 1 : 0, Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(bPartnerMayEndTurn ? 1 : 0, Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(bPartnerMayEdit ? 1 : 0, Params);
	SendCoopCommand(CMD_SETTINGS, Params);
	`log("Coop settings: sent to the partner:" @ SettingsText(), , 'X2TC');
}

// Host: the guest's END TURN with "Partner may end the turn" on (no question).
function HostEndTurnForPartner()
{
	local XComTacticalController TacticalController;

	if (!bPartnerMayEndTurn || CurrentTurnTeam() != eTeam_XCom)
	{
		`log("Coop turn: the partner's End Turn refused (allowed=" $ bPartnerMayEndTurn $ "," @ CurrentTurnText() $ ")", , 'X2TC');
		return;
	}
	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController != none)
	{
		`log("Coop turn: the partner ends XCOM's turn", , 'X2TC');
		TacticalController.PerformEndTurn(ePlayerEndTurnType_PlayerInput);
	}
}

// Both: redraw an open squad screen (owners or settings changed).
function RefreshSquadScreen()
{
	local X2TC_CoopSquadScreen SquadScreen;

	SquadScreen = class'X2TC_CoopSquadScreen'.static.FindOpen();
	if (SquadScreen != none)
	{
		SquadScreen.RefreshRows();
	}
}

// Guest: its END TURN button only makes sense during its input phase.
function bool GuestCanSignalReady()
{
	local X2TC_CoopReplayMgr Follower;

	Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
	return Follower != none && Follower.bInputPhase;
}

// Timer function, once a second: logs connection state changes; on the guest, retries
// the connection and sends pings until a pong arrives.
function Poll()
{
	local XComGameStateNetworkManager NetworkMgr;
	local bool bServer, bClient, bAttempt;
	local int NumConnections;

	if (DroppedMoveUnitID > 0)
	{
		ClearMovingMark(DroppedMoveUnitID); // 0.9.8
		DroppedMoveUnitID = 0;
	}

	NetworkMgr = `XCOMNETMANAGER;
	if (NetworkMgr == none)
	{
		return;
	}

	LogHitch();
	LogEngineMultiplayerChange("poll");

	bServer = NetworkMgr.HasServerConnection();
	bClient = NetworkMgr.HasClientConnection();
	NumConnections = NetworkMgr.Connections.Length;

	if (bServer != bLastServer || bClient != bLastClient || NumConnections != LastConnections)
	{
		bLastServer = bServer;
		bLastClient = bClient;
		LastConnections = NumConnections;
		`log("Coop" @ RoleName() $ ": state server=" $ bServer @ "client=" $ bClient @ "connections=" $ NumConnections @ "at" @ Seconds $ "s", , 'X2TC');
	}

	// 1.0.2: a connection closed since the last poll (OnConnectionClosed).
	if (Role == eCoopRole_Host && bHostClosePending)
	{
		HostCheckClosedConnection(NumConnections);
	}
	// 1.0.2: the guest lost the host; drop its own connection now (FIX_DROP_LINK).
	if (Role == eCoopRole_Guest && bGuestDropPending)
	{
		bGuestDropPending = false;
		bClosingOnPurpose = true;
		NetworkMgr.Disconnect();
		`log("Coop guest: disconnected at once (host lost; the dialog no longer keeps the connection)", , 'X2TC');
	}

	// Host: log player-turn starts and send new frames to a following guest.
	if (Role == eCoopRole_Host && bGuestFollowing)
	{
		HostScanTurns();
		// The objects check on the host too, at each XCOM turn (objective hacks:
		// compare with the partner's lines).
		if (CurrentTurnTeam() != HostLastTurnTeam)
		{
			HostLastTurnTeam = CurrentTurnTeam();
			if (HostLastTurnTeam == eTeam_XCom)
			{
				HostObjectChecks++;
				class'X2TC_CoopObjectLink'.static.CheckObjects("host, XCOM turn" @ HostObjectChecks, HostObjectChecks == 1);
			}
		}
		if (bMovePending)
		{
			TryApplyGuestMove();
		}
		if (bAbilityPending)
		{
			TryApplyGuestAbility();
		}
		// 0.9.11: a hacked or mind-controlled unit the game left in its old AI group.
		if (!bMissionEnded)
		{
			class'X2TC_CoopMindControlGroup'.static.FixOne(CurrentTurnTeam());
		}
		HostMaybeSendPartial(NetworkMgr);
	}
	// Close the session once the mission is over (also if the guest left).
	if (Role == eCoopRole_Host && bMissionEnded)
	{
		HostCheckMissionEnd();
	}

	// Guest: the history may only grow through the host's histories. Growth
	// without one would mean an action was applied on the guest itself.
	if (Role == eCoopRole_Guest && bFollowerInstalled && GuestExpectedFrames > 0
		&& `XCOMHISTORY.GetNumGameStates() != GuestExpectedFrames
		&& `XCOMHISTORY.GetNumGameStates() != GuestLastWarnedFrames)
	{
		GuestLastWarnedFrames = `XCOMHISTORY.GetNumGameStates();
		`log("Coop guest: WARNING: history frames=" $ GuestLastWarnedFrames @ "but the host's last history had" @ GuestExpectedFrames $ ": changed on the guest itself", , 'X2TC');
	}

	// After the mission map is open, the guest only logs state changes.
	if (Role == eCoopRole_Guest && !bLoadingMission)
	{
		if (NumConnections == 0)
		{
			// Not connected yet: ask again every few seconds, as the shell does once for
			// Steam clients (XComShellPresentationLayer.uc L1173-1197).
			if (ConnectAttempts < CONNECT_MAX_ATTEMPTS && Seconds - LastAttemptSecond >= CONNECT_RETRY_SECONDS)
			{
				ConnectAttempts++;
				LastAttemptSecond = Seconds;
				bAttempt = NetworkMgr.ForceConnectionAttempt();
				`log("Coop guest: connection attempt" @ ConnectAttempts @ "of" @ CONNECT_MAX_ATTEMPTS $ ", sent=" $ bAttempt, , 'X2TC');
				class'X2TC_CoopStatus'.static.Show("connecting (attempt" @ ConnectAttempts @ "of" @ CONNECT_MAX_ATTEMPTS $ ")...");
				if (ConnectAttempts == CONNECT_MAX_ATTEMPTS)
				{
					`log("Coop guest: last connection attempt sent; no more retries", , 'X2TC');
				}
			}
			// Give up a while after the last attempt, so JOIN works again (a mistyped
			// address shouldn't need a restart).
			else if (ConnectAttempts >= CONNECT_MAX_ATTEMPTS && !bConnectedLogged
				&& Seconds - LastAttemptSecond >= CONNECT_RETRY_SECONDS)
			{
				CancelGuestConnect("no answer after" @ ConnectAttempts @ "attempts");
				ShowGuestMessage("CO-OP: COULDN'T CONNECT", "No answer from the host after" @ CONNECT_MAX_ATTEMPTS @ "tries. Check the address and that the host clicked CO-OP: HOST BY IP, then click CO-OP: JOIN BY IP again.");
				return;
			}
		}
		else
		{
			if (!bConnectedLogged)
			{
				bConnectedLogged = true;
				`log("Coop guest: connected (connections=" $ NumConnections @ "at" @ Seconds $ "s)", , 'X2TC');
			}
			if (!bPongReceived && PingsSent < PING_MAX && Seconds - LastPingSecond >= PING_RETRY_SECONDS)
			{
				SendPing(NetworkMgr);
			}
			if (bWaitingForContent && !bContentCheckDone && !bVersionMismatch
				&& Seconds - ContentWaitStartSecond >= CONTENT_TIMEOUT_SECONDS)
			{
				OnContentCheckTimeout();
				if (Role == eCoopRole_None)
				{
					return;
				}
			}
		}
	}
	if (Role == eCoopRole_Host && bWaitingForContent && !bContentCheckDone && !bVersionMismatch
		&& Seconds - ContentWaitStartSecond >= CONTENT_TIMEOUT_SECONDS)
	{
		OnContentCheckTimeout();
	}

	// The partner's time pings (clock offset for the lag lines).
	if (Role == eCoopRole_Guest && bFollowerInstalled && NumConnections > 0)
	{
		GetLag().GuestMaybeTimePing(Seconds);
	}

	// The hack probe, once a second while a mission is shared.
	if ((Role == eCoopRole_Host && bGuestFollowing) || (Role == eCoopRole_Guest && bFollowerInstalled))
	{
		ProbeHackNow();
		CheckHackBusy(); // 0.9.9
	}

	Seconds++;
}

// The lag lines' object (X2TC_CoopLagLog), made on first use.
function X2TC_CoopLagLog GetLag()
{
	if (Lag == none)
	{
		Lag = new class'X2TC_CoopLagLog';
	}
	return Lag;
}

// From the visual watcher's tick: the partner samples its screen (X2TC_CoopLagLog),
// which drives catch-up and skip-ahead.
function LagTick()
{
	if (Role == eCoopRole_Guest && bFollowerInstalled)
	{
		GetLag().GuestTick();
	}
}

// The hack probe (X2TC_CoopObjectLink.ProbeHack): the selected XCOM unit against nearby
// must-hack objects, on both PCs, from the poll. Only with Verbose log on.
function ProbeHackNow()
{
	local XComTacticalController TacticalController;
	local XComGameState_Unit UnitState;

	if (!class'X2TC_CoopFixes'.static.Verbose())
	{
		return;
	}
	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none)
	{
		return;
	}
	UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
	if (UnitState == none || UnitState.GetTeam() != eTeam_XCom)
	{
		return;
	}
	class'X2TC_CoopObjectLink'.static.ProbeHack(UnitState, RoleName(), LastHackProbe);
	class'X2TC_CoopShotProbe'.static.Probe(RoleName(), LastShotProbe);
}

// The partner is still on the main menu with a JOIN started (connecting, or
// connected but not yet loading the mission).
function bool IsGuestConnecting()
{
	return Role == eCoopRole_Guest && !bLoadingMission && !bFollowerInstalled;
}

// show CONNECTING (CANCEL) so a join can be stopped -- Kc
// Drops a JOIN that hasn't reached the mission, so JOIN works again without a restart.
function CancelGuestConnect(string Why)
{
	`log("Coop guest: connecting cancelled (" $ Why $ "); attempts" @ ConnectAttempts $ ", connected=" $ bConnectedLogged, , 'X2TC');
	TearDown("connect cancelled", false);
	ConnectAttempts = 0;
	class'X2TC_CoopListener'.static.SetJoinLabel(false);
}

// 1.0.4: single choke point for every SendRemoteCommand call. Logs byte size when
// Verbose is on, and refuses to send if over MAX_REMOTE_COMMAND_BYTES so one remote
// command never overflows an XCom channel bunch (e.g. >41 mods in one ping).
static function bool SendCoopCommand(string Command, array<byte> Params, optional XComGameStateNetworkManager NetworkMgr)
{
	if (NetworkMgr == none)
	{
		NetworkMgr = `XCOMNETMANAGER;
	}
	if (NetworkMgr == none)
	{
		`log("Coop net: REFUSED to send" @ Command $ ": no network manager", , 'X2TC');
		return false;
	}
	if (Params.Length > MAX_REMOTE_COMMAND_BYTES)
	{
		`log("Coop net: REFUSED to send" @ Command $ ":" @ Params.Length @ "param bytes exceeds single-bunch cap of" @ MAX_REMOTE_COMMAND_BYTES, , 'X2TC');
		return false;
	}
	if (class'X2TC_CoopFixes'.static.Verbose())
	{
		`log("Coop net: sending" @ Command @ "(" $ Params.Length @ "param bytes)", , 'X2TC');
	}
	NetworkMgr.SendRemoteCommand(Command, Params);
	return true;
}

function SendPing(XComGameStateNetworkManager NetworkMgr)
{
	local array<byte> Params;
	local string LocalList;
	local int TotalParts;

	PingsSent++;
	LastPingSecond = Seconds;
	LocalList = ContentList();
	TotalParts = ContentPartCount(LocalList);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(PingsSent, Params);
	// Version stays first so an older 1.0.3 host/guest still reads it and shows the version-mismatch dialog.
	class'XComGameStateNetworkManager'.static.AddCommandParam_String(ModVersion(), Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(TotalParts, Params);
	SendCoopCommand(CMD_PING, Params, NetworkMgr);
	`log("Coop guest: ping" @ PingsSent @ "sent (version" @ ModVersion() $ ", content parts" @ TotalParts $ ", chars" @ Len(LocalList) $ ")", , 'X2TC');
}

function OnRemoteCommand(string Command, array<byte> RawParams)
{
	local XComGameStateNetworkManager NetworkMgr;
	local array<byte> Params, Reply;
	local int Number, HostPartCount, OtherPartCount, TargetUnitID;
	local string OtherVersion, Reason;

	// The lag lines' commands (X2TC_CoopLagLog).
	if (Command == class'X2TC_CoopLagLog'.const.CMD_TIME_PING)
	{
		if (Role == eCoopRole_Host)
		{
			GetLag().HostAnswerTimePing(RawParams);
		}
		return;
	}
	if (Command == class'X2TC_CoopLagLog'.const.CMD_TIME_PONG)
	{
		if (Role == eCoopRole_Guest)
		{
			GetLag().GuestOnTimePong(RawParams);
		}
		return;
	}
	if (Command == class'X2TC_CoopLagLog'.const.CMD_UPDATE_INFO)
	{
		if (Role == eCoopRole_Guest)
		{
			GetLag().GuestUpdateInfo(RawParams);
		}
		return;
	}

	if (Command == CMD_GUEST_MOVE)
	{
		if (Role == eCoopRole_Host)
		{
			ReceiveGuestMove(RawParams);
		}
		return;
	}

	if (Command == CMD_GUEST_ABILITY)
	{
		if (Role == eCoopRole_Host)
		{
			ReceiveGuestAbility(RawParams);
		}
		return;
	}

	if (Command == CMD_SETTINGS)
	{
		if (Role == eCoopRole_Guest)
		{
			Params = RawParams;
			bOwnershipOn = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params) != 0;
			bPartnerMayEndTurn = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params) != 0;
			bPartnerMayEdit = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params) != 0;
			`log("Coop settings: from the host:" @ SettingsText(), , 'X2TC');
			class'X2TC_CoopTurnUI'.static.SetGuestEndTurnLabel(bPartnerMayEndTurn);
			if (bPartnerMayEndTurn && bReadySent)
			{
				ClearReadySent();
			}
			RefreshSquadScreen();
		}
		return;
	}

	if (Command == CMD_SET_OWNER || Command == CMD_SET_SETTING)
	{
		if (Role == eCoopRole_Host)
		{
			Params = RawParams;
			Number = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
			if (!bPartnerMayEdit)
			{
				`log("Coop settings: refused a change from the partner (Partner may edit is off)", , 'X2TC');
				SendSettings(); // puts the guest's screen back
				return;
			}
			if (Command == CMD_SET_OWNER)
			{
				RequestOwner(Number, class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params), "partner");
			}
			else
			{
				RequestSetting(Number, class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params) != 0, "partner");
			}
		}
		return;
	}

	if (Command == CMD_MISSION_END_SHOWN)
	{
		if (Role == eCoopRole_Host && bMissionEnded && MissionEndAckedSecond < 0)
		{
			MissionEndAckedSecond = Seconds;
			`log("Coop mission end (host): the guest shows \"mission over\"; closing in" @ MISSION_END_DISCONNECT_SECONDS $ "s", , 'X2TC');
		}
		return;
	}

	if (Command == CMD_HACK_CHOICE)
	{
		if (Role == eCoopRole_Host)
		{
			Params = RawParams;
			PendingHackOption = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
			PendingHackTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
			`log("Coop hack (host): the partner chose" @ HackOptionText(PendingHackOption) $ "; applying it on this PC's hidden hack screen", , 'X2TC');
			HostDriveHack();
		}
		return;
	}

	if (Command == CMD_GUEST_END_TURN)
	{
		if (Role == eCoopRole_Host)
		{
			HostEndTurnForPartner();
		}
		return;
	}

	if (Command == CMD_GUEST_READY)
	{
		if (Role == eCoopRole_Host)
		{
			bGuestReady = true;
			`log("Coop turn: the partner is ready to end the turn (" $ CurrentTurnText() $ ")", , 'X2TC');
			HostInspectionStatus = "Partner is ready to end the turn";
			class'X2TC_CoopTurnUI'.static.SetStatusText("Partner is ready to end the turn");
		}
		return;
	}

	if (Command == CMD_MOVE_RESULT)
	{
		Params = RawParams;
		Number = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		TargetUnitID = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		Reason = class'XComGameStateNetworkManager'.static.GetCommandParam_String(Params);
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop" @ RoleName() $ ": action result from the host:" @ (Number == 1 ? "applied" : "refused") $ "," @ Reason @ "(unit" @ TargetUnitID $ ", frames=" $ `XCOMHISTORY.GetNumGameStates() $ ")", , 'X2TC');
		if (Role == eCoopRole_Guest)
		{
			if (Number != 1)
			{
				// Refused: no frames or MoveEnd will arrive, so release this soldier right away.
				ClearGuestPendingUnit(TargetUnitID);
				ShowRefusal(Reason);
				LastOwnActionTime = 0; // 0.9.8: no frame will come; the next order may go
				ClearMovingMark(TargetUnitID > 0 ? TargetUnitID : LastGuestMoveUnitID);
			}
			else if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SIMULTANEOUS))
			{
				// Switch off: the pre-1.0.7 behaviour (release on the host's answer).
				ClearMovingMark(TargetUnitID > 0 ? TargetUnitID : LastGuestMoveUnitID);
			}
		}
		return;
	}

	if (Command == CMD_FOLLOWING)
	{
		Params = RawParams;
		Number = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		`log("Coop" @ RoleName() $ ": guest is following (its replay started at frame" @ Number $ ")", , 'X2TC');
		if (Role == eCoopRole_Host && !bGuestFollowing)
		{
			bGuestFollowing = true;
			class'X2TC_CoopStatus'.static.Show("partner joined", true);
			// Log the turn starts the guest will replay from the start state, to pair them.
			HostTurnScanFrame = Number - 1;
			HostScanTurns();
			// Squad screen: owners are the host's until changed; log them once,
			// and give the guest the settings.
			if (!bOwnersAssigned)
			{
				bOwnersAssigned = true;
				class'X2TC_CoopOwnership'.static.LogOwners();
			}
			SendSettings();
		}
		return;
	}

	if (Command == class'X2TC_CoopNarrativeSync'.const.CMD_NARRATIVE)
	{
		if (Role == eCoopRole_Guest)
		{
			GetNarrSync().ReceiveLines(RawParams);
		}
		return;
	}

	if (Command == CMD_HISTORY_RECEIVED)
	{
		Params = RawParams;
		Number = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		if (Role == eCoopRole_Host)
		{
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: partial history" @ PartialSends @ "acknowledged after" @ (Seconds - PartialSentSecond) $ "s; guest frames=" $ Number @ "sent frames=" $ PartialSentFrames @ "match=" $ (Number == PartialSentFrames), , 'X2TC');
			bPartialInFlight = false;
			GetLag().HostAcked(Number);
		}
		return;
	}

	if (Command == CMD_REQUEST_HISTORY)
	{
		`log("Coop" @ RoleName() $ ": history request received", , 'X2TC');
		if (Role == eCoopRole_Host)
		{
			SendHistoryToGuest();
		}
		return;
	}

	if (Command == CMD_CONTENT_PART)
	{
		ReceiveContentPart(RawParams);
		return;
	}

	if (Command != CMD_PING && Command != CMD_PONG)
	{
		return;
	}

	Params = RawParams;
	Number = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);

	// Both carry the sender's mod version first (empty from 1.0.0, string from 1.0.1+),
	// followed by the content piece count in 1.0.4+. Check version before reading the count.
	OtherVersion = class'XComGameStateNetworkManager'.static.GetCommandParam_String(Params);

	if (Command == CMD_PING)
	{
		if (Role != eCoopRole_Host)
		{
			return;
		}
		NetworkMgr = `XCOMNETMANAGER;
		if (!bHostHandshakeStarted || Number == 1)
		{
			ResetContentState();
			bHostHandshakeStarted = true;
		}
		bVersionMismatch = (OtherVersion != ModVersion());
		HostPartCount = bVersionMismatch ? 0 : ContentPartCount(ContentList());
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Number, Reply);
		class'XComGameStateNetworkManager'.static.AddCommandParam_String(ModVersion(), Reply);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(HostPartCount, Reply);
		SendCoopCommand(CMD_PONG, Reply, NetworkMgr);
		if (bVersionMismatch)
		{
			`log("Coop" @ RoleName() $ ": ping" @ Number @ "received (guest version" @ OtherVersion $ ", mine" @ ModVersion() $ "), pong sent", , 'X2TC');
			`log("Coop host: VERSION MISMATCH: the guest runs" @ OtherVersion @ "and this PC" @ ModVersion() $ "; the history will not be sent", , 'X2TC');
		}
		else
		{
			OtherPartCount = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
			`log("Coop" @ RoleName() $ ": ping" @ Number @ "received (guest version" @ OtherVersion $ ", mine" @ ModVersion() $ ", guest parts" @ OtherPartCount $ ", host parts" @ HostPartCount $ "), pong sent", , 'X2TC');
			InitExpectedContentParts(OtherPartCount);
			if (!bContentCheckDone && !bWaitingForContent)
			{
				bWaitingForContent = true;
				ContentWaitStartSecond = Seconds;
			}
			if (!bHostContentPartsSent)
			{
				bHostContentPartsSent = true;
				SendContentParts(NetworkMgr);
			}
			MaybeFinishContentCheck();
		}
	}
	else
	{
		if (!bPongReceived)
		{
			bPongReceived = true;
			`log("Coop" @ RoleName() $ ": pong" @ Number @ "received (at" @ Seconds $ "s; host version" @ OtherVersion $ ", mine" @ ModVersion() $ ")", , 'X2TC');
			if (Role == eCoopRole_Guest)
			{
				if (OtherVersion != ModVersion())
				{
					bVersionMismatch = true;
					`log("Coop guest: VERSION MISMATCH: the host runs" @ OtherVersion @ "and this PC" @ ModVersion() $ "; not joining", , 'X2TC');
					ShowGuestMessage("CO-OP: VERSION MISMATCH", "This PC runs Fireteam" @ ModVersion() @ "and the host runs" @ OtherVersion $ ". Install the same build on both and join again.");
				}
				else
				{
					OtherPartCount = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
					InitExpectedContentParts(OtherPartCount);
					if (!bContentCheckDone && !bWaitingForContent)
					{
						bWaitingForContent = true;
						ContentWaitStartSecond = Seconds;
					}
					if (!bGuestContentPartsSent)
					{
						bGuestContentPartsSent = true;
						SendContentParts(`XCOMNETMANAGER);
					}
					MaybeFinishContentCheck();
				}
			}
		}
	}
}

function ResetContentState()
{
	bVersionMismatch = false;
	bContentMismatch = false;
	bHostHandshakeStarted = false;
	bHostContentPartsSent = false;
	bGuestContentPartsSent = false;
	bWaitingForContent = false;
	bContentCheckDone = false;
	bPendingHistoryRequest = false;
	ContentWaitStartSecond = 0;
	ContentSendList = "";
	ContentSendNext = 0;
	ContentSendTotal = 0;
	ExpectedOtherParts = 0;
	OtherContentParts.Length = 0;
	OtherContentPartSeen.Length = 0;
}

static function int ContentPartCount(string FullList)
{
	local int LenList;

	LenList = Len(FullList);
	if (LenList <= 0)
	{
		return 1;
	}
	return (LenList + CONTENT_PART_CHARS - 1) / CONTENT_PART_CHARS;
}

function InitExpectedContentParts(int TotalParts)
{
	local int OldLen, i;

	if (TotalParts <= 0 || TotalParts > 200)
	{
		return;
	}
	if (ExpectedOtherParts == TotalParts && OtherContentParts.Length == TotalParts)
	{
		return;
	}
	OldLen = OtherContentParts.Length;
	ExpectedOtherParts = TotalParts;
	OtherContentParts.Length = TotalParts;
	OtherContentPartSeen.Length = TotalParts;
	for (i = OldLen; i < TotalParts; i++)
	{
		OtherContentPartSeen[i] = 0;
	}
}

// Queues this PC's content list in pieces and sends the first few now; FastSend sends
// the rest, CONTENT_PARTS_PER_TICK at a time, so a long list never goes out in one tick.
function bool SendContentParts(XComGameStateNetworkManager NetworkMgr)
{
	ContentSendList = ContentList();
	ContentSendTotal = ContentPartCount(ContentSendList);
	ContentSendNext = 0;
	`log("Coop" @ RoleName() $ ": sending" @ ContentSendTotal @ "content part(s) (" $ Len(ContentSendList) @ "chars," @ CONTENT_PARTS_PER_TICK @ "per tick)", , 'X2TC');
	return SendQueuedContentParts(NetworkMgr);
}

function bool SendQueuedContentParts(optional XComGameStateNetworkManager NetworkMgr)
{
	local string PartText;
	local int Sent;
	local array<byte> Params;

	while (ContentSendNext < ContentSendTotal && Sent < CONTENT_PARTS_PER_TICK)
	{
		PartText = Mid(ContentSendList, ContentSendNext * CONTENT_PART_CHARS, CONTENT_PART_CHARS);
		Params.Length = 0;
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(ContentSendNext, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(ContentSendTotal, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_String(PartText, Params);
		if (!SendCoopCommand(CMD_CONTENT_PART, Params, NetworkMgr))
		{
			OnContentSendFailed();
			return false;
		}
		ContentSendNext++;
		Sent++;
	}
	if (Sent > 0 && ContentSendNext >= ContentSendTotal)
	{
		`log("Coop" @ RoleName() $ ": sent" @ ContentSendTotal @ "content part(s)", , 'X2TC');
	}
	return true;
}

// A piece could not be sent (no network manager, or the size guard refused it). Stop
// here instead of waiting: the other PC stops getting pieces and times out on its side.
function OnContentSendFailed()
{
	`log("Coop" @ RoleName() $ ": CONTENT SEND FAILED at part" @ (ContentSendNext + 1) @ "of" @ ContentSendTotal $ "; not joining", , 'X2TC');
	ContentSendTotal = 0;
	ContentSendNext = 0;
	bWaitingForContent = false;
	bContentCheckDone = true;
	bContentMismatch = true;
	bPendingHistoryRequest = false;
	if (Role == eCoopRole_Guest)
	{
		CancelGuestConnect("mod list could not be sent");
		ShowGuestMessage("CO-OP: MOD CHECK FAILED", "This PC couldn't send its mod list to the host. Join again; if it keeps happening, send both Launch.log files.");
	}
	else if (Role == eCoopRole_Host)
	{
		class'X2TC_CoopStatus'.static.Show("mod check failed", true);
		ShowGuestMessage("CO-OP: MOD CHECK FAILED", "This PC couldn't send its mod list to the partner. The mission history was not sent.");
	}
}

function ReceiveContentPart(array<byte> RawParams)
{
	local array<byte> Params;
	local int PartIndex, TotalParts;
	local string PartText;

	if (Role == eCoopRole_None || bVersionMismatch || bContentCheckDone)
	{
		return;
	}
	Params = RawParams;
	PartIndex = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
	TotalParts = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
	PartText = class'XComGameStateNetworkManager'.static.GetCommandParam_String(Params);
	if (TotalParts <= 0 || TotalParts > 200 || PartIndex < 0 || PartIndex >= TotalParts)
	{
		`log("Coop" @ RoleName() $ ": ignored invalid content part" @ PartIndex @ "of" @ TotalParts, , 'X2TC');
		return;
	}
	if (ExpectedOtherParts == 0)
	{
		InitExpectedContentParts(TotalParts);
	}
	else if (TotalParts != ExpectedOtherParts)
	{
		`log("Coop" @ RoleName() $ ": ignored content part" @ PartIndex @ "with total" @ TotalParts @ "(expected" @ ExpectedOtherParts $ ")", , 'X2TC');
		return;
	}
	if (OtherContentPartSeen[PartIndex] == 0)
	{
		ContentWaitStartSecond = Seconds; // the timeout counts from the last new piece
	}
	OtherContentParts[PartIndex] = PartText;
	OtherContentPartSeen[PartIndex] = 1;
	if (class'X2TC_CoopFixes'.static.Verbose())
	{
		`log("Coop" @ RoleName() $ ": received content part" @ (PartIndex + 1) @ "of" @ TotalParts @ "(" $ Len(PartText) @ "chars)", , 'X2TC');
	}
	MaybeFinishContentCheck();
}

function int ReceivedContentPartsCount()
{
	local int i, Count;

	for (i = 0; i < OtherContentPartSeen.Length; i++)
	{
		if (OtherContentPartSeen[i] != 0)
		{
			Count++;
		}
	}
	return Count;
}

function MaybeFinishContentCheck()
{
	local string LocalList, OtherContent, FullDiff, DialogDiff;

	if (bVersionMismatch || bContentCheckDone || ExpectedOtherParts <= 0)
	{
		return;
	}
	if (Role == eCoopRole_Guest && !bPongReceived)
	{
		return;
	}
	if (Role == eCoopRole_Host && !bHostHandshakeStarted)
	{
		return;
	}
	if (ReceivedContentPartsCount() < ExpectedOtherParts)
	{
		return;
	}

	bWaitingForContent = false;
	bContentCheckDone = true;
	LocalList = ContentList();
	OtherContent = JoinStrings(OtherContentParts, "");
	bContentMismatch = (OtherContent != LocalList);

	if (Role == eCoopRole_Host)
	{
		if (bContentMismatch)
		{
			FullDiff = ContentDifference(LocalList, OtherContent, "host", "guest");
			`log("Coop host: CONTENT MISMATCH (mods or DLC by name):" @ FullDiff $ "; the history will not be sent", , 'X2TC');
			bPendingHistoryRequest = false;
			// 1.0.11: the host sees the message too, with COPY LIST
			DialogDiff = ContentDifference(LocalList, OtherContent, "This PC", "Partner", CONTENT_DIFF_DIALOG_MAX);
			ShowContentMismatch("CO-OP: DIFFERENT MODS OR DLC", "Your partner's mods and DLC differ from this PC's (the order doesn't matter). " $ DialogDiff $ ".",
				ContentDifferenceLines(LocalList, OtherContent, "This PC (host)", "Partner"));
		}
		else
		{
			`log("Coop host: mods and DLC match the guest's (by name, any order," @ ExpectedOtherParts @ "part(s)," @ Len(LocalList) @ "chars):" @ LocalList, , 'X2TC');
			if (bPendingHistoryRequest)
			{
				bPendingHistoryRequest = false;
				SendHistoryToGuest();
			}
		}
	}
	else if (Role == eCoopRole_Guest)
	{
		if (bContentMismatch)
		{
			FullDiff = ContentDifference(OtherContent, LocalList, "host", "guest");
			DialogDiff = ContentDifference(OtherContent, LocalList, "Host", "This PC", CONTENT_DIFF_DIALOG_MAX);
			`log("Coop guest: CONTENT MISMATCH (mods or DLC by name):" @ FullDiff $ "; not joining", , 'X2TC');
			ShowContentMismatch("CO-OP: DIFFERENT MODS OR DLC", "Both games need the same mods and DLC (the order doesn't matter). " $ DialogDiff $ ".",
				ContentDifferenceLines(OtherContent, LocalList, "Host", "This PC (partner)")); // 1.0.11: COPY LIST
		}
		else
		{
			`log("Coop guest: mods and DLC match the host's (by name, any order," @ ExpectedOtherParts @ "part(s)," @ Len(LocalList) @ "chars)", , 'X2TC');
			RequestHistory();
		}
	}
}

function OnContentCheckTimeout()
{
	local int ReceivedCount;

	bWaitingForContent = false;
	bContentMismatch = true;
	bPendingHistoryRequest = false;
	ReceivedCount = ReceivedContentPartsCount();
	if (Role == eCoopRole_Guest)
	{
		`log("Coop guest: CONTENT TIMEOUT: received" @ ReceivedCount @ "of" @ ExpectedOtherParts @ "content parts, none new for" @ CONTENT_TIMEOUT_SECONDS $ "s; not joining", , 'X2TC');
		CancelGuestConnect("mod check timed out");
		ShowGuestMessage("CO-OP: MOD CHECK TIMED OUT", "Only" @ ReceivedCount @ "of" @ ExpectedOtherParts @ "mod-list parts arrived from the host; nothing new came for" @ CONTENT_TIMEOUT_SECONDS @ "seconds. Check the connection and join again.");
	}
	else if (Role == eCoopRole_Host)
	{
		`log("Coop host: CONTENT TIMEOUT: received" @ ReceivedCount @ "of" @ ExpectedOtherParts @ "content parts, none new for" @ CONTENT_TIMEOUT_SECONDS $ "s; the history will not be sent", , 'X2TC');
		class'X2TC_CoopStatus'.static.Show("partner mod check timed out", true);
		ShowGuestMessage("CO-OP: MOD CHECK TIMED OUT", "Only" @ ReceivedCount @ "of" @ ExpectedOtherParts @ "mod-list parts arrived from the partner; nothing new came for" @ CONTENT_TIMEOUT_SECONDS @ "seconds. The mission history was not sent.");
	}
}

// This game's installed mods and DLC by name, sorted so the load order doesn't
// matter: "mod:A,mod:B,dlc:C,...". The same lists the game hashes for its own checks
// (Helpers.GetInstalledModNames / GetInstalledDLCNames L103-104), not hashed.
static function string ContentList()
{
	local array<string> Items, Names;
	local int i;

	Names = class'Helpers'.static.GetInstalledModNames();
	for (i = 0; i < Names.Length; i++)
	{
		Items.AddItem("mod:" $ Names[i]);
	}
	Names = class'Helpers'.static.GetInstalledDLCNames();
	for (i = 0; i < Names.Length; i++)
	{
		Items.AddItem("dlc:" $ Names[i]);
	}
	SortStrings(Items);
	return JoinStrings(Items, ",");
}

static function SortStrings(out array<string> Items)
{
	local int i, j;
	local string Swap;

	for (i = 0; i < Items.Length; i++)
	{
		for (j = i + 1; j < Items.Length; j++)
		{
			if (Caps(Items[j]) < Caps(Items[i]))
			{
				Swap = Items[i];
				Items[i] = Items[j];
				Items[j] = Swap;
			}
		}
	}
}

static function string JoinStrings(array<string> Items, string Separator)
{
	return JoinStringsLimit(Items, Separator, Items.Length);
}

static function string JoinStringsLimit(array<string> Items, string Separator, int Limit)
{
	local string Text;
	local int i, EndIdx;

	EndIdx = Min(Items.Length, Limit);
	for (i = 0; i < EndIdx; i++)
	{
		if (i > 0)
		{
			Text $= Separator;
		}
		Text $= Items[i];
	}
	return Text;
}

// What one list has and the other doesn't, e.g. "Host only: mod:X; This PC only:
// dlc:Y" (names of mods and DLC, not personal data). When MaxItems > 0, caps total
// items shown across both sides at MaxItems and appends ", and N more".
static function string ContentDifference(string ListA, string ListB, string NameA, string NameB, optional int MaxItems)
{
	local array<string> A, B, OnlyA, OnlyB;
	local int i, CapA, CapB;
	local string Text;

	ParseStringIntoArray(ListA, A, ",", true);
	ParseStringIntoArray(ListB, B, ",", true);
	for (i = 0; i < A.Length; i++)
	{
		if (B.Find(A[i]) == INDEX_NONE)
		{
			OnlyA.AddItem(A[i]);
		}
	}
	for (i = 0; i < B.Length; i++)
	{
		if (A.Find(B[i]) == INDEX_NONE)
		{
			OnlyB.AddItem(B[i]);
		}
	}
	if (MaxItems > 0 && OnlyA.Length + OnlyB.Length > MaxItems)
	{
		if (OnlyA.Length > 0 && OnlyB.Length > 0)
		{
			CapB = Min(OnlyB.Length, MaxItems / 2);
			CapA = Min(OnlyA.Length, MaxItems - CapB);
			if (CapA + CapB < MaxItems)
			{
				CapB = Min(OnlyB.Length, MaxItems - CapA);
			}
		}
		else
		{
			CapA = Min(OnlyA.Length, MaxItems);
			CapB = Min(OnlyB.Length, MaxItems);
		}
	}
	else
	{
		CapA = OnlyA.Length;
		CapB = OnlyB.Length;
	}
	if (OnlyA.Length > 0)
	{
		Text = NameA @ "only:" @ JoinStringsLimit(OnlyA, ", ", CapA);
		if (CapA < OnlyA.Length)
		{
			Text $= ", and" @ (OnlyA.Length - CapA) @ "more";
		}
	}
	if (OnlyB.Length > 0)
	{
		if (Text != "")
		{
			Text $= "; ";
		}
		Text $= NameB @ "only:" @ JoinStringsLimit(OnlyB, ", ", CapB);
		if (CapB < OnlyB.Length)
		{
			Text $= ", and" @ (OnlyB.Length - CapB) @ "more";
		}
	}
	if (Text == "")
	{
		Text = "the lists differ (empty list from an older build?)";
	}
	return Text;
}

// 1.0.11: the whole difference for COPY LIST, one item per line, with no cap.
static function string ContentDifferenceLines(string ListA, string ListB, string NameA, string NameB)
{
	local array<string> A, B;
	local string Text;
	local int i, Count;
	local string NL;

	NL = Chr(10); // a line break in the copied text
	ParseStringIntoArray(ListA, A, ",", true);
	ParseStringIntoArray(ListB, B, ",", true);
	Text = "Fireteam" @ ModVersion() @ "mod check: mods and DLC that differ (by name; the order doesn't matter)";
	Text $= NL $ NameA @ "only:";
	Count = 0;
	for (i = 0; i < A.Length; i++)
	{
		if (B.Find(A[i]) == INDEX_NONE)
		{
			Text $= NL $ "- " $ A[i];
			Count++;
		}
	}
	if (Count == 0)
	{
		Text $= NL $ "- (none)";
	}
	Text $= NL $ NameB @ "only:";
	Count = 0;
	for (i = 0; i < B.Length; i++)
	{
		if (A.Find(B[i]) == INDEX_NONE)
		{
			Text $= NL $ "- " $ B[i];
			Count++;
		}
	}
	if (Count == 0)
	{
		Text $= NL $ "- (none)";
	}
	return Text;
}

// The mod's version (X2DownloadableContentInfo_X2TacticalCoop.X2TC_VERSION).
static function string ModVersion()
{
	return class'X2DownloadableContentInfo_X2TacticalCoop'.const.X2TC_VERSION;
}

// Guest: a message box on the current screen (UIRaiseDialog, XComPresentationLayerBase.uc
// L1443; TDialogueBoxData, UIDialogueBox.uc L24-38).
function ShowGuestMessage(string Title, string Text)
{
	local XComPlayerController PC;
	local TDialogueBoxData DialogData;

	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (PC == none || PC.Pres == none)
	{
		return;
	}
	DialogData.eType = eDialog_Warning;
	DialogData.strTitle = Title;
	DialogData.strText = Text;
	DialogData.strAccept = "OK";
	PC.Pres.UIRaiseDialog(DialogData);
}

// 1.0.11: the mod-mismatch message, on either PC, with a second button, COPY LIST (the
// dialog's cancel button: the game passes 'eUIAction_Cancel', UIDialogueBox.uc
// L459-469). It puts CopyText, the whole difference, on the clipboard
// (PlayerController.CopyToClipboard, Engine PlayerController.uc L509). Both buttons close
// the dialog.
function ShowContentMismatch(string Title, string Text, string CopyText)
{
	local XComPlayerController PC;
	local TDialogueBoxData DialogData;

	ContentCopyText = CopyText;
	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (PC == none || PC.Pres == none)
	{
		return;
	}
	DialogData.eType = eDialog_Warning;
	DialogData.strTitle = Title;
	DialogData.strText = Text;
	DialogData.strAccept = "OK";
	DialogData.strCancel = "COPY LIST";
	DialogData.fnCallback = OnContentMismatchDialog;
	PC.Pres.UIRaiseDialog(DialogData);
}

function OnContentMismatchDialog(name eAction)
{
	local PlayerController PC;

	if (eAction != 'eUIAction_Cancel')
	{
		return;
	}
	PC = class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController();
	if (PC == none || ContentCopyText == "")
	{
		return;
	}
	PC.CopyToClipboard(ContentCopyText);
	`log("Coop: mod difference copied to the clipboard (" $ Len(ContentCopyText) @ "chars)", , 'X2TC');
	class'X2TC_CoopStatus'.static.Show("mod list copied", true);
}

// Guest: a message with one button that takes the guest back to the main menu
// (LeaveAsGuest). Shown once.
function ShowGuestLeaveDialog(string Title, string Text)
{
	local XComPlayerController PC;
	local TDialogueBoxData DialogData;
	local X2TC_CoopSquadScreen SquadScreen;

	if (bMissionDialogShown)
	{
		return;
	}
	bMissionDialogShown = true;
	SquadScreen = class'X2TC_CoopSquadScreen'.static.FindOpen();
	if (SquadScreen != none)
	{
		SquadScreen.CloseScreen();
	}
	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (PC == none || PC.Pres == none)
	{
		`log("Coop guest: no presentation layer for the dialog; leaving at once", , 'X2TC');
		LeaveAsGuest();
		return;
	}
	DialogData.eType = eDialog_Normal;
	DialogData.strTitle = Title;
	DialogData.strText = Text;
	DialogData.strAccept = "Main menu";
	DialogData.fnCallback = OnGuestLeaveDialog;
	PC.Pres.UIRaiseDialog(DialogData);
	`log("Coop guest: dialog shown:" @ Title, , 'X2TC');
}

function OnGuestLeaveDialog(name eAction)
{
	`log("Coop guest: dialog closed (" $ eAction $ "); leaving for the main menu", , 'X2TC');
	LeaveAsGuest();
}

// Guest: called by the follower when its replay has reached the end-of-battle
// frame and finished showing it. The guest's own ruleset is left alone (the stock
// replay only ends the battle for Challenge Mode, XComReplayMgr.uc L258-265; ending it
// here would run the campaign cleanup on the guest's copy).
function OnGuestMissionEnd(int Frame)
{
	local array<byte> NoParams;
	local XComPlayerController PC;
	local XComPresentationLayer Pres;
	local X2TC_CoopSquadScreen SquadScreen;

	if (bMissionEnded)
	{
		return;
	}
	bMissionEnded = true;
	MissionEndFrame = Frame;
	`log("Coop mission end (guest): end-of-battle frame" @ Frame $ "," @ MissionResultText() @ "(history frames=" $ `XCOMHISTORY.GetNumGameStates() $ ", connections=" $ `XCOMNETMANAGER.Connections.Length $ ")", , 'X2TC');
	class'X2TC_CoopTurnUI'.static.SyncCameraCheckbox();
	class'X2TC_CoopTurnUI'.static.SetStatusText("");
	if (ShownBannerText != "")
	{
		bBannerShown = false;
		ShownBannerText = "";
		class'X2TC_CoopTurnUI'.static.HideBanner();
	}
	// Tell the host the mission-end screen is up, so it can close the session now.
	NoParams.Length = 0;
	if (`XCOMNETMANAGER.Connections.Length > 0)
	{
		SendCoopCommand(CMD_MISSION_END_SHOWN, NoParams);
	}
	SquadScreen = class'X2TC_CoopSquadScreen'.static.FindOpen();
	if (SquadScreen != none)
	{
		SquadScreen.CloseScreen();
	}
	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	Pres = PC != none ? XComPresentationLayer(PC.Pres) : none;
	if (Pres != none)
	{
		Pres.UIMissionSummaryScreen();
		if (Pres.m_kMissionSummary != none)
		{
			bMissionDialogShown = true;
			`log("Coop mission end (guest): opened vanilla UIMissionSummary", , 'X2TC');
			return;
		}
	}
	ShowGuestLeaveDialog("CO-OP: MISSION OVER", MissionResultText() $ ". Returning to main menu.");
}

// Guest: ask the host for its whole history, once.
function RequestHistory()
{
	local array<byte> NoParams;

	if (bHistoryRequested)
	{
		return;
	}
	bHistoryRequested = true;
	NoParams.Length = 0; // assigned before use, as stock code does (X2TacticalMPGameRuleset.uc L343)
	SendCoopCommand(CMD_REQUEST_HISTORY, NoParams);
	`log("Coop guest: history requested", , 'X2TC');
	class'X2TC_CoopStatus'.static.Show("connected; receiving the mission...");
}

// Host: send the whole history to the guest, once per session.
function SendHistoryToGuest()
{
	local XComGameStateHistory History;
	local XComGameStateNetworkManager NetworkMgr;
	local int BytesBefore, BunchesBefore, Bytes, Bunches;

	if (bHistorySent)
	{
		`log("Coop host: history already sent; ignoring the request", , 'X2TC');
		return;
	}
	if (bVersionMismatch || bContentMismatch)
	{
		`log("Coop host: history request refused: version or content mismatch (see the ping line)", , 'X2TC');
		return;
	}
	if (!bContentCheckDone)
	{
		bPendingHistoryRequest = true;
		`log("Coop host: history request waiting for guest content parts (" $ ReceivedContentPartsCount() $ "/" $ ExpectedOtherParts $ ")", , 'X2TC');
		return;
	}

	History = `XCOMHISTORY;
	NetworkMgr = `XCOMNETMANAGER;
	bHistorySent = true;
	LastSentFrames = History.GetNumGameStates();
	`log("Coop host: sending history, frames=" $ LastSentFrames @ "plot=" $ GetPlotName(History), , 'X2TC');
	CountOutData(NetworkMgr, BytesBefore, BunchesBefore);
	NetworkMgr.SendHistory(History, `XEVENTMGR);
	GetPacer().HoldAfterSend(NetworkMgr, BunchesBefore); // 0.9.1
	CountOutData(NetworkMgr, Bytes, Bunches);
	class'X2TC_CoopStatus'.static.Show("partner connected; sending the mission...");
	`log("Coop host: history sent (queued), frames=" $ LastSentFrames $ ", queued bytes=" $ (Bytes - BytesBefore) @ "in" @ (Bunches - BunchesBefore) @ "bunches, data types=" $ QueuedTypes(NetworkMgr, BunchesBefore), , 'X2TC');
}

// Guest: the host's history has arrived (the network manager has already
// loaded it; the lobby treats this call the same way, UIMPShell_Lobby.uc L820-824).
// Open the mission's map from it in the game's replay mode.
function OnReceiveHistory(XComGameStateHistory InHistory, X2EventManager EventManager)
{
	local XComGameStateHistory History;
	local XComGameState_BattleData BattleData;
	local PlayerController PC;
	local string MapCommand;

	History = `XCOMHISTORY;
	`log("Coop" @ RoleName() $ ": history received, frames=" $ History.GetNumGameStates() @ "(delegate's history is the game's:" @ (InHistory == History) $ ")", , 'X2TC');

	if (Role != eCoopRole_Guest)
	{
		return;
	}
	if (bLoadingMission)
	{
		`log("Coop guest: mission already loading; ignoring this history", , 'X2TC');
		return;
	}
	ScrubReplayVisuals(0, History.GetNumGameStates() - 1);

	BattleData = XComGameState_BattleData(History.GetSingleGameStateObjectForClass(class'XComGameState_BattleData', true));
	if (BattleData == none || (BattleData.MapData.PlotMapName == "" && BattleData.m_strMapCommand == ""))
	{
		`log("Coop guest: the history has no battle data or map name; not loading", , 'X2TC');
		return;
	}
	MapCommand = BuildGuestMapCommand(BattleData);
	if (MapCommand == "")
	{
		return;
	}

	PC = class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController();
	if (PC == none)
	{
		`log("Coop guest: no local player controller to open the map", , 'X2TC');
		return;
	}

	bLoadingMission = true;
	GuestExpectedFrames = History.GetNumGameStates();
	MapCommand $= "?LoadingSave";
	`log("Coop guest: history received, frames=" $ History.GetNumGameStates() @ "plot=" $ GetPlotName(History) $ "; opening it in replay mode:" @ MapCommand, , 'X2TC');
	// The game's own "replay after load" switch (UIDebugChallengeMode.uc L379-382).
	`ONLINEEVENTMGR.bInitiateReplayAfterLoad = true;
	PC.ConsoleCommand(MapCommand);
}

// Builds a safe "open <PlotMapName>?game=XComGame.XComTacticalGame" command from the
// synced battle data, matching XComTacticalGame.GetSavedGameCommand (L650-653).
// Multi-part transitions (TransferToNewMission, XComPlayerController.uc L1860-1863)
// update MapData.PlotMapName without updating m_strMapCommand, and seamless-travel
// launches store "servertravel ..." in m_strMapCommand (XGStrategy.uc L429).
static function string BuildGuestMapCommand(XComGameState_BattleData BattleData)
{
	local string PlotName, Command;

	PlotName = BattleData.MapData.PlotMapName;
	if (PlotName != "")
	{
		if (InStr(PlotName, " ") != INDEX_NONE || InStr(PlotName, "|") != INDEX_NONE
			|| InStr(PlotName, "?") != INDEX_NONE || InStr(PlotName, ";") != INDEX_NONE)
		{
			`log("Coop guest: the host's PlotMapName isn't a plain map name; not loading:" @ PlotName, , 'X2TC');
			return "";
		}
		Command = "open " $ PlotName $ "?game=XComGame.XComTacticalGame";
		if (BattleData.m_strMapCommand != "" && !(Locs(BattleData.m_strMapCommand) ~= Locs(Command)))
		{
			`log("Coop guest: overriding host m_strMapCommand (" $ BattleData.m_strMapCommand $ ") with PlotMapName (" $ PlotName $ ")", , 'X2TC');
		}
		return Command;
	}
	if (Locs(Left(BattleData.m_strMapCommand, 5)) != "open " || InStr(BattleData.m_strMapCommand, "|") != INDEX_NONE)
	{
		`log("Coop guest: the host's map command isn't a plain \"open\" command; not loading:" @ BattleData.m_strMapCommand, , 'X2TC');
		return "";
	}
	return BattleData.m_strMapCommand;
}

// Guest: called by X2TC_CoopListener when a tactical screen opens on the
// guest. Logs that the session survived the map load, the replay state and frame, and
// restarts the poll timer once.
function OnGuestMissionScreen(string ScreenName)
{
	local XComTacticalGRI TacticalGRI;
	local XComReplayMgr ReplayMgr;
	local string ReplayText;

	TacticalGRI = XComTacticalGRI(class'WorldInfo'.static.GetWorldInfo().GRI);
	ReplayText = "no replay manager";
	if (TacticalGRI != none && TacticalGRI.ReplayMgr != none)
	{
		ReplayMgr = TacticalGRI.ReplayMgr;
		ReplayText = "in replay=" $ ReplayMgr.bInReplay @ "replay frame=" $ ReplayMgr.CurrentHistoryFrame;
	}

	if (ScreenName == "replay screen")
	{
		class'X2TC_CoopStatus'.static.Show("joined", true);
	}
	`log("Coop guest:" @ ScreenName @ "opened; session kept (loading mission=" $ bLoadingMission $ ", connections=" $ `XCOMNETMANAGER.Connections.Length $ "), frames=" $ `XCOMHISTORY.GetNumGameStates() $ "," @ ReplayText, , 'X2TC');

	if (bLoadingMission && !bMissionTimerStarted)
	{
		bMissionTimerStarted = true;
		LastConnections = -1;
		StartTimer();
	}

	// Replace the stock replay manager before the game starts its replay. The tactical
	// HUD opens before that (the HUD at "in replay=False", the replay screen 0.3 s later
	// at "in replay=True").
	if (bLoadingMission && !bFollowerInstalled && TacticalGRI != none)
	{
		InstallFollower(TacticalGRI);
	}
}

// Guest: put X2TC_CoopReplayMgr in place of the stock replay manager.
function InstallFollower(XComTacticalGRI TacticalGRI)
{
	local XComReplayMgr OldMgr;
	local X2TC_CoopReplayMgr NewMgr;
	local string OldName;

	OldMgr = TacticalGRI.ReplayMgr;
	if (OldMgr != none && OldMgr.bInReplay)
	{
		`log("Coop guest: the stock replay already started; follower not installed (stock replay stays)", , 'X2TC');
		bFollowerInstalled = true;
		return;
	}

	// Again here, before the replay builds any visualization (in case the map
	// load replaced the history's objects).
	ScrubReplayVisuals(0, `XCOMHISTORY.GetNumGameStates() - 1);
	NewMgr = TacticalGRI.Spawn(class'X2TC_CoopReplayMgr', TacticalGRI);
	if (NewMgr == none)
	{
		`log("Coop guest: couldn't spawn the follower", , 'X2TC');
		return;
	}

	OldName = "none";
	if (OldMgr != none)
	{
		OldName = string(OldMgr.Class.Name);
	}
	TacticalGRI.ReplayMgr = NewMgr;
	bFollowerInstalled = true;
	if (OldMgr != none)
	{
		OldMgr.Destroy();
	}
	`log("Coop guest: follower installed (replaced" @ OldName $ ")", , 'X2TC');
	// As on the host (the guest's map is the host's mission from here on).
	EnsureMapCleanup();
	class'X2TC_CoopVisualWatcher'.static.EnsureInMap();
	LogNetDiagnostics("guest follower installed");
	class'X2TC_CoopFixes'.static.LogState("JOIN");
}

// One X2TC_CoopMapCleanup in this map, which tells the session when the map is cleaned
// up (before it unloads), so leaving a map doesn't crash. Not kept in a
// variable: a reference from this session (which outlives the map) to an actor of the map
// would itself keep the map from being freed.
function EnsureMapCleanup()
{
	local WorldInfo World;
	local X2TC_CoopMapCleanup Existing;

	World = class'WorldInfo'.static.GetWorldInfo();
	if (World == none)
	{
		return;
	}
	foreach World.DynamicActors(class'X2TC_CoopMapCleanup', Existing)
	{
		return;
	}
	if (World.Spawn(class'X2TC_CoopMapCleanup') == none)
	{
		`log("Coop cleanup: couldn't spawn the map cleanup actor", , 'X2TC');
	}
}

// Called by X2TC_CoopMapCleanup when the map is cleaned up. Stock multiplayer
// disconnects or resets the network manager here (X2TacticalMPGameRuleset.uc L108-138);
// the single-player ruleset doesn't, so a session still open (the host quit mid-mission,
// or the guest left and the host played on) left contexts in the manager that point into
// the old map ("World ... not cleaned up by garbage collection").
function OnMapCleanup()
{
	if (!IsActive())
	{
		return;
	}
	// 1.0.17: the partner left its co-op mission another way than LEAVE (the pause menu's
	// exit): the next main menu opens the co-op room too. Not while a JOIN loads the
	// mission (the main menu map closes then; the follower isn't installed yet).
	if (Role == eCoopRole_Guest && bFollowerInstalled)
	{
		class'X2TC_CoopRoomState'.static.SetLanding("left the mission another way");
	}
	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_CRASH_CLEANUP))
	{
		`log("Coop cleanup: the map is closing with the session open (" $ RoleName() $ "); crash cleanup is off, nothing done", , 'X2TC');
		return;
	}
	`log("Coop cleanup: the map is closing with the session open (" $ RoleName() $ ", frames=" $ `XCOMHISTORY.GetNumGameStates() $ "); closing it", , 'X2TC');
	TearDown("map closing", true);
}

// Every way this PC ends a session (LEAVE, the host's mission end, a cancelled JOIN, the
// map closing): mark the close as our own (no "host disconnected" dialog), optionally keep
// the game's own connection-error handling out, disconnect, release the network data,
// close the Steam session, give the player's fast-mode setting back, and forget the
// session (ResetSession also stops this session's timers).
function TearDown(string Why, bool bQuietNetwork)
{
	local PlayerController PC;

	bClosingOnPurpose = true;
	if (bQuietNetwork)
	{
		PC = class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController();
		if (PC != none)
		{
			PC.bIgnoreNetworkMessages = true;
		}
	}
	if (`XCOMNETMANAGER != none)
	{
		`XCOMNETMANAGER.Disconnect();
	}
	ReleaseNetworkData(Why, false);
	DestroySteamGame(Why);
	class'X2TC_CoopTurnUI'.static.SyncCameraCheckbox();
	class'X2TC_CoopCatchUp'.static.Restore(Why);
	RemoveOpponentLeftMessage(Why);
	ResetSession();
}

// 1.0.19: the game's lost-connection code queues its multiplayer "OPPONENT LEFT" message
// whenever the engine reports a multiplayer game (XComTacticalController.uc L2688-2693),
// which co-op turns on, and the next main menu showed it (Kc, 1.0.18 run). Every co-op
// session end takes it out of the queue (OnlineEventMgr.uc L911-916). The mod's own
// "CO-OP: HOST DISCONNECTED" box is not affected.
static function RemoveOpponentLeftMessage(string Why)
{
	local XComOnlineEventMgr EventMgr;

	EventMgr = `ONLINEEVENTMGR;
	if (EventMgr == none || !EventMgr.IsSystemMessageQueued(SystemMessage_QuitReasonOpponentDisconnected))
	{
		return;
	}
	EventMgr.RemoveAllSystemMessagesOfType(SystemMessage_QuitReasonOpponentDisconnected);
	`log("Coop cleanup: the game's \"OPPONENT LEFT\" message removed (" $ Why $ ")", , 'X2TC');
}

// Empty the network manager's per-connection data: the list of every context sent
// or received (ContextHistory, XComGameStateNetworkManager.uc L65-73) and the rest, with
// the native ResetConnectionData (L255), as stock multiplayer does when it keeps the
// connection (X2TacticalMPGameRuleset.uc L129-136). Disconnects first if asked. Logs the
// list's length before and after (what ResetConnectionData empties is native: a guess
// until this line shows it).
function ReleaseNetworkData(string Why, bool bDisconnect)
{
	local XComGameStateNetworkManager NetworkMgr;
	local int Before;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_CRASH_CLEANUP))
	{
		`log("Coop cleanup: crash cleanup is off; network data kept (" $ Why $ ")", , 'X2TC');
		return;
	}
	NetworkMgr = `XCOMNETMANAGER;
	if (NetworkMgr == none)
	{
		return;
	}
	Before = NetworkMgr.ContextHistory.Length;
	if (bDisconnect)
	{
		NetworkMgr.Disconnect();
	}
	NetworkMgr.ResetConnectionData();
	`log("Coop cleanup (" $ RoleName() $ "): network data released (" $ Why $ "); sent and received contexts" @ Before @ "->" @ NetworkMgr.ContextHistory.Length $ ", disconnected here=" $ bDisconnect @ "connections now=" $ NetworkMgr.HasConnections(), , 'X2TC');
}

// Diagnostics: log when the engine's multiplayer flag changes while a session runs
// (with the connection state), to find what turns it on and whether it turns off again.
function LogEngineMultiplayerChange(string Why)
{
	local XComEngine Engine;
	local XComGameStateNetworkManager NetworkMgr;
	local int Value;

	Engine = `XENGINE;
	NetworkMgr = `XCOMNETMANAGER;
	if (Engine == none)
	{
		return;
	}
	Value = Engine.IsMultiPlayerGame() ? 1 : 0;
	if (Value == LastEngineMultiplayer)
	{
		return;
	}
	LastEngineMultiplayer = Value;
	`log("Coop diagnostics (" $ Why $ "): engine multiplayer game now" @ (Value == 1) @ "(" $ RoleName()
		$ ", server=" $ (NetworkMgr != none && NetworkMgr.HasServerConnection())
		@ "client=" $ (NetworkMgr != none && NetworkMgr.HasClientConnection())
		@ "connections=" $ (NetworkMgr != none ? NetworkMgr.Connections.Length : -1) $ ")", , 'X2TC');
}

// The follow camera is skipped when the engine
// reports a multiplayer game (X2Action_CameraFollowUnit.uc L47-61). Log what it reports.
static function LogNetDiagnostics(string Why)
{
	local WorldInfo World;
	local XComEngine Engine;
	local XComGameState_BattleData BattleData;

	World = class'WorldInfo'.static.GetWorldInfo();
	Engine = `XENGINE;
	// 1.0.13: the battle's own multiplayer flag (XComGameState_BattleData.uc L870-873; set
	// only by the MP lobby, UIMPShell_Lobby.uc L645). LWOTC's MP checks could use it.
	BattleData = XComGameState_BattleData(`XCOMHISTORY.GetSingleGameStateObjectForClass(class'XComGameState_BattleData', true));
	`log("Coop diagnostics (" $ Why $ "): engine multiplayer game=" $ (Engine != none && Engine.IsMultiPlayerGame())
		@ "battle data multiplayer=" $ (BattleData != none ? string(BattleData.IsMultiplayer()) : "no battle data")
		@ "net mode=" $ (World != none ? string(World.NetMode) : "none")
		@ "class overrides=0", , 'X2TC');
}

// True if this guest's follower replaced the stock replay manager.
function bool HasFollower()
{

	return class'X2TC_CoopReplayMgr'.static.FindFollower() != none;
}

// Guest: called by X2TC_CoopReplayMgr when its replay starts.
function OnFollowerStarted(int StartFrame)
{
	local array<byte> Params;

	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(StartFrame, Params);
	SendCoopCommand(CMD_FOLLOWING, Params);
	`log("Coop guest: follow mode on (replay from frame" @ StartFrame $ "), told the host", , 'X2TC');
}

// Guest: a partial history from the host has been loaded into the history by
// the network manager; the follower steps to it. Answer with the new frame count, as
// the stock multiplayer guest answers "HistoryReceived" (X2TacticalMPGameRuleset.uc
// L304-313).
function OnReceivePartialHistory(XComGameStateHistory InHistory, X2EventManager EventManager)
{
	local array<byte> Params;
	local int Frames, PreviousFrames;

	Frames = `XCOMHISTORY.GetNumGameStates();
	PreviousFrames = GuestExpectedFrames;
	GuestExpectedFrames = Frames;
	PartialsReceived++;
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop" @ RoleName() $ ": partial history" @ PartialsReceived @ "received, frames=" $ Frames, , 'X2TC');
	if (Role != eCoopRole_Guest)
	{
		return;
	}
	GetLag().GuestHistoryArrived(Frames); // first, so the time is the arrival's
	// Before the follower replays these frames.
	ScrubReplayVisuals(Max(PreviousFrames, 0), Frames - 1);
	GetNarrSync().StreamNewUnits(); // 0.8.9
	GetNarrSync().ApplyLines();
	LogInterruptFrames("guest, as received", Max(PreviousFrames, 0), Frames - 1, 0);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Frames, Params);
	SendCoopCommand(CMD_HISTORY_RECEIVED, Params);

	// The host's own soldier acted in these frames: show FRIENDLY ACTION.
	if (PreviousFrames > 0 && HasHostSoldierAction(PreviousFrames, Frames - 1))
	{
		ShowBanner("the host's soldier acted, frames" @ PreviousFrames @ "->" @ Frames);
	}
	// Owners may have changed in these frames.
	RefreshSquadScreen();
}

// Guest: a change container's optional visualization function
// (XComGameStateContext_ChangeContainer.uc L15) is sent by name only. When the host bound
// it to an object that isn't in the history, the guest can't find it and the game asserts
// ("Failed to find function BuildVisualizationForNoiseAlert", from the Community
// Highlander's civilian noise alert, Issue #510, X2AIBTDefaultActions.uc L1150, L1211;
// the SDK's own comment at L31 says such delegates don't work in a replay). For
// the known cases, clear the function on the guest's copy before the follower replays the
// frame: the guest loses only that frame's flyover. Every other received change container
// that has one is logged, to find more cases. Fix switch: "Stability: partner skips visuals it can't build".
function ScrubReplayVisuals(int FromFrame, int ToFrame)
{
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext_ChangeContainer ChangeContext;
	local delegate<XComGameStateContext.BuildVisualizationDelegate> EmptyBuildFn;
	local int Frame;
	local bool bHadFn;

	History = `XCOMHISTORY;
	for (Frame = Max(FromFrame, 0); Frame <= ToFrame && Frame < History.GetNumGameStates(); Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		if (GameState == none)
		{
			continue;
		}
		ChangeContext = XComGameStateContext_ChangeContainer(GameState.GetContext());
		if (ChangeContext == none)
		{
			continue;
		}
		bHadFn = (ChangeContext.BuildVisualizationFn != none
			|| ChangeContext.PreBuildVisualizationFn.Length > 0
			|| ChangeContext.PostBuildVisualizationFn.Length > 0);
		if (IsUnbuildableVisual(ChangeContext.ChangeInfo))
		{
			if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_REPLAY_VISUALS))
			{
				ChangeContext.BuildVisualizationFn = EmptyBuildFn;
				ChangeContext.PreBuildVisualizationFn.Length = 0;
				ChangeContext.PostBuildVisualizationFn.Length = 0;
				if (bHadFn)
				{
					`log("Coop guest: frame" @ Frame @ "\"" $ ChangeContext.ChangeInfo $ "\": visualization function removed (it can't be found on this PC)", , 'X2TC');
				}
			}
			else if (bHadFn)
			{
				`log("Coop guest: frame" @ Frame @ "\"" $ ChangeContext.ChangeInfo $ "\": known to crash this PC, kept because the fix is off", , 'X2TC');
			}
		}
		else if (ChangeContext.BuildVisualizationFn != none)
		{
			`log("Coop guest: frame" @ Frame @ "change container \"" $ ChangeContext.ChangeInfo $ "\" has a visualization function (kept)", , 'X2TC');
		}
	}
}

// Change containers whose visualization function the guest can't find (by ChangeInfo).
static function bool IsUnbuildableVisual(string ChangeInfo)
{
	return ChangeInfo == "BehaviorTree - DoNoiseAlert"; // Highlander Issue #510
}

// Guest: true if any frame in FromFrame..ToFrame is an ability (moves are the
// StandardMove ability) used by a P1 soldier during XCOM's turn. Interrupts during the
// aliens' turn (overwatch shots) don't count.
function bool HasHostSoldierAction(int FromFrame, int ToFrame)
{
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext_Ability AbilityContext;
	local XComGameState_Unit UnitState;
	local int Frame;

	if (CurrentTurnTeam() != eTeam_XCom)
	{
		return false;
	}
	History = `XCOMHISTORY;
	for (Frame = Max(FromFrame, 0); Frame <= ToFrame && Frame < History.GetNumGameStates(); Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		if (GameState == none)
		{
			continue;
		}
		AbilityContext = XComGameStateContext_Ability(GameState.GetContext());
		if (AbilityContext == none)
		{
			continue;
		}
		UnitState = XComGameState_Unit(History.GetGameStateForObjectID(AbilityContext.InputContext.SourceObject.ObjectID, eReturnType_Reference, Frame));
		if (!class'X2TC_CoopOwnership'.static.IsOwnableSoldier(UnitState))
		{
			continue;
		}
		// Ownership on: P1's soldiers (the host can't act with P2's: it is locked once only
		// they can act).
		if (OwnershipOn())
		{
			if (class'X2TC_CoopOwnership'.static.GetOwner(UnitState) == class'X2TC_CoopOwnership'.const.OWNER_HOST)
			{
				return true;
			}
		}
		// Ownership off (a guess to test): any soldier, except the
		// one the guest ordered itself in the last few seconds. (The host's banner comes
		// from applying the guest's action, so it needs no rule in either mode.)
		else if (UnitState.ObjectID != LastOwnActionUnitID
			|| class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds - LastOwnActionTime > OWN_ACTION_SECONDS)
		{
			return true;
		}
	}
	return false;
}

// Host: send the new frames if there are any, one send at a time, not while
// the ruleset is building a game state on another thread (the multiplayer ruleset waits
// for the same, X2TacticalMPGameRuleset.uc L1352-1356).
function HostMaybeSendPartial(XComGameStateNetworkManager NetworkMgr)
{
	local X2TacticalGameRuleset Rules;
	local int Frames, BytesBefore, BunchesBefore, Bytes, Bunches, StartMs;
	local array<byte> InfoParams;

	// When new frames first wait to be sent (the lag line's "wait").
	GetLag().HostNotePending(`XCOMHISTORY.GetNumGameStates() > LastSentFrames);
	if (bPartialInFlight)
	{
		if (Seconds - PartialSentSecond >= PARTIAL_ACK_TIMEOUT_SECONDS)
		{
			`log("Coop host: partial history" @ PartialSends @ "not acknowledged after" @ PARTIAL_ACK_TIMEOUT_SECONDS $ "s; sending again when there are new frames", , 'X2TC');
			bPartialInFlight = false;
		}
		return;
	}

	Frames = `XCOMHISTORY.GetNumGameStates();
	if (Frames <= LastSentFrames)
	{
		return;
	}

	Rules = `TACTICALRULES;
	if (Rules != none && Rules.BuildingLatentGameState)
	{
		return;
	}

	class'X2TC_CoopNarrativeSync'.static.HostSendLines(LastSentFrames, Frames - 1); // before the frames
	CountOutData(NetworkMgr, BytesBefore, BunchesBefore);
	StartMs = GetLag().NowMs(); // the send call is timed ("build")
	NetworkMgr.SendPartialHistory(`XCOMHISTORY, `XEVENTMGR);
	CountOutData(NetworkMgr, Bytes, Bunches); // counted before pacing, as before
	GetPacer().HoldAfterSend(NetworkMgr, BunchesBefore); // 0.9.1

	PartialSends++;
	bPartialInFlight = true;
	PartialSentSecond = Seconds;
	PartialSentFrames = Frames;
	// The update's timing, right behind it (logging only).
	GetLag().HostSent(PartialSends, Frames, Bytes - BytesBefore, StartMs, CurrentTurnTeam() != eTeam_XCom, InfoParams);
	SendCoopCommand(class'X2TC_CoopLagLog'.const.CMD_UPDATE_INFO, InfoParams, NetworkMgr);
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: partial history" @ PartialSends @ "sent, frames" @ LastSentFrames @ "->" @ Frames @ "(+" $ (Frames - LastSentFrames) $ "), during" @ CurrentTurnText() $ ", queued bytes=" $ (Bytes - BytesBefore) @ "in" @ (Bunches - BunchesBefore) @ "bunches, data types=" $ QueuedTypes(NetworkMgr, BunchesBefore), , 'X2TC');
	LogInterruptFrames("host, as sent", LastSentFrames, Frames - 1, 0);
	LastSentFrames = Frames;
}

// Diagnostics (the guest's soldier sometimes stopped partway, then jumped ahead at its
// next move). A move cut by an interrupt is pruned as "terminal" when
// the interrupt frame's context has no resume link (ResumeHistoryIndex -1 with status
// Interrupt; XComGameStateContext.MergeIntoVisualizationTree, SDK L432-445), and that link
// is written into the interrupt frame only when the resume frame is added
// (InterruptionPostProcess, L640-656). Log every interrupt/resume frame with its links: the
// host when it sends them (and again 1 batch later, ExtraFrames), the guest when it
// receives them. Matching lines = the guest's copy has the links; a -1 on the guest only
// would confirm the guess.
static function LogInterruptFrames(string Who, int FromFrame, int ToFrame, int ExtraFrames)
{
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext Context;
	local int Frame;

	if (!class'X2TC_CoopFixes'.static.Verbose())
	{
		return; // 1.0.1: logging only; skip the frame walk too
	}
	History = `XCOMHISTORY;
	for (Frame = Max(FromFrame - ExtraFrames, 0); Frame <= ToFrame && Frame < History.GetNumGameStates(); Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		Context = GameState != none ? GameState.GetContext() : none;
		if (Context == none || Context.InterruptionStatus == eInterruptionStatus_None)
		{
			continue;
		}
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop interrupts (" $ Who $ "): frame" @ Frame @ Context.InterruptionStatus @ "interrupted-from=" $ Context.InterruptionHistoryIndex @ "resumes-at=" $ Context.ResumeHistoryIndex @ "(" $ Context.SummaryString() $ ")", , 'X2TC');
	}
}

// Total bytes and bunches waiting in the network manager's outgoing queue. Read before
// and after a send, the difference is that send's size as queued (whether that is the
// size on the wire, compressed or not, isn't known from the script source).
function CountOutData(XComGameStateNetworkManager NetworkMgr, out int Bytes, out int Bunches)
{
	local int i;

	Bytes = 0;
	Bunches = NetworkMgr.OutGameData.Length;
	for (i = 0; i < NetworkMgr.OutGameData.Length; i++)
	{
		Bytes += NetworkMgr.OutGameData[i].GameStateRaw.Length;
	}
}

// The distinct data types of the outgoing bunches from FirstIndex on, as numbers (the
// order of eGameDataType, XComGameStateNetworkManager.uc L23-33: 1 History, 2 GameState,
// 3 MergeGameState, 6 GameStateContext, 7 HistoryDelta), e.g. "7" or "1,7".
function string QueuedTypes(XComGameStateNetworkManager NetworkMgr, int FirstIndex)
{
	local array<int> Seen;
	local string Text;
	local int i, TypeId;

	for (i = Max(FirstIndex, 0); i < NetworkMgr.OutGameData.Length; i++)
	{
		TypeId = int(NetworkMgr.OutGameData[i].GameDataType);
		if (Seen.Find(TypeId) == INDEX_NONE)
		{
			Seen.AddItem(TypeId);
			Text $= (Text == "" ? "" : ",") $ TypeId;
		}
	}
	return Text == "" ? "none" : Text;
}

// "team T turn N" for the player whose turn it is on this machine, or "no player turn".
function string CurrentTurnText()
{
	local X2TacticalGameRuleset Rules;
	local XComGameState_Player PlayerState;

	Rules = `TACTICALRULES;
	if (Rules == none || Rules.CachedUnitActionPlayerRef.ObjectID <= 0)
	{
		return "no player turn";
	}
	PlayerState = XComGameState_Player(`XCOMHISTORY.GetGameStateForObjectID(Rules.CachedUnitActionPlayerRef.ObjectID));
	if (PlayerState == none)
	{
		return "no player turn";
	}
	return "team" @ int(PlayerState.TeamFlag) @ "turn" @ PlayerState.PlayerTurnCount;
}

// Host: log the player-turn starts in frames not checked yet.
function HostScanTurns()
{
	local int LastFrame;

	local int EndFrame;

	LastFrame = `XCOMHISTORY.GetNumGameStates() - 1;
	if (LastFrame > HostTurnScanFrame)
	{
		LogTurnBegins("host", HostTurnScanFrame + 1, LastFrame);
		// The end of the battle (win, loss or full evac).
		EndFrame = FindGameEndFrame(HostTurnScanFrame + 1, LastFrame);
		if (EndFrame >= 0 && !bMissionEnded)
		{
			bMissionEnded = true;
			MissionEndFrame = EndFrame;
			MissionEndSecond = Seconds;
			MissionEndAckedSecond = -1;
			bMissionEndFrameAcked = false;
			`log("Coop mission end (host): end-of-battle frame" @ EndFrame $ "," @ MissionResultText() $ "; sending it to the guest, then closing the co-op session", , 'X2TC');
		}
		HostTurnScanFrame = LastFrame;
	}
}

// Both: the first end-of-battle frame (eGameRule_TacticalGameEnd, built by
// X2TacticalGameRuleset.EndBattle L282) in FromFrame..ToFrame, or -1.
static function int FindGameEndFrame(int FromFrame, int ToFrame)
{
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext_TacticalGameRule RuleContext;
	local int Frame;

	History = `XCOMHISTORY;
	for (Frame = Max(FromFrame, 0); Frame <= ToFrame && Frame < History.GetNumGameStates(); Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		if (GameState == none)
		{
			continue;
		}
		RuleContext = XComGameStateContext_TacticalGameRule(GameState.GetContext());
		if (RuleContext != none && RuleContext.GameRuleType == eGameRule_TacticalGameEnd)
		{
			return Frame;
		}
	}
	return -1;
}

// "XCOM won" / "XCOM lost" from the battle data (bLocalPlayerWon, set when the end
// frame is built, XComGameState_BattleData.uc L161; the host plays XCOM).
static function string MissionResultText()
{
	local XComGameState_BattleData BattleData;

	BattleData = XComGameState_BattleData(`XCOMHISTORY.GetSingleGameStateObjectForClass(class'XComGameState_BattleData', true));
	if (BattleData == none)
	{
		return "result unknown (no battle data)";
	}
	if (BattleData.bLocalPlayerWon)
	{
		return "XCOM won";
	}
	return "XCOM lost";
}

// Host, every poll after the mission ended: once the guest has the end frame,
// wait MISSION_END_DISCONNECT_SECONDS and close the session; give up waiting after
// MISSION_END_MAX_SECONDS.
function HostCheckMissionEnd()
{
	if (!bMissionEnded || Role != eCoopRole_Host)
	{
		return;
	}
	if (!bMissionEndFrameAcked && bGuestFollowing && !bPartialInFlight && LastSentFrames > MissionEndFrame)
	{
		bMissionEndFrameAcked = true;
		`log("Coop mission end (host): the guest has the end frame (sent frames" @ LastSentFrames $ "); waiting for its \"mission over\" dialog (up to" @ MISSION_END_MAX_SECONDS $ "s)", , 'X2TC');
	}
	if (!bGuestFollowing && MissionEndAckedSecond < 0)
	{
		HostEndSession("mission over, the guest already left");
	}
	else if (MissionEndAckedSecond >= 0 && Seconds - MissionEndAckedSecond >= MISSION_END_DISCONNECT_SECONDS)
	{
		HostEndSession("mission over, guest informed");
	}
	else if (Seconds - MissionEndSecond >= MISSION_END_MAX_SECONDS)
	{
		HostEndSession("mission over, no confirmation from the guest after" @ MISSION_END_MAX_SECONDS $ "s (following=" $ bGuestFollowing $ ")");
	}
}

// Host: close the co-op connection and forget the session, so the next mission
// can HOST again. The host's own game goes on (summary screen, campaign).
function HostEndSession(string Why)
{
	`log("Coop mission end (host): closing the co-op session (" $ Why $ "); frames=" $ `XCOMHISTORY.GetNumGameStates() @ "partials sent=" $ PartialSends, , 'X2TC');
	if (bEndTurnIconDisabled)
	{
		class'X2TC_CoopTurnUI'.static.SetEndTurnIconEnabled(true);
	}
	bHostLocked = false; // no input change: the game owns the input after the battle
	bBannerShown = false;
	if (ShownBannerText != "")
	{
		ShownBannerText = "";
		class'X2TC_CoopTurnUI'.static.HideBanner();
	}
	class'X2TC_CoopTurnUI'.static.SetStatusText("");
	class'X2TC_CoopTurnUI'.static.SyncCameraCheckbox();
	// As the guest's LEAVE does: the game's own connection-error handling stays out.
	TearDown("host session closed", true);
	`log("Coop mission end (host): session closed; HOST works again in the next mission", , 'X2TC');
}

// Logs "Coop sync (<who>): turn begin, team T turn count N, frame F" for every
// player-turn start in frames FromFrame..ToFrame. Host and guest log the same lines if
// their histories match.
static function LogTurnBegins(string Who, int FromFrame, int ToFrame)
{
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext_TacticalGameRule RuleContext;
	local XComGameState_Player PlayerState;
	local int Frame;

	if (!class'X2TC_CoopFixes'.static.Verbose())
	{
		return; // 1.0.1: logging only; skip the frame walk too
	}
	History = `XCOMHISTORY;
	for (Frame = Max(FromFrame, 0); Frame <= ToFrame && Frame < History.GetNumGameStates(); Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		if (GameState == none)
		{
			continue;
		}
		RuleContext = XComGameStateContext_TacticalGameRule(GameState.GetContext());
		if (RuleContext == none || RuleContext.GameRuleType != eGameRule_PlayerTurnBegin)
		{
			continue;
		}
		PlayerState = XComGameState_Player(History.GetGameStateForObjectID(RuleContext.PlayerRef.ObjectID, eReturnType_Reference, Frame));
		if (PlayerState != none)
		{
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop sync (" $ Who $ "): turn begin, team" @ int(PlayerState.TeamFlag) @ "turn count" @ PlayerState.PlayerTurnCount $ ", frame" @ Frame, , 'X2TC');
		}
		else
		{
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop sync (" $ Who $ "): turn begin, player object" @ RuleContext.PlayerRef.ObjectID $ ", frame" @ Frame, , 'X2TC');
		}
	}
}

// The mission's plot name from the battle data, or "unknown". (Not personal data.)
static function string GetPlotName(XComGameStateHistory History)
{
	local XComGameState_BattleData BattleData;

	BattleData = XComGameState_BattleData(History.GetSingleGameStateObjectForClass(class'XComGameState_BattleData', true));
	if (BattleData == none || BattleData.MapData.PlotMapName == "")
	{
		return "unknown";
	}
	return BattleData.MapData.PlotMapName;
}

function OnAcceptedConnection(int ConnectionIdx)
{
	`log("Coop" @ RoleName() $ ": connection accepted (connection" @ ConnectionIdx $ ")", , 'X2TC');
}

function OnConnectionClosed(int ConnectionIdx)
{
	local X2TC_CoopReplayMgr Follower;

	`log("Coop" @ RoleName() $ ": connection closed (connection" @ ConnectionIdx $ ")", , 'X2TC');
	// 1.0.18: after a finished mission the host closing the session is expected; no
	// "disconnected" line then (Kc). 1.0.19: also once the replay has passed the
	// end-of-battle frame (the host closed 2 s before the summary in the 1.0.18 run).
	Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
	if (Role != eCoopRole_Host && !bMissionEnded && !(Follower != none && Follower.MissionEndFrameSeen >= 0))
	{
		class'X2TC_CoopStatus'.static.Show("disconnected from the host", true);
	}
	// The guest in a mission lost the host (the host quit, crashed or closed the
	// session): tell the player and offer the way back to the main menu.
	if (Role == eCoopRole_Guest && bFollowerInstalled)
	{
		Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
		if (bMissionEnded)
		{
			`log("Coop mission end (guest): the host closed the session after the mission (expected)", , 'X2TC');
		}
		else if (Follower != none && Follower.MissionEndFrameSeen >= 0)
		{
			// The replay already passed the end of the battle; "mission over"
			// follows once its last animations finish (CheckMissionEnd).
			`log("Coop mission end (guest): the host closed the session after the end frame; showing \"mission over\" when the replay is done", , 'X2TC');
		}
		else if (bClosingOnPurpose)
		{
			// 1.0.1: this PC left (LEAVE, or the map closing); no dialog on the way out.
			`log("Coop guest: connection closed by this PC (leaving)", , 'X2TC');
		}
		else
		{
			`log("Coop guest: WARNING: the host disconnected during the mission (frames=" $ `XCOMHISTORY.GetNumGameStates() $ ")", , 'X2TC');
			// 1.0.2: disconnect at the next poll, not only when the dialog is clicked. While
			// the dialog stayed up, this PC's network driver kept running, and the host's next
			// mission accepted it as an extra connection; its timeout then looked like the
			// partner leaving. Disconnecting shuts the driver down, as LEAVE does. Not from
			// inside this handler: Disconnect raises another close notification.
			if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_DROP_LINK))
			{
				bGuestDropPending = true;
			}
			ShowGuestLeaveDialog("CO-OP: HOST DISCONNECTED", "The connection to the host was lost. Returning to main menu.");
		}
	}
	if (Role == eCoopRole_Host)
	{
		// 1.0.2: decide at the next poll (HostCheckClosedConnection). While this handler
		// runs, the closing connection still counts; one poll later a real leave reads 0
		// connections, while a stale extra connection's close leaves the partner's in place.
		bHostClosePending = true;
	}
}

// Host, from Poll: a connection closed since the last poll. With none left, the partner is
// gone (status and HostPartnerGone, as before 1.0.2). With one left, an extra connection
// closed (for example the partner's old connection from the previous mission, accepted
// when this mission started hosting), and the partner is still here.
function HostCheckClosedConnection(int NumConnections)
{
	bHostClosePending = false;
	if (NumConnections == 0)
	{
		class'X2TC_CoopStatus'.static.Show("partner disconnected", true);
		HostPartnerGone();
	}
	else
	{
		`log("Coop host: an extra connection closed; the partner is still connected (connections=" $ NumConnections $ ")", , 'X2TC');
	}
}

// Host: the partner's connection closed. Stop sending and play on alone, and let the
// partner rejoin this mission: owners, remembered assignments and the Steam session stay,
// so a rejoining partner gets its soldiers back, and the next ping checks the version and
// content again. 1.0.1: also when the partner left before its replay started (while it
// was still receiving the mission); before, that case kept "history already sent" and
// refused every rejoin.
function HostPartnerGone()
{
	if (bGuestFollowing || bHistorySent)
	{
		`log("Coop host: the partner is gone (" $ (bGuestFollowing ? "it was following" : "before its replay started") $ "); partial history sends stopped, the mission goes on", , 'X2TC');
		bGuestFollowing = false;
		bPartialInFlight = false;
		bMovePending = false;
		PendingGuestMoves.Length = 0;
		bAbilityPending = false;
		// The contexts sent so far point into this map; release them now (the server
		// stays up). Without this, leaving the map afterwards crashed.
		ReleaseNetworkData("the guest left", false);
		// HostTurnUI no longer runs, so undo its lock, banner and End Turn icon here
		// (otherwise FRIENDLY ACTION stays up and the host can't act or save).
		bBannerShown = false;
		if (bHostLocked)
		{
			UnlockHost("the partner left");
		}
		if (bEndTurnIconDisabled)
		{
			bEndTurnIconDisabled = false;
			class'X2TC_CoopTurnUI'.static.SetEndTurnIconEnabled(true);
		}
		UpdateBanner();
		GetPacer().DropHeld("the partner left");
		bHistorySent = false;
		`log("Coop host: the partner can rejoin; a rejoin will get the whole mission again", , 'X2TC');
	}
	bGuestReady = false;
	ResetContentState();
}

// Both: log a gap between polls longer than HITCH_SECONDS (a freeze or a long
// frame, e.g. while a large history is processed).
function LogHitch()
{
	local WorldInfo World;
	local float Now;

	World = class'WorldInfo'.static.GetWorldInfo();
	if (World == none)
	{
		return;
	}
	Now = World.RealTimeSeconds;
	if (LastPollRealTime > 0 && Now - LastPollRealTime > HITCH_SECONDS)
	{
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop" @ RoleName() $ ": hitch, poll gap" @ (Now - LastPollRealTime) $ "s (frames=" $ `XCOMHISTORY.GetNumGameStates() $ ")", , 'X2TC');
	}
	LastPollRealTime = Now;
}

// 1.0.7 / 1.0.8, guest: drop expired or replayed per-unit pending order entries,
// clearing stale m_bIsMoving only if the unit is no longer being visualized.
function PruneGuestPendingOrders()
{
	local X2TC_CoopReplayMgr Follower;
	local XComGameState_Unit UnitState;
	local XGUnit UnitVisualizer;
	local float Now;
	local int ReplayFrame, i;
	local bool bExpired, bStepped;

	Now = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
	ReplayFrame = Follower != none ? Follower.CurrentHistoryFrame : `XCOMHISTORY.GetNumGameStates();
	for (i = GuestOrderUnitIDs.Length - 1; i >= 0; i--)
	{
		bExpired = (GuestOrderTimes[i] <= 0 || Now - GuestOrderTimes[i] > GUEST_ORDER_TIMEOUT_SECONDS || Now < GuestOrderTimes[i]);
		bStepped = ReplayedUnitAction(GuestOrderUnitIDs[i], GuestOrderFrames[i], ReplayFrame);
		if (bExpired || bStepped)
		{
			UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(GuestOrderUnitIDs[i]));
			UnitVisualizer = UnitState != none ? XGUnit(UnitState.GetVisualizer()) : none;
			if (UnitVisualizer != none && UnitVisualizer.m_bIsMoving
				&& (`XCOMVISUALIZATIONMGR == none || !`XCOMVISUALIZATIONMGR.IsActorBeingVisualized(UnitVisualizer)))
			{
				ClearMovingMark(GuestOrderUnitIDs[i]);
			}
			GuestOrderUnitIDs.Remove(i, 1);
			GuestOrderTimes.Remove(i, 1);
			GuestOrderFrames.Remove(i, 1);
		}
	}
}

// Guest: true if a frame from FromFrame up to ToFrame (the replay's current frame) is an
// ability (a move included) whose source is this unit, i.e. the host played its order.
// Another unit's frame doesn't count: under simultaneous moves it can arrive first.
function bool ReplayedUnitAction(int UnitID, int FromFrame, int ToFrame)
{
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext_Ability AbilityContext;
	local int Frame, LastFrame;

	History = `XCOMHISTORY;
	LastFrame = Min(ToFrame, History.GetNumGameStates() - 1);
	LastFrame = Min(LastFrame, FromFrame + 200);
	for (Frame = Max(FromFrame, 0); Frame <= LastFrame; Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		AbilityContext = GameState != none ? XComGameStateContext_Ability(GameState.GetContext()) : none;
		if (AbilityContext != none && AbilityContext.InputContext.SourceObject.ObjectID == UnitID)
		{
			return true;
		}
	}
	return false;
}

function bool IsGuestUnitPending(int UnitID)
{
	if (UnitID <= 0)
	{
		return false;
	}
	PruneGuestPendingOrders();
	return GuestOrderUnitIDs.Find(UnitID) != INDEX_NONE;
}

function RecordGuestOrder(int UnitID, int FramesNow)
{
	local int Index;
	local float Now;

	if (UnitID <= 0)
	{
		return;
	}
	Now = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	Index = GuestOrderUnitIDs.Find(UnitID);
	if (Index != INDEX_NONE)
	{
		GuestOrderTimes[Index] = Now;
		GuestOrderFrames[Index] = FramesNow;
		return;
	}
	GuestOrderUnitIDs.AddItem(UnitID);
	GuestOrderTimes.AddItem(Now);
	GuestOrderFrames.AddItem(FramesNow);
}

function ClearGuestPendingUnit(int UnitID)
{
	local int Index;

	if (UnitID <= 0)
	{
		return;
	}
	Index = GuestOrderUnitIDs.Find(UnitID);
	if (Index != INDEX_NONE)
	{
		GuestOrderUnitIDs.Remove(Index, 1);
		GuestOrderTimes.Remove(Index, 1);
		GuestOrderFrames.Remove(Index, 1);
	}
}

// 0.9.4 / 1.0.7 / 1.0.8, guest: when FIX_SIMULTANEOUS is on, blocks duplicate orders
// on the same unit (whether pending or still visualizing) while letting the guest move others.
function bool GuestOrderPending(string What, int UnitID)
{
	local XComGameState_Unit UnitState;
	local XGUnit UnitVisualizer;

	if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SIMULTANEOUS))
	{
		if (IsGuestUnitPending(UnitID))
		{
			`log("Coop guest:" @ What @ "for unit" @ UnitID @ "not sent: unit" @ UnitID @ "still has an order pending", , 'X2TC');
			class'X2TC_CoopStatus'.static.Show("waiting for the host on unit" @ UnitID, true);
			return true;
		}
		UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(UnitID));
		UnitVisualizer = UnitState != none ? XGUnit(UnitState.GetVisualizer()) : none;
		if (UnitVisualizer != none && `XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.IsActorBeingVisualized(UnitVisualizer))
		{
			`log("Coop guest:" @ What @ "for unit" @ UnitID @ "not sent: unit" @ UnitID @ "is still animating", , 'X2TC');
			class'X2TC_CoopStatus'.static.Show("unit" @ UnitID @ "is still moving: order not sent", true); // 1.0.13
			return true;
		}
		return false;
	}
	// 0.9.8: 8 s (was 15): an order the host applied with no new frame held the
	// partner's next order that long. The clock restarts with each map, hence <= 0 too.
	if (LastOwnActionTime <= 0 || class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds - LastOwnActionTime > 8.0
		|| class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds < LastOwnActionTime)
	{
		return false;
	}
	if (`XCOMHISTORY.GetNumGameStates() > LastOwnActionFrames)
	{
		return false;
	}
	`log("Coop guest:" @ What @ "for unit" @ UnitID @ "not sent: the last order (unit" @ LastOwnActionUnitID $ ") has no result yet", , 'X2TC');
	class'X2TC_CoopStatus'.static.Show("waiting for the host to play your last order", true);
	return true;
}

// Guest: send a captured move (unit and path tiles) to the host.
function SendGuestMove(int UnitID, array<TTile> Tiles, int FramesNow)
{
	local array<byte> Params;
	local float Now;

	// 0.8.8: the same move captured twice (same unit and tile count, under 1 s apart)
	// made the soldier snap back and move again with its second action. A repeat to the
	// same last tile within 3 s is dropped.
	Now = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	if (GuestOrderPending("move", UnitID))
	{
		DroppedMoveUnitID = UnitID; // 0.9.8: the game marks the unit as moving anyway
		return;
	}
	if (Tiles.Length > 0 && UnitID == LastGuestMoveUnitID && Now - LastOwnActionTime < 3.0
		&& Tiles[Tiles.Length - 1] == LastGuestMoveDest)
	{
		`log("Coop guest: the same move again within 3 s (unit" @ UnitID $ "); not sent", , 'X2TC');
		DroppedMoveUnitID = UnitID;
		return;
	}
	if (Tiles.Length > 0)
	{
		LastGuestMoveDest = Tiles[Tiles.Length - 1];
	}

	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(UnitID, Params);
	AddTileParams(Tiles, Params);
	if (!SendCoopCommand(CMD_GUEST_MOVE, Params))
	{
		DroppedMoveUnitID = UnitID; // the mark is set after this returns; the next poll clears it
		class'X2TC_CoopStatus'.static.Show("move too large to send", true);
		return;
	}
	ClearReadySent();
	RecordGuestOrder(UnitID, FramesNow);
	LastOwnActionUnitID = UnitID;
	LastOwnActionTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	LastOwnActionFrames = FramesNow;
	MovesSent++;
	LastGuestMoveUnitID = UnitID;
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop guest: captured move" @ MovesSent @ "(unit" @ UnitID $ "," @ Tiles.Length @ "tiles), sent; not applied locally (frames=" $ FramesNow $ ")", , 'X2TC');
	// 1.0.8 logging: the destination and how current the partner's screen was
	if (class'X2TC_CoopFixes'.static.Verbose() && Tiles.Length > 0) `log("Coop aim (guest): move unit" @ UnitID @ "to tile" @ Tiles[Tiles.Length - 1].X $ "," $ Tiles[Tiles.Length - 1].Y $ "," $ Tiles[Tiles.Length - 1].Z $ ";" @ GuestViewText(), , 'X2TC');
}

// Guest: the controller marks a unit as moving when it submits a path
// (XComTacticalController.PerformPath L1104-1109) and refuses further orders for it while
// the mark is set (L1098). The guest's own submit is never applied, so clear the mark
// when the host answers; an applied move then plays from the host's frames. The tutorial
// does the same after a refused submission (XComTutorialMgr.ResetUnitIsMoving L590-593).
function ClearGuestUnitMoving()
{
	ClearMovingMark(LastGuestMoveUnitID);
}

// 0.9.8: one unit's moving mark (the move went to the host, or was dropped).
function ClearMovingMark(int UnitID)
{
	local XComGameState_Unit UnitState;
	local XGUnit UnitVisualizer;

	if (Role != eCoopRole_Guest || UnitID <= 0)
	{
		return;
	}
	UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(UnitID));
	if (UnitState != none)
	{
		UnitVisualizer = XGUnit(UnitState.GetVisualizer());
	}
	if (UnitVisualizer != none && UnitVisualizer.m_bIsMoving)
	{
		UnitVisualizer.m_bIsMoving = false;
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop guest: cleared the moving mark on unit" @ UnitID, , 'X2TC');
	}
}

// Hack routing: "CANCEL" or "reward option N".
static function string HackOptionText(int Option)
{
	if (Option == 0)
	{
		return "CANCEL";
	}
	return "reward option" @ string(Option);
}

// The hack screen on this machine's screen stack, or none.
static function UIHackingScreen FindHackScreen()
{
	local XComPresentationLayer Pres;

	Pres = class'X2TC_CoopTurnUI'.static.GetPres();
	if (Pres == none || Pres.ScreenStack == none)
	{
		return none;
	}
	return UIHackingScreen(Pres.ScreenStack.GetScreen(class'UIHackingScreen'));
}

// Guest: a hack's FinalizeHack (or CancelHack) visual is merged into the hack action's
// tree while that action still waits for its screen (FinalizeHackAbility_MergeVisualization,
// Highlander X2Ability_DefaultAbilitySet.uc L2119-2160). On the guest the result frame
// always comes later from the host, so a screen that finished first (e.g. the other
// player's copy ended after 0.5 s) left nothing to merge into ("InsertSubtree called with
// a NULL InsertionTreeNode") and the visualizer stalled, freezing the guest. Hold the screen's "done" callback
// (X2Action_Hack.SetupHackingScreen sets OnHackingComplete, L238) until the replay has
// passed the result frame for this target; then end the screen through its own HackEnded
// (UIHackingScreen.uc L490-498). Part of the "Hacks" fix switch.
function GuestHoldHack(UIHackingScreen HackScreen, bool bMine)
{
	if (HeldHackScreen != none)
	{
		`log("Coop hack (guest): a new hack screen opened while another was held; releasing the old one", , 'X2TC');
		ReleaseHeldHack("a new hack screen opened");
	}
	HeldHackScreen = HackScreen;
	HeldHackComplete = HackScreen.OnHackingComplete;
	HackScreen.OnHackingComplete = OnHeldHackScreenDone;
	HeldHackTargetID = HackScreen.OriginalContext != none ? HackScreen.OriginalContext.InputContext.PrimaryTarget.ObjectID : -1;
	HeldHackFinalizeName = HackScreen.FinalizeHackAbility != none ? HackScreen.FinalizeHackAbility.GetMyTemplateName() : '';
	HeldHackCancelName = HackScreen.CancelHackAbility != none ? HackScreen.CancelHackAbility.GetMyTemplateName() : '';
	HeldHackScanFrame = `XCOMHISTORY.GetNumGameStates();
	// 0.9.10: from the hack's own frame. A hack enters the history only once it's finished,
	// so the other player's hack and its result arrive in the same update; the result was
	// already in the history and never checked.
	if (HackScreen.OriginalContext != none && HackScreen.OriginalContext.AssociatedState != none
		&& HackScreen.OriginalContext.AssociatedState.HistoryIndex >= 0
		&& HackScreen.OriginalContext.AssociatedState.HistoryIndex < HeldHackScanFrame)
	{
		HeldHackScanFrame = HackScreen.OriginalContext.AssociatedState.HistoryIndex + 1;
	}
	bHeldHackMine = bMine;
	bHeldHackScreenDone = false;
	bHeldHackResultSeen = false;
	HeldHackTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	`log("Coop hack (guest): holding the hack screen until its result is replayed (target" @ HeldHackTargetID $ ", result abilities" @ HeldHackFinalizeName $ "/" $ HeldHackCancelName $ ", started here=" $ bMine $ ", from frame" @ HeldHackScanFrame $ ")", , 'X2TC');
}

// The held screen's own end (its owner pressed a key after the result, or cancelled).
function OnHeldHackScreenDone()
{
	bHeldHackScreenDone = true;
	`log("Coop hack (guest): the hack screen is done (result replayed=" $ bHeldHackResultSeen $ ")", , 'X2TC');
	MaybeReleaseHeldHack();
}

// Called by the follower after each replay step: did the replay pass the result frame?
static function GuestCheckHackResult()
{
	local X2TC_CoopSession Session;

	Session = FindGuestSession();
	if (Session != none && Session.HeldHackScreen != none)
	{
		Session.CheckHeldHackResult();
	}
}

function CheckHeldHackResult()
{
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext_Ability AbilityContext;
	local X2TC_CoopReplayMgr Follower;
	local int Frame, LastFrame;

	Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
	if (Follower == none || bHeldHackResultSeen)
	{
		return;
	}
	History = `XCOMHISTORY;
	LastFrame = Min(Follower.CurrentHistoryFrame, History.GetNumGameStates() - 1);
	for (Frame = HeldHackScanFrame; Frame <= LastFrame; Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		AbilityContext = GameState != none ? XComGameStateContext_Ability(GameState.GetContext()) : none;
		if (AbilityContext != none && AbilityContext.InputContext.PrimaryTarget.ObjectID == HeldHackTargetID
			&& (AbilityContext.InputContext.AbilityTemplateName == HeldHackFinalizeName || AbilityContext.InputContext.AbilityTemplateName == HeldHackCancelName))
		{
			bHeldHackResultSeen = true;
			`log("Coop hack (guest): the replay passed the hack's result," @ AbilityContext.InputContext.AbilityTemplateName @ "at frame" @ Frame, , 'X2TC');
			if (bHackMeterWaiting && AbilityContext.InputContext.AbilityTemplateName == HeldHackFinalizeName)
			{
				ShowHostHackRoll(AbilityContext); // 0.9.9
			}
			break;
		}
	}
	HeldHackScanFrame = Max(HeldHackScanFrame, LastFrame + 1);
	MaybeReleaseHeldHack();
}

// Release once the result has been replayed and (for the guest's own hack) its screen is
// done; the other player's copy is released on the result alone. After
// HACK_HOLD_MAX_SECONDS, release anyway (a stall is better than a permanent freeze).
function MaybeReleaseHeldHack()
{
	if (HeldHackScreen == none)
	{
		return;
	}
	if (bHeldHackResultSeen && (bHeldHackScreenDone || !bHeldHackMine))
	{
		ReleaseHeldHack("result replayed");
	}
	// 0.9.9: the meter was given the host's roll but never reported its end (no "press a
	// key" yet). A guess that the Flash calls failed; don't hold the screen for minutes.
	else if (HackMeterShownTime > 0 && !HeldHackScreen.bWaitingForInput
		&& class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds - HackMeterShownTime > HACK_METER_DONE_SECONDS)
	{
		ReleaseHeldHack("the meter showed the host's roll" @ int(HACK_METER_DONE_SECONDS) $ "s ago and never finished");
	}
	else if (class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds - HeldHackTime > HACK_HOLD_MAX_SECONDS)
	{
		ReleaseHeldHack("no result after" @ HACK_HOLD_MAX_SECONDS $ "s");
	}
}

function ReleaseHeldHack(string Why)
{
	local UIHackingScreen Screen;

	Screen = HeldHackScreen;
	if (Screen == none)
	{
		return;
	}
	Screen.OnHackingComplete = HeldHackComplete;
	if (bHackMeterWaiting)
	{
		class'X2TC_CoopStatus'.static.Show("hack: no roll from the host", true); // 0.9.9
	}
	ClearHeldHack();
	`log("Coop hack (guest): hack screen released (" $ Why $ ")", , 'X2TC');
	// 0.9.9: the screen's OnInit timer sets "hack UI busy" 3.3 s after it opens (Highlander
	// UIHackingScreen.uc L190, L231-240). A release before then left the flag on for good,
	// so the mouse no longer moved the cursor. The game's own
	// cancel clears the same timer (L420).
	if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_HACK_ROUTING))
	{
		Screen.ClearTimer('StartScaryComputerLoopAkEvent');
	}
	// The screen's owner is its hack action (X2Action_Hack.SetupHackingScreen spawns it
	// with the action as owner). If the release lands while the soldier's begin animation
	// still plays, the action resets its "UI done" flag afterwards and waits forever
	// (X2Action_Hack.uc L466-480), a soft lock. TickHackNudge repeats the action's own
	// callback until it completes.
	if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_HACK_ROUTING))
	{
		NudgeHackAction = X2Action_Hack(Screen.Owner);
		NudgeStartTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
		NudgeLastTime = NudgeStartTime;
		NudgeCount = 0;
	}
	Screen.HackEnded(); // calls the hack action's own callback, then clears the UI busy flag
}

// Guest, five times a second: once a second after a release, call the hack
// action's public OnHackingUIComplete (X2Action_Hack.uc L197) again while the action
// hasn't completed; harmless once it waits (it only sets the flag). Stops when the action
// completes, or after HACK_NUDGE_MAX_SECONDS.
function TickHackNudge()
{
	local float Now;

	if (NudgeHackAction == none)
	{
		return;
	}
	Now = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	if (NudgeHackAction.bDeleteMe || NudgeHackAction.bCompleted)
	{
		if (NudgeCount > 0)
		{
			`log("Coop hack (guest): the hack action finished after" @ NudgeCount @ "repeated release(s)", , 'X2TC');
		}
		NudgeHackAction = none;
		return;
	}
	if (Now - NudgeStartTime > HACK_NUDGE_MAX_SECONDS)
	{
		`log("Coop hack (guest): the hack action still hadn't finished after" @ int(HACK_NUDGE_MAX_SECONDS) $ "s of repeated releases; stopped", , 'X2TC');
		NudgeHackAction = none;
		return;
	}
	if (Now - NudgeLastTime >= 1.0)
	{
		NudgeLastTime = Now;
		NudgeCount++;
		if (NudgeCount == 1)
		{
			`log("Coop hack (guest): the hack action is still waiting after its release; repeating the release once a second", , 'X2TC');
		}
		NudgeHackAction.OnHackingUIComplete();
	}
}

// Forget the held screen without ending it (session reset, map cleanup).
function ClearHeldHack()
{
	RestoreHackMeterPath();
	HeldHackScreen = none;
	HeldHackComplete = none;
	HeldHackTargetID = -1;
	bHeldHackScreenDone = false;
	bHeldHackResultSeen = false;
	bHackMeterWaiting = false;
	HackMeterShownTime = 0;
	HackMeterNames.Length = 0;
	HackMeterTexts.Length = 0;
}

// 0.9.9, guest: called by X2TC_CoopReplayMgr when its own hack screen's Hack button
// submits FinalizeHack (the choice has just been sent). InitiateHack goes on to fill the
// meter from this PC's roll (Highlander UIHackingScreen.uc L607-635:
// BuildContextFromAbility rolls SYNC_RAND, X2AbilityToHitCalc_Hacking.uc L19), but only the
// host's roll counts. Its meter calls address the screen's Flash path (MCPath), so point it
// at an unused name until the next tick; ShowHostHackRoll makes the same calls with the
// host's roll. A guess: Flash ignores a call to a missing path.
function MuteHackMeter(UIHackingScreen Screen)
{
	local int i;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_HACK_METER)
		|| Screen == none || Screen != HeldHackScreen || !bHeldHackMine || MutedHackScreen != none)
	{
		return;
	}
	// The texts are cached before the roll, as InitiateHack does (L598-605).
	HackMeterNames.Length = 0;
	HackMeterTexts.Length = 0;
	for (i = 0; i < Screen.HackRewards.Length; i++)
	{
		HackMeterNames.AddItem(Screen.HackRewards[i].GetFriendlyName());
		HackMeterTexts.AddItem(Screen.HackRewards[i].GetDescription(none));
	}
	MutedHackScreen = Screen;
	MutedHackMCPath = Screen.MCPath;
	Screen.MCPath = 'X2TC_MutedHackMeter';
	bHackMeterWaiting = true;
	HackMeterShownTime = 0;
	`log("Coop hack (guest): this PC's roll isn't shown; the meter waits for the host's roll (reward option" @ Screen.SelectedHackRewardOption $ ")", , 'X2TC');
	class'X2TC_CoopStatus'.static.Show("hack sent; waiting for the host's roll");
}

// 0.9.9, guest: give the muted screen its Flash path back (next tick, before the host's
// roll is shown, and with the hold).
function RestoreHackMeterPath()
{
	if (MutedHackScreen == none)
	{
		return;
	}
	MutedHackScreen.MCPath = MutedHackMCPath;
	MutedHackScreen = none;
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop hack (guest): hack screen's Flash path restored", , 'X2TC');
}

// 0.9.9, guest: the replay reached the host's FinalizeHack for the guest's own hack. Fill
// the meter as InitiateHack does (L610-635), with the host's roll: a roll under the
// selected reward's chance wins that reward, otherwise reward 0. On a fail the game adds a
// cosmetic second roll to the meter (L620, its own comment); that roll is local to each PC,
// so here the meter shows the true roll.
function ShowHostHackRoll(XComGameStateContext_Ability HostContext)
{
	local UIHackingScreen Screen;
	local int Roll, Selected, RewardIndex, Shown;
	local float Chance;
	local string RewardName, RewardText;
	local bool bFailed;

	Screen = HeldHackScreen;
	RestoreHackMeterPath();
	bHackMeterWaiting = false;
	if (Screen == none || Screen.HackRewards.Length == 0)
	{
		return;
	}
	Roll = HostContext.ResultContext.StatContestResult;
	Selected = Screen.SelectedHackRewardOption;
	Chance = Screen.GetHackChance(Selected);
	RewardIndex = (Roll < Chance) ? Selected : 0;
	if (RewardIndex >= Screen.HackRewards.Length)
	{
		RewardIndex = 0;
	}
	Shown = 100 - Roll;
	RewardName = RewardIndex < HackMeterNames.Length ? HackMeterNames[RewardIndex] : Screen.HackRewards[RewardIndex].GetFriendlyName();
	RewardText = RewardIndex < HackMeterTexts.Length ? HackMeterTexts[RewardIndex] : Screen.HackRewards[RewardIndex].GetDescription(none);
	bFailed = Screen.HackRewards[RewardIndex].bBadThing;
	Screen.AS_SetMeterRolledScore(Shown);
	Screen.AS_UpdateHackComplete(bFailed ? Screen.HackFailedLabel : Screen.HackSuccessLabel, RewardName, RewardText, Screen.HackCompleteAnyKeyToContinue, RewardIndex);
	Screen.AS_InitHack();
	HackMeterShownTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	`log("Coop hack (guest): showing the host's roll" @ Roll @ "(chance" @ int(Chance) $ "% for option" @ Selected $ "; reward" @ RewardIndex @ RewardName $ "; meter" @ Shown $ ")", , 'X2TC');
	class'X2TC_CoopStatus'.static.Show("hack: host's roll shown", true);
}

// 0.9.9, both PCs, once a second while a mission is shared: "hack UI busy" stops the
// HUD's mouse picks (XComHUD.uc L106-114; XComPresentationLayer.uc L650-660), so the
// cursor stops following the mouse. The game sets it only while a hack screen is open or
// the friendly-fire prompt is up (UITacticalHUD_AbilityContainer.uc L860, L876, L885,
// L890). If the UI reads busy on two checks in a row with neither open, the Flash movie
// inited and no modal screen up, the flag is left over: clear it. If it still reads busy
// afterwards, something else is the cause; wait until it isn't (logged once).
function CheckHackBusy()
{
	local XComPresentationLayer Pres;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_HACK_ROUTING))
	{
		return;
	}
	Pres = class'X2TC_CoopTurnUI'.static.GetPres();
	if (Pres == none || Pres.ScreenStack == none || Pres.Get2DMovie() == none)
	{
		return;
	}
	if (!Pres.UIIsBusy())
	{
		HackBusyChecks = 0;
		return;
	}
	if (HackBusyChecks < 0
		|| !Pres.Get2DMovie().bIsInited || Pres.Get2DMovie().HasModalScreens()
		|| Pres.ScreenStack.GetScreen(class'UIHackingScreen') != none
		|| Pres.ScreenStack.GetScreen(class'UIDialogueBox') != none
		|| Pres.IsInState('State_FriendlyFirePopup'))
	{
		if (HackBusyChecks > 0)
		{
			HackBusyChecks = 0;
		}
		return;
	}
	HackBusyChecks++;
	if (HackBusyChecks >= 2)
	{
		Pres.SetHackUIBusy(false);
		HackBusyChecks = Pres.UIIsBusy() ? -1 : 0;
		`log("Coop hack (" $ RoleName() $ "): \"hack UI busy\" was left on with no hack screen or prompt open; cleared (still busy=" $ (HackBusyChecks < 0) $ ")", , 'X2TC');
	}
}

// Guest: its choice on its own hack screen (captured by X2TC_CoopReplayMgr when the
// screen submits FinalizeHack or CancelHack), sent instead of the ability: the host's
// FinalizeHack reads the reward option from the hack screen on its own screen stack
// (X2Ability_DefaultAbilitySet.uc L1787-1800), so the host plays it on its hidden copy.
// X2TC_CoopHackListener marked this watched screen as started (no clicks); the
// host's HostDriveHack clears it again before it plays the partner's choice.
function MarkHackWatchLocked(UIHackingScreen HackScreen)
{
	HackWatchLockedName = HackScreen.Name;
}

function SendHackChoice(int Option)
{
	local array<byte> Params;

	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Option, Params);
	SendCoopCommand(CMD_HACK_CHOICE, Params);
	`log("Coop hack (guest): sent" @ HackOptionText(Option) @ "to the host (frames=" $ `XCOMHISTORY.GetNumGameStates() $ ")", , 'X2TC');
}

// Host, five times a second while a hack choice is pending or running: apply the
// guest's choice on the host's hidden hack screen (X2TC_CoopHackListener hid it), as the
// screen's own buttons would (UIHackingScreen.InitiateHack L501-553, OnCancel L326-343):
// the host's game rolls and submits FinalizeHack (or CancelHack) itself. Then, once the
// hidden screen shows its result and waits for a key (bWaitingForInput, OnCommand
// "HackEnded" L434-447), end it so the hack action carries on (HackEnded L490-498).
function HostDriveHack()
{
	local UIHackingScreen HackScreen;
	local XComGameStateHistory History;
	local float Now;
	local int Option;

	Now = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	HackScreen = FindHackScreen();

	if (bHostHackDriven)
	{
		if (HackScreen == none)
		{
			bHostHackDriven = false;
			`log("Coop hack (host): the hidden hack screen closed by itself", , 'X2TC');
			return;
		}
		if (HackScreen.bWaitingForInput || Now - HostHackDrivenTime > HACK_RESULT_WAIT_SECONDS)
		{
			bHostHackDriven = false;
			`log("Coop hack (host): the hidden screen's result is done (waiting for a key=" $ HackScreen.bWaitingForInput $ ", after" @ (Now - HostHackDrivenTime) $ "s); ending it", , 'X2TC');
			HackScreen.HackEnded();
		}
		return;
	}

	if (PendingHackOption < 0)
	{
		return;
	}
	if (HackScreen == none)
	{
		if (Now - PendingHackTime > HACK_CHOICE_WAIT_SECONDS)
		{
			`log("Coop hack (host): no hack screen opened within" @ HACK_CHOICE_WAIT_SECONDS $ "s; the partner's" @ HackOptionText(PendingHackOption) @ "is dropped", , 'X2TC');
			PendingHackOption = -1;
		}
		return;
	}
	Option = PendingHackOption;
	PendingHackOption = -1;
	if (class'X2TC_CoopOwnership'.static.GetOwner(HackScreen.UnitState) != class'X2TC_CoopOwnership'.const.OWNER_GUEST)
	{
		`log("Coop hack (host): the open hack screen is for unit" @ (HackScreen.UnitState != none ? HackScreen.UnitState.ObjectID : -1) $ ", not a partner's soldier; the partner's choice is dropped", , 'X2TC');
		return;
	}
	// A lock set by the watcher fix isn't a real start; clear it so the screen's own
	// InitiateHack / OnCancel run (both assert the flag is false, UIHackingScreen.uc L330, L510;
	// the Highlander's OnCancel also returns early while it's set, its L412).
	if (HackScreen.m_hackStarted && HackWatchLockedName != '' && HackScreen.Name == HackWatchLockedName)
	{
		HackScreen.m_hackStarted = false;
		HackWatchLockedName = '';
		`log("Coop hack (host): watcher lock cleared to play the partner's choice", , 'X2TC');
	}
	if (HackScreen.m_hackStarted)
	{
		`log("Coop hack (host): the hidden hack already started; the partner's choice is dropped", , 'X2TC');
		return;
	}
	if (Option == 0)
	{
		if (HackScreen.CancelHackAbility == none)
		{
			`log("Coop hack (host): this hack can't be cancelled; the partner's cancel is dropped", , 'X2TC');
			return;
		}
		`log("Coop hack (host): cancelling the hack of unit" @ HackScreen.UnitState.ObjectID @ "on the hidden screen", , 'X2TC');
		HackScreen.OnCancel();
		return;
	}
	HackScreen.SelectedHackRewardOption = Option;
	`log("Coop hack (host): starting the hack of unit" @ HackScreen.UnitState.ObjectID @ "with" @ HackOptionText(Option) @ "(chance" @ HackScreen.GetHackChance(Option) $ "%) on the hidden screen", , 'X2TC');
	HackScreen.InitiateHack();
	bHostHackDriven = true;
	HostHackDrivenTime = Now;
	History = `XCOMHISTORY;
	// 1.0.1: the hack's result is a latent submission that lands later, so the newest frame
	// here isn't it (the old line logged an unrelated "StandardMove (roll 0)"). The roll
	// shows on the partner's "showing the host's roll" line.
	`log("Coop hack (host): hack started on the hidden screen; its result follows in a later frame (frames now" @ History.GetNumGameStates() $ ")", , 'X2TC');
}

// Guest: send a captured ability (template, source, primary target, target locations)
// to the host.
function SendGuestAbility(XComGameStateContext_Ability AbilityContext, int FramesNow)
{
	local array<byte> Params;
	local int i;
	local vector Loc;
	local array<TTile> PathTiles;

	if (GuestOrderPending(string(AbilityContext.InputContext.AbilityTemplateName), AbilityContext.InputContext.SourceObject.ObjectID))
	{
		// 1.0.8 logging: where the dropped click aimed (the aiming screen closes anyway)
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop aim (guest): dropped" @ AbilityContext.InputContext.AbilityTemplateName @ "unit" @ AbilityContext.InputContext.SourceObject.ObjectID @ AimText(AbilityContext.InputContext.TargetLocations, AbilityContext.InputContext.MultiTargets) $ ";" @ GuestViewText(), , 'X2TC');
		return;
	}
	class'XComGameStateNetworkManager'.static.AddCommandParam_String(string(AbilityContext.InputContext.AbilityTemplateName), Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(AbilityContext.InputContext.SourceObject.ObjectID, Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(AbilityContext.InputContext.PrimaryTarget.ObjectID, Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(AbilityContext.InputContext.TargetLocations.Length, Params);
	for (i = 0; i < AbilityContext.InputContext.TargetLocations.Length; i++)
	{
		Loc = AbilityContext.InputContext.TargetLocations[i];
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Round(Loc.X), Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Round(Loc.Y), Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Round(Loc.Z), Params);
	}
	// 0.9.13: the movement path the aiming built (a melee attack's chosen tile); without it
	// the host's game picks its own attack tile, the nearest one
	// (XComGameStateContext_Ability.uc L1534-1545). Count 0 when there is none.
	// "the ranger doesn't seem to go to the tile highlighted" -- Kc
	if (AbilityContext.InputContext.MovementPaths.Length > 0)
	{
		PathTiles = AbilityContext.InputContext.MovementPaths[0].MovementTiles;
	}
	AddTileParams(PathTiles, Params);
	if (!SendCoopCommand(CMD_GUEST_ABILITY, Params))
	{
		class'X2TC_CoopStatus'.static.Show("ability too large to send", true);
		return;
	}
	ClearReadySent();
	RecordGuestOrder(AbilityContext.InputContext.SourceObject.ObjectID, FramesNow);
	LastOwnActionUnitID = AbilityContext.InputContext.SourceObject.ObjectID;
	LastOwnActionTime = class'WorldInfo'.static.GetWorldInfo().RealTimeSeconds;
	LastOwnActionFrames = FramesNow;
	AbilitiesSent++;
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop guest: captured ability" @ AbilitiesSent @ AbilityContext.InputContext.AbilityTemplateName @ "(unit" @ AbilityContext.InputContext.SourceObject.ObjectID $ ", target" @ AbilityContext.InputContext.PrimaryTarget.ObjectID $ "," @ AbilityContext.InputContext.TargetLocations.Length @ "locations," @ PathTiles.Length @ "path tiles), sent; not applied locally (frames=" $ FramesNow $ ")", , 'X2TC');
	// 1.0.8 logging: the aim point read at the click, the units the partner's aiming
	// showed, and how current their screen was
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop aim (guest): sent" @ AbilityContext.InputContext.AbilityTemplateName @ "unit" @ AbilityContext.InputContext.SourceObject.ObjectID @ AimText(AbilityContext.InputContext.TargetLocations, AbilityContext.InputContext.MultiTargets) $ ";" @ GuestViewText(), , 'X2TC');
}

// Logging only (1.0.8): an ability's aim point, its tile and the units hit, in one short
// piece, e.g. "at 1234,567,64 (tile 12,5,0) hits 2: 58,60".
static function string AimText(array<vector> Locs, array<StateObjectReference> Hits)
{
	local string Text;
	local TTile Tile;
	local int i;

	if (Locs.Length == 0)
	{
		Text = "no location";
	}
	else
	{
		Tile = `XWORLD.GetTileCoordinatesFromPosition(Locs[0]);
		Text = "at" @ Round(Locs[0].X) $ "," $ Round(Locs[0].Y) $ "," $ Round(Locs[0].Z) @ "(tile" @ Tile.X $ "," $ Tile.Y $ "," $ Tile.Z $ ")";
		if (Locs.Length > 1)
		{
			Text = Text @ "+" $ (Locs.Length - 1) @ "more";
		}
	}
	Text = Text @ "hits" @ Hits.Length;
	for (i = 0; i < Hits.Length && i < 8; i++)
	{
		Text = Text $ (i == 0 ? ": " : ",") $ Hits[i].ObjectID;
	}
	if (Hits.Length > 8)
	{
		Text = Text $ ",...";
	}
	return Text;
}

// Logging only (1.0.8): how current the partner's screen was when they gave an order, so a
// shot aimed at an old picture shows in the log, e.g. "view behind 1.2s, oldest frame 1731
// X2Action_CreateDoppelganger, replay frame 1915 of 1915, input on=True, aiming=True".
function string GuestViewText()
{
	local X2TC_CoopReplayMgr Follower;
	local string ActionName, BehindText, OldestText;
	local int Oldest;

	Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
	BehindText = "?";
	OldestText = "none";
	if (Lag != none)
	{
		if (Lag.LastBehindMs >= 0)
		{
			BehindText = class'X2TC_CoopLagLog'.static.SecondsText(Lag.LastBehindMs);
		}
		Oldest = Lag.OldestPlayingFrame(ActionName);
		if (Oldest >= 0)
		{
			OldestText = string(Oldest) @ ActionName;
		}
	}
	return "view behind" @ BehindText $ ", oldest frame" @ OldestText
		$ ", replay frame" @ (Follower != none ? string(Follower.CurrentHistoryFrame) : "?") @ "of" @ `XCOMHISTORY.GetNumGameStates()
		$ ", input on=" $ (Follower != none && Follower.bGuestInputOn)
		$ ", aiming=" $ class'X2TC_CoopTurnUI'.static.IsAiming();
}

// Host: a guest ability arrived; keep it and try to apply it.
function ReceiveGuestAbility(array<byte> RawParams)
{
	local array<byte> Params;
	local int i, Count, SrcUnitID;
	local vector Loc;

	Params = RawParams;
	if (bAbilityPending)
	{
		class'XComGameStateNetworkManager'.static.GetCommandParam_String(Params);
		SrcUnitID = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		SendMoveResult(false, "another guest ability is still waiting", SrcUnitID);
		return;
	}
	PendingAbilityName = name(class'XComGameStateNetworkManager'.static.GetCommandParam_String(Params));
	PendingAbilitySourceID = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
	PendingAbilityTargetID = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
	Count = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
	PendingAbilityLocations.Length = 0;
	for (i = 0; i < Count; i++)
	{
		Loc.X = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		Loc.Y = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		Loc.Z = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		PendingAbilityLocations.AddItem(Loc);
	}
	// 0.9.13: the aiming's movement path (count 0 when none).
	GetTileParams(Params, PendingAbilityPathTiles);

	AbilitiesReceived++;
	bAbilityPending = true;
	PendingAbilitySecond = Seconds;
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: guest ability" @ AbilitiesReceived @ PendingAbilityName @ "received (unit" @ PendingAbilitySourceID $ ", target" @ PendingAbilityTargetID $ "," @ PendingAbilityLocations.Length @ "locations," @ PendingAbilityPathTiles.Length @ "path tiles)", , 'X2TC');
	ClearGuestReady("the partner acted again");
	TryApplyGuestAbility();
}

// Host: apply the pending guest ability through
// XComGameStateContext_Ability.ActivateAbility (L1334-1373) with the host's own available
// action for it (X2TacticalGameRuleset.GetGameRulesCache_Unit L545), so the host's state
// and roll decide the result.
function TryApplyGuestAbility()
{
	local X2TacticalGameRuleset Rules;
	local XComGameState_Unit UnitState;
	local StateObjectReference AbilityRef;
	local GameRulesCache_Unit UnitCache;
	local AvailableAction Action;
	local int i, ActionIndex, TargetIndex, FramesBefore;
	local array<StateObjectReference> Hits; // 1.0.8 logging
	local string BusyReason, Refusal;
	local XComGameState_Ability AbilityState;
	local AvailableTarget AreaTarget;
	local array<TTile> UsePath;

	Rules = `TACTICALRULES;
	UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(PendingAbilitySourceID));
	Refusal = GuestOrderRefusal(UnitState, PendingAbilitySourceID);
	if (Refusal != "")
	{
		RefuseGuestAbility(Refusal);
		return;
	}

	BusyReason = HostBusyReason();
	if (BusyReason != "")
	{
		if (Seconds - PendingAbilitySecond >= MOVE_RETRY_SECONDS)
		{
			RefuseGuestAbility("still busy after" @ MOVE_RETRY_SECONDS $ "s (" $ BusyReason $ ")");
		}
		return;
	}

	AbilityRef = UnitState.FindAbility(PendingAbilityName);
	if (AbilityRef.ObjectID <= 0 || !Rules.GetGameRulesCache_Unit(UnitState.GetReference(), UnitCache))
	{
		RefuseGuestAbility("unit" @ PendingAbilitySourceID @ "has no" @ PendingAbilityName);
		return;
	}
	ActionIndex = -1;
	for (i = 0; i < UnitCache.AvailableActions.Length; i++)
	{
		if (UnitCache.AvailableActions[i].AbilityObjectRef.ObjectID == AbilityRef.ObjectID)
		{
			ActionIndex = i;
			break;
		}
	}
	if (ActionIndex < 0)
	{
		RefuseGuestAbility(PendingAbilityName @ "is not in unit" @ PendingAbilitySourceID $ "'s available actions");
		return;
	}
	Action = UnitCache.AvailableActions[ActionIndex];
	if (Action.AvailableCode != 'AA_Success')
	{
		RefuseGuestAbility(PendingAbilityName @ "not available:" @ Action.AvailableCode);
		return;
	}

	// The guest's primary target among the host's targets; for abilities without one
	// (overwatch, evac, location-targeted), the first entry if there is one.
	TargetIndex = -1;
	if (PendingAbilityTargetID > 0)
	{
		for (i = 0; i < Action.AvailableTargets.Length; i++)
		{
			if (Action.AvailableTargets[i].PrimaryTarget.ObjectID == PendingAbilityTargetID)
			{
				TargetIndex = i;
				break;
			}
		}
		if (TargetIndex < 0)
		{
			RefuseGuestAbility("target" @ PendingAbilityTargetID @ "is not a valid target of" @ PendingAbilityName @ "on the host");
			return;
		}
	}
	else if (Action.AvailableTargets.Length > 0)
	{
		TargetIndex = 0;
	}

	// For an ability aimed at a location, the units in its area are "additional targets"
	// that the aiming screen works out on the player's machine (XComGameStateContext_Ability.uc
	// L1489-1500 reads them from the action). The host works them out itself from the
	// ability's own area rules (XComGameState_Ability.GatherAdditionalAbilityTargetsForLocation
	// L412-434), so the host's state decides who is hit (without this, a partner's rocket
	// damaged terrain but no unit).
	if (PendingAbilityTargetID <= 0 && PendingAbilityLocations.Length > 0)
	{
		AbilityState = XComGameState_Ability(`XCOMHISTORY.GetGameStateForObjectID(AbilityRef.ObjectID));
		if (AbilityState != none && AbilityState.GetMyTemplate() != none && AbilityState.GetMyTemplate().AbilityMultiTargetStyle != none)
		{
			if (TargetIndex < 0)
			{
				Action.AvailableTargets.Length = 1;
				TargetIndex = 0;
			}
			AreaTarget = Action.AvailableTargets[TargetIndex];
			AreaTarget.AdditionalTargets.Length = 0;
			AbilityState.GatherAdditionalAbilityTargetsForLocation(PendingAbilityLocations[0], AreaTarget);
			Action.AvailableTargets[TargetIndex] = AreaTarget;
			`log("Coop host: guest ability" @ AbilitiesReceived @ PendingAbilityName @ "aimed at a location: the host found" @ AreaTarget.AdditionalTargets.Length @ "units in its area", , 'X2TC');
		}
	}

	// 0.9.13: a melee attack's path from the partner's aiming, so the unit goes to the tile
	// the partner picked (with no path the game picks the nearest attack tile,
	// XComGameStateContext_Ability.uc L1534-1545; a path is used as given, L1548-1554).
	// Only if the path starts at the unit's tile here; otherwise the game picks, as before.
	UsePath.Length = 0;
	if (PendingAbilityPathTiles.Length > 1)
	{
		if (PendingAbilityPathTiles[0] == UnitState.TileLocation)
		{
			UsePath = PendingAbilityPathTiles;
			`log("Coop host: guest ability" @ AbilitiesReceived @ PendingAbilityName @ "melee path of" @ UsePath.Length @ "tiles used (to" @ UsePath[UsePath.Length - 1].X $ "," $ UsePath[UsePath.Length - 1].Y $ "," $ UsePath[UsePath.Length - 1].Z $ ")", , 'X2TC');
		}
		else
		{
			`log("Coop host: guest ability" @ AbilitiesReceived @ PendingAbilityName @ "path starts at" @ PendingAbilityPathTiles[0].X $ "," $ PendingAbilityPathTiles[0].Y $ "," $ PendingAbilityPathTiles[0].Z
				@ "but the unit is at" @ UnitState.TileLocation.X $ "," $ UnitState.TileLocation.Y $ "," $ UnitState.TileLocation.Z $ "; the game picks the tile", , 'X2TC');
		}
	}

	FramesBefore = `XCOMHISTORY.GetNumGameStates();
	bAbilityPending = false;
	if (class'XComGameStateContext_Ability'.static.ActivateAbility(Action, TargetIndex, PendingAbilityLocations, none, UsePath))
	{
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: guest ability" @ AbilitiesReceived @ PendingAbilityName @ "applied (unit" @ PendingAbilitySourceID $ ", target index" @ TargetIndex $ ", waited" @ (Seconds - PendingAbilitySecond) $ "s), frames" @ FramesBefore @ "->" @ `XCOMHISTORY.GetNumGameStates(), , 'X2TC');
		// 1.0.8 logging: the point the host fired at and the units its area held
		if (class'X2TC_CoopFixes'.static.Verbose())
		{
			if (TargetIndex >= 0 && TargetIndex < Action.AvailableTargets.Length)
			{
				Hits = Action.AvailableTargets[TargetIndex].AdditionalTargets;
			}
			`log("Coop aim (host): applied" @ PendingAbilityName @ "unit" @ PendingAbilitySourceID @ "target" @ PendingAbilityTargetID @ AimText(PendingAbilityLocations, Hits) @ "after" @ (Seconds - PendingAbilitySecond) $ "s", , 'X2TC');
		}
		SendMoveResult(true, string(PendingAbilityName) @ "unit" @ PendingAbilitySourceID, PendingAbilitySourceID);
		HostMaybeSendPartial(`XCOMNETMANAGER); // don't wait for the next poll
		ShowBanner("P2's" @ PendingAbilityName @ "unit" @ PendingAbilitySourceID);
		HostLookAtPartnerAbility(PendingAbilityName, PendingAbilitySourceID);
	}
	else
	{
		`log("Coop host: guest ability" @ AbilitiesReceived @ PendingAbilityName @ "not applied: ActivateAbility returned false", , 'X2TC');
		SendMoveResult(false, string(PendingAbilityName) $ ": ActivateAbility returned false", PendingAbilitySourceID);
	}
}

// Host: the game never adds a "look at the user" camera for a player-controlled unit (the player
// is already looking at it; XComGameStateContext_Ability.InsertSourceUnitLookAtAction
// returns early for IsPlayerControlled, Highlander L761-811), and abilities that skip
// exit cover get no framing camera at all (X2Action_ExitCover). In co-op the host isn't
// looking at the partner's soldier (its camera didn't go to the partner's Overdrive), so
// for those abilities look at it for 1.5 s.
function HostLookAtPartnerAbility(name AbilityName, int SourceUnitID)
{
	local X2AbilityTemplate Template;
	local XComGameState_Unit UnitState;
	local X2Camera_LookAtActorTimed LookAtCamera;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_PARTNER_LOOKAT)
		|| !class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_WATCHER_CAMERA))
	{
		return;
	}
	Template = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager().FindAbilityTemplate(AbilityName);
	if (Template == none || !Template.bSkipExitCoverWhenFiring)
	{
		return; // attacks exit cover, and their framing camera already shows them
	}
	UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(SourceUnitID));
	if (UnitState == none || UnitState.GetVisualizer() == none || `CAMERASTACK == none)
	{
		return;
	}
	LookAtCamera = new class'X2Camera_LookAtActorTimed';
	LookAtCamera.ActorToFollow = UnitState.GetVisualizer();
	LookAtCamera.LookAtDuration = 1.5;
	`CAMERASTACK.AddCamera(LookAtCamera);
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop camera: host looks at the partner's unit" @ SourceUnitID @ "for" @ AbilityName, , 'X2TC');
}

function RefuseGuestAbility(string Reason)
{
	bAbilityPending = false;
	`log("Coop host: guest ability" @ AbilitiesReceived @ PendingAbilityName @ "refused:" @ Reason, , 'X2TC');
	SendMoveResult(false, string(PendingAbilityName) $ ":" @ Reason, PendingAbilitySourceID);
}

// Host: a guest move arrived; queue it (FIFO when simultaneous moves are on) and try to apply.
function ReceiveGuestMove(array<byte> RawParams)
{
	local array<byte> Params;
	local CoopPendingGuestMove MoveOrder;

	Params = RawParams;
	MoveOrder.UnitID = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
	GetTileParams(Params, MoveOrder.Tiles);
	MoveOrder.ReceivedSecond = Seconds;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SIMULTANEOUS) && PendingGuestMoves.Length > 0)
	{
		SendMoveResult(false, "another guest move is still waiting", MoveOrder.UnitID);
		return;
	}
	if (PendingGuestMoves.Length >= MAX_QUEUED_GUEST_MOVES)
	{
		SendMoveResult(false, "move queue full", MoveOrder.UnitID);
		return;
	}

	MovesReceived++;
	PendingGuestMoves.AddItem(MoveOrder);
	bMovePending = true;
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: guest move" @ MovesReceived @ "received (unit" @ MoveOrder.UnitID $ "," @ MoveOrder.Tiles.Length @ "tiles, queue=" $ PendingGuestMoves.Length $ ")", , 'X2TC');
	ClearGuestReady("the partner acted again");
	TryApplyGuestMove();
}

// Host: true when a non-blocking simultaneous move cannot be submitted yet.
function string HostMoveBusyReason(XGUnit UnitVisualizer)
{
	local X2TacticalGameRuleset Rules;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SIMULTANEOUS))
	{
		return HostBusyReason();
	}
	Rules = `TACTICALRULES;
	if (Rules == none)
	{
		return "no tactical ruleset";
	}
	if (Rules.BuildingLatentGameState)
	{
		return "ruleset building a game state";
	}
	if (`XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.VisualizerBlockingAbilityActivation())
	{
		return "visualizer blocking ability activation";
	}
	if (UnitVisualizer != none && `XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.IsActorBeingVisualized(UnitVisualizer))
	{
		return "unit still moving";
	}
	return "";
}

// Host: apply queued guest moves through GameStateMoveUnit (same as host clicks;
// SetVisualizationOrderIndependent(true) lets parallel moves run together).
function TryApplyGuestMove()
{
	local CoopPendingGuestMove MoveOrder;
	local XComGameState_Unit UnitState;
	local XComTacticalController TacticalController;
	local XGUnit UnitVisualizer;
	local array<PathingInputData> Paths;
	local PathingInputData Path;
	local string BusyReason, Refusal;
	local int FramesBefore;
	local TTile Destination;

	while (PendingGuestMoves.Length > 0)
	{
		MoveOrder = PendingGuestMoves[0];
		UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(MoveOrder.UnitID));
		Refusal = GuestOrderRefusal(UnitState, MoveOrder.UnitID);
		if (Refusal != "")
		{
			PendingGuestMoves.Remove(0, 1);
			bMovePending = PendingGuestMoves.Length > 0;
			RefuseGuestMove(Refusal, MoveOrder.UnitID);
			continue;
		}
		if (MoveOrder.Tiles.Length == 1)
		{
			Destination = MoveOrder.Tiles[0];
			MoveOrder.Tiles.Length = 0;
			if (!class'X2PathSolver'.static.BuildPath(UnitState, UnitState.TileLocation, Destination, MoveOrder.Tiles, true) || MoveOrder.Tiles.Length < 2)
			{
				PendingGuestMoves.Remove(0, 1);
				bMovePending = PendingGuestMoves.Length > 0;
				RefuseGuestMove("no path in range to tile" @ class'X2TC_CoopReplayMgr'.static.TileText(Destination), MoveOrder.UnitID);
				continue;
			}
			PendingGuestMoves[0] = MoveOrder;
			`log("Coop host: built a path of" @ MoveOrder.Tiles.Length @ "tiles to" @ class'X2TC_CoopReplayMgr'.static.TileText(Destination), , 'X2TC');
		}
		if (MoveOrder.Tiles.Length < 2)
		{
			PendingGuestMoves.Remove(0, 1);
			bMovePending = PendingGuestMoves.Length > 0;
			RefuseGuestMove("path has fewer than 2 tiles", MoveOrder.UnitID);
			continue;
		}

		UnitVisualizer = XGUnit(UnitState.GetVisualizer());
		BusyReason = HostMoveBusyReason(UnitVisualizer);
		if (BusyReason != "")
		{
			if (Seconds - MoveOrder.ReceivedSecond >= MOVE_RETRY_SECONDS)
			{
				PendingGuestMoves.Remove(0, 1);
				bMovePending = PendingGuestMoves.Length > 0;
				RefuseGuestMove("still busy after" @ MOVE_RETRY_SECONDS $ "s (" $ BusyReason $ ")", MoveOrder.UnitID);
				continue;
			}
			return;
		}

		TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
		if (TacticalController == none || UnitVisualizer == none)
		{
			PendingGuestMoves.Remove(0, 1);
			bMovePending = PendingGuestMoves.Length > 0;
			RefuseGuestMove("no tactical controller or unit visualizer", MoveOrder.UnitID);
			continue;
		}

		Paths.Length = 0;
		Path.MovingUnitRef = UnitState.GetReference();
		Path.MovementTiles = MoveOrder.Tiles;
		Paths.AddItem(Path);
		AddAttachedUnitPaths(UnitState, MoveOrder.Tiles, Paths);

		PendingGuestMoves.Remove(0, 1);
		bMovePending = PendingGuestMoves.Length > 0;
		FramesBefore = `XCOMHISTORY.GetNumGameStates();
		if (TacticalController.GameStateMoveUnit(UnitVisualizer, Paths))
		{
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: guest move" @ MovesReceived @ "applied (unit" @ MoveOrder.UnitID $ ", waited" @ (Seconds - MoveOrder.ReceivedSecond) $ "s), frames" @ FramesBefore @ "->" @ `XCOMHISTORY.GetNumGameStates(), , 'X2TC');
			SendMoveResult(true, "unit" @ MoveOrder.UnitID, MoveOrder.UnitID);
			HostMaybeSendPartial(`XCOMNETMANAGER); // don't wait for the next poll
			ShowBanner("P2's move, unit" @ MoveOrder.UnitID);
		}
		else
		{
			`log("Coop host: guest move" @ MovesReceived @ "not applied: GameStateMoveUnit returned false", , 'X2TC');
			SendMoveResult(false, "GameStateMoveUnit returned false", MoveOrder.UnitID);
		}
	}
}

// Host: the game's own click path adds a follow path for each cosmetic unit attached to the mover, a SPARK's BIT or
// a Specialist's Gremlin (XComTacticalController.GameStateMoveUnitSingle, Highlander
// L1189-1213); the guest's moves went through GameStateMoveUnit with the mover's path
// only, so a partner's SPARK's BIT stopped following and fired rockets from where it was
// left. Add the same paths here: to the mover's last tile, raised by the unit's offset
// for its attached cosmetic unit, built by the path solver. Fix switch: "Partner: BIT and Gremlin follow moves".
function AddAttachedUnitPaths(XComGameState_Unit MovingUnit, array<TTile> MoverTiles, out array<PathingInputData> Paths)
{
	local array<XComGameState_Unit> AttachedUnits;
	local array<TTile> TilePath;
	local PathingInputData PathData;
	local XGUnit CosmeticVisualizer;
	local TTile Destination;
	local int i;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_ATTACHED_MOVES) || MoverTiles.Length == 0)
	{
		return;
	}
	MovingUnit.GetAttachedUnits(AttachedUnits);
	for (i = 0; i < AttachedUnits.Length; i++)
	{
		if (AttachedUnits[i] == none)
		{
			continue;
		}
		Destination = MoverTiles[MoverTiles.Length - 1];
		Destination.Z += MovingUnit.GetDesiredZTileOffsetForAttachedCosmeticUnit();
		TilePath.Length = 0;
		if (!class'X2PathSolver'.static.BuildPath(AttachedUnits[i], AttachedUnits[i].TileLocation, Destination, TilePath) || TilePath.Length == 0)
		{
			`log("Coop host: no follow path for attached unit" @ AttachedUnits[i].ObjectID @ "of unit" @ MovingUnit.ObjectID @ "(from" @ class'X2TC_CoopReplayMgr'.static.TileText(AttachedUnits[i].TileLocation) @ "to" @ class'X2TC_CoopReplayMgr'.static.TileText(Destination) $ ")", , 'X2TC');
			continue;
		}
		CosmeticVisualizer = XGUnit(AttachedUnits[i].GetVisualizer());
		if (CosmeticVisualizer != none)
		{
			CosmeticVisualizer.bNextMoveIsFollow = true;
		}
		PathData.MovingUnitRef = AttachedUnits[i].GetReference();
		PathData.MovementTiles = TilePath;
		Paths.AddItem(PathData);
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: attached unit" @ AttachedUnits[i].ObjectID @ "follows unit" @ MovingUnit.ObjectID @ "(" $ TilePath.Length @ "tiles, from" @ class'X2TC_CoopReplayMgr'.static.TileText(AttachedUnits[i].TileLocation) $ ")", , 'X2TC');
	}
}

// Tiles as command params: the count, then X, Y, Z per tile (partner moves and ability
// paths).
static function AddTileParams(array<TTile> Tiles, out array<byte> Params)
{
	local int i;

	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Tiles.Length, Params);
	for (i = 0; i < Tiles.Length; i++)
	{
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Tiles[i].X, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Tiles[i].Y, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(Tiles[i].Z, Params);
	}
}

// Reads what AddTileParams wrote.
static function GetTileParams(out array<byte> Params, out array<TTile> Tiles)
{
	local int i, Count;
	local TTile Tile;

	Count = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
	Tiles.Length = 0;
	for (i = 0; i < Count; i++)
	{
		Tile.X = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		Tile.Y = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		Tile.Z = class'XComGameStateNetworkManager'.static.GetCommandParam_Int(Params);
		Tiles.AddItem(Tile);
	}
}

// Host: why the partner's order for this unit is refused, or "". The same checks for
// moves and abilities: a living XCOM unit, the partner's own while ownership is on,
// and XCOM's turn.
function string GuestOrderRefusal(XComGameState_Unit UnitState, int UnitID)
{
	if (UnitState == none || UnitState.GetTeam() != eTeam_XCom || UnitState.IsDead())
	{
		return "unit" @ UnitID @ "is not a living XCOM unit";
	}
	if (OwnershipOn() && class'X2TC_CoopOwnership'.static.GetOwner(UnitState) != class'X2TC_CoopOwnership'.const.OWNER_GUEST)
	{
		`log("Coop rejected: unit" @ UnitID @ "is P1's, action from P2", , 'X2TC');
		return "unit" @ UnitID @ "belongs to P1";
	}
	if (CurrentTurnTeam() != eTeam_XCom)
	{
		return "not XCOM's turn (" $ CurrentTurnText() $ ")";
	}
	return "";
}

// Host: what keeps the partner's order waiting, or "" (no ruleset, a game state being
// built, or the visualizer busy).
function string HostBusyReason()
{
	local X2TacticalGameRuleset Rules;

	Rules = `TACTICALRULES;
	if (Rules == none)
	{
		return "no tactical ruleset";
	}
	if (Rules.BuildingLatentGameState)
	{
		return "ruleset building a game state";
	}
	if (class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
	{
		return "visualizer busy";
	}
	return "";
}

function RefuseGuestMove(string Reason, optional int UnitID)
{
	bMovePending = PendingGuestMoves.Length > 0;
	`log("Coop host: guest move" @ MovesReceived @ "refused:" @ Reason @ "(unit" @ UnitID $ ")", , 'X2TC');
	SendMoveResult(false, Reason, UnitID);
}

function SendMoveResult(bool bApplied, string Detail, optional int UnitID)
{
	local array<byte> Params;

	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(bApplied ? 1 : 0, Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_Int(UnitID, Params);
	class'XComGameStateNetworkManager'.static.AddCommandParam_String(Detail, Params);
	if (!SendCoopCommand(CMD_MOVE_RESULT, Params))
	{
		Params.Length = 0;
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(bApplied ? 1 : 0, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_Int(UnitID, Params);
		class'XComGameStateNetworkManager'.static.AddCommandParam_String(bApplied ? "applied" : "refused (see host log)", Params);
		SendCoopCommand(CMD_MOVE_RESULT, Params);
	}
}

// The team whose turn it is on this machine, or eTeam_None.
function ETeam CurrentTurnTeam()
{
	local X2TacticalGameRuleset Rules;
	local XComGameState_Player PlayerState;

	Rules = `TACTICALRULES;
	if (Rules == none || Rules.CachedUnitActionPlayerRef.ObjectID <= 0)
	{
		return eTeam_None;
	}
	PlayerState = XComGameState_Player(`XCOMHISTORY.GetGameStateForObjectID(Rules.CachedUnitActionPlayerRef.ObjectID));
	if (PlayerState == none)
	{
		return eTeam_None;
	}
	return PlayerState.TeamFlag;
}

// Guest: leave the co-op mission: ignore the game's own connection-error
// handling (XComGameViewportClient.uc L32, L76), disconnect, forget the session, and open
// the main menu map.
function LeaveAsGuest()
{
	local PlayerController PC;

	`log("Coop guest: LEAVE clicked (frames=" $ `XCOMHISTORY.GetNumGameStates() $ ", moves sent=" $ MovesSent $ ")", , 'X2TC');
	// 1.0.15: every way out of the partner's mission comes here, so the next main menu
	// opens the co-op room (X2TC_CoopRoomState, X2TC_CoopMenuBar).
	class'X2TC_CoopRoomState'.static.SetLanding(bMissionEnded ? "mission over" : "left the mission");
	TearDown("guest left", true);
	PC = class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController();
	`log("Coop guest: disconnected; opening the main menu:" @ LEAVE_MAP_COMMAND, , 'X2TC');
	if (PC != none)
	{
		PC.ConsoleCommand(LEAVE_MAP_COMMAND);
	}
}

// Back to "no session", so JOIN works again. The delegates stay registered.
// 0.8.7: clears the game's pending online-check callback (XComMCP.OnEventCompleted), as
// the game's own lost-connection code does (XComTacticalController.uc L3085, L3105).
// Guess: the callback outlived the tactical controller and crashed the partner ~1 s
// after the main menu loaded ("Failed to find function None in XComMCP").
static function ClearMcpCallback(string Why)
{
	if (`XENGINE != none && `XENGINE.MCPManager != none)
	{
		`XENGINE.MCPManager.OnEventCompleted = none;
		`log("Coop: online-check callback cleared (" $ Why $ ")", , 'X2TC');
	}
}

// 0.8.9: the session's narrative sync (X2TC_CoopNarrativeSync), made on first use.
// 0.9.1: the host's queue pacer (X2TC_CoopPacer), made on first use.
function X2TC_CoopPacer GetPacer()
{
	if (Pacer == none)
	{
		Pacer = new class'X2TC_CoopPacer';
	}
	return Pacer;
}

function X2TC_CoopNarrativeSync GetNarrSync()
{
	if (NarrSync == none)
	{
		NarrSync = new class'X2TC_CoopNarrativeSync';
	}
	return NarrSync;
}

function ResetSession()
{
	local PlayerController PC;

	ClearMcpCallback("session reset");
	// 1.0.1: stop this session's timers (they used to run on, doing nothing, until the
	// map unloaded). A new session starts them again (StartTimer).
	PC = class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController();
	if (PC != none)
	{
		PC.ClearTimer(nameof(Poll), self);
		PC.ClearTimer(nameof(FastSend), self);
	}
	Role = eCoopRole_None;
	bHistoryRequested = false;
	bHistorySent = false;
	bClosingOnPurpose = false;
	bHostClosePending = false;
	bGuestDropPending = false;
	HackWatchLockedName = '';
	LastTurnTeam = eTeam_None;
	MovesReceived = 0;
	AbilitiesReceived = 0;
	bLoadingMission = false;
	bMissionTimerStarted = false;
	bFollowerInstalled = false;
	bGuestFollowing = false;
	bPartialInFlight = false;
	bMovePending = false;
	bPongReceived = false;
	bConnectedLogged = false;
	LastSentFrames = 0;
	PartialsReceived = 0;
	MovesSent = 0;
	LastPollRealTime = 0;
	GuestExpectedFrames = 0;
	GuestLastWarnedFrames = 0;
	bAbilityPending = false;
	PendingGuestMoves.Length = 0;
	GuestOrderUnitIDs.Length = 0;
	GuestOrderTimes.Length = 0;
	GuestOrderFrames.Length = 0;
	AbilitiesSent = 0;
	LastGuestMoveUnitID = 0;
	bVersionMismatch = false;
	bOwnersAssigned = false;
	bGuestReady = false;
	bReadySent = false;
	bBannerShown = false;
	bEndTurnIconDisabled = false;
	// Session-only settings: back to the defaults.
	bOwnershipOn = true;
	bPartnerMayEndTurn = false;
	bPartnerMayEdit = false;
	LastOwnActionTime = 0;  // 0.9.8: the clock restarts with each map
	LastOwnActionFrames = 0;
	// Clear per-unit pending order arrays on reset too.
	GuestOrderUnitIDs.Length = 0;
	GuestOrderTimes.Length = 0;
	GuestOrderFrames.Length = 0;
	PendingGuestMoves.Length = 0;
	DroppedMoveUnitID = 0;
	bJoinAfterDestroy = false;
	NarrSync = none;
	Pacer = none;
	PendingOwnerUnitIDs.Length = 0;
	PendingOwnerValues.Length = 0;
	LastOwnActionUnitID = 0;
	// Input lock, banner, refusal message and mission end.
	bHostLocked = false;
	HostPrevUnitID = 0;
	bHostPrevUnitCouldAct = false;
	HostInspectionStatus = "";
	GuestInspectionStatus = "";
	bReadOnlyBordersHidden = false;
	ShownBannerText = "";
	RefusalShownTime = 0;
	bMissionEnded = false;
	MissionEndFrame = -1;
	MissionEndAckedSecond = -1;
	bMissionEndFrameAcked = false;
	bMissionDialogShown = false;
	HostTurnScanFrame = 0;
	PartialSends = 0;
	// Steam (DestroySteamGame runs before this where a session existed).
	RestoreStockInviteHandler("session reset");
	ResetContentState();
	bSteamSession = false;
	bSteamGameCreated = false;
	bSteamInviteArmed = false;
	bSteamJoinStarted = false;
	// Hack routing.
	PendingHackOption = -1;
	bHostHackDriven = false;
	// Hack hold, single-player rules, diagnostics.
	ClearHeldHack();
	class'X2TC_CoopSPRules'.static.EndSession();
	LastEngineMultiplayer = -1;
	// Lag lines, objects check, hack probe.
	Lag = none;
	HostLastTurnTeam = eTeam_None;
	HostObjectChecks = 0;
	LastHackProbe = "";
	// Hack nudge, shot probe, catch-up.
	NudgeHackAction = none;
	NudgeCount = 0;
	HackBusyChecks = 0; // 0.9.9
	LastShotProbe = "";
	class'X2TC_CoopCatchUp'.static.Restore("session reset");
}

defaultproperties
{
	Role = eCoopRole_None
	bOwnershipOn = true
	PendingHackOption = -1
	LastEngineMultiplayer = -1
	HeldHackTargetID = -1
}
