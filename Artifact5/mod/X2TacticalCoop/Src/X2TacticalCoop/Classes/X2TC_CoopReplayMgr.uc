//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopReplayMgr
//
//  What it changes: the guest's replay manager in a co-op mission. X2TC_CoopSession puts
//  it in place of the stock replay manager on the guest's copy of the host's mission,
//  before the game starts its replay. It replays from the mission's start state like the
//  stock one (so the scene is built the way that's known to work), then keeps following: whenever the guest's history grows (the host's
//  partial histories), it steps forward to the newest frame, the way the inactive
//  player's replay manager does in stock multiplayer. It never stops the replay, so the
//  guest's ruleset never adds game states of its own (AddNewStatesAllowed is false while
//  bInReplay is set).
//
//  It writes X2TC lines: replay started, "replayed to frame N" each time it has caught
//  up, and (through X2TC_CoopSession.LogTurnBegins) every player-turn start it passes,
//  with its frame, to compare with the host's.
//
//  Not a class override: an extra actor, spawned and assigned to the game's ReplayMgr
//  field (XComGameReplicationInfo.uc L25), as the multiplayer game does with
//  XComMPReplayMgr (XComMPTacticalGRI.uc L287).
//
//  It extends the tutorial's replay manager (XComTutorialMgr), so bInTutorial is
//  set. In that mode a context the guest submits during the replay goes to
//  HandleSubmittedGameStateContext instead of being applied (X2GameRuleset.uc L290-293),
//  and input state changes are allowed (XComTacticalController.uc L780-786). This class
//  captures there: moves go to the host through X2TC_CoopSession; anything else is
//  logged as not sent. It turns the guest's input on during XCOM's turn (once caught up
//  and the visualizer is idle) and back to the replay's input otherwise. The tutorial's
//  own behaviour (its replay start, "next ability only" filtering, markers, demo steps,
//  the end-of-battle observer) is switched off, and every tutorial function it replaces
//  logs once when called, so anything tutorial-specific that fires shows in Launch.log.
//
//  1.0.14/1.0.16: the history the partner joins with (a rejoin can bring a whole mission)
//  is stepped without animations (the game's skip-visualization list), then one "replay
//  sync" places units, fog and the map as the newest frame has them. Frames sent after
//  JOIN play as before. In the 1.0.13 run a rejoin played the whole mission's animations
//  and one of them (frame 1390) never finished. Switch: "Partner: skip old animations
//  when joining".
//
//  Selection (NEXT SOLDIER, Tab, the automatic skip) only lands on the
//  guest's own soldiers (X2TC_CoopOwnership, P2) and moves off P1's; the start and end
//  of XCOM's input phase are passed to the session (its "ready" lasts one turn).
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\XComReplayMgr.uc     (StartReplay L44-68, StepReplayForward,
//                                           CurrentHistoryFrame, StepForwardStopFrame, bInReplay)
//    XComGame\Classes\XComGameStateVisualizationMgr.uc (SkipVisualization L497-500;
//                                           BuildVisualizationFrame bReplaySkip L216-261)
//    XComGame\Classes\XComTutorialMgr.uc   (bInTutorial default L756; StartReplay L85-114;
//                                           IsNextAbility/IsTarget L129-143; markers L291-456;
//                                           HandleSubmittedGameStateContext L161, L657)
//    XComGame\Classes\XComMPReplayMgr.uc   (the following pattern: PlayingReplay.Tick L141-154)
//    XComGame\Classes\X2TacticalGameRuleset.uc (AddNewStatesAllowed L682-692; the replay
//                                               start after a load, L3063-3077)
//    XComGame\Classes\XComTacticalController.uc (SetInputState L780-786, GetInputState L788,
//                                                Visualizer_SelectNextUnit L591,
//                                                GetActiveUnitStateRef L832)
//    XComGame\Classes\XComGameStateVisualizationMgr.uc (VisualizerBusy)
//---------------------------------------------------------------------------------------

class X2TC_CoopReplayMgr extends XComTutorialMgr;

// The input state the guest gets during XCOM's turn (the state a stopped replay returns
// to, XComReplayMgr.uc StopReplay).
const GUEST_INPUT_STATE = 'ActiveUnit_Moving';
const REPLAY_INPUT_STATE = 'InReplayPlayback';

var int TurnScanFrame;   // last frame checked for player-turn starts
var bool bBehind;        // stepping toward the newest frame
var bool bGuestInputOn;  // the guest's input is on (XCOM's turn, caught up)
var bool bInputPhase;    // XCOM's turn: tutorial mode on (the ruleset stays in PerformingReplay)
var string LastAbilityKey; // the last ability capture (template, source, target)
var bool bPawnForceLogged; // the "pathing pawn shown" line, once per input-on
var float LastStateLogTime; // the 0.5 s move-state line
var int LastRefreshUnitID;  // the unit, frame and input state of the last pathing refresh
var int LastRefreshFrame;
var name LastSeenInputState;
var float LastAbilityTime; // its WorldInfo.RealTimeSeconds
var array<name> LoggedTutorialCalls; // tutorial functions already logged once
var int LastSkipFromUnitID; // the P1 soldier the selection last moved off (retried after new frames)
var int LastCheckedUnitID;  // Goal 12: last unit checked for transition-only auto-advance
var bool bLastCheckedCouldAct; // Goal 12: whether LastCheckedUnitID had actions at last check
var int MissionEndFrameSeen;     // the end-of-battle frame the replay passed (-1 = none)
var int TargetRefreshes;         // RefreshTargets calls this mission
var float MissionEndSeenTime;    // its WorldInfo.RealTimeSeconds
var bool bMissionOver;           // "mission over" handed to the session; no more input
var string LastStateLine;        // 1.0.9: the last "move state" line logged (change-only)
var bool bLoggedNoneCanAct;      // "none of the guest's soldiers can act" logged once
var bool bTutorialControlsSet;   // this follower turned bIsTutorialAllowingControls on
var string LastTutorialControlsWhy; // the reason last logged for that flag
var string LastHackAvailability;    // the last logged hack-ability line
var int ObjectChecks;               // map-object checks so far (X2TC_CoopObjectLink)
var int JoinSkipFromFrame;          // 1.0.14: the frame the replay started at
var int JoinSkipUntilFrame;         // 1.0.14: last frame received at JOIN (-1 = no skip)

const MISSION_END_WAIT_SECONDS = 8.0; // longest wait for the visualizer after the end frame

// The co-op follower in this mission (the partner's replay manager), or none.
static function X2TC_CoopReplayMgr FindFollower()
{
	local XComTacticalGRI TacticalGRI;

	TacticalGRI = XComTacticalGRI(class'WorldInfo'.static.GetWorldInfo().GRI);
	if (TacticalGRI == none)
	{
		return none;
	}
	return X2TC_CoopReplayMgr(TacticalGRI.ReplayMgr);
}

simulated event StartReplay(int SessionStartStateIndex)
{
	local X2TC_CoopSession Session;

	TurnScanFrame = SessionStartStateIndex - 1;
	`log("Coop follower: starting replay at frame" @ SessionStartStateIndex @ "of" @ `XCOMHISTORY.GetNumGameStates(), , 'X2TC');
	StartJoinSkip(SessionStartStateIndex);

	// The stock start (XComReplayMgr's, skipping the tutorial's frame search, UI toggle and
	// end-of-battle observer): builds the start frame's visualization and steps once.
	super(XComReplayMgr).StartReplay(SessionStartStateIndex);
	`log("Coop follower: tutorial mode=" $ bInTutorial @ "(turned on only during XCOM's input phase)", , 'X2TC');
	ScanTurnBegins();
	bBehind = true;
	GotoState('WaitForPlayerInput');

	Session = class'X2TC_CoopSession'.static.FindGuestSession();
	if (Session != none)
	{
		Session.OnFollowerStarted(SessionStartStateIndex);
	}
	else
	{
		`log("Coop follower: no guest session to tell", , 'X2TC');
	}
	// The M key and right-click for move to cursor.
	class'X2TC_CoopInput'.static.Install();
}

// 0.9.6b: the partner's tutorial mode (on during XCOM's input phase) made the game build
// the tutorial's evac movie for any EVAC (X2Ability_DefaultAbilitySet.uc L2782-2785:
// `REPLAY.bInTutorial), which blacked out the map. Tutorial mode is off while a step that
// includes an evac builds its visualization.
simulated event StepReplayForward(bool bStepAll = false)
{
	local bool bWasTutorial;

	bWasTutorial = bInTutorial;
	if (bInTutorial && NextFramesHaveEvac())
	{
		bInTutorial = false;
		`log("Coop follower: an evac is next; tutorial mode off while it's built (frame" @ (CurrentHistoryFrame + 1) $ ")", , 'X2TC');
	}
	super.StepReplayForward(bStepAll);
	bInTutorial = bWasTutorial;
}

function bool NextFramesHaveEvac()
{
	local XComGameStateHistory History;
	local XComGameStateContext_Ability AbilityContext;
	local string AbilityName;
	local int Frame, Last;

	History = `XCOMHISTORY;
	Last = Min(StepForwardStopFrame, History.GetNumGameStates() - 1);
	for (Frame = CurrentHistoryFrame + 1; Frame <= Last; Frame++)
	{
		AbilityContext = XComGameStateContext_Ability(History.GetGameStateFromHistory(Frame).GetContext());
		if (AbilityContext == none)
		{
			continue;
		}
		// 0.9.10: in capitals. Names print in the case the game first used ("EVAC"), and
		// InStr is case-sensitive, so "Evac" never matched and the tutorial's movie still
		// played.
		AbilityName = Caps(string(AbilityContext.InputContext.AbilityTemplateName));
		if (InStr(AbilityName, "EVAC") != -1 && AbilityName != "PLACEEVACZONE")
		{
			return true;
		}
	}
	return false;
}

function ScanTurnBegins()
{
	local int EndFrame;

	if (CurrentHistoryFrame > TurnScanFrame)
	{
		class'X2TC_CoopSession'.static.LogTurnBegins("guest", TurnScanFrame + 1, CurrentHistoryFrame);
		// The end of the battle, passed by the replay.
		if (MissionEndFrameSeen < 0)
		{
			EndFrame = class'X2TC_CoopSession'.static.FindGameEndFrame(TurnScanFrame + 1, CurrentHistoryFrame);
			if (EndFrame >= 0)
			{
				MissionEndFrameSeen = EndFrame;
				MissionEndSeenTime = WorldInfo.RealTimeSeconds;
				`log("Coop mission end (guest): the replay passed the end-of-battle frame" @ EndFrame @ "(replay frame" @ CurrentHistoryFrame $ ", history frames=" $ `XCOMHISTORY.GetNumGameStates() $ "); waiting for the visualizer", , 'X2TC');
			}
		}
		TurnScanFrame = CurrentHistoryFrame;
	}
}

// 1.0.16 (1.0.14 redone): the frames received at JOIN get no animations: each is put in the
// game's own skip list (XComGameStateVisualizationMgr.SkipVisualization L497-500; a listed
// frame gets an empty block, L266-274), and once the replay reaches the last of them one
// replay sync places every unit and the map as that frame has them (as the stock start does
// for its first frame, XComReplayMgr.uc L58-59). 1.0.14 built a replay sync for every frame
// (bVisualizationSkip), each a full state copy and a sync of every object on the map
// (XComGameStateContext_TacticalGameRule.uc L650-690); 266 of them froze the partner.
function StartJoinSkip(int StartFrame)
{
	local XComGameStateVisualizationMgr VisualizationMgr;
	local int Frame;

	JoinSkipFromFrame = StartFrame;
	JoinSkipUntilFrame = -1;
	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_JOIN_SKIP))
	{
		`log("Coop follower: join catch-up: animations kept (switch off)", , 'X2TC');
		return;
	}
	VisualizationMgr = `XCOMVISUALIZATIONMGR;
	if (VisualizationMgr == none || `XCOMHISTORY.GetNumGameStates() - 1 <= StartFrame)
	{
		return;
	}
	JoinSkipUntilFrame = `XCOMHISTORY.GetNumGameStates() - 1;
	for (Frame = StartFrame + 1; Frame <= JoinSkipUntilFrame; Frame++)
	{
		VisualizationMgr.SkipVisualization(Frame);
	}
	`log("Coop follower: join catch-up: skipping animations for frames" @ (StartFrame + 1) $ "-" $ JoinSkipUntilFrame, , 'X2TC');
}

// Once the replay has passed the last frame received at JOIN: one replay sync of the frame
// it stands on. Frames still in the skip list are already stepped by then.
function EndJoinSkipIfDone()
{
	local XComGameStateVisualizationMgr VisualizationMgr;
	local array<X2Action> NewActions;

	if (JoinSkipUntilFrame < 0 || CurrentHistoryFrame < JoinSkipUntilFrame)
	{
		return;
	}
	VisualizationMgr = `XCOMVISUALIZATIONMGR;
	if (VisualizationMgr != none)
	{
		VisualizationMgr.BuildVisualizationFrame(CurrentHistoryFrame, NewActions, true);
		VisualizationMgr.CheckStartBuildTree();
	}
	`log("Coop follower: join catch-up: animations skipped for" @ (JoinSkipUntilFrame - JoinSkipFromFrame) @ "frames (frames" @ (JoinSkipFromFrame + 1) $ "-" $ JoinSkipUntilFrame $ "); one sync at frame" @ CurrentHistoryFrame, , 'X2TC');
	JoinSkipUntilFrame = -1;
}

// 1.0.17: the challenge result screen (UIChallengePostScreen, opened by the stock replay
// screen's "play to the end", UIReplay.uc L374-382) showed on a 1.0.16 rejoin. In a co-op
// mission that isn't a challenge it is closed at once, and what it hid comes back
// (XComPresentationLayer.UIChallengeModeSummaryScreen L933-961 hides the HUD and icons).
function CloseChallengeResult()
{
	local XComPresentationLayer Pres;
	local UIScreen ResultScreen;

	Pres = `PRES;
	if (Pres == none || Pres.ScreenStack == none || `ONLINEEVENTMGR.bIsChallengeModeGame)
	{
		return;
	}
	ResultScreen = Pres.ScreenStack.GetScreen(class'UIChallengePostScreen');
	if (ResultScreen == none)
	{
		return;
	}
	ResultScreen.CloseScreen();
	if (Pres.GetTacticalHUD() != none)
	{
		Pres.GetTacticalHUD().Show();
	}
	if (Pres.GetActionIconMgr() != none)
	{
		Pres.GetActionIconMgr().ShowIcons(true);
	}
	`log("Coop guest: challenge result screen closed (not a challenge)", , 'X2TC');
}

// Once the end of the battle has been shown (caught up and the visualizer idle,
// or MISSION_END_WAIT_SECONDS after it was passed), the guest's input goes off for good
// and the session shows "mission over".
function CheckMissionEnd()
{
	local X2TC_CoopSession Session;
	local bool bIdle;

	if (MissionEndFrameSeen < 0 || bMissionOver)
	{
		return;
	}
	bIdle = !bBehind && !class'XComGameStateVisualizationMgr'.static.VisualizerBusy();
	if (!bIdle && WorldInfo.RealTimeSeconds - MissionEndSeenTime < MISSION_END_WAIT_SECONDS)
	{
		return;
	}
	bMissionOver = true;
	`log("Coop mission end (guest): shown (idle=" $ bIdle $ ", waited" @ (WorldInfo.RealTimeSeconds - MissionEndSeenTime) $ "s)", , 'X2TC');
	Session = class'X2TC_CoopSession'.static.FindGuestSession();
	if (Session != none)
	{
		Session.OnGuestMissionEnd(MissionEndFrameSeen);
	}
	else
	{
		`log("Coop mission end (guest): no guest session to tell", , 'X2TC');
	}
}

// The following state. It's named WaitForPlayerInput because the controller refuses
// every move while a tutorial manager is in any other state
// (XComTacticalController.PerformPath L1098); under another name, moves never reached the
// capture.
// It replaces the tutorial's state of that name (XComTutorialMgr.uc L655-751): its
// validating HandleSubmittedGameStateContext and its Begin code (which sets up the
// tutorial's next scripted input) are overridden here.
state WaitForPlayerInput
{
	simulated function bool HandleSubmittedGameStateContext(XComGameStateContext SubmittedContext)
	{
		return global.HandleSubmittedGameStateContext(SubmittedContext);
	}

	event Tick(float DeltaTime)
	{
		StepForwardStopFrame = `XCOMHISTORY.GetNumGameStates() - 1;

		if (CurrentHistoryFrame < StepForwardStopFrame)
		{
			bBehind = true;
			// Enemy turns played longer on the guest. Outside XCOM's turn, once the
			// visualizer is idle, build every pending frame in one step (bStepAll,
			// XComReplayMgr.StepReplayForward L104, L139), as live play builds the AI's
			// frames together, so parallel visuals can merge. That this is the main cause is
			// a guess. Fix switch: "Partner screen: faster enemy turns".
			if (!IsXComTurn() && !class'XComGameStateVisualizationMgr'.static.VisualizerBusy()
				&& class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_STEP_ALL))
			{
				StepReplayForward(true);
			}
			else
			{
				StepReplayForward();
			}
			ScanTurnBegins();
			class'X2TC_CoopSession'.static.GuestCheckHackResult();
		}
		else if (bBehind)
		{
			bBehind = false;
			LastSkipFromUnitID = 0;
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop guest: replayed to frame" @ CurrentHistoryFrame @ "(history frames=" $ `XCOMHISTORY.GetNumGameStates() $ ")", , 'X2TC');
			RefreshTargets("caught up");
		}

		// 1.0.14: also when the stock start already stepped to the end.
		EndJoinSkipIfDone();
		UpdateGuestInput();
		CheckMissionEnd();
		CloseChallengeResult();
	}

Begin:
	// Nothing: the tutorial's own Begin code (PushState('WaitForVisualizers'),
	// SetupForPlayerInputUsingFrame) must not run.
}

// Two levels:
//  - The XCOM input phase, for the whole of XCOM's turn once caught up: tutorial mode on,
//    and the ruleset taken out of its replay state the way the tutorial does before the
//    player's input (SetupForPlayerInputUsingFrame, XComTutorialMgr.uc L291-305:
//    EndReplay, then Visualizer_SelectUnit). EndReplay moves the ruleset from
//    PerformingReplay through TurnPhase_Begin to TurnPhase_WaitForTutorialInput
//    (X2TacticalGameRuleset.uc L5434-5451, L4963-4978); the game states TurnPhase_Begin
//    builds reach HandleSubmittedGameStateContext and are not applied. Leaving the phase
//    calls ResumeReplay (back to PerformingReplay, L1418-1421) and turns tutorial mode
//    off. Testing showed why: in PerformingReplay no soldier could be selected, and
//    tutorial mode on from the start played the tutorial's intro (X2TacticalGameRuleset.uc
//    L3422-3437).
//  - Input on (ActiveUnit_Moving) inside the phase while nothing is animating and the
//    replay is caught up; the replay's input state otherwise.
function UpdateGuestInput()
{
	local bool bWantPhase, bWant, bCanMoveNow;
	local XComTacticalController TacticalController;
	local X2TacticalGameRuleset Rules;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	Rules = `TACTICALRULES;
	if (TacticalController == none || Rules == none)
	{
		return;
	}

	// The phase may only begin once the ruleset is in PerformingReplay. If it begins during
	// LoadTacticalGame, that sees tutorial mode on and plays the tutorial intro
	// (X2TacticalGameRuleset.uc L3422-3437), and EndReplay does nothing there.
	bWantPhase = IsXComTurn() && (bInputPhase || (!bBehind && Rules.IsInState('PerformingReplay')))
		&& MissionEndFrameSeen < 0; // no input after the end of the battle
	// No EndReplay/ResumeReplay here. EndReplay took the ruleset through TurnPhase_Begin,
	// whose phase change is added straight to the history (BeginState_RulesAuthority,
	// X2TacticalGameRuleset.uc L706-723, AddGameStateToHistory, not a submit), so the
	// guest's history grew by 2 frames by itself. The ruleset stays in PerformingReplay;
	// selection and ability capture work there.
	if (bWantPhase && !bInputPhase)
	{
		bInputPhase = true;
		bInTutorial = true;
		LastCheckedUnitID = 0;
		bLastCheckedCouldAct = false;
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: XCOM input phase begins (tutorial mode on, ruleset state" @ Rules.GetStateName() $ ", frame" @ CurrentHistoryFrame $ ")", , 'X2TC');
		TellSessionInputPhase(true);
		// Check map objects against the host's states (objective hacks); detail the first time.
		ObjectChecks++;
		class'X2TC_CoopObjectLink'.static.CheckObjects("XCOM turn" @ ObjectChecks, ObjectChecks == 1);
	}
	else if (!bWantPhase && bInputPhase)
	{
		SetGuestInput(TacticalController, false);
		bInputPhase = false;
		bInTutorial = false;
		HideAbilityShine(); // RefreshShine does nothing once tutorial mode is off
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: XCOM input phase ends (tutorial mode off, ruleset state" @ Rules.GetStateName() $ ", frame" @ CurrentHistoryFrame $ ")", , 'X2TC');
		TellSessionInputPhase(false);
	}

	if (bGuestInputOn)
	{
		KeepPathingVisible(TacticalController);
		SkipUnitWithoutActions(TacticalController);
		RefreshPathingIfNeeded(TacticalController);
		LogMoveState(TacticalController);
	}

	// 1.0.8: pause guest input while following P1's move/ability (P1 moves don't trigger
	// VisualizerBlockingAbilityActivation, so check VisualizationTree / queued frames).
	if (IsVisualizingPartnerAction())
	{
		bCanMoveNow = false;
	}
	else if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SIMULTANEOUS))
	{
		bCanMoveNow = (`XCOMVISUALIZATIONMGR == none || !`XCOMVISUALIZATIONMGR.VisualizerBlockingAbilityActivation())
			&& (StepForwardStopFrame - CurrentHistoryFrame <= 4);
	}
	else
	{
		bCanMoveNow = !bBehind && !class'XComGameStateVisualizationMgr'.static.VisualizerBusy();
	}
	bWant = bInputPhase && bCanMoveNow && HasControllableSoldier();
	if (bWant != bGuestInputOn)
	{
		SetGuestInput(TacticalController, bWant);
	}
	UpdateTutorialControls(TacticalController);
	if (bInputPhase)
	{
		HideAbilityShine();
		LogHackAvailability(TacticalController); // diagnostics
	}
}

// Diagnostics (the guest's Specialist couldn't use an access point, and nothing was
// captured): the selected unit's hack-type abilities and the code the
// game gives each (the HUD shows a hack icon only for AA_Success, UITacticalHUD_
// AbilityContainer ShouldShowAbilityIcon). Logged when the line changes.
function LogHackAvailability(XComTacticalController TacticalController)
{
	local X2TacticalGameRuleset Rules;
	local GameRulesCache_Unit UnitCache;
	local XComGameState_Ability AbilityState;
	local string Line, TemplateText;
	local int i;

	if (!class'X2TC_CoopFixes'.static.Verbose())
	{
		return; // 1.0.1: logging only
	}
	Rules = `TACTICALRULES;
	if (Rules == none || TacticalController.GetActiveUnitStateRef().ObjectID <= 0
		|| !Rules.GetGameRulesCache_Unit(TacticalController.GetActiveUnitStateRef(), UnitCache))
	{
		return;
	}
	for (i = 0; i < UnitCache.AvailableActions.Length; i++)
	{
		AbilityState = XComGameState_Ability(`XCOMHISTORY.GetGameStateForObjectID(UnitCache.AvailableActions[i].AbilityObjectRef.ObjectID));
		if (AbilityState == none)
		{
			continue;
		}
		TemplateText = string(AbilityState.GetMyTemplateName());
		if (InStr(TemplateText, "Hack") != INDEX_NONE || InStr(TemplateText, "Intrusion") != INDEX_NONE)
		{
			Line @= TemplateText $ "=" $ UnitCache.AvailableActions[i].AvailableCode $ "(targets " $ UnitCache.AvailableActions[i].AvailableTargets.Length $ ")";
		}
	}
	if (Line != "" && Line != LastHackAvailability)
	{
		LastHackAvailability = Line;
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: hack abilities of unit" @ TacticalController.GetActiveUnitStateRef().ObjectID $ ":" $ Line, , 'X2TC');
	}
}

// The guest showed no move range or cover icons. In tutorial mode the move input's Tick hides the path, both move-range borders and the cover icons
// unless the tutorial manager's bIsTutorialAllowingControls is on (XComTacticalInput.uc
// L1905-1925: SetPathingUIVisible(false, false) every frame; ActionIconMgr.ShowIcons and
// the Volume's BorderComponent(Dashing).SetUIHidden in L1821-1848). The tutorial turns it
// on only in PlayUntilPlayerInputRequired.EndState (XComTutorialMgr.uc L628), which this
// follower never enters. Its only script readers are those two lines (L1910-1911); any
// native reader is unknown, so changes are logged. On while the guest's input is on and
// its selected soldier can act (the conditions under which the game shows them itself,
// L1893-1903); off otherwise. Fix switch: "Partner screen: move range and cover icons".
function UpdateTutorialControls(XComTacticalController TacticalController)
{
	local XComGameState_Unit ActiveUnitState;
	local XGUnit UnitVis;
	local X2TC_CoopSession Session;
	local bool bAllow;
	local string Why;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_GUEST_BORDERS))
	{
		if (!bIsTutorialAllowingControls)
		{
			return; // never on, nothing to undo
		}
		Why = "fix switched off";
	}
	else if (!bGuestInputOn)
	{
		Why = "input off";
	}
	else
	{
		ActiveUnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
		UnitVis = ActiveUnitState != none ? XGUnit(ActiveUnitState.GetVisualizer()) : none;
		Session = class'X2TC_CoopSession'.static.FindGuestSession();
		if (ActiveUnitState == none || !GuestMayControl(ActiveUnitState))
		{
			Why = "the selected unit isn't the partner's";
		}
		else if (class'X2TC_CoopSession'.static.IsInspectingOtherSoldier())
		{
			Why = "inspecting view-only";
		}
		else if (UnitVis != none && (UnitVis.m_bIsMoving
			|| (`XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.IsActorBeingVisualized(UnitVis))))
		{
			Why = "the selected soldier is moving";
		}
		else if (Session != none && Session.IsGuestUnitPending(ActiveUnitState.ObjectID))
		{
			Why = "waiting for the host on this soldier";
		}
		else if (!class'X2TC_CoopOwnership'.static.UnitCanAct(ActiveUnitState))
		{
			Why = "the selected soldier can't act";
		}
		else
		{
			bAllow = true;
			Why = "partner's soldier selected, input on";
		}
	}
	if (bAllow != bIsTutorialAllowingControls)
	{
		bIsTutorialAllowingControls = bAllow;
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: tutorial controls flag" @ (bAllow ? "ON" : "OFF") @ "(" $ Why $ "; input state" @ TacticalController.GetInputState()
			@ "pawn" @ (TacticalController.m_kPathingPawn != none ? string(TacticalController.m_kPathingPawn.Name) : "none")
			@ "hidden=" $ (TacticalController.m_kPathingPawn != none && TacticalController.m_kPathingPawn.bHidden) $ ")", , 'X2TC');
	}
}

// A soldier the guest may select: its own (P2's), or any with the squad
// screen's "Soldier ownership" off.
function bool GuestMayControl(XComGameState_Unit UnitState)
{
	local X2TC_CoopSession Session;

	Session = class'X2TC_CoopSession'.static.FindGuestSession();
	if (Session != none && !Session.OwnershipOn())
	{
		return true;
	}
	return class'X2TC_CoopOwnership'.static.GetOwner(UnitState) == class'X2TC_CoopOwnership'.const.OWNER_GUEST;
}

// True if any living soldier is one the guest may control (without this check, the input
// stayed on for a soldier given back to the host).
function bool HasControllableSoldier()
{
	local array<XComGameState_Unit> Squad;
	local int i;

	class'X2TC_CoopOwnership'.static.GetSquad(Squad);
	for (i = 0; i < Squad.Length; i++)
	{
		if (!Squad[i].IsIncapacitated() && GuestMayControl(Squad[i]))
		{
			return true;
		}
	}
	return false;
}

// A left-click on a soldier selects it (the game's own click-to-select is off whenever a
// tutorial manager exists, XComTacticalInput.uc L2846). Uses the tile
// under the 3D cursor; ignored over the HUD (XComInputBase.TestMouseConsumedByFlash L166)
// and outside move mode. Returns true if a soldier was selected.
function bool SelectUnitUnderCursor()
{
	local XComTacticalController TacticalController;
	local XComInputBase InputBase;
	local array<StateObjectReference> UnitRefs;
	local XComGameState_Unit UnitState;
	local vector CursorLocation;
	local TTile CursorTile;
	local int i;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none || !bGuestInputOn || TacticalController.GetInputState() != GUEST_INPUT_STATE)
	{
		return false;
	}
	InputBase = XComInputBase(TacticalController.PlayerInput);
	if (InputBase != none && InputBase.TestMouseConsumedByFlash())
	{
		return false;
	}
	CursorLocation = `CURSOR.Location;
	if (!`XWORLD.GetFloorTileForPosition(CursorLocation, CursorTile))
	{
		CursorTile = `XWORLD.GetTileCoordinatesFromPosition(CursorLocation);
	}
	UnitRefs = `XWORLD.GetUnitsOnTile(CursorTile);
	for (i = 0; i < UnitRefs.Length; i++)
	{
		UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(UnitRefs[i].ObjectID));
		if (UnitState == none || UnitState.GetTeam() != eTeam_XCom
			|| UnitState.ObjectID == TacticalController.GetActiveUnitStateRef().ObjectID)
		{
			continue;
		}
		if (class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
		{
			TacticalController.bManuallySwitchedUnitsWhileVisualizerBusy = true;
		}
		if (TacticalController.Visualizer_SelectUnit(UnitState))
		{
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: clicked unit" @ UnitState.ObjectID @ "(owned=" $ GuestMayControl(UnitState) $ ") selected (tile" @ TileText(CursorTile) $ ")", , 'X2TC');
			return true;
		}
	}
	return false;
}

// The guest's "ready to end the turn" lasts one XCOM turn.
function TellSessionInputPhase(bool bBegins)
{
	local X2TC_CoopSession Session;

	Session = class'X2TC_CoopSession'.static.FindGuestSession();
	if (Session != none)
	{
		Session.OnGuestInputPhase(bBegins);
	}
}

// The whole move-mode state while the guest's input is on, sampled every 0.5 s (replaces
// the change-only "move check" lines). 1.0.9: logged only when it changes, without the
// cursor fields (they changed with every mouse move; the 1.0.1 path problem they served
// is fixed). It was 3,232 of 5,132 mod lines in the 1.0.8 laptop log.
function LogMoveState(XComTacticalController TacticalController)
{
	local XComGameState_Unit UnitState;
	local XGUnit UnitVisualizer;
	local XComPathingPawn PathingPawn;
	local TTile Origin;
	local float MaxCost;
	local string Line;

	if (!class'X2TC_CoopFixes'.static.Verbose() || WorldInfo.RealTimeSeconds - LastStateLogTime < 0.5)
	{
		return; // 1.0.1: logging only
	}
	LastStateLogTime = WorldInfo.RealTimeSeconds;

	UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
	if (UnitState != none)
	{
		UnitVisualizer = XGUnit(UnitState.GetVisualizer());
	}
	PathingPawn = TacticalController.m_kPathingPawn;

	Line = "input=" $ TacticalController.GetInputState()
		@ "unit=" $ TacticalController.GetActiveUnitStateRef().ObjectID;
	if (UnitState != none)
	{
		Line @= "AP=" $ UnitState.NumAllActionPoints() @ "tile=" $ TileText(UnitState.TileLocation);
	}
	if (PathingPawn != none)
	{
		Line @= "pawn=" $ PathingPawn.Name @ "hidden=" $ PathingPawn.bHidden @ "dest=" $ TileText(PathingPawn.LastDestinationTile) @ "path=" $ PathingPawn.PathTiles.Length;
	}
	if (UnitVisualizer != none && UnitVisualizer.m_kReachableTilesCache != none)
	{
		UnitVisualizer.m_kReachableTilesCache.GetCacheOriginAndMaxCost(Origin, MaxCost);
		Line @= "cache origin=" $ TileText(Origin) @ "max cost=" $ MaxCost;
		Line @= "unit moving=" $ UnitVisualizer.m_bIsMoving;
	}
	Line @= "history index=" $ `XCOMHISTORY.GetCurrentHistoryIndex() $ "/" $ `XCOMHISTORY.GetNumGameStates()
		@ "visualizer busy=" $ class'XComGameStateVisualizationMgr'.static.VisualizerBusy()
		@ "blocks abilities=" $ `XCOMVISUALIZATIONMGR.VisualizerBlockingAbilityActivation()
		@ "tutorial state=" $ IsInState('WaitForPlayerInput')
		@ "tutorial controls=" $ bIsTutorialAllowingControls;
	if (Line == LastStateLine)
	{
		return; // 1.0.9: unchanged
	}
	LastStateLine = Line;
	`log("Coop follower: move state:" @ Line, , 'X2TC');
}

// The diagnostics showed the pathing pawn hidden in every line, so its Tick cleared the
// path (XComPathingPawn.uc L900-920). The pawn hides itself every
// tick while the stock replay screen is in the stack and tutorial mode is off (L870),
// and the replay screen was closed during its own OnInit, possibly too early to leave
// the stack. While the guest's input is on: close a replay screen still in the stack,
// and show the pawn on the active unit if it is hidden (what the input state's
// BeginState should have done, XComTacticalInput.uc L1741-1790). Logged once per
// input-on.
function KeepPathingVisible(XComTacticalController TacticalController)
{
	local UIScreen ReplayScreen;
	local XComGameState_Unit ActiveUnitState;
	local XComPathingPawn PathingPawn;
	local X2TC_CoopSession Session;

	if (TacticalController.Pres != none && TacticalController.Pres.ScreenStack != none)
	{
		ReplayScreen = TacticalController.Pres.ScreenStack.GetScreen(class'UIReplay');
		if (ReplayScreen != none)
		{
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: the stock replay screen was still in the stack; closing it now", , 'X2TC');
			ReplayScreen.CloseScreen();
		}
	}

	PathingPawn = TacticalController.m_kPathingPawn;
	if (PathingPawn == none || !PathingPawn.bHidden || class'X2TC_CoopSession'.static.IsInspectingOtherSoldier())
	{
		return;
	}
	ActiveUnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
	if (ActiveUnitState == none || XGUnit(ActiveUnitState.GetVisualizer()) == none)
	{
		return;
	}
	// 1.0.9: no path or tile marker on a soldier who can't act (it came back after a
	// soldier's last move, 1.0.8 run)
	if (!class'X2TC_CoopOwnership'.static.UnitCanAct(ActiveUnitState))
	{
		return;
	}
	Session = class'X2TC_CoopSession'.static.FindGuestSession();
	if (XGUnit(ActiveUnitState.GetVisualizer()).m_bIsMoving
		|| (`XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.IsActorBeingVisualized(ActiveUnitState.GetVisualizer()))
		|| (Session != none && Session.IsGuestUnitPending(ActiveUnitState.ObjectID)))
	{
		return;
	}
	PathingPawn.SetVisible(true);
	PathingPawn.SetActive(XGUnit(ActiveUnitState.GetVisualizer()));
	if (!bPawnForceLogged)
	{
		bPawnForceLogged = true;
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: pathing pawn was hidden; shown on unit" @ ActiveUnitState.ObjectID @ "(hidden now=" $ PathingPawn.bHidden $ ")", , 'X2TC');
	}
}

// With the pawn visible, its destination still didn't follow the mouse in move mode, while it did during ability targeting (path of 2+ tiles=True only
// in UsingTargetingMethod). Move mode reads the unit's reachable-tiles cache
// (XComPathingPawn.SetActive L451-468: ActiveCache = the XGUnit's
// m_kReachableTilesCache), which keeps a unit state and a history index of its own
// (X2ReachableTilesCache.uc L30-41) and on the guest is never refreshed by the normal
// turn loop. Refresh it with the unit's current state, and re-activate the pawn: when the
// input comes on, when the active unit changes, after each catch-up, and when the input
// state returns to move mode after targeting.
// the line stayed frozen after esc -- Kc
function RefreshPathingIfNeeded(XComTacticalController TacticalController)
{
	local name InputStateName;
	local int ActiveUnitID;
	local string Reason;
	local XComGameState_Unit ActiveUnitState;
	local Actor UnitVis;

	InputStateName = TacticalController.GetInputState();
	ActiveUnitID = TacticalController.GetActiveUnitStateRef().ObjectID;
	ActiveUnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(ActiveUnitID));
	UnitVis = ActiveUnitState != none ? ActiveUnitState.GetVisualizer() : none;
	if (XGUnit(UnitVis) != none && (XGUnit(UnitVis).m_bIsMoving
		|| (`XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.IsActorBeingVisualized(UnitVis))))
	{
		LastSeenInputState = InputStateName;
		return;
	}

	if (ActiveUnitID != LastRefreshUnitID)
	{
		Reason = "unit changed";
	}
	else if (CurrentHistoryFrame != LastRefreshFrame && !bBehind)
	{
		Reason = "new frames";
	}
	else if (InputStateName == GUEST_INPUT_STATE && LastSeenInputState != GUEST_INPUT_STATE)
	{
		Reason = "back to move mode from" @ LastSeenInputState;
	}
	LastSeenInputState = InputStateName;

	if (Reason == "" || InputStateName != GUEST_INPUT_STATE || class'X2TC_CoopSession'.static.IsInspectingOtherSoldier())
	{
		return;
	}
	LastRefreshUnitID = ActiveUnitID;
	LastRefreshFrame = CurrentHistoryFrame;
	// 1.0.9: refreshing re-activates the pathing pawn, which showed the path and tile
	// marker on a soldier with no actions left; hide them instead
	if (!class'X2TC_CoopOwnership'.static.UnitCanAct(ActiveUnitState))
	{
		HidePathingUI(TacticalController);
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: unit" @ ActiveUnitID @ "can't act; path hidden (" $ Reason $ ")", , 'X2TC');
		return;
	}
	RefreshPathing(TacticalController, Reason);
}

function RefreshPathing(XComTacticalController TacticalController, string Reason)
{
	local XComGameState_Unit UnitState;
	local XGUnit UnitVisualizer;
	local TTile Origin;
	local float MaxCost;

	UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
	if (UnitState != none)
	{
		UnitVisualizer = XGUnit(UnitState.GetVisualizer());
	}
	if (UnitVisualizer == none || UnitVisualizer.m_kReachableTilesCache == none || TacticalController.m_kPathingPawn == none)
	{
		return;
	}
	UnitVisualizer.m_kReachableTilesCache.SetCacheUnit(UnitState);
	UnitVisualizer.m_kReachableTilesCache.ForceCacheUpdate();
	UnitVisualizer.m_kReachableTilesCache.UpdateTileCacheIfNeeded();
	UnitVisualizer.m_kReachableTilesCache.GetCacheOriginAndMaxCost(Origin, MaxCost);
	TacticalController.m_kPathingPawn.SetActive(UnitVisualizer);
	// Goal 11d: invalidate replay-stale concealment caches and refresh detection tiles
	// using public SrcOrig methods (ConcealmentRenderingComponent is private in SrcOrig).
	TacticalController.m_kPathingPawn.MarkAllConcealmentCachesDirty();
	TacticalController.m_kPathingPawn.UpdateConcealmentTiles();
	TacticalController.m_kPathingPawn.UpdateConcealmentTilesVisibility(false);
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: pathing refreshed (" $ Reason $ "): unit" @ UnitState.ObjectID @ "action points=" $ UnitState.NumAllActionPoints() @ "cache origin=" $ TileText(Origin) @ "max cost=" $ MaxCost @ "action team=" $ int(`TACTICALRULES.GetUnitActionTeam()) @ "frame" @ CurrentHistoryFrame, , 'X2TC');
}

// Goal 12: let the guest click and inspect spent P2 soldiers or P1 soldiers as in
// vanilla. Only auto-advance when the turn begins on a P1 soldier, or when the currently
// selected guest-controlled soldier just transitioned from able-to-act to unable-to-act.
function SkipUnitWithoutActions(XComTacticalController TacticalController)
{
	local XComGameState_Unit ActiveUnitState, UnitState;
	local int ActiveID, i;
	local bool bCanAct, bGuestControlled, bShouldAdvance;

	if (bBehind)
	{
		return;
	}
	if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SIMULTANEOUS))
	{
		if (`XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.VisualizerBlockingAbilityActivation())
		{
			return;
		}
	}
	else if (class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
	{
		return;
	}
	ActiveUnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
	ActiveID = ActiveUnitState != none ? ActiveUnitState.ObjectID : 0;
	bCanAct = ActiveUnitState != none && class'X2TC_CoopOwnership'.static.UnitCanAct(ActiveUnitState);
	bGuestControlled = ActiveUnitState != none && GuestMayControl(ActiveUnitState);

	bShouldAdvance = false;
	if (LastCheckedUnitID <= 0 && (!bGuestControlled || !bCanAct))
	{
		// Start of XCOM's turn (or just gained input): land on an actionable P2 unit if any.
		bShouldAdvance = true;
	}
	else if (ActiveID > 0 && ActiveID == LastCheckedUnitID && bGuestControlled && bLastCheckedCouldAct && !bCanAct)
	{
		// Selected P2 soldier just finished its last action.
		bShouldAdvance = true;
	}
	LastCheckedUnitID = ActiveID;
	bLastCheckedCouldAct = bCanAct;

	if (!bShouldAdvance)
	{
		return;
	}
	// If none of the guest's soldiers can act, every soldier this skips to can't act either,
	// so it would re-select them and pull the camera back.
	if (!GuestHasSoldierThatCanAct())
	{
		if (!bLoggedNoneCanAct)
		{
			bLoggedNoneCanAct = true;
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: none of the guest's soldiers can act; selection left on unit" @ ActiveID, , 'X2TC');
		}
		return;
	}
	LastSkipFromUnitID = ActiveID;
	// Try each P2 soldier once, through the same selection the NEXT SOLDIER button uses.
	for (i = 0; i < 8; i++)
	{
		if (SelectGuestUnit(TacticalController, 1) <= 0)
		{
			return;
		}
		UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TacticalController.GetActiveUnitStateRef().ObjectID));
		if (UnitState != none && class'X2TC_CoopOwnership'.static.UnitCanAct(UnitState))
		{
			LastCheckedUnitID = UnitState.ObjectID;
			bLastCheckedCouldAct = true;
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: unit" @ ActiveID @ "finished acting or is P1's; selected unit" @ UnitState.ObjectID, , 'X2TC');
			return;
		}
		if (UnitState == ActiveUnitState)
		{
			break;
		}
	}
}

// True if any living XCOM unit the guest may control can act.
function bool GuestHasSoldierThatCanAct()
{
	local XComGameState_Unit UnitState;

	foreach `XCOMHISTORY.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (UnitState.GetTeam() == eTeam_XCom && !UnitState.IsDead() && !UnitState.bRemovedFromPlay
			&& !UnitState.GetMyTemplate().bIsCosmetic && GuestMayControl(UnitState)
			&& class'X2TC_CoopOwnership'.static.UnitCanAct(UnitState))
		{
			return true;
		}
	}
	return false;
}

static function string TileText(TTile Tile)
{
	return Tile.X $ "," $ Tile.Y $ "," $ Tile.Z;
}

// Fallback for moves: the tile under the 3D cursor, sent as a one-tile move; the
// host builds the path itself (X2TC_CoopSession). For the guest's M key (X2TC_CoopInput).
function MoveActiveUnitToCursor()
{
	local XComTacticalController TacticalController;
	local X2TC_CoopSession Session;
	local XComGameState_Unit UnitState;
	local XGUnit UnitVis;
	local array<TTile> Tiles;
	local TTile CursorTile;
	local vector CursorLocation;
	local int UnitID;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	Session = class'X2TC_CoopSession'.static.FindGuestSession();
	if (TacticalController == none || Session == none || !bGuestInputOn)
	{
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: MOVE TO CURSOR ignored (input on=" $ bGuestInputOn $ ")", , 'X2TC');
		return;
	}
	UnitID = TacticalController.GetActiveUnitStateRef().ObjectID;
	UnitState = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(UnitID));
	UnitVis = UnitState != none ? XGUnit(UnitState.GetVisualizer()) : none;
	if (UnitVis != none && (UnitVis.m_bIsMoving
		|| (`XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.IsActorBeingVisualized(UnitVis))))
	{
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: MOVE TO CURSOR ignored (unit" @ UnitID @ "is already moving)", , 'X2TC');
		return;
	}
	CursorLocation = `CURSOR.Location;
	if (!`XWORLD.GetFloorTileForPosition(CursorLocation, CursorTile))
	{
		CursorTile = `XWORLD.GetTileCoordinatesFromPosition(CursorLocation);
	}
	Tiles.AddItem(CursorTile);
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: MOVE TO CURSOR: unit" @ UnitID @ "to tile" @ TileText(CursorTile), , 'X2TC');
	Session.SendGuestMove(UnitID, Tiles, `XCOMHISTORY.GetNumGameStates());
	bIsTutorialAllowingControls = false;
	HidePathingUI(TacticalController);
}

function SetGuestInput(XComTacticalController TacticalController, bool bOn)
{
	bGuestInputOn = bOn;
	bPawnForceLogged = false;
	LastRefreshUnitID = -1; // refresh the pathing at the next tick with input on
	if (bOn)
	{
		if (TacticalController.GetActiveUnitStateRef().ObjectID <= 0)
		{
			SelectGuestUnit(TacticalController, 1);
		}
		TacticalController.SetInputState(GUEST_INPUT_STATE);
		RefreshTargets("input on");
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: input on (state" @ TacticalController.GetInputState() $ ", active unit" @ TacticalController.GetActiveUnitStateRef().ObjectID $ ", ruleset state" @ `TACTICALRULES.GetStateName() $ ", frame" @ CurrentHistoryFrame $ ")", , 'X2TC');
	}
	else
	{
		TacticalController.SetInputState(REPLAY_INPUT_STATE);
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: input off (state" @ TacticalController.GetInputState() $ ", frame" @ CurrentHistoryFrame $ ")", , 'X2TC');
		HidePathingUI(TacticalController);
	}
}

// The partner's soldier saw an enemy but couldn't target it until the host took the
// soldier and gave it back. The ruleset caches each unit's actions and
// their targets by history index and rebuilds the cache only when the index changes
// (X2TacticalGameRuleset.GetGameRulesCache_Unit L545-642). While the replay steps, the
// index moves to each frame before the visibility manager is updated for it
// (XComReplayMgr.StepReplayForward L158-168), so a cache built in between keeps the old
// visibility and still counts as current for the newest frame; a new frame (the host's
// owner change) rebuilds it. That's a guess from the source; X2TC_CoopShotProbe logs the
// evidence.
// Once caught up, mark the caches outdated the ruleset's own way (OnObliterateGameState
// L408-418 marks every entry newer than the current index), by lowering the index by one
// for that call only, then refresh the enemy bar. Nothing is added to the history. Fix
// switch: "Partner: refresh targets once caught up".
function RefreshTargets(string Why)
{
	local XComGameStateHistory History;
	local X2TacticalGameRuleset Rules;
	local XComPresentationLayer Pres;
	local int Index;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_TARGET_REFRESH))
	{
		return;
	}
	History = `XCOMHISTORY;
	Rules = `TACTICALRULES;
	Index = History.GetCurrentHistoryIndex();
	if (Rules == none || Index <= 0)
	{
		return;
	}
	History.SetCurrentHistoryIndex(Index - 1);
	Rules.OnObliterateGameState(none);
	History.SetCurrentHistoryIndex(Index);
	TargetRefreshes++;
	Pres = `PRES;
	if (bInputPhase && Pres != none && Pres.GetTacticalHUD() != none && Pres.GetTacticalHUD().m_kEnemyTargets != none)
	{
		Pres.GetTacticalHUD().m_kEnemyTargets.RealizeTargets(-1);
	}
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: targets refreshed (" $ Why $ ", index" @ Index $ ", refresh" @ TargetRefreshes $ ")", , 'X2TC');
}

// A path to the cursor showed while a soldier moved. Leaving the move input state for the replay's state keeps the path, both range borders and the cover
// icons up (XComTacticalInput ActiveUnit_Moving.EndState: no SetPathingUIVisible(false)
// when the next state is InReplayPlayback; Highlander L1840-1850). Hide them the way
// SetPathingUIVisible does (Highlander L1866-1893, all public calls). Fix switch: "Partner screen: hide the path while moving".
function HidePathingUI(XComTacticalController TacticalController)
{
	local XComWorldData WorldData;
	local XComPresentationLayer Pres;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_PATH_HIDE))
	{
		return;
	}
	if (TacticalController.m_kPathingPawn != none)
	{
		TacticalController.m_kPathingPawn.UpdateConcealmentTilesVisibility(true);
		TacticalController.m_kPathingPawn.SetVisible(false);
	}
	WorldData = class'XComWorldData'.static.GetWorldData();
	if (WorldData != none && WorldData.Volume != none)
	{
		WorldData.Volume.BorderComponent.SetUIHidden(true);
		WorldData.Volume.BorderComponentDashing.SetUIHidden(true);
	}
	Pres = `PRES;
	if (Pres != none)
	{
		Pres.GetActionIconMgr().ShowIcons(false);
		Pres.GetLevelBorderMgr().ShowBorder(false);
	}
}

// Every ability icon glowed on the guest. In tutorial mode each icon
// shows the tutorial shine when IsNextAbility says yes (UITacticalHUD_Ability.RefreshShine
// and ShouldShowShine, Highlander L307-337), and this follower must answer yes (other
// code hides abilities otherwise, e.g. ThrowGrenade). Hide the shine on every icon that
// shows it, during the input phase and once when it ends. Fix switch: "Partner screen: no glow on ability icons".
function HideAbilityShine()
{
	local UITacticalHUD HUD;
	local int i;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_GLOW))
	{
		return;
	}
	HUD = class'X2TC_CoopTurnUI'.static.GetHUD();
	if (HUD == none || HUD.m_kAbilityHUD == none)
	{
		return;
	}
	for (i = 0; i < HUD.m_kAbilityHUD.m_arrUIAbilities.Length; i++)
	{
		if (HUD.m_kAbilityHUD.m_arrUIAbilities[i] != none && HUD.m_kAbilityHUD.m_arrUIAbilities[i].bIsShiney)
		{
			HUD.m_kAbilityHUD.m_arrUIAbilities[i].HideShine();
		}
	}
}

// Selects the next (Direction 1) or previous (-1) XCOM unit the game lets the player
// select, after the current one, with Visualizer_SelectUnit (XComTacticalController.uc
// L189-260), because the game's own unit cycling is switched off while the replay
// manager is a tutorial manager (L540-544). Returns the selected unit's ID or 0.
function int SelectGuestUnit(XComTacticalController TacticalController, int Direction)
{
	local array<XComGameState_Unit> Units;
	local XComGameState_Unit UnitState;
	local XGUnit UnitVisualizer;
	local X2TC_CoopSession Session;
	local int i, Start, Index, Skipped, ActiveID, ActiveSlot;
	local bool bSkipSpent, bSimul;

	// A soldier bound by a Viper could be selected but not used, so skip soldiers that
	// can't act (X2TC_CoopOwnership.UnitCanAct: no action points, or the
	// ruleset's unit cache says no actions). Fix switch: "Partner: Tab skips soldiers that can't act".
	bSkipSpent = class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_BOUND_SKIP);
	bSimul = class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SIMULTANEOUS);
	Session = bSimul ? class'X2TC_CoopSession'.static.FindGuestSession() : none;
	ActiveID = TacticalController.GetActiveUnitStateRef().ObjectID;
	ActiveSlot = -1;

	// Only the soldiers the guest may control.
	foreach `XCOMHISTORY.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (UnitState.GetTeam() == eTeam_XCom && !UnitState.IsDead() && !UnitState.IsIncapacitated()
			&& !UnitState.bRemovedFromPlay && !UnitState.GetMyTemplate().bIsCosmetic
			&& GuestMayControl(UnitState))
		{
			// 1.0.17: where the selected soldier sits in the full order, even when it is
			// left out below (it is moving), so Tab goes on from there, not from the top.
			if (UnitState.ObjectID == ActiveID)
			{
				ActiveSlot = Units.Length;
			}
			if (bSkipSpent && !class'X2TC_CoopOwnership'.static.UnitCanAct(UnitState))
			{
				Skipped++;
				continue;
			}
			if (bSimul)
			{
				UnitVisualizer = XGUnit(UnitState.GetVisualizer());
				if ((UnitVisualizer != none && (UnitVisualizer.m_bIsMoving
						|| (`XCOMVISUALIZATIONMGR != none && `XCOMVISUALIZATIONMGR.IsActorBeingVisualized(UnitVisualizer))))
					|| (Session != none && Session.IsGuestUnitPending(UnitState.ObjectID)))
				{
					Skipped++;
					continue;
				}
			}
			Units.AddItem(UnitState);
		}
	}
	if (Units.Length == 0)
	{
		if (Skipped > 0)
		{
			if (!bLoggedNoneCanAct)
			{
				bLoggedNoneCanAct = true; // once until a soldier is selected again
				if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: none of the guest's" @ Skipped @ "soldiers can act; selection unchanged", , 'X2TC');
			}
		}
		else
		{
			`log("Coop follower: no soldier the guest may control (none given to P2 on the squad screen?)", , 'X2TC');
		}
		return 0;
	}

	// The selected soldier is Units[ActiveSlot] when it is in the list; when it was left
	// out, ActiveSlot is the next soldier after it (1.0.16 started from the top then).
	Start = 0;
	if (ActiveSlot >= 0)
	{
		if (ActiveSlot < Units.Length && Units[ActiveSlot].ObjectID == ActiveID)
		{
			Start = ActiveSlot + Direction;
		}
		else
		{
			Start = Direction > 0 ? ActiveSlot : ActiveSlot - 1;
		}
	}

	for (i = 0; i < Units.Length; i++)
	{
		Index = ((Start + i * Direction) % Units.Length + Units.Length) % Units.Length;
		if (class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
		{
			TacticalController.bManuallySwitchedUnitsWhileVisualizerBusy = true;
		}
		if (TacticalController.Visualizer_SelectUnit(Units[Index]))
		{
			bLoggedNoneCanAct = false;
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: selected unit" @ Units[Index].ObjectID, , 'X2TC');
			return Units[Index].ObjectID;
		}
	}
	`log("Coop follower: the game refused to select any of" @ Units.Length @ "XCOM units", , 'X2TC');
	return 0;
}

// 1.0.8: release any active follow-moving camera and unlock panning mid-move when Tab
// cannot cycle to a different soldier (e.g. only 1 P2 soldier or all others walking).
function BreakFollowCamera(XComTacticalController TacticalController)
{
	local X2Camera Cam;

	if (`CAMERASTACK != none)
	{
		Cam = `CAMERASTACK.FindCameraWithTag('MovementFramingCamera');
		if (X2Camera_FollowMovingUnit(Cam) != none)
		{
			`CAMERASTACK.RemoveCamera(Cam);
		}
	}
	if (`XCOMVISUALIZATIONMGR != none)
	{
		`XCOMVISUALIZATIONMGR.HandleNewUnitSelection();
	}
	if (TacticalController != none && class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
	{
		TacticalController.bManuallySwitchedUnitsWhileVisualizerBusy = true;
	}
}

// 1.0.8: true while P1's XCOM/VIP action is animating in VisualizationTree or waiting in
// the next few replay frames, so P2 does not click right as P1's camera yank triggers.
function bool IsVisualizingPartnerAction()
{
	local X2TC_CoopSession Session;
	local XComGameStateVisualizationMgr VisMgr;
	local XComGameStateHistory History;
	local XComGameState GameState;
	local XComGameStateContext_Ability AbilityContext;
	local XComGameState_Unit UnitState;
	local array<X2Action> Nodes;
	local int i, Frame, MaxFrame;

	Session = class'X2TC_CoopSession'.static.FindGuestSession();
	if (Session == none || !Session.OwnershipOn())
	{
		return false;
	}
	VisMgr = `XCOMVISUALIZATIONMGR;
	History = `XCOMHISTORY;
	if (VisMgr != none && VisMgr.VisualizationTree != none)
	{
		VisMgr.GetNodesOfType(VisMgr.VisualizationTree, class'X2Action', Nodes);
		for (i = 0; i < Nodes.Length; i++)
		{
			if (Nodes[i] == none || Nodes[i].bCompleted)
			{
				continue;
			}
			AbilityContext = XComGameStateContext_Ability(Nodes[i].StateChangeContext);
			if (AbilityContext == none || AbilityContext.InputContext.SourceObject.ObjectID <= 0)
			{
				continue;
			}
			UnitState = XComGameState_Unit(History.GetGameStateForObjectID(AbilityContext.InputContext.SourceObject.ObjectID));
			if (UnitState != none && UnitState.GetTeam() == eTeam_XCom && !GuestMayControl(UnitState))
			{
				return true;
			}
		}
	}
	MaxFrame = Min(StepForwardStopFrame, CurrentHistoryFrame + 4);
	for (Frame = CurrentHistoryFrame + 1; Frame <= MaxFrame; Frame++)
	{
		GameState = History.GetGameStateFromHistory(Frame);
		AbilityContext = GameState != none ? XComGameStateContext_Ability(GameState.GetContext()) : none;
		if (AbilityContext == none || AbilityContext.InputContext.SourceObject.ObjectID <= 0)
		{
			continue;
		}
		UnitState = XComGameState_Unit(History.GetGameStateForObjectID(AbilityContext.InputContext.SourceObject.ObjectID));
		if (UnitState != none && UnitState.GetTeam() == eTeam_XCom && !GuestMayControl(UnitState))
		{
			return true;
		}
	}
	return false;
}

// For the guest's NEXT SOLDIER button (X2TC_CoopListener) and Tab.
function SelectNextGuestUnit()
{
	SelectGuestUnitStep(1);
}

// The next (1) or previous (-1) soldier, during XCOM's input phase (H = previous).
function SelectGuestUnitStep(int Direction)
{
	local XComTacticalController TacticalController;
	local int BeforeID, AfterID;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none || !bInputPhase)
	{
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: soldier selection ignored (input phase=" $ bInputPhase $ ")", , 'X2TC');
		return;
	}
	BeforeID = TacticalController.GetActiveUnitStateRef().ObjectID;
	AfterID = SelectGuestUnit(TacticalController, Direction);
	if (AfterID <= 0 || AfterID == BeforeID)
	{
		BreakFollowCamera(TacticalController);
	}
}

// True during the XCOM player's turn, as the replay last saw it (StepReplayForward sets
// the ruleset's CachedUnitActionPlayerRef at each turn start).
function bool IsXComTurn()
{
	local X2TacticalGameRuleset Rules;
	local XComGameState_Player PlayerState;

	Rules = `TACTICALRULES;
	if (Rules == none || Rules.CachedUnitActionPlayerRef.ObjectID <= 0)
	{
		return false;
	}
	PlayerState = XComGameState_Player(`XCOMHISTORY.GetGameStateForObjectID(Rules.CachedUnitActionPlayerRef.ObjectID));
	return PlayerState != none && PlayerState.TeamFlag == eTeam_XCom;
}

// Every context the guest submits during the replay arrives here (tutorial
// mode). Nothing is applied on the guest; moves go to the host.
simulated function bool HandleSubmittedGameStateContext(XComGameStateContext SubmittedContext)
{
	local XComGameStateContext_Ability AbilityContext;
	local X2TC_CoopSession Session;
	local XComTacticalController TacticalController;
	local int FramesBefore;
	local string AbilityKey;

	FramesBefore = `XCOMHISTORY.GetNumGameStates();
	AbilityContext = XComGameStateContext_Ability(SubmittedContext);
	Session = class'X2TC_CoopSession'.static.FindGuestSession();

	if (AbilityContext == none)
	{
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: captured a non-ability context, not sent:" @ SubmittedContext.Class.Name @ "(frames=" $ FramesBefore $ ")", , 'X2TC');
		return false;
	}

	if (AbilityContext.InputContext.AbilityTemplateName == 'StandardMove' && AbilityContext.InputContext.MovementPaths.Length > 0)
	{
		if (Session != none)
		{
			Session.SendGuestMove(AbilityContext.InputContext.MovementPaths[0].MovingUnitRef.ObjectID,
				AbilityContext.InputContext.MovementPaths[0].MovementTiles, FramesBefore);
			TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
			if (TacticalController != none)
			{
				bIsTutorialAllowingControls = false;
				HidePathingUI(TacticalController);
			}
			return true; // as for abilities below
		}
		`log("Coop follower: captured a move but found no guest session", , 'X2TC');
		return false;
	}

	// Hack routing: the guest's own hack screen submits FinalizeHack (its Hack button)
	// or CancelHack (the co-op Cancel button). Send the choice, not the ability: the host
	// plays it on its hidden copy of the screen (X2TC_CoopSession.HostDriveHack).
	if (Session != none && class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_HACK_ROUTING)
		&& SendHackChoiceIfHack(AbilityContext, Session))
	{
		return true;
	}

	// Abilities go to the host too. The UI re-submits a refused activation (each ability
	// came in two or three times), so an identical capture within a second is not sent
	// again.
	AbilityKey = AbilityContext.InputContext.AbilityTemplateName $ "/" $ AbilityContext.InputContext.SourceObject.ObjectID $ "/" $ AbilityContext.InputContext.PrimaryTarget.ObjectID;
	if (AbilityKey == LastAbilityKey && WorldInfo.RealTimeSeconds - LastAbilityTime < 1.0)
	{
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: captured ability" @ AbilityContext.InputContext.AbilityTemplateName @ "again within 1 s; not sent twice", , 'X2TC');
		return false;
	}
	LastAbilityKey = AbilityKey;
	LastAbilityTime = WorldInfo.RealTimeSeconds;

	if (Session != none)
	{
		Session.SendGuestAbility(AbilityContext, FramesBefore);
		// Report success for a forwarded ability. In tutorial mode ActivateAbility takes
		// the non-latent path, whose result is this return value
		// (XComGameStateContext_Ability.uc L1348-1351, L1451); false left the targeting UI
		// open and made the UI submit again. Nothing is applied on the guest either
		// way: the ruleset returns this value without adding anything
		// (X2GameRuleset.uc L290-293).
		return true;
	}
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: captured ability" @ AbilityContext.InputContext.AbilityTemplateName @ "but found no guest session", , 'X2TC');
	return false;
}

// If this context is the open hack screen's finalize or cancel ability (whatever
// the hack's template names them, UIHackingScreen.InitScreen L86-109), send the guest's
// choice (its selected reward option, or 0 to cancel) and return true.
function bool SendHackChoiceIfHack(XComGameStateContext_Ability AbilityContext, X2TC_CoopSession Session)
{
	local UIHackingScreen HackScreen;
	local name TemplateName;

	HackScreen = class'X2TC_CoopSession'.static.FindHackScreen();
	if (HackScreen == none)
	{
		return false;
	}
	TemplateName = AbilityContext.InputContext.AbilityTemplateName;
	// The guest once picked and rolled on the host's hack, so a choice from the host's hack
	// (watched here) is never sent. True: nothing is applied here either.
	// Switch "Hacks: the watcher can't click".
	if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_HACK_NO_CLICK)
		&& class'X2TC_CoopOwnership'.static.GetOwner(HackScreen.UnitState) != class'X2TC_CoopOwnership'.const.OWNER_GUEST
		&& ((HackScreen.FinalizeHackAbility != none && TemplateName == HackScreen.FinalizeHackAbility.GetMyTemplateName())
			|| (HackScreen.CancelHackAbility != none && TemplateName == HackScreen.CancelHackAbility.GetMyTemplateName())))
	{
		`log("Coop follower: captured" @ TemplateName @ "from the host's hack (watched here); dropped, not sent", , 'X2TC');
		return true;
	}
	if (HackScreen.FinalizeHackAbility != none && TemplateName == HackScreen.FinalizeHackAbility.GetMyTemplateName())
	{
		`log("Coop follower: captured" @ TemplateName @ "from this PC's hack screen (reward option" @ HackScreen.SelectedHackRewardOption $ "); sending the choice, not the ability", , 'X2TC');
		Session.SendHackChoice(HackScreen.SelectedHackRewardOption);
		// 0.9.9: this PC's roll (made for this context) isn't the one that counts; the
		// meter waits for the host's (switch "Hacks: the partner's meter shows the host's roll").
		Session.MuteHackMeter(HackScreen);
		return true;
	}
	if (HackScreen.CancelHackAbility != none && TemplateName == HackScreen.CancelHackAbility.GetMyTemplateName())
	{
		`log("Coop follower: captured" @ TemplateName @ "from this PC's hack screen; sending CANCEL, not the ability", , 'X2TC');
		Session.SendHackChoice(0);
		return true;
	}
	return false;
}

// Logs a tutorial function the first time this follower intercepts it.
function LogTutorialCall(name FunctionName)
{
	if (LoggedTutorialCalls.Find(FunctionName) != INDEX_NONE)
	{
		return;
	}
	LoggedTutorialCalls.AddItem(FunctionName);
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop follower: tutorial call intercepted:" @ FunctionName @ "(logged once)", , 'X2TC');
}

// The tutorial's "only the scripted next ability / target" filters: every ability and
// target is allowed for the guest (UITacticalHUD.uc L528, UITacticalHUD_Ability.uc
// L95-100, UITacticalHUD_Enemies.uc L427-432).
simulated function bool IsNextAbility(name TemplateName)
{
	LogTutorialCall('IsNextAbility');
	return true;
}

simulated function bool IsTarget(int ObjectID)
{
	LogTutorialCall('IsTarget');
	return true;
}

// Tutorial steps, markers and demo mode: switched off, logged.
function StartDemoSequenceDeferred()
{
	LogTutorialCall('StartDemoSequenceDeferred');
}

simulated function ToggleDemoMode()
{
	LogTutorialCall('ToggleDemoMode');
}

function SetupForPlayerInputUsingFrame(int FrameToUse)
{
	LogTutorialCall('SetupForPlayerInputUsingFrame');
}

function SetTargetLocationMarkers()
{
	LogTutorialCall('SetTargetLocationMarkers');
}

function SetMoveMarkers()
{
	LogTutorialCall('SetMoveMarkers');
}

function DoTimedFocusOnTargetPoint()
{
	LogTutorialCall('DoTimedFocusOnTargetPoint');
}

function HandleTooManyInvalidSubmissions(XComGameStateContext_Ability AbilityContext)
{
	LogTutorialCall('HandleTooManyInvalidSubmissions');
}

event OnActiveUnitChanged(XComGameState_Unit NewActiveUnit)
{
	LogTutorialCall('OnActiveUnitChanged');
}

event OnVisualizationBlockComplete(XComGameState AssociatedGameState)
{
	// The tutorial ends the battle here when it sees the end-of-battle frame; this
	// follower never registers as an observer, so this should never run.
	LogTutorialCall('OnVisualizationBlockComplete');
}

defaultproperties
{
	bSingleStepMode=false
	bInReplay=false
	// Off until the XCOM input phase (on from the start, it played the tutorial intro).
	bInTutorial=false
	MissionEndFrameSeen=-1
	JoinSkipUntilFrame=-1
}
