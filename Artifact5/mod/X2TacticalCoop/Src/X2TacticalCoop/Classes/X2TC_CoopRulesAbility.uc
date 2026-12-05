//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopRulesAbility
//
//  What it changes: creates the hidden passive ability X2TC_CoopRules, which carries
//  X2TC_CoopRulesEffect (flanking crit and suppression as in single player while connected
//  in co-op). Character templates are left untouched so single-player saves never depend
//  on this mod: the ability is granted only while a co-op session is active, once to
//  units in play at HOST and on mid-mission spawns via FinalizeUnitAbilitiesForInit (and
//  left on those units if the session ends later, per plan). Outside co-op the effect
//  adds nothing.
//  Built like the game's own pure passives (X2Ability.PurePassive L1575-1604): self
//  target, triggered when the unit enters play, no icon, no visualization, and hidden from
//  the barracks ability summary. Its name and description are in
//  Localization/X2TacticalCoop.int, in case any screen still shows it. The template's
//  availability is left at the default (every game area, X2DataTemplate.uc L140), so units
//  created mid-mission while connected keep it.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\X2Ability.uc                 (PurePassive L1575, DeadEye, SelfTarget,
//                                                   UnitPostBeginPlayTrigger defaults)
//    XComGame\Classes\X2AbilityTemplate.uc         (LocFriendlyName L108-110,
//                                                   bDontDisplayInAbilitySummary L138)
//    XComGame\Classes\X2AbilityTemplateManager.uc  (FindAbilityTemplate)
//    XComGame\Classes\X2TacticalGameRuleset.uc     (InitAbilityForUnit L788)
//    XComGame\Classes\XComGameState_Unit.uc        (FindAbility L12049)
//    XComGame\Classes\XComGameStateHistory.uc      (CleanupPendingGameState L298)
//    XComGame\Classes\UIUtilities_Strategy.uc      (ability summary filter L1408-1434)
//---------------------------------------------------------------------------------------

class X2TC_CoopRulesAbility extends X2Ability dependson(X2TacticalGameRulesetDataStructures);

const ABILITY_NAME = 'X2TC_CoopRules';

static function array<X2DataTemplate> CreateTemplates()
{
	local array<X2DataTemplate> Templates;

	Templates.AddItem(CreateCoopRules());
	return Templates;
}

static function X2AbilityTemplate CreateCoopRules()
{
	local X2AbilityTemplate Template;
	local X2TC_CoopRulesEffect RulesEffect;

	`CREATE_X2ABILITY_TEMPLATE(Template, 'X2TC_CoopRules');
	Template.IconImage = "img:///UILibrary_PerkIcons.UIPerk_standard";
	Template.AbilitySourceName = 'eAbilitySource_Perk';
	Template.eAbilityIconBehaviorHUD = eAbilityIconBehavior_NeverShow;
	Template.Hostility = eHostility_Neutral;
	Template.bIsPassive = true;
	Template.bDisplayInUITooltip = false;
	Template.bDisplayInUITacticalText = false;
	// Keeps it out of the barracks ability lists (UIUtilities_Strategy.uc L1408-1434).
	Template.bDontDisplayInAbilitySummary = true;

	Template.AbilityToHitCalc = default.DeadEye;
	Template.AbilityTargetStyle = default.SelfTarget;
	Template.AbilityTriggers.AddItem(default.UnitPostBeginPlayTrigger);

	RulesEffect = new class'X2TC_CoopRulesEffect';
	RulesEffect.BuildPersistentEffect(1, true, false);
	Template.AddTargetEffect(RulesEffect);

	Template.BuildNewGameStateFn = TypicalAbility_BuildGameState;
	// no visualization, as the game's pure passives
	return Template;
}

// At HOST: grant the passive to every living non-cosmetic unit currently in play.
static function GrantToUnitsInPlay()
{
	local XComGameStateHistory History;
	local X2TacticalGameRuleset Rules;
	local X2AbilityTemplateManager AbilityMgr;
	local X2AbilityTemplate RulesTemplate;
	local XComGameState NewGameState;
	local XComGameState_Unit UnitState, NewUnit;
	local int Added;

	History = `XCOMHISTORY;
	Rules = `TACTICALRULES;
	AbilityMgr = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager();
	if (History == none || Rules == none || AbilityMgr == none)
	{
		return;
	}
	RulesTemplate = AbilityMgr.FindAbilityTemplate(ABILITY_NAME);
	if (RulesTemplate == none)
	{
		`log("Coop rules: template" @ ABILITY_NAME @ "not found; skipping session grant", , 'X2TC');
		return;
	}
	NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("X2TC: Grant Coop Rules");
	foreach History.IterateByClassType(class'XComGameState_Unit', UnitState)
	{
		if (!UnitState.bRemovedFromPlay && !UnitState.IsDead()
			&& UnitState.GetMyTemplate() != none && !UnitState.GetMyTemplate().bIsCosmetic
			&& UnitState.FindAbility(ABILITY_NAME).ObjectID <= 0)
		{
			NewUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', UnitState.ObjectID));
			class'X2TacticalGameRuleset'.static.InitAbilityForUnit(RulesTemplate, NewUnit, NewGameState);
			Added++;
		}
	}
	if (Added > 0)
	{
		Rules.SubmitGameState(NewGameState);
	}
	else
	{
		History.CleanupPendingGameState(NewGameState);
	}
	`log("Coop rules: granted" @ ABILITY_NAME @ "to" @ Added @ "units in play for this co-op session", , 'X2TC');
}

// For units initialized mid-mission while a co-op session is running (reinforcements,
// Lost, Shadowbind, etc.).
static function AppendToSetupData(XComGameState_Unit UnitState, out array<AbilitySetupData> SetupData)
{
	local X2AbilityTemplateManager AbilityMgr;
	local X2AbilityTemplate RulesTemplate;
	local AbilitySetupData NewData;
	local int i;

	if (UnitState == none || UnitState.GetMyTemplate() == none || UnitState.GetMyTemplate().bIsCosmetic)
	{
		return;
	}
	for (i = 0; i < SetupData.Length; i++)
	{
		if (SetupData[i].TemplateName == ABILITY_NAME || (SetupData[i].Template != none && SetupData[i].Template.DataName == ABILITY_NAME))
		{
			return;
		}
	}
	AbilityMgr = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager();
	if (AbilityMgr == none)
	{
		return;
	}
	RulesTemplate = AbilityMgr.FindAbilityTemplate(ABILITY_NAME);
	if (RulesTemplate == none)
	{
		return;
	}
	NewData.TemplateName = ABILITY_NAME;
	NewData.Template = RulesTemplate;
	SetupData.AddItem(NewData);
}
