//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopSummaryListener
//
//  What it changes: adapts the vanilla end-of-mission summary screen (UIMissionSummary)
//    only on the guest side of a finished co-op mission. Host and solo summary screens
//    are left completely untouched.
//    - Skips the automatic tactical photobooth capture and black camera fade by setting
//      bUserPhotoTaken = true and bAllSoldiersDead = true (UIMissionSummary.uc
//      L663, L724-743).
//    - Hides the Photobooth / Poster button (m_PosterButton) so the guest cannot leave
//      the summary flow into the campaign photobooth.
//    - Relabels NavHelp.ContinueButton to "MAIN MENU".
//    - 1.0.13: keeps the screen's values for this launch (X2TC_LastMission.Capture).
//    - Returns the guest to the main menu (X2TC_CoopSession.LeaveAsGuest) when the
//      summary screen closes (OnRemoved).
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIScreenListener.uc   (ScreenClass, OnInit, OnRemoved)
//    XComGame\Classes\UIMissionSummary.uc   (bUserPhotoTaken, bAllSoldiersDead,
//                                            m_PosterButton, NavHelp)
//    XComGame\Classes\UINavigationHelp.uc   (ContinueButton L120-166)
//    XComGame\Classes\UILargeButton.uc      (extends UIButton; SetText L72)
//---------------------------------------------------------------------------------------

class X2TC_CoopSummaryListener extends UIScreenListener;

event OnInit(UIScreen Screen)
{
	local UIMissionSummary Summary;
	local X2TC_CoopSession GuestSession;

	Summary = UIMissionSummary(Screen);
	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();
	if (Summary == none || GuestSession == none || !GuestSession.bMissionEnded)
	{
		return;
	}

	// Skip the photobooth fade + auto-snapshot in CloseScreenTakePhoto so clicking
	// Continue or pressing Enter/Space closes straight to OnRemoved. Also guard
	// gamepad Y so the guest cannot jump into the photobooth screen.
	Summary.bUserPhotoTaken = true;
	Summary.bAllSoldiersDead = true;
	if (Summary.m_PosterButton != none)
	{
		Summary.m_PosterButton.Hide();
	}

	if (Summary.NavHelp != none && Summary.NavHelp.ContinueButton != none)
	{
		Summary.NavHelp.ContinueButton.SetText("MAIN MENU");
		Summary.NavHelp.ContinueButton.Show();
	}

	`log("Coop mission end (guest): customized vanilla UIMissionSummary (MAIN MENU button, photobooth skipped)", , 'X2TC');

	// 1.0.13 (co-op room R3 part 1): keep this screen's values for the room's panel.
	class'X2TC_LastMission'.static.Capture(Summary);
}

event OnRemoved(UIScreen Screen)
{
	local UIMissionSummary Summary;
	local X2TC_CoopSession GuestSession;

	Summary = UIMissionSummary(Screen);
	GuestSession = class'X2TC_CoopSession'.static.FindGuestSession();
	if (Summary == none || GuestSession == none || !GuestSession.bMissionEnded)
	{
		return;
	}

	`log("Coop mission end (guest): UIMissionSummary closed; leaving for the main menu", , 'X2TC');
	GuestSession.LeaveAsGuest();
}

defaultproperties
{
	ScreenClass = class'UIMissionSummary';
}
