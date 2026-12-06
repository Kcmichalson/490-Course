//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopTurnUI
//
//  What it changes: pieces of the co-op tactical screen, as static helpers the session
//  and the follower call:
//    - the blue banner: the game's own turn banner (UITurnOverlay), its XCOM-turn style
//      with our text: "FRIENDLY ACTION" while the other player's soldier acts, and
//      "NO SOLDIERS ASSIGNED" on the partner's screen while it has none; the stock
//      texts are put back when it is hidden;
//    - a small status line at the top right ("Partner is ready to end the turn",
//      "Waiting for the host to end the turn"): a UIText the listener adds to the HUD;
//    - the host's End Turn icon on the HUD, set disabled while the host should be asked
//      first (its click then only plays the game's "no" sound) and normal otherwise;
//    - the guest's END TURN label ("(READY)" unless the partner may end the turn).
//  Holds no references; everything is looked up when needed.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UITurnOverlay.uc        (m_sXComTurn and the other texts L32-39,
//                                              SetDisplayText L159-189,
//                                              ShowXComTurn/HideXComTurn L283-313)
//    XComGame\Classes\XComPresentationLayer.uc (m_kTurnOverlay L40)
//    XComGame\Classes\UITacticalHUD.uc        (m_kMouseControls L72)
//    XComGame\Classes\UITacticalHUD_MouseControls.uc (ButtonItems L45, m_optEndTurn L32,
//                                              SetButtonState L167, OnAccept L205-216)
//    XComGame\Classes\UIPanel.uc              (GetChild L850)
//    XComGame\Classes\UIText.uc               (SetText)
//---------------------------------------------------------------------------------------

class X2TC_CoopTurnUI extends Object dependson(UI_Definitions);

const FRIENDLY_TEXT = "FRIENDLY ACTION";
// the partner has none to control -- Kc
const NO_SOLDIERS_TEXT = "NO SOLDIERS ASSIGNED";
const STATUS_TEXT_NAME = 'X2TC_CoopStatus';
const GUEST_END_TURN_NAME = 'X2TC_CoopGuestEndTurn'; // the listener's button name
const CAMERA_MENU_ITEM_NAME = 'X2TC_CoopFollowCamButton'; // 1.0.8: follow-cam toggle inside Co-op dropdown

static function XComPresentationLayer GetPres()
{
	local XComPlayerController PC;

	PC = XComPlayerController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	if (PC == none)
	{
		return none;
	}
	return XComPresentationLayer(PC.Pres);
}

static function UITacticalHUD GetHUD()
{
	local XComPresentationLayer Pres;

	Pres = GetPres();
	if (Pres == none || Pres.ScreenStack == none)
	{
		return none;
	}
	return UITacticalHUD(Pres.ScreenStack.GetScreen(class'UITacticalHUD'));
}

// Logging only (1.0.8): true while an ability's aiming is open on this PC. The ability
// bar keeps its targeting method while aiming (UITacticalHUD_AbilityContainer.uc L40).
static function bool IsAiming()
{
	local UITacticalHUD HUD;

	HUD = GetHUD();
	return HUD != none && HUD.m_kAbilityHUD != none && HUD.m_kAbilityHUD.TargetingMethod != none;
}

static function UITurnOverlay GetOverlay()
{
	local XComPresentationLayer Pres;

	Pres = GetPres();
	if (Pres == none)
	{
		return none;
	}
	return Pres.m_kTurnOverlay;
}

// The blue XCOM-turn banner with our text (FRIENDLY_TEXT or NO_SOLDIERS_TEXT). It stays up
// until HideBanner (UITurnOverlay.ShowXComTurn L283-295 has no timer of its own).
static function ShowBanner(string Text)
{
	local UITurnOverlay Overlay;

	Overlay = GetOverlay();
	if (Overlay == none)
	{
		`log("Coop UI: no turn overlay for the" @ Text @ "banner", , 'X2TC');
		return;
	}
	Overlay.SetDisplayText(Overlay.m_sAlienTurn, Text, Overlay.m_sOtherTurn, Overlay.m_sTheLostTurn, Overlay.m_sReflexAction, Overlay.m_sSpecialTurn, Overlay.m_sChosenTurn);
	Overlay.ShowXComTurn();
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop UI:" @ Text @ "banner shown", , 'X2TC');
}

// Hides the banner and restores the overlay's own texts.
static function HideBanner()
{
	local UITurnOverlay Overlay;

	Overlay = GetOverlay();
	if (Overlay == none)
	{
		return;
	}
	Overlay.HideXComTurn();
	Overlay.SetDisplayText(Overlay.m_sAlienTurn, Overlay.m_sXComTurn, Overlay.m_sOtherTurn, Overlay.m_sTheLostTurn, Overlay.m_sReflexAction, Overlay.m_sSpecialTurn, Overlay.m_sChosenTurn);
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop UI: banner hidden", , 'X2TC');
}

// The status line at the top right ("" hides it).
static function SetStatusText(string Text)
{
	local UITacticalHUD HUD;
	local UIText StatusText;

	HUD = GetHUD();
	if (HUD == none)
	{
		return;
	}
	StatusText = UIText(HUD.GetChild(STATUS_TEXT_NAME, false));
	if (StatusText == none)
	{
		return;
	}
	if (Text == "")
	{
		StatusText.Hide();
	}
	else
	{
		StatusText.SetText(Text);
		StatusText.Show();
	}
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop UI: status text:" @ (Text == "" ? "(hidden)" : Text), , 'X2TC');
}

// Guest: its END TURN button's label for the "Partner may end the turn" setting.
static function SetGuestEndTurnLabel(bool bMayEndTurn)
{
	local UITacticalHUD HUD;
	local UIButton Button;

	HUD = GetHUD();
	if (HUD == none)
	{
		return;
	}
	Button = UIButton(HUD.GetChild(GUEST_END_TURN_NAME, false));
	if (Button == none)
	{
		return;
	}
	if (bMayEndTurn)
	{
		Button.SetText("CO-OP: END TURN");
	}
	else
	{
		Button.SetText("CO-OP: END TURN (READY)");
	}
}

// Host: the HUD's End Turn icon normal (true) or disabled (false). Only changes it when
// its state differs; returns true if it changed.
static function bool SetEndTurnIconEnabled(bool bEnabled)
{
	local UITacticalHUD HUD;
	local UITacticalHUD_MouseControls Controls;
	local EUIState Wanted;

	HUD = GetHUD();
	if (HUD == none || HUD.m_kMouseControls == none)
	{
		return false;
	}
	Controls = HUD.m_kMouseControls;
	if (Controls.m_optEndTurn < 0 || Controls.m_optEndTurn >= Controls.ButtonItems.Length)
	{
		return false;
	}
	Wanted = eUIState_Disabled;
	if (bEnabled)
	{
		Wanted = eUIState_Normal;
	}
	if (Controls.ButtonItems[Controls.m_optEndTurn].UIState == Wanted)
	{
		return false;
	}
	Controls.SetButtonState(Controls.m_optEndTurn, Wanted);
	if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop UI: host End Turn icon" @ (bEnabled ? "enabled" : "disabled (the partner's soldiers can still act)"), , 'X2TC');
	return true;
}

// 1.0.8: label and sync for the CO-OP: FOLLOW CAM item in the Co-op dropdown.
static function string CameraMenuLabel()
{
	local bool bOn;

	// The switch the menu item toggles; safe mode turns every fix off, so say so.
	bOn = class'X2TC_CoopFixes'.static.GetSwitch(class'X2TC_CoopFixes'.const.FIX_WATCHER_CAMERA);
	if (class'X2TC_CoopFixes'.default.bSafeMode)
	{
		return "CO-OP: FOLLOW CAM [" $ (bOn ? "ON" : "OFF") $ ", SAFE MODE]";
	}
	return "CO-OP: FOLLOW CAM [" $ (bOn ? "ON" : "OFF") $ "]";
}

static function SyncCameraCheckbox()
{
	local UITacticalHUD HUD;
	local X2TC_CoopMenu Menu;

	HUD = GetHUD();
	if (HUD == none)
	{
		return;
	}
	Menu = X2TC_CoopMenu(HUD.GetChild(class'X2TC_CoopMenu'.const.MENU_NAME, false));
	if (Menu != none)
	{
		Menu.SetItemLabel(CAMERA_MENU_ITEM_NAME, CameraMenuLabel());
	}
}
