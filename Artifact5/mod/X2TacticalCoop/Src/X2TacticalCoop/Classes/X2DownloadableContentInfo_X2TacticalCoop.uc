//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2DownloadableContentInfo_X2TacticalCoop
//
//  What it changes: after the game creates its templates, it writes two lines tagged
//  X2TC to Launch.log: that it loaded, and the mod's version (X2TC_VERSION below). With
//  X2TC_CoopListener's main-menu line, this tells "the mod didn't load" apart from "the
//  listener didn't fire". It also swaps the Skulljack calc at startup and adds
//  X2TC_CoopRules to newly initialized units only while a co-op session is active so solo
//  saves never depend on this mod.
//
//  Relies on (path in Development\SrcOrig):
//    XComGame\Classes\X2DownloadableContentInfo.uc  (DLCIdentifier L25,
//                                                    OnPostTemplatesCreated L105,
//                                                    FinalizeUnitAbilitiesForInit L227)
//
//  DLCIdentifier is set in Config/XComGame.ini. The class name follows the usual
//  X2DownloadableContentInfo_<package> pattern.
//---------------------------------------------------------------------------------------

class X2DownloadableContentInfo_X2TacticalCoop extends X2DownloadableContentInfo;

// The mod's version. Logged at load so two players can check they run the same build
// (the game's own mods hash doesn't seem to cover file contents).
const X2TC_VERSION = "1.0.12";

static event OnPostTemplatesCreated()
{
	`log("DLC info loaded (OnPostTemplatesCreated)", , 'X2TC');
	`log("version" @ X2TC_VERSION, , 'X2TC');
	// Swap Skulljack calc; X2TC_CoopRules is granted per session at HOST and below.
	class'X2TC_CoopStasisLanceCalc'.static.SwapIntoTemplates();
}

static function FinalizeUnitAbilitiesForInit(XComGameState_Unit UnitState, out array<AbilitySetupData> SetupData, optional XComGameState StartState, optional XComGameState_Player PlayerState, optional bool bMultiplayerDisplay)
{
	if (!class'X2TC_CoopSession'.static.IsSessionActive())
	{
		return;
	}
	class'X2TC_CoopRulesAbility'.static.AppendToSetupData(UnitState, SetupData);
}
