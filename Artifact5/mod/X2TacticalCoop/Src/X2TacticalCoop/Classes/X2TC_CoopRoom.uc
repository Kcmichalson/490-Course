//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopRoom
//
//  What it changes (1.0.15, co-op room R2; layout 1.0.16): the screen the main menu's
//    CO-OP button opens (it replaces X2TC_CoopJoinScreen there), and the screen the partner
//    lands in when its co-op mission ends (LEAVE, a lost host, the mission summary's MAIN
//    MENU; flag kept by X2TC_CoopRoomState). Three layers, bottom to top:
//    - X2TC_CoopRoomBackdrop: the room's see-through bordered panel;
//    - X2TC_CoopLastMissionScreen: the last co-op mission's end-of-mission panel, when a
//      mission was played in this launch;
//    - this screen: "CO-OP ROOM", the co-op status in
//      the title font under the mission panel ("Waiting for the host", then the join steps;
//      X2TC_CoopStatus sends its lines here while the room is on top), and the buttons:
//      REJOIN LAST HOST (only with an address used in this launch; one click, no retry),
//      JOIN BY IP, JOIN (STEAM), LEAVE.
//    1.0.16: joining keeps the room open; while connecting the join buttons are off and
//    LEAVE reads CANCEL (cancels the join, stays in the room). Esc, B or right-click leave
//    the room (and cancel a join). 1.0.17: styled like the game's pop-ups (no darkening);
//    the shield only without a mission panel; status text and one row of buttons under the
//    mission panel; status text bigger. 1.0.18 (Kc: "Just get rid of the spinning element
//    for now"): no image; the turning shield Kc wanted is the game's Bink movie
//    CIN_XP_UI_LogoSpin.bk2, which the engine plays full screen only. The address is
//    never shown or logged. New screens, not
//    class overrides; built like X2TC_CoopJoinScreen.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIScreen.uc       (InitScreen L60, OnUnrealCommand L107, CloseScreen L127)
//    XComGame\Classes\UIScreenStack.uc  (Push L317, GetScreen)
//    XComGame\Classes\UIUtilities_Text.uc (AddFontInfo L286)
//    XComGame\Classes\UIText.uc         (InitText L25 with the title font, SetCenteredText L95)
//    XComGame\Classes\UIButton.uc       (InitButton L53, SetDisabled L132, SetText)
//---------------------------------------------------------------------------------------

class X2TC_CoopRoom extends UIScreen;

// 1.0.17: positions in the 1920x1080 movie space, unanchored (the mission panel's Flash
// uses the same space, so nothing moves apart on a 16:10 screen). Compact: the room without
// a last mission; tall: with the mission panel (its frame, y 185-890 in the 1.0.16 run).
const PANEL_LEFT = 560;          // inside X2TC_CoopRoomBackdrop's 840-wide box
const PANEL_INNER_WIDTH = 800;
const COMPACT_HEADER_Y = 355;    // 1.0.18: no shield, so the compact panel is shorter
const COMPACT_STATUS_Y = 440;
const COMPACT_BUTTONS_Y = 520;
const TALL_HEADER_Y = 35;
const TALL_STATUS_Y = 905;
const TALL_BUTTONS_Y = 980;
const BUTTON_SLOT = 200;         // one row, centred
const STATUS_FONT_SIZE = 30;
const TICK_SECONDS = 0.05;
const WAITING_TEXT = "Waiting for the host";

var X2TC_CoopMenuBar MenuBar;
var X2TC_CoopRoomBackdrop Backdrop;
var X2TC_CoopLastMissionScreen LastMissionScreen;
var UIX2PanelHeader Header;
var UIText StatusText;
var UIButton RejoinButton;
var UIButton IPButton;
var UIButton SteamButton;
var UIButton LeaveButton;
var array<UIButton> Buttons;
var int DotCount;
var int DotTicks;
var bool bShowingWaiting;  // the status line is the waiting text (with dots)
var bool bWasConnecting;
var bool bTall;            // the last mission's panel is shown

// Opens the room on the main menu (once). Why: "CO-OP clicked" or the landing reason.
static function Open(X2TC_CoopMenuBar Opener, string Why)
{
	local X2TC_CoopRoom Room;
	local X2TC_CoopRoomBackdrop Back;
	local X2TC_CoopLastMissionScreen MissionPanel;
	local UIScreenStack Stack;

	if (Opener == none || Opener.Movie == none || Opener.Movie.Pres == none || Opener.Movie.Pres.ScreenStack == none)
	{
		`log("Coop room: not opened (no presentation layer)", , 'X2TC');
		return;
	}
	Stack = Opener.Movie.Pres.ScreenStack;
	if (Stack.GetScreen(class'X2TC_CoopRoom') != none)
	{
		return;
	}
	Back = Opener.Movie.Pres.Spawn(class'X2TC_CoopRoomBackdrop', Opener.Movie.Pres);
	Back.bTall = class'X2TC_LastMission'.default.bCaptured;
	Stack.Push(Back);
	if (class'X2TC_LastMission'.default.bCaptured)
	{
		MissionPanel = Opener.Movie.Pres.Spawn(class'X2TC_CoopLastMissionScreen', Opener.Movie.Pres);
		Stack.Push(MissionPanel);
	}
	Room = Opener.Movie.Pres.Spawn(class'X2TC_CoopRoom', Opener.Movie.Pres);
	Room.MenuBar = Opener;
	Room.Backdrop = Back;
	Room.LastMissionScreen = MissionPanel;
	Room.bTall = MissionPanel != none;
	Stack.Push(Room);
	`log("Coop room: opened (" $ Why $ "; last mission=" $ (MissionPanel != none) $ ", rejoin address=" $ class'X2TC_CoopRoomState'.static.HasLastAddress() $ ")", , 'X2TC');
}

// The open room, or none (X2TC_CoopStatus sends its lines here, also while the address box
// is open over it).
static function X2TC_CoopRoom FindOpen()
{
	local XComPlayerController LocalPC;

	LocalPC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (LocalPC == none || LocalPC.Pres == none || LocalPC.Pres.ScreenStack == none)
	{
		return none;
	}
	return X2TC_CoopRoom(LocalPC.Pres.ScreenStack.GetScreen(class'X2TC_CoopRoom'));
}

simulated function InitScreen(XComPlayerController InitController, UIMovie InitMovie, optional name InitName)
{
	super.InitScreen(InitController, InitMovie, InitName);

	Header = Spawn(class'UIX2PanelHeader', self);
	Header.InitPanelHeader('X2TC_RoomHeader', "CO-OP ROOM" @ class'X2TC_CoopListener'.static.VersionTag(), "");
	Header.SetHeaderWidth(PANEL_INNER_WIDTH);
	Header.SetPosition(PANEL_LEFT, bTall ? TALL_HEADER_Y : COMPACT_HEADER_Y);

	StatusText = Spawn(class'UIText', self).InitText('X2TC_RoomStatus', "", true);
	StatusText.SetSize(PANEL_INNER_WIDTH, STATUS_FONT_SIZE + 24);
	StatusText.SetPosition(PANEL_LEFT, bTall ? TALL_STATUS_Y : COMPACT_STATUS_Y);
	bShowingWaiting = true;
	UpdateWaitText();

	if (class'X2TC_CoopRoomState'.static.HasLastAddress())
	{
		RejoinButton = AddRoomButton('X2TC_RoomRejoin', "REJOIN LAST HOST", OnRejoinClicked);
	}
	IPButton = AddRoomButton('X2TC_RoomJoinIP', "JOIN BY IP", OnIPClicked);
	SteamButton = AddRoomButton('X2TC_RoomJoinSteam', "JOIN (STEAM)", OnSteamClicked);
	LeaveButton = AddRoomButton('X2TC_RoomLeave', "LEAVE", OnLeaveClicked);
	PlaceButtons();

	SetTimer(TICK_SECONDS, true, nameof(RoomTick));
}

function UIButton AddRoomButton(name ButtonName, string Label, delegate<UIButton.OnClickedDelegate> OnClicked)
{
	local UIButton Button;

	Button = Spawn(class'UIButton', self);
	Button.InitButton(ButtonName, Label, OnClicked);
	Buttons.AddItem(Button);
	return Button;
}

// One row, centred in the panel (1.0.16's two rows overlapped the mission panel).
function PlaceButtons()
{
	local int i, Left;

	Left = PANEL_LEFT + PANEL_INNER_WIDTH / 2 - Buttons.Length * BUTTON_SLOT / 2;
	for (i = 0; i < Buttons.Length; i++)
	{
		Buttons[i].SetPosition(Left + i * BUTTON_SLOT + 20, bTall ? TALL_BUTTONS_Y : COMPACT_BUTTONS_Y);
	}
}

// The waiting dots change every 0.5 s; the buttons follow the join state.
function RoomTick()
{
	local X2TC_CoopSession GuestSession;
	local bool bConnecting;

	DotTicks++;
	if (DotTicks >= 10)
	{
		DotTicks = 0;
		DotCount = (DotCount + 1) % 4;
		if (bShowingWaiting)
		{
			UpdateWaitText();
		}
	}
	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();
	bConnecting = GuestSession != none && GuestSession.IsGuestConnecting();
	if (bConnecting != bWasConnecting)
	{
		bWasConnecting = bConnecting;
		SetJoinButtons(!bConnecting);
		if (!bConnecting)
		{
			bShowingWaiting = true;
			UpdateWaitText();
		}
	}
}

function SetJoinButtons(bool bEnabled)
{
	if (RejoinButton != none)
	{
		RejoinButton.SetDisabled(!bEnabled);
	}
	IPButton.SetDisabled(!bEnabled);
	SteamButton.SetDisabled(!bEnabled);
	LeaveButton.SetText(bEnabled ? "LEAVE" : "CANCEL");
}

function UpdateWaitText()
{
	local string Dots;
	local int i;

	for (i = 0; i < DotCount; i++)
	{
		Dots $= ".";
	}
	SetStatusLine(WAITING_TEXT $ Dots);
}

// A co-op status line, shown in the room instead of the top right (X2TC_CoopStatus).
function ShowStatus(string Text)
{
	bShowingWaiting = false;
	SetStatusLine(Text);
}

// 1.0.17: bigger (Kc), title font, centred.
function SetStatusLine(string Text)
{
	StatusText.SetHTMLText("<p align='CENTER'>" $ class'UIUtilities_Text'.static.AddFontInfo(Text, false, true, false, STATUS_FONT_SIZE) $ "</p>");
}

function OnRejoinClicked(UIButton Button)
{
	`log("Coop room: REJOIN clicked", , 'X2TC');
	if (MenuBar != none)
	{
		MenuBar.RejoinLastHost();
	}
}

function OnIPClicked(UIButton Button)
{
	`log("Coop room: JOIN BY IP clicked", , 'X2TC');
	if (MenuBar != none)
	{
		MenuBar.ChooseIP();
	}
}

function OnSteamClicked(UIButton Button)
{
	`log("Coop room: JOIN (STEAM) clicked", , 'X2TC');
	if (MenuBar != none)
	{
		MenuBar.ChooseSteam();
	}
}

// LEAVE, or CANCEL while a join is connecting (then the room stays).
function OnLeaveClicked(UIButton Button)
{
	if (CancelJoinIfConnecting("CANCEL in the co-op room"))
	{
		return;
	}
	`log("Coop room: closed (LEAVE)", , 'X2TC');
	CloseScreen();
}

function bool CancelJoinIfConnecting(string Why)
{
	local X2TC_CoopSession GuestSession;

	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();
	if (GuestSession == none || !GuestSession.IsGuestConnecting())
	{
		return false;
	}
	GuestSession.CancelGuestConnect(Why);
	return true;
}

simulated function CloseScreen()
{
	ClearTimer(nameof(RoomTick));
	if (LastMissionScreen != none)
	{
		LastMissionScreen.CloseScreen();
		LastMissionScreen = none;
	}
	if (Backdrop != none)
	{
		Backdrop.CloseScreen();
		Backdrop = none;
	}
	super.CloseScreen();
}

simulated function bool OnUnrealCommand(int cmd, int arg)
{
	if (!CheckInputIsReleaseOrDirectionRepeat(cmd, arg))
	{
		return false;
	}
	switch (cmd)
	{
		case class'UIUtilities_Input'.const.FXS_BUTTON_B:
		case class'UIUtilities_Input'.const.FXS_KEY_ESCAPE:
		case class'UIUtilities_Input'.const.FXS_R_MOUSE_DOWN:
			CancelJoinIfConnecting("Esc in the co-op room");
			`log("Coop room: closed (Esc, B or right-click)", , 'X2TC');
			CloseScreen();
			return true;
	}
	return super.OnUnrealCommand(cmd, arg);
}

defaultproperties
{
	bConsumeMouseEvents = true
	InputState = eInputState_Consume
}
