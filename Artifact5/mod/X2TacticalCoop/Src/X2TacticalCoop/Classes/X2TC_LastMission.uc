//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_LastMission
//
//  What it changes (1.0.13, co-op room R3 part 1): nothing on screen. When the partner's
//    end-of-mission summary (UIMissionSummary) opens, it reads the values that screen
//    shows, in the order of its SetMissionInfo call (18 strings, then the status number
//    and the enemies killed / total), and keeps them for this launch so the co-op room
//    can show the same panel later (R3 part 2). Verbose logs every value.
//    The values live in config variables that are never saved (this class never calls
//    SaveConfig or StaticSaveConfig), so they last until the game closes.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIMissionSummary.uc     (OnInit L90-190: the single-player
//                                              SetMissionInfo values; the getters
//                                              L257-565; SetMissionInfo L571-617)
//    XComGame\Classes\XComGameState_BattleData.uc (m_iMissionID, m_strOpName,
//                                              bLocalPlayerWon, bMissionAborted,
//                                              IsMultiplayer L870-873)
//    XComGame\Classes\XComGameState_HeadquartersXCom.uc (GetGeneratedMissionData L7387)
//    XComGame\Classes\X2MissionTemplate.uc    (PostMissionType L13)
//    XComGame\Classes\XGGameData.uc           (GeneratedMissionData L513)
//    XComGame\Classes\UI_Definitions.uc       (EUIState: eUIState_Good, eUIState_Bad)
//---------------------------------------------------------------------------------------

class X2TC_LastMission extends Object
	dependson(XGGameData, UI_Definitions)
	config(X2TacticalCoop_NullConfig);

var config bool bCaptured;
var config int Status;          // UIMissionSummary MISSION_SUCCESS (0) or MISSION_FAILURE (1)
var config array<string> Texts; // the 18 SetMissionInfo strings, in order
var config int EnemiesKilled;
var config int EnemiesTotal;

// Reads Summary's values as its single-player OnInit does (UIMissionSummary.uc L100-185).
static function Capture(UIMissionSummary Summary)
{
	local XComGameState_BattleData BattleData;
	local XComGameState_HeadquartersXCom XComHQ;
	local GeneratedMissionData GeneratedMission;
	local X2MissionTemplate MissionTemplate;
	local array<string> NewTexts;
	local string ResultText, MissionType;
	local int NewStatus, Killed, Total;

	BattleData = Summary != none ? Summary.BattleData : none;
	if (BattleData == none)
	{
		`log("Coop last mission: not captured (the summary has no battle data)", , 'X2TC');
		return;
	}
	XComHQ = class'UIUtilities_Strategy'.static.GetXComHQ(true);
	if (XComHQ != none)
	{
		GeneratedMission = XComHQ.GetGeneratedMissionData(BattleData.m_iMissionID);
		MissionTemplate = class'X2MissionTemplateManager'.static.GetMissionTemplateManager().FindMissionTemplate(GeneratedMission.Mission.MissionName);
	}
	MissionType = MissionTemplate != none ? MissionTemplate.PostMissionType : "";

	if (BattleData.bLocalPlayerWon && !BattleData.bMissionAborted)
	{
		ResultText = class'UIUtilities_Text'.static.GetColoredText(Summary.m_strMissionComplete, eUIState_Good);
		NewStatus = class'UIMissionSummary'.const.MISSION_SUCCESS;
	}
	else if (BattleData.bMissionAborted)
	{
		ResultText = class'UIUtilities_Text'.static.GetColoredText(Summary.m_strMissionAbandoned, eUIState_Bad);
		NewStatus = class'UIMissionSummary'.const.MISSION_FAILURE;
	}
	else
	{
		ResultText = class'UIUtilities_Text'.static.GetColoredText(Summary.m_strMissionFailed, eUIState_Bad);
		NewStatus = class'UIMissionSummary'.const.MISSION_FAILURE;
	}
	Killed = Summary.GetNumEnemiesKilled(Total);

	NewTexts.AddItem(ResultText);
	NewTexts.AddItem(BattleData.m_strOpName);
	NewTexts.AddItem(Summary.m_strMissionTypeLabel);
	NewTexts.AddItem(MissionType);
	NewTexts.AddItem(Summary.GetObjectiveLabel());
	NewTexts.AddItem(Summary.GetObjectiveValue());
	NewTexts.AddItem(Summary.GetTurnsLabel());
	NewTexts.AddItem(Summary.GetTurnsValue());
	NewTexts.AddItem(""); // loot label (empty in the game's own call)
	NewTexts.AddItem(""); // loot value
	NewTexts.AddItem(Summary.m_strEnemiesKilledLabel);
	NewTexts.AddItem(Summary.GetEnemiesKilled());
	NewTexts.AddItem(Summary.m_strSoldiersWoundedLabel);
	NewTexts.AddItem(Summary.GetSoldiersInjured());
	NewTexts.AddItem(Summary.m_strSoldiersKilledLabel);
	NewTexts.AddItem(Summary.GetSoldiersKilled());
	NewTexts.AddItem(Summary.m_strRatingLabel);
	NewTexts.AddItem(Summary.GetMissionRating());

	default.Texts = NewTexts;
	default.Status = NewStatus;
	default.EnemiesKilled = Killed;
	default.EnemiesTotal = Total;
	default.bCaptured = true;

	`log("Coop last mission: captured" @ BattleData.m_strOpName @ "(status" @ NewStatus $ ", mission type found=" $ (MissionTemplate != none)
		$ ", the screen's own layout=" $ (BattleData.IsMultiplayer() ? "multiplayer" : "single-player") $ ")", , 'X2TC');
	LogValues();
}

// Verbose: every kept value, one line each.
static function LogValues()
{
	local int i;

	if (!class'X2TC_CoopFixes'.static.Verbose())
	{
		return;
	}
	if (!default.bCaptured)
	{
		`log("Coop last mission: nothing captured this launch", , 'X2TC');
		return;
	}
	for (i = 0; i < default.Texts.Length; i++)
	{
		`log("Coop last mission: text" @ i $ ": \"" $ default.Texts[i] $ "\"", , 'X2TC');
	}
	`log("Coop last mission: status" @ default.Status @ "enemies killed" @ default.EnemiesKilled @ "of" @ default.EnemiesTotal, , 'X2TC');
}
