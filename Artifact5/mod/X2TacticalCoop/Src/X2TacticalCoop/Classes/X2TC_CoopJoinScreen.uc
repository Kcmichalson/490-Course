//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopJoinScreen
//
//  What it changes: the small screen the main menu's CO-OP button opens
//  (X2TC_CoopMenuBar), with JOIN (STEAM), JOIN BY IP and CANCEL. It replaces a two-button
//  dialog box (1.0.1): a dialog's Escape always chose its second button, which was JOIN
//  BY IP, so there was no plain way to back out. Esc, the B button, right-click or CANCEL
//  close it. A new screen, not a class override; built like X2TC_CoopFixesScreen.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIScreen.uc                  (InitScreen L60, OnUnrealCommand L107,
//                                                   CloseScreen L127, InputState L54)
//    XComGame\Classes\UIScreenStack.uc             (Push L317)
//    XComGame\Classes\UIMovie.uc                   (Pres L19)
//    XComGame\Classes\XComPresentationLayerBase.uc (ScreenStack L30)
//---------------------------------------------------------------------------------------

class X2TC_CoopJoinScreen extends UIScreen;

const PANEL_WIDTH = 480;
const PANEL_HEIGHT = 290;

var X2TC_CoopMenuBar MenuBar; // the main menu's CO-OP button helper that opened this screen
var UIPanel Container;
var UIBGBox PanelBG;
var UIX2PanelHeader Header;
var UIButton SteamButton;
var UIButton IPButton;
var UIButton CancelButton;

// Opens the screen on the main menu (once). The helper handles the two join choices.
static function Open(X2TC_CoopMenuBar Opener)
{
	local X2TC_CoopJoinScreen JoinScreen;

	if (Opener == none || Opener.Movie == none || Opener.Movie.Pres == none || Opener.Movie.Pres.ScreenStack == none)
	{
		`log("Coop: CO-OP join screen not opened (no presentation layer)", , 'X2TC');
		return;
	}
	if (Opener.Movie.Pres.ScreenStack.GetScreen(class'X2TC_CoopJoinScreen') != none)
	{
		return;
	}
	JoinScreen = Opener.Movie.Pres.Spawn(class'X2TC_CoopJoinScreen', Opener.Movie.Pres);
	JoinScreen.MenuBar = Opener;
	Opener.Movie.Pres.ScreenStack.Push(JoinScreen);
}

simulated function InitScreen(XComPlayerController InitController, UIMovie InitMovie, optional name InitName)
{
	super.InitScreen(InitController, InitMovie, InitName);

	Container = Spawn(class'UIPanel', self).InitPanel('X2TC_JoinContainer');
	Container.AnchorCenter();
	Container.SetPosition(-PANEL_WIDTH / 2, -PANEL_HEIGHT / 2);
	Container.SetSize(PANEL_WIDTH, PANEL_HEIGHT);

	PanelBG = Spawn(class'UIBGBox', Container).InitBG('X2TC_JoinBG', 0, 0, PANEL_WIDTH, PANEL_HEIGHT);

	Header = Spawn(class'UIX2PanelHeader', Container);
	Header.InitPanelHeader('X2TC_JoinHeader', "CO-OP" @ class'X2TC_CoopListener'.static.VersionTag(), "Join a friend's co-op mission");
	Header.SetHeaderWidth(PANEL_WIDTH - 20);
	Header.SetPosition(10, 10);

	SteamButton = Spawn(class'UIButton', Container);
	SteamButton.InitButton('X2TC_JoinSteam', "JOIN (STEAM)", OnSteamClicked);
	SteamButton.SetPosition(30, 100);

	IPButton = Spawn(class'UIButton', Container);
	IPButton.InitButton('X2TC_JoinIP', "JOIN BY IP", OnIPClicked);
	IPButton.SetPosition(30, 150);

	CancelButton = Spawn(class'UIButton', Container);
	CancelButton.InitButton('X2TC_JoinCancel', "CANCEL", OnCancelClicked);
	CancelButton.SetPosition(30, PANEL_HEIGHT - 60);
}

function OnSteamClicked(UIButton Button)
{
	CloseScreen();
	if (MenuBar != none)
	{
		MenuBar.ChooseSteam();
	}
}

function OnIPClicked(UIButton Button)
{
	CloseScreen();
	if (MenuBar != none)
	{
		MenuBar.ChooseIP();
	}
}

function OnCancelClicked(UIButton Button)
{
	`log("Coop: CO-OP join screen cancelled", , 'X2TC');
	CloseScreen();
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
			`log("Coop: CO-OP join screen closed (Esc, B or right-click)", , 'X2TC');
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
