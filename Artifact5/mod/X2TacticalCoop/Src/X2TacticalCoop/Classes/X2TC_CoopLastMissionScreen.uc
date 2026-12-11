//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopLastMissionScreen
//
//  What it changes (1.0.15, co-op room R3 part 2): shows the last co-op mission's
//    end-of-mission panel under the co-op room, on the main menu. It uses the game's own
//    summary panel (the same Flash package and clip name as UIMissionSummary) and fills it
//    with the same Flash call, SetMissionInfo, using the values X2TC_LastMission kept when
//    the partner's summary opened. It extends UIScreen, not UIMissionSummary, so none of
//    that screen's battle reads (BATTLE(), the photobooth check) run on the main menu. No
//    buttons and no input of its own; X2TC_CoopRoom opens and closes it.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIMissionSummary.uc  (Package and MCName L812-813; SetMissionInfo
//                                           L571-617: a number, 18 strings, two numbers)
//    XComGame\Classes\UIScreen.uc          (InitScreen, OnInit, InputState)
//---------------------------------------------------------------------------------------

class X2TC_CoopLastMissionScreen extends UIScreen;

simulated function OnInit()
{
	local int i;

	super.OnInit();
	if (!class'X2TC_LastMission'.default.bCaptured || class'X2TC_LastMission'.default.Texts.Length != 18)
	{
		`log("Coop last mission: panel not filled (captured=" $ class'X2TC_LastMission'.default.bCaptured
			$ ", values=" $ class'X2TC_LastMission'.default.Texts.Length $ ")", , 'X2TC');
		return;
	}
	MC.BeginFunctionOp("SetMissionInfo");
	MC.QueueNumber(class'X2TC_LastMission'.default.Status);
	for (i = 0; i < 18; i++)
	{
		MC.QueueString(class'X2TC_LastMission'.default.Texts[i]);
	}
	MC.QueueNumber(class'X2TC_LastMission'.default.EnemiesKilled);
	MC.QueueNumber(class'X2TC_LastMission'.default.EnemiesTotal);
	MC.EndOp();
	`log("Coop last mission: panel shown (" $ class'X2TC_LastMission'.default.Texts[1] $ ")", , 'X2TC');
}

defaultproperties
{
	Package = "/ package/gfxMissionSummary/MissionSummary";
	MCName = "theMissionSummary";
	InputState = eInputState_None;
	bHideOnLoseFocus = false;
}
