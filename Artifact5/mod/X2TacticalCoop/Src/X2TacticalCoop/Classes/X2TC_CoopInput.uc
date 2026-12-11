//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopInput
//
//  What it changes: the co-op keys and clicks. Two of them are the guest's fallback
//  moves, sent as a destination only:
//    - the M key: move the selected soldier to the tile under the 3D cursor;
//    - a right-click on the map, only while the game's own path is empty (when the
//      normal path works, right-click is left to the game).
//  Both act only while the guest's follower has its input on (XCOM's turn, caught up);
//  every other key and click passes through untouched.
//  The rest:
//    - Tab and H select the next and previous soldier. On the guest that's its own
//      soldiers during XCOM's input phase; on the host, only its own soldiers that can act.
//    - Backspace and End on the host go through the co-op End Turn check while the
//      partner's soldiers can still act and it isn't ready (X2TC_CoopSession). On the
//      guest they end the turn when "Partner may end the turn" is on.
//    - Left-click selects a soldier on the guest.
//    - Escape on the guest opens the pause menu while its input is off (GuestOpenPauseMenu).
//  The host builds the path (X2TC_CoopSession, X2PathSolver.BuildPath).
//
//  How: an Interaction inserted at the front of the game viewport's global interactions
//  (GameViewportClient.InsertInteraction, Engine\Classes\GameViewportClient.uc L756),
//  the way the engine's console sees keys before the game; its OnReceivedNativeInputKey
//  delegate (Engine\Classes\Interaction.uc L84-87) returns true only for the inputs it
//  uses. Installed once per game, looked up by name in the transient package like
//  X2TC_CoopSession. Not a class override.
//
//  Relies on (paths in Development\SrcOrig):
//    Engine\Classes\Interaction.uc          (OnReceivedNativeInputKey L87)
//    Engine\Classes\GameViewportClient.uc   (InsertInteraction L756-788)
//    XComGame\Classes\XComPathingPawn.uc    (PathTiles L142)
//    XComGame\Classes\XComPresentationLayerBase.uc (UIPauseMenu L1802-1830,
//                                           IsPauseMenuRaised L1832)
//    XComGame\Classes\XComTacticalController.uc (ShouldBlockPauseMenu L2208-2217)
//---------------------------------------------------------------------------------------

class X2TC_CoopInput extends Interaction;

const INPUT_OBJECT_NAME = "X2TC_CoopInput_Main";
const MOVE_KEY = 'M';
// previous soldier
// shift tab is the steam overlay hotkey don't use -- Kc
const PREVIOUS_KEY = 'H';

var bool bShiftDown;      // a Shift key is held (for Shift+Tab)
var int WheelEventsLogged; // wheel events logged so far (only the first few are logged)
var int EscapeEventsLogged; // Escape presses logged while the partner waits (only the first few)

// Installs the input once per game. Logs whether it was installed now or already there.
static function Install()
{
	local GameViewportClient Viewport;
	local X2TC_CoopInput CoopInput;

	if (FindObject("Transient." $ INPUT_OBJECT_NAME, class'X2TC_CoopInput') != none)
	{
		`log("Coop input: already installed (M key, right-click)", , 'X2TC');
		return;
	}
	Viewport = class'Engine'.static.GetEngine().GameViewport;
	if (Viewport == none)
	{
		`log("Coop input: no game viewport; M key and right-click not installed", , 'X2TC');
		return;
	}
	CoopInput = new(none, INPUT_OBJECT_NAME) class'X2TC_CoopInput';
	CoopInput.OnReceivedNativeInputKey = CoopInput.HandleKey;
	Viewport.InsertInteraction(CoopInput, 0);
	`log("Coop input: installed (M key = move to cursor; right-click = move to cursor when the game has no path)", , 'X2TC');
}

function bool HandleKey(int ControllerId, name Key, EInputEvent EventType, optional float AmountDepressed = 1.f, optional bool bGamepad)
{
	local X2TC_CoopReplayMgr Follower;
	local XComTacticalController TacticalController;
	local X2TC_CoopSession Session;
	local int Direction;

	// Shift is tracked (never consumed) so Shift+Tab means "previous", as in the game
	// (XComTacticalInput.uc Key_Tab L2197-2210), when Steam's overlay doesn't take it.
	if (Key == 'LeftShift' || Key == 'RightShift')
	{
		bShiftDown = (EventType != IE_Released);
		return false;
	}

	// The squad screen handles its own keys and clicks (a right-click there closes it
	// and must not move a soldier).
	if (class'X2TC_CoopSquadScreen'.static.FindOpen() != none || class'X2TC_CoopFixesScreen'.static.IsOpen())
	{
		return false; // the fixes screen too (its list scrolls with the wheel)
	}

	// Host: Backspace and End end the turn (XComTacticalInput.uc Key_Backspace
	// L2462, Key_End L2468, Back_Button L2417-2442, on release). While the host should be
	// asked first, they go through the co-op check instead; otherwise the game has them.
	if (Key == 'BackSpace' || Key == 'End')
	{
		if (IsPauseOrModalBlocked())
		{
			return false;
		}
		Session = class'X2TC_CoopSession'.static.FindSession();
		// Guest: with "Partner may end the turn" on, the same keys end the turn on
		// the guest too (its END TURN button's path); otherwise they do nothing there.
		if (Session != none && Session.RoleName() == "guest")
		{
			Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
			if (Follower == none || !Follower.bInputPhase || !Session.bPartnerMayEndTurn || IsDialogShowing())
			{
				return false;
			}
			if (EventType == IE_Released)
			{
				`log("Coop input:" @ Key @ "-> guest End Turn (Partner may end the turn is on)", , 'X2TC');
				Session.GuestEndTurnPressed();
			}
			return true;
		}
		// Also while the host's input is locked (Multiplayer_Inactive doesn't end the turn
		// on these keys).
		if (Session == none || Session.RoleName() != "host" || !Session.bGuestFollowing
			|| !(Session.HostShouldAskBeforeEndTurn() || Session.bHostLocked) || IsDialogShowing())
		{
			return false;
		}
		if (EventType == IE_Released)
		{
			`log("Coop input:" @ Key @ "-> co-op End Turn check", , 'X2TC');
			Session.HostEndTurnRequested(string(Key));
		}
		return true;
	}

	Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();

	// Guest: Tab selects the next of the guest's soldiers, as in normal play (the game's
	// own cycling is off with a tutorial-style replay manager, XComTacticalController.uc
	// L540-544). H selects the previous one (unbound in the game's DefaultInput.ini and an
	// empty Key_H in XComInputBase.uc L1148). On the host, Tab and H cycle only the host's
	// own soldiers that can act.
	if (Key == 'Tab' || Key == PREVIOUS_KEY)
	{
		if (IsPauseOrModalBlocked())
		{
			return false;
		}
		Direction = 1;
		if (Key == PREVIOUS_KEY || bShiftDown)
		{
			Direction = -1;
		}
		Session = class'X2TC_CoopSession'.static.FindSession();
		if (Session != none && Session.IsHost())
		{
			if (!Session.HostOwnsCycleKeys())
			{
				return false;
			}
			if (EventType == IE_Pressed)
			{
				Session.HostCycleOwnSoldier(Direction);
			}
			return true;
		}
		if (Follower == none || !Follower.bInputPhase)
		{
			return false;
		}
		if (EventType == IE_Pressed)
		{
			`log("Coop input:" @ Key @ "-> soldier" @ Direction, , 'X2TC');
			Follower.SelectGuestUnitStep(Direction);
		}
		return true;
	}

	// The mouse wheel didn't change floors on the guest (F and C did). The game binds MouseScrollUp/Down to the same F/C handlers (DefaultInput.ini, tactical
	// section), which in move mode call the 3D cursor's AscendFloor / DescendFloor
	// (XComTacticalInput ActiveUnit_Moving Key_F/Key_C, XCom3DCursor.uc L355-364). The
	// wheel is lost somewhere before that on the guest (cause not found in source). While
	// the guest's input is on, step the floor here. The first few wheel events are logged
	// either way. Fix switch: "Partner screen: mouse wheel changes floors".
	if (Key == 'MouseScrollUp' || Key == 'MouseScrollDown')
	{
		Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
		if (Follower == none)
		{
			return false; // the host's own game handles its wheel
		}
		if (WheelEventsLogged < 6)
		{
			WheelEventsLogged++;
			TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
			`log("Coop input:" @ Key @ EventType @ "(guest input on=" $ Follower.bGuestInputOn @ "input state" @ (TacticalController != none ? string(TacticalController.GetInputState()) : "none") $ ")", , 'X2TC');
		}
		if (!Follower.bGuestInputOn || !class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_WHEEL))
		{
			return false;
		}
		if (EventType == IE_Pressed)
		{
			if (Key == 'MouseScrollUp')
			{
				`CURSOR.AscendFloor();
			}
			else
			{
				`CURSOR.DescendFloor();
			}
			// 1.0.8 logging: each floor step, and whether an ability was being aimed
			if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop wheel (guest): floor" @ (Key == 'MouseScrollUp' ? "up" : "down") @ "(aiming=" $ class'X2TC_CoopTurnUI'.static.IsAiming() $ ")", , 'X2TC');
		}
		return true;
	}

	// The guest couldn't pause while none of its soldiers could act. Its input is then
	// InReplayPlayback, whose Escape goes to the global
	// Start_Button (XComTacticalInput.uc L1696-1709 -> UIPauseMenu(, true)). That opens
	// nothing while ShouldBlockPauseMenu() is true (XComPresentationLayerBase.uc L1813;
	// XComTacticalController.uc L2208-2217: the player's state is 'EndingTurn' or the shot
	// HUD is up). Our guess is that the guest's player sits in 'EndingTurn' while it has
	// nothing to do; GuestOpenPauseMenu logs it. While the guest's input is off, Escape opens
	// the pause menu here, past the gameplay block and with saving off (only the host saves).
	// The pause listener then pauses only this PC. Fix switch: "Partner screen: pause while waiting".
	if (Key == 'Escape' && Follower != none && !Follower.bGuestInputOn)
	{
		return EventType == IE_Released && GuestOpenPauseMenu();
	}

	// Left-click on a soldier selects it on the guest (the follower checks the HUD,
	// move mode and ownership); every other left-click passes through.
	if (Key == 'LeftMouseButton')
	{
		// The host viewing the partner's soldier: the game's own left-click would loot or
		// interact with that soldier (XComTacticalInput.uc ActiveUnit_Moving.LMouse).
		if (Follower == none && class'X2TC_CoopSession'.static.IsInspectingOtherSoldier()
			&& !IsPauseOrModalBlocked() && !IsDialogShowing())
		{
			return HostViewOnlyLeftClick(EventType);
		}
		// 1.0.8 logging: a partner's click that lands while their input is off does nothing.
		// 1.0.13: it also says why on the status line, unless a pause screen, dialog or aim is up.
		if (Follower != none && !Follower.bGuestInputOn && EventType == IE_Released)
		{
			if (class'X2TC_CoopFixes'.static.Verbose())
			{
				`log("Coop click (guest): left-click while input is off (input phase=" $ Follower.bInputPhase $ ", behind=" $ Follower.bBehind $ ", aiming=" $ class'X2TC_CoopTurnUI'.static.IsAiming() $ ")", , 'X2TC');
			}
			// 1.0.18: not after the mission has ended (clicks on the summary, Kc).
			if (!IsPauseOrModalBlocked() && !IsDialogShowing() && !class'X2TC_CoopTurnUI'.static.IsAiming()
				&& !(class'X2TC_CoopSession'.static.FindSession() != none && class'X2TC_CoopSession'.static.FindSession().bMissionEnded))
			{
				class'X2TC_CoopStatus'.static.Show(InputOffText(Follower), true);
			}
		}
		return !IsPauseOrModalBlocked() && EventType == IE_Released && Follower != none && Follower.SelectUnitUnderCursor();
	}

	// Goal 12: while inspecting the other player's soldier read-only, block move/ability
	// inputs while letting camera keys, Tab/H, Backspace/End, Escape, and left-click work.
	if (class'X2TC_CoopSession'.static.IsInspectingOtherSoldier() && !IsPauseOrModalBlocked() && !IsDialogShowing())
	{
		if (IsReadOnlyBlockedKey(Key))
		{
			return true;
		}
	}

	if (EventType != IE_Released || (Key != MOVE_KEY && Key != 'RightMouseButton'))
	{
		return false;
	}
	if (IsPauseOrModalBlocked() || Follower == none || !Follower.bGuestInputOn)
	{
		return false;
	}

	if (Key == 'RightMouseButton')
	{
		// Leave the click to the game when its own path is there (normal moves work).
		TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
		if (TacticalController != none && TacticalController.m_kPathingPawn != none && TacticalController.m_kPathingPawn.PathTiles.Length > 1)
		{
			return false;
		}
	}

	`log("Coop input:" @ Key @ "-> move to cursor", , 'X2TC');
	Follower.MoveActiveUnitToCursor();
	return true;
}

// Guest, Escape released while its input is off: open the pause menu unless one is
// already up, a dialog or hack screen is open, or the switch is off. Returns true if it
// opened it (the key is then consumed); false leaves Escape to the game.
function bool GuestOpenPauseMenu()
{
	local XComTacticalController TacticalController;
	local XComPresentationLayer Pres;
	local bool bBlocked, bOn;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none)
	{
		return false;
	}
	Pres = XComPresentationLayer(TacticalController.Pres);
	if (Pres == none || Pres.ScreenStack == none || Pres.IsPauseMenuRaised() || Pres.UIIsShowingDialog()
		|| class'X2TC_CoopSession'.static.FindHackScreen() != none)
	{
		return false; // the open screen has the key
	}
	bBlocked = TacticalController.ShouldBlockPauseMenu();
	bOn = class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_PARTNER_PAUSE);
	if (EscapeEventsLogged < 6)
	{
		EscapeEventsLogged++;
		`log("Coop input: Escape while the partner's input is off (input state" @ string(TacticalController.GetInputState())
			@ "player state" @ (TacticalController.m_XGPlayer != none ? string(TacticalController.m_XGPlayer.GetStateName()) : "none")
			@ "game blocks pause=" $ bBlocked @ "input blocked=" $ Pres.ScreenStack.IsInputBlocked
			@ "fix=" $ bOn $ ")", , 'X2TC');
	}
	if (!bOn)
	{
		return false;
	}
	Pres.UIPauseMenu(true, true); // true: past the gameplay block; true: no saving on the partner
	return Pres.IsPauseMenuRaised();
}

// True while a dialog box is up (our End Turn question included), so its own keys work.
// 1.0.13: why a partner's left-click did nothing (shown on the status line).
function string InputOffText(X2TC_CoopReplayMgr Follower)
{
	if (Follower.bBehind)
	{
		return "click ignored: still playing the host's last actions";
	}
	if (!Follower.bInputPhase)
	{
		return "click ignored: it isn't XCOM's turn";
	}
	// 1.0.14: Kc's wording. In the 1.0.13 run every one of these came while the partner's
	// own move was still replaying.
	return "Command ignored, actions still pending";
}

function bool IsDialogShowing()
{
	local XComPlayerController PC;

	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	return PC != none && PC.Pres != none && PC.Pres.UIIsShowingDialog();
}

// Audit finding 11: true while the pause menu or a modal UI screen holds input focus,
// so co-op hotkeys pass through instead of acting behind the pause menu.
function bool IsPauseOrModalBlocked()
{
	local XComPlayerController PC;
	local XComPresentationLayer Pres;

	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (PC == none)
	{
		return false;
	}
	Pres = XComPresentationLayer(PC.Pres);
	if (Pres == none)
	{
		return false;
	}
	return Pres.IsPauseMenuRaised() || (Pres.ScreenStack != none && Pres.ScreenStack.IsInputBlocked);
}

// Keys that issue moves or activate abilities and must be swallowed while inspecting the
// other player's soldier read-only.
// Host, viewing the partner's soldier: a click on the HUD passes through; a click on
// another XCOM soldier selects it; any other click in the world is eaten, so it can't
// loot, open a door or use an object with the partner's soldier.
function bool HostViewOnlyLeftClick(EInputEvent EventType)
{
	local XComTacticalController TacticalController;
	local XComInputBase InputBase;
	local array<StateObjectReference> UnitRefs;
	local XComGameState_Unit UnitState;
	local vector CursorLocation;
	local TTile CursorTile;
	local int i;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (TacticalController == none)
	{
		return false;
	}
	InputBase = XComInputBase(TacticalController.PlayerInput);
	if (InputBase != none && InputBase.TestMouseConsumedByFlash())
	{
		return false;
	}
	if (EventType != IE_Released)
	{
		return true;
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
		if (TacticalController.Visualizer_SelectUnit(UnitState))
		{
			return true;
		}
	}
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop host: left-click ignored while viewing the partner's soldier", , 'X2TC');
	return true;
}

function bool IsReadOnlyBlockedKey(name Key)
{
	return Key == 'RightMouseButton' || Key == MOVE_KEY || Key == 'Enter' || Key == 'SpaceBar'
		|| Key == 'One' || Key == 'Two' || Key == 'Three' || Key == 'Four' || Key == 'Five'
		|| Key == 'Six' || Key == 'Seven' || Key == 'Eight' || Key == 'Nine' || Key == 'Zero'
		|| Key == 'NumPadZero' || Key == 'NumPadOne' || Key == 'NumPadTwo' || Key == 'NumPadThree'
		|| Key == 'NumPadFour' || Key == 'NumPadFive' || Key == 'NumPadSix' || Key == 'NumPadSeven'
		|| Key == 'NumPadEight' || Key == 'NumPadNine'
		|| Key == 'R' || Key == 'Y' || Key == 'B' || Key == 'X' || Key == 'V' || Key == 'U' || Key == 'P' || Key == 'K';
}
