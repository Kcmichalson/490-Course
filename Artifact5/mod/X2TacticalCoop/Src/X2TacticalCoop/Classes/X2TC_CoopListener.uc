//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopListener
//
//  What it changes: adds the co-op controls to the main menu and the tactical HUD.
//    - Main menu: on the retail menu, X2TC_CoopMenuBar puts one CO-OP button in the
//      bottom row. On any other main menu screen, two top-right buttons instead:
//      CO-OP: JOIN (STEAM) (then accept the host's invite) and CO-OP: JOIN BY IP (the
//      game's text box for the host's address, an IP address or its one-number form).
//      While a JOIN BY IP connects, its button reads CO-OP: CONNECTING (CANCEL) and a
//      click cancels it; SetJoinLabel relabels either kind of button.
//    - Tactical HUD of a single-player mission (not multiplayer matches): the Co-op icon
//      and its panel (X2TC_CoopMenu), and the status line (a UIText named
//      X2TC_CoopStatus that X2TC_CoopTurnUI sets). The host's panel has HOST (STEAM),
//      HOST BY IP and EXPERIMENTAL FIXES; once hosting, SQUAD and END TURN appear and the
//      other way to host is hidden. HOST is refused in the campaign's tutorial mission
//      (XComGameReplicationInfo.uc L159-166 spawns XComTutorialMgr there). On the
//      partner's copy of the host's mission the panel has SQUAD, NEXT SOLDIER,
//      EXPERIMENTAL FIXES and LEAVE, and END TURN (READY) sits outside it.
//    - The game's replay screen (UIReplay) on the partner: tells the session it opened,
//      and closes it once the session's follower (X2TC_CoopReplayMgr) has replaced the
//      stock replay manager.
//  Each writes X2TC lines to Launch.log; the address itself is never logged.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIScreenListener.uc         (ScreenClass, OnInit)
//    XComGame\Classes\UIShell.uc                  (main menu; m_bDisableActions)
//    XComGame\Classes\UITacticalHUD.uc            (the tactical screen)
//    XComGame\Classes\UIReplay.uc                 (the replay screen; pushed by
//                                                  XComPresentationLayerBase.UIReplayScreen L2253)
//    XComGame\Classes\XComMPTacticalGame.uc       (extends XComTacticalGame, L5)
//    XComGame\Classes\UIButton.uc                 (InitButton, SetText L72, DisableButton)
//    XComGame\Classes\UIPanel.uc                  (AnchorTopRight, SetPosition, DisableNavigation,
//                                                  GetChildByName L856)
//    XComGame\Classes\UIInputDialogue.uc          (TInputDialogData L26, callbacks L59-61)
//    XComGame\Classes\XComPresentationLayerBase.uc (UIInputDialog L1609, PlayUISound L2761)
//    XComGame\Classes\UIText.uc                   (InitText L25, SetWidth L104)
//    XComGame\Classes\UIScreenStack.uc            (GetFirstInstanceOf L620)
//---------------------------------------------------------------------------------------

class X2TC_CoopListener extends UIScreenListener dependson(UIInputDialogue);

// Long enough for an IP address or its one-number form, with room for a mistake.
const ADDRESS_MAX_CHARS = 40;
// JOIN's label while a JOIN is connecting; a click cancels it
// (X2TC_CoopSession.CancelGuestConnect).
// a mistyped address needed a restart -- Kc
const CONNECTING_LABEL = "CO-OP: CONNECTING (CANCEL)";

event OnInit(UIScreen Screen)
{
	local X2TC_CoopSession GuestSession;

	if (UIShell(Screen) != none)
	{
		class'X2TC_CoopSession'.static.ClearMcpCallback("main menu");
		`log("Main menu listener loaded, screen class:" @ string(Screen.Class.Name), , 'X2TC');
	}

	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();

	if (UIShell(Screen) != none && class'X2TC_CoopMenuBar'.static.AddToMainMenu(Screen))
	{
		// One CO-OP button in the main menu's own row, left of MULTIPLAYER.
		`log("Coop: CO-OP button attached to the main menu row of" @ string(Screen.Class.Name), , 'X2TC');
		class'X2TC_CoopSession'.static.LogNetDiagnostics("main menu");
	}
	else if (UIShell(Screen) != none)
	{
		// Steam first (the main path), then BY IP, and no MULTIPLAYER button. Only where
		// the row button can't be added (not the retail menu).
		AddButton(Screen, 'X2TC_CoopJoinSteamButton', "CO-OP: JOIN (STEAM)" @ VersionTag(), OnJoinSteamClicked, 40);
		AddButton(Screen, 'X2TC_CoopJoinButton', JoinLabel(GuestSession != none && GuestSession.IsGuestConnecting()), OnJoinClicked, 90);
		`log("Coop: JOIN (STEAM) and JOIN BY IP buttons added to" @ string(Screen.Class.Name), , 'X2TC');
		class'X2TC_CoopSession'.static.LogNetDiagnostics("main menu");
	}
	else if (UIAvengerHUD(Screen) != none)
	{
		// Is the engine's multiplayer flag off again back on the Avenger?
		class'X2TC_CoopSession'.static.LogNetDiagnostics("Avenger");
	}
	else if (UITacticalHUD(Screen) != none && IsSinglePlayerTactical(Screen))
	{
		AddReleaseHUD(Screen, GuestSession);
	}
	else if (UIReplay(Screen) != none)
	{
		// The game's replay screen, which its replay mode opens. With no guest
		// session here, the session object was lost in the map load (or this is not co-op).
		if (GuestSession != none)
		{
			GuestSession.OnGuestMissionScreen("replay screen");
			// With our follower in charge, close the stock replay screen, so the
			// ruleset's replay state doesn't press its play button and the Challenge
			// summary doesn't open at the end (X2TacticalGameRuleset.uc L4993-5001,
			// UIReplay.uc L374-382).
			if (GuestSession.HasFollower())
			{
				// Closed 0.2 s later rather than inside its own OnInit, which
				// may have left it in the screen stack (the pathing pawn hides itself while
				// it is there; X2TC_CoopReplayMgr.KeepPathingVisible also checks).
				`log("Coop guest: closing the stock replay screen in 0.2 s (the follower drives the replay)", , 'X2TC');
				Screen.SetTimer(0.2, false, 'CloseScreen');
				// 1.0.17: until then, the ruleset's replay state presses its play button if
				// it is on top (X2TacticalGameRuleset.uc L4993-5001); as "playing", that
				// press pauses it instead of playing to the end, which opened the challenge
				// result on the 1.0.16 rejoin (UIReplay.uc L235-260, L374-382).
				UIReplay(Screen).m_bPaused = false;
			}
		}
		else
		{
			`log("Coop: replay screen opened, no guest session found (session object exists=" $ (class'X2TC_CoopSession'.static.FindSession() != none) $ ")", , 'X2TC');
		}
	}
}

// The release HUD (the Co-op icon and its panel, X2TC_CoopMenu).
function AddReleaseHUD(UIScreen Screen, X2TC_CoopSession GuestSession)
{
	local X2TC_CoopMenu Menu;
	local X2TC_CoopSession Session;
	local bool bHosting;

	Menu = Screen.Spawn(class'X2TC_CoopMenu', Screen);
	Menu.InitCoopMenu();
	AddStatusText(Screen, 56);
	if (GuestSession != none)
	{
		GuestSession.OnGuestMissionScreen("tactical HUD");
		Menu.AddItem('X2TC_CoopSquadButton', "CO-OP: SQUAD", OnSquadClicked, "Who controls which soldier (the host changes it)");
		Menu.AddItem('X2TC_CoopNextButton', "CO-OP: NEXT SOLDIER", OnNextSoldierClicked, "Select your next soldier that can act (Tab works too)");
		Menu.AddItem(class'X2TC_CoopTurnUI'.const.CAMERA_MENU_ITEM_NAME, class'X2TC_CoopTurnUI'.static.CameraMenuLabel(), OnFollowCamMenuClicked, "Auto-follow allied moves while connected (enemies always follow)");
		Menu.AddItem('X2TC_CoopFixesButton', "CO-OP: EXPERIMENTAL FIXES", OnFixesClicked, "For troubleshooting only: switch co-op fixes off on this PC if one misbehaves");
		Menu.AddItem('X2TC_CoopLeaveButton', "CO-OP: LEAVE" @ VersionTag(), OnLeaveClicked, "Leave the mission; the host plays on alone");
		`log("Coop: Co-op menu (SQUAD, NEXT SOLDIER, FOLLOW CAM, FIXES, LEAVE) added to the guest's tactical HUD", , 'X2TC');
		class'X2TC_CoopFixes'.static.LogState("guest's tactical HUD");
		return;
	}
	Session = class'X2TC_CoopSession'.static.FindSession();
	bHosting = Session != none && Session.IsHost() && Session.IsPollRunning();
	Menu.AddItem('X2TC_CoopHostSteamButton', "CO-OP: HOST (STEAM)" @ VersionTag(), OnHostSteamClicked, "Host this mission and invite a Steam friend");
	Menu.AddItem('X2TC_CoopHostButton', "CO-OP: HOST BY IP" @ VersionTag(), OnHostClicked, "Host on your network, share your IPv4 address to let others join.");
	Menu.AddItem('X2TC_CoopSquadButton', "CO-OP: SQUAD", OnSquadClicked, "Give soldiers to the partner or take them back");
	Menu.AddItem('X2TC_CoopHostEndTurn', "CO-OP: END TURN", OnHostEndTurnClicked, "End XCOM's turn (asks first while the partner's soldiers can act)");
	Menu.AddItem(class'X2TC_CoopTurnUI'.const.CAMERA_MENU_ITEM_NAME, class'X2TC_CoopTurnUI'.static.CameraMenuLabel(), OnFollowCamMenuClicked, "Auto-follow allied moves while connected (enemies always follow)");
	Menu.AddItem('X2TC_CoopFixesButton', "CO-OP: EXPERIMENTAL FIXES", OnFixesClicked, "For troubleshooting only: switch co-op fixes off on this PC if one misbehaves");
	Menu.SetItemVisible('X2TC_CoopSquadButton', bHosting);
	Menu.SetItemVisible('X2TC_CoopHostEndTurn', bHosting);
	`log("Coop: Co-op menu (HOST (STEAM), HOST BY IP, FOLLOW CAM, FIXES) added to the tactical HUD (tutorial mission=" $ IsTutorialMission() $ ", hosting=" $ bHosting $ ")", , 'X2TC');
	class'X2TC_CoopSession'.static.LogNetDiagnostics("tactical HUD, before HOST");
}

// After HOST BY IP or HOST (STEAM) starts hosting: show SQUAD and END TURN, and hide the
// other way to host.
function ShowHostingItems(UIButton Button, name OtherHostButton)
{
	local X2TC_CoopMenu Menu;

	if (Button == none || Button.ParentPanel == none)
	{
		return;
	}
	Menu = X2TC_CoopMenu(Button.ParentPanel.ParentPanel);
	if (Menu == none)
	{
		return;
	}
	Menu.SetItemVisible(OtherHostButton, false);
	Menu.SetItemVisible('X2TC_CoopSquadButton', true);
	Menu.SetItemVisible('X2TC_CoopHostEndTurn', true);
	class'X2TC_CoopTurnUI'.static.SyncCameraCheckbox();
}

// "(vX.Y.Z)": the mod's version on the CO-OP buttons, so each machine's build can be
// checked on screen.
static function string VersionTag()
{
	return "(v" $ class'X2TC_CoopSession'.static.ModVersion() $ ")";
}

// The main-menu JOIN button's label.
static function string JoinLabel(bool bConnecting)
{
	return bConnecting ? CONNECTING_LABEL : "CO-OP: JOIN BY IP" @ VersionTag();
}

// Relabels the main menu's JOIN button, if the main menu is open.
static function SetJoinLabel(bool bConnecting)
{
	local XComPlayerController PC;
	local UIScreen ShellScreen;
	local UIButton JoinButton;

	// The main menu row's CO-OP button, if it's there.
	JoinButton = class'X2TC_CoopMenuBar'.static.FindBarButton();
	if (JoinButton != none)
	{
		JoinButton.SetText(class'X2TC_CoopMenuBar'.static.BarLabel(bConnecting));
	}
	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (PC == none || PC.Pres == none || PC.Pres.ScreenStack == none)
	{
		return;
	}
	ShellScreen = PC.Pres.ScreenStack.GetFirstInstanceOf(class'UIShell');
	if (ShellScreen == none)
	{
		return;
	}
	JoinButton = UIButton(ShellScreen.GetChildByName('X2TC_CoopJoinButton', false));
	if (JoinButton != none)
	{
		JoinButton.SetText(JoinLabel(bConnecting));
	}
}

// A single-player tactical game (XComTacticalGame but not the multiplayer subclass).
function bool IsSinglePlayerTactical(UIScreen Screen)
{
	local GameInfo Game;

	Game = Screen.WorldInfo.Game;
	return Game != none && Game.IsA('XComTacticalGame') && !Game.IsA('XComMPTacticalGame');
}

function AddButton(UIScreen Screen, name ButtonName, string Label, delegate<UIButton.OnClickedDelegate> Handler, float Y)
{
	local UIButton NewButton;

	NewButton = Screen.Spawn(class'UIButton', Screen);
	NewButton.InitButton(ButtonName, Label, Handler);
	NewButton.AnchorTopRight();
	NewButton.SetPosition(-340, Y);
	// Mouse only: keep it out of keyboard and controller navigation.
	NewButton.DisableNavigation();
}

// The co-op status line (X2TC_CoopTurnUI.SetStatusText), hidden until used.
function AddStatusText(UIScreen Screen, float Y)
{
	local UIText StatusText;

	StatusText = Screen.Spawn(class'UIText', Screen);
	StatusText.InitText(class'X2TC_CoopTurnUI'.const.STATUS_TEXT_NAME, "");
	StatusText.AnchorTopRight();
	StatusText.SetPosition(-340, Y);
	StatusText.SetWidth(320);
	StatusText.Hide();
}

// 1.0.8: toggle FIX_WATCHER_CAMERA from inside the Co-op dropdown menu.
function OnFollowCamMenuClicked(UIButton Button)
{
	local bool bNewOn;

	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	bNewOn = !class'X2TC_CoopFixes'.static.GetSwitch(class'X2TC_CoopFixes'.const.FIX_WATCHER_CAMERA);
	class'X2TC_CoopFixes'.static.SetSwitch(class'X2TC_CoopFixes'.const.FIX_WATCHER_CAMERA, bNewOn);
	class'X2TC_CoopTurnUI'.static.SyncCameraCheckbox();
}

// Host: the first click starts hosting over Steam; later clicks reopen the Steam
// invite overlay.
function OnHostSteamClicked(UIButton Button)
{
	local X2TC_CoopSession Session;

	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	if (RefuseInTutorial("HOST (STEAM)"))
	{
		return;
	}
	Session = class'X2TC_CoopSession'.static.GetSession();
	if (Session.IsHost() && Session.bSteamSession && Session.IsPollRunning())
	{
		`log("Coop: HOST (STEAM) clicked again; reopening the invite overlay", , 'X2TC');
		Session.ShowSteamInvite();
		return;
	}
	`log("Coop: HOST (STEAM) clicked", , 'X2TC');
	if (Session.StartHostSteam())
	{
		Button.SetText("CO-OP: INVITE (STEAM)" @ VersionTag());
		ShowHostingItems(Button, 'X2TC_CoopHostButton');
	}
}

// Guest: wait for the host's Steam invite.
function OnJoinSteamClicked(UIButton Button)
{
	`log("Coop: JOIN (STEAM) clicked", , 'X2TC');
	PlayClickSound(Button);
	if (class'X2TC_CoopSession'.static.IsSessionActive())
	{
		`log("Coop: JOIN (STEAM) ignored: a co-op session is already running", , 'X2TC');
		return;
	}
	class'X2TC_CoopSession'.static.GetSession().ArmSteamInvite();
}

// The co-op squad screen, on either machine.
function OnSquadClicked(UIButton Button)
{
	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	class'X2TC_CoopSquadScreen'.static.Open();
}

// The guest is ready to end XCOM's turn.
function OnGuestEndTurnClicked(UIButton Button)
{
	local X2TC_CoopSession GuestSession;

	PlayClickSound(Button);
	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();
	if (GuestSession == none)
	{
		`log("Coop: guest END TURN clicked, but no guest session", , 'X2TC');
		return;
	}
	GuestSession.GuestEndTurnPressed();
}

// The host's END TURN (the co-op check, then the game's own end turn).
function OnHostEndTurnClicked(UIButton Button)
{
	local X2TC_CoopSession Session;

	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	Session = class'X2TC_CoopSession'.static.FindSession();
	if (Session == none || Session.RoleName() != "host")
	{
		`log("Coop: host END TURN clicked before HOST; use the game's own End Turn", , 'X2TC');
		return;
	}
	Session.HostEndTurnRequested("button");
}

function PlayClickSound(UIButton Button)
{
	if (Button.Movie != none && Button.Movie.Pres != none)
	{
		Button.Movie.Pres.PlayUISound(eSUISound_MenuSelect);
	}
}

// The fixes screen, on either machine.
function OnFixesClicked(UIButton Button)
{
	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	class'X2TC_CoopFixesScreen'.static.Open();
}

// The campaign's tutorial mission runs its own scripted replay manager
// (XComTutorialMgr, spawned when the tutorial is on: XComGameReplicationInfo.uc L159-166);
// co-op isn't offered there.
function bool IsTutorialMission()
{
	return XComTutorialMgr(`REPLAY) != none;
}

// True (and a short message) if this is the tutorial mission.
function bool RefuseInTutorial(string What)
{
	if (!IsTutorialMission())
	{
		return false;
	}
	`log("Coop:" @ What @ "refused: this is the tutorial mission", , 'X2TC');
	class'X2TC_CoopTurnUI'.static.SetStatusText("Co-op isn't available in the tutorial mission");
	return true;
}

function OnHostClicked(UIButton Button)
{
	`log("Coop: HOST clicked", , 'X2TC');
	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	if (RefuseInTutorial("HOST"))
	{
		return;
	}
	if (class'X2TC_CoopSession'.static.GetSession().StartHost())
	{
		Button.SetText("CO-OP: HOSTING" @ VersionTag());
		Button.DisableButton();
		ShowHostingItems(Button, 'X2TC_CoopHostSteamButton');
	}
}

// Selects the guest's next XCOM soldier.
function OnNextSoldierClicked(UIButton Button)
{
	local X2TC_CoopReplayMgr Follower;

	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	Follower = class'X2TC_CoopReplayMgr'.static.FindFollower();
	if (Follower == none)
	{
		`log("Coop: NEXT SOLDIER clicked, but no follower", , 'X2TC');
		return;
	}
	Follower.SelectNextGuestUnit();
}

// The guest leaves the co-op mission and goes back to the main menu.
function OnLeaveClicked(UIButton Button)
{
	local X2TC_CoopSession GuestSession;

	PlayClickSound(Button);
	class'X2TC_CoopMenu'.static.CloseFor(Button);
	Button.DisableButton();
	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();
	if (GuestSession == none)
	{
		`log("Coop: LEAVE clicked, but no guest session; opening the main menu anyway", , 'X2TC');
		Button.ConsoleCommand(class'X2TC_CoopSession'.const.LEAVE_MAP_COMMAND);
		return;
	}
	GuestSession.LeaveAsGuest();
}

function OnJoinClicked(UIButton Button)
{
	local UIShell ShellScreen;
	local TInputDialogData DialogData;
	local X2TC_CoopSession GuestSession;

	`log("Coop: JOIN clicked", , 'X2TC');

	// While a JOIN is connecting, the button reads CONNECTING (CANCEL).
	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();
	if (GuestSession != none && GuestSession.IsGuestConnecting())
	{
		PlayClickSound(Button);
		GuestSession.CancelGuestConnect("CANCEL clicked");
		return;
	}

	ShellScreen = UIShell(Button.Screen);
	if (ShellScreen != none && ShellScreen.m_bDisableActions)
	{
		`log("Coop: JOIN ignored: main menu actions are disabled", , 'X2TC');
		return;
	}

	if (class'X2TC_CoopSession'.static.IsSessionActive())
	{
		`log("Coop: JOIN ignored: a co-op session is already running", , 'X2TC');
		return;
	}

	if (Button.Movie == none || Button.Movie.Pres == none)
	{
		`log("Coop: JOIN clicked, but the button has no presentation layer", , 'X2TC');
		return;
	}

	PlayClickSound(Button);
	DialogData.strTitle = "CO-OP: HOST ADDRESS";
	DialogData.strInputBoxText = "";
	DialogData.iMaxChars = ADDRESS_MAX_CHARS;
	DialogData.fnCallbackAccepted = OnAddressAccepted;
	DialogData.fnCallbackCancelled = OnAddressCancelled;
	Button.Movie.Pres.UIInputDialog(DialogData);
}

function OnAddressAccepted(string Text)
{
	local string Address;

	// Spaces typed by mistake would break the address.
	Address = Repl(Text, " ", "");
	`log("Coop: address entered (form:" @ class'X2TC_CoopSession'.static.AddressForm(Address) $ ")", , 'X2TC');
	if (class'X2TC_CoopSession'.static.GetSession().StartGuest(Address))
	{
		SetJoinLabel(true);
	}
}

function OnAddressCancelled(string Text)
{
	`log("Coop: address box cancelled", , 'X2TC');
}

defaultproperties
{
	ScreenClass = none
}
