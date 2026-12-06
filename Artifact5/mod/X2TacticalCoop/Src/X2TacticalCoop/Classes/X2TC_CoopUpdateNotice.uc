//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopUpdateNotice
//
//  What it changes: adds a small "what's new" window to the retail main menu, just above
//  the bottom row and centred over the mod's CO-OP button (X2TC_CoopMenuBar):
//    - centred text: "Version x.y.z", two short bullets and "..."; a square X at the top
//      right; DON'T SHOW AGAIN centred along the bottom;
//    - a plain panel, not a screen, so the menu keeps working while it's open, and it
//      takes no navigation focus;
//    - shown only if DON'T SHOW AGAIN was never clicked and this version's notes haven't
//      been closed yet. X marks this version as seen; DON'T SHOW AGAIN sets a permanent
//      flag.
//  just a small window like this that doesn't interrupt the usage of the menu -- Kc
//  The X and DON'T SHOW AGAIN are the game's own boxes (UIBGBox, which highlights under
//  the mouse) with text on top, because a UIButton sizes itself to its label. There's no
//  READ MORE: no script call opens a web page, and Kc asked to drop it if it couldn't.
//  The two values are saved in the player's config folder as
//  X2TacticalCoop_NullConfig.ini. The mod ships NO default file of that name: with a
//  shipped default (1.0.3's first builds), the saved values were gone at the next launch.
//  The Highlander saves its own "do not show again" the same way
//  (X2WOTCCommunityHighlander_NullConfig, CHModDependency.uc L118-122, no shipped file).
//  Kc approved this saved file; every other switch is never saved.
//  Shown only on the first main menu of a launch (X2TC_CoopFixes.NoticeOfferedThisLaunch),
//  hidden until the CO-OP button has settled, then placed once (it used to follow the
//  button and jumped about while the row was laid out).
//  The text is below in constants; change it for each release.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIShell.uc         (MainMenuContainer L35, MainMenu L36)
//    XComGame\Classes\UIPanel.uc         (InitPanel L96, SetPosition L343, SetSize L361,
//                                         ProcessMouseEvents L203, DisableNavigation L654)
//    XComGame\Classes\UIBGBox.uc         (InitBG L18, bHighlightOnMouseEvent)
//    XComGame\Classes\UIText.uc          (InitText L25, SetHtmlText, SetWidth)
//    XComGame\Classes\UIUtilities_Text.uc (AddFontInfo L286, AlignCenter L220)
//    XComGame\Classes\UIUtilities_Input.uc (FXS_L_MOUSE_UP L74)
//    Core\Classes\Object.uc              (StaticSaveConfig L1949)
//---------------------------------------------------------------------------------------

class X2TC_CoopUpdateNotice extends UIPanel config(X2TacticalCoop_NullConfig);

const NOTICE_NAME = 'X2TC_CoopUpdateNotice';

// This release's notes: two bullets of 2-4 words (Kc's format).
const BULLET_1 = "Mission results + follow cam";
const BULLET_2 = "Simultaneous soldier moves";

const NOTICE_WIDTH = 240;   // 1.0.3 second look: about 40% narrower than the first 400 (Kc)
const NOTICE_HEIGHT = 150;
const GAP_ABOVE_ROW = 12;
const CLOSE_SIZE = 28;
const NEVER_WIDTH = 140;
const NEVER_HEIGHT = 28;
const TITLE_FONT_SIZE = 24;  // the game's title font is 32
const BODY_FONT_SIZE = 18;   // the game's body font is 22
const BUTTON_FONT_SIZE = 14;

// Saved in the player's own copy of the file (StaticSaveConfig).
var config string LastClosedVersion; // the version whose notes the player closed with X
var config bool bNeverShowUpdates;   // DON'T SHOW AGAIN: never show the window again

var UIBGBox PanelBG;
var UIText TitleText;
var UIText Bullet1Text;
var UIText Bullet2Text;
var UIText MoreText;
var UIBGBox CloseBox;
var UIText CloseLabel;
var UIBGBox NeverBox;
var UIText NeverLabel;
var float LastBarX;       // the CO-OP button's place at the last check (PlaceWhenSettled)
var float LastBarWidth;

// The version this build reports (the same one the CO-OP button shows).
static function string CurrentVersion()
{
	return class'X2DownloadableContentInfo_X2TacticalCoop'.const.X2TC_VERSION;
}

// True if the window should open on this main menu.
static function bool ShouldShow()
{
	return !default.bNeverShowUpdates && default.LastClosedVersion != CurrentVersion();
}

// Adds the window to a retail main menu, once, if it should show. Called by
// X2TC_CoopMenuBar when it attaches to the menu.
static function MaybeShow(UIFinalShell Shell)
{
	local X2TC_CoopUpdateNotice Notice;

	if (Shell == none || Shell.MainMenuContainer == none)
	{
		return;
	}
	if (class'X2TC_CoopFixes'.static.NoticeOfferedThisLaunch())
	{
		return; // only the first main menu of a launch
	}
	class'X2TC_CoopFixes'.static.MarkNoticeOffered();
	if (!ShouldShow())
	{
		`log("Coop notes: not shown (never show=" $ default.bNeverShowUpdates $ ", last closed=" $ default.LastClosedVersion $ ", version " $ CurrentVersion() $ ")", , 'X2TC');
		return;
	}
	Notice = Shell.Spawn(class'X2TC_CoopUpdateNotice', Shell.MainMenuContainer);
	Notice.InitNotice();
}

// Centred text in the game's fonts, at a given size.
static function string CentredText(string Text, bool bTitleFont, int FontSize)
{
	return class'UIUtilities_Text'.static.AlignCenter(class'UIUtilities_Text'.static.AddFontInfo(Text, false, bTitleFont, false, FontSize));
}

// A line of centred text across a given width.
function UIText AddCentredText(name TextName, UIPanel Holder, string Text, bool bTitleFont, int FontSize, float TextX, float TextY, float TextWidth)
{
	local UIText NewText;

	NewText = Spawn(class'UIText', Holder).InitText(TextName);
	NewText.SetPosition(TextX, TextY);
	NewText.SetWidth(TextWidth);
	NewText.SetHtmlText(CentredText(Text, bTitleFont, FontSize));
	return NewText;
}

function InitNotice()
{
	InitPanel(NOTICE_NAME);
	DisableNavigation();
	SetSize(NOTICE_WIDTH, NOTICE_HEIGHT);

	PanelBG = Spawn(class'UIBGBox', self).InitBG('X2TC_NoticeBG', 0, 0, NOTICE_WIDTH, NOTICE_HEIGHT);

	TitleText = AddCentredText('X2TC_NoticeTitle', self, "Version" @ CurrentVersion(), true, TITLE_FONT_SIZE, 0, 8, NOTICE_WIDTH);
	Bullet1Text = AddCentredText('X2TC_NoticeBullet1', self, "-" @ BULLET_1, false, BODY_FONT_SIZE, 0, 46, NOTICE_WIDTH);
	Bullet2Text = AddCentredText('X2TC_NoticeBullet2', self, "-" @ BULLET_2, false, BODY_FONT_SIZE, 0, 70, NOTICE_WIDTH);
	MoreText = AddCentredText('X2TC_NoticeMore', self, "...", false, BODY_FONT_SIZE, 0, 90, NOTICE_WIDTH);

	// The square X, top right.
	CloseBox = Spawn(class'UIBGBox', self);
	CloseBox.bHighlightOnMouseEvent = true;
	CloseBox.InitBG('X2TC_NoticeClose', NOTICE_WIDTH - CLOSE_SIZE - 8, 8, CLOSE_SIZE, CLOSE_SIZE, eUIState_Normal);
	CloseBox.ProcessMouseEvents(OnCloseMouse);
	CloseLabel = AddCentredText('X2TC_NoticeCloseLabel', self, "X", false, BUTTON_FONT_SIZE + 4, NOTICE_WIDTH - CLOSE_SIZE - 8, 9, CLOSE_SIZE);
	CloseLabel.ProcessMouseEvents(OnCloseMouse);

	// DON'T SHOW AGAIN, centred along the bottom.
	NeverBox = Spawn(class'UIBGBox', self);
	NeverBox.bHighlightOnMouseEvent = true;
	NeverBox.InitBG('X2TC_NoticeNever', (NOTICE_WIDTH - NEVER_WIDTH) / 2, NOTICE_HEIGHT - NEVER_HEIGHT - 8, NEVER_WIDTH, NEVER_HEIGHT, eUIState_Normal);
	NeverBox.ProcessMouseEvents(OnNeverMouse);
	NeverLabel = AddCentredText('X2TC_NoticeNeverLabel', self, "DON'T SHOW AGAIN", false, BUTTON_FONT_SIZE, (NOTICE_WIDTH - NEVER_WIDTH) / 2, NOTICE_HEIGHT - NEVER_HEIGHT - 4, NEVER_WIDTH);
	NeverLabel.ProcessMouseEvents(OnNeverMouse);

	// Hidden until the CO-OP button has its final place, then placed once.
	Hide();
	SetTimer(0.2, true, nameof(PlaceWhenSettled));
	`log("Coop notes: shown for version" @ CurrentVersion(), , 'X2TC');
}

// Centres the window over the row's CO-OP button, just above the row, once the button
// has a width and the same place on two checks in a row (the shell lays the row out as
// each button's size arrives).
function PlaceWhenSettled()
{
	local UIButton BarButton;

	BarButton = class'X2TC_CoopMenuBar'.static.FindBarButton();
	if (BarButton == none || BarButton.Width <= 0)
	{
		return;
	}
	if (BarButton.X != LastBarX || BarButton.Width != LastBarWidth)
	{
		LastBarX = BarButton.X;
		LastBarWidth = BarButton.Width;
		return;
	}
	ClearTimer(nameof(PlaceWhenSettled));
	SetPosition(BarButton.X + (BarButton.Width - NOTICE_WIDTH) / 2, BarButton.Y - NOTICE_HEIGHT - GAP_ABOVE_ROW);
	Show();
}

function OnCloseMouse(UIPanel Panel, int Cmd)
{
	if (Cmd != class'UIUtilities_Input'.const.FXS_L_MOUSE_UP)
	{
		return;
	}
	default.LastClosedVersion = CurrentVersion();
	StaticSaveConfig();
	`log("Coop notes: closed (X); version" @ CurrentVersion() @ "marked as seen", , 'X2TC');
	CloseNotice();
}

function OnNeverMouse(UIPanel Panel, int Cmd)
{
	if (Cmd != class'UIUtilities_Input'.const.FXS_L_MOUSE_UP)
	{
		return;
	}
	default.bNeverShowUpdates = true;
	default.LastClosedVersion = CurrentVersion();
	StaticSaveConfig();
	`log("Coop notes: DON'T SHOW AGAIN clicked; the window won't show again", , 'X2TC');
	CloseNotice();
}

function CloseNotice()
{
	ClearTimer(nameof(PlaceWhenSettled));
	PlayClick();
	Remove();
}

function PlayClick()
{
	if (Movie != none && Movie.Pres != none)
	{
		Movie.Pres.PlayUISound(eSUISound_MenuSelect);
	}
}
