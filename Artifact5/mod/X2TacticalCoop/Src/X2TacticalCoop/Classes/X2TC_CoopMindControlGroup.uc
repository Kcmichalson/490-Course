//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopMindControlGroup
//
//  What it changes: a hacked or mind-controlled unit that the game left in its old AI
//  group (0.9.9 run: a hacked ADVENT MEC stayed in its ADVENT group, so at the alien
//  turn's start the group gave it action points and the turn waited for the human to
//  move it). Single player didn't show it (Kc's 0.9.10 test).
//    The game's mind control moves the unit through the first AI player data in the
//  history, whatever team's it is; when that data's group list misses the unit's group,
//  the unit is never removed from it nor marked "displaced". The host checks once a second
//  and does what the game meant to: removes the unit from the other team's group and adds
//  it to that group's displaced list (so the game can put it back when the control ends).
//  If it is the other team's turn, it also clears the unit's action points. One unit per
//  call, in one change state.
//    0.9.12: the 0.9.11 run showed the game's add to the hacker's group can fail too (the
//  MEC was in no XCOM group, so it never got XCOM-turn points). If the unit isn't in a
//  group of its own team, it joins the group holding its controller (the source of its
//  X2Effect_MindControl effect, XComGameState_Effect ApplyEffectParameters). Host only; the partner gets it in the history. Fix switch:
//  "Mind control: the unit leaves its old group".
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\X2Effect_MindControl.uc        (UpdateAIData L48-81)
//    XComGame\Classes\XComGameState_Unit.uc          (GetAIPlayerDataID L5644-5655,
//                                                     IsMindControlled L7690)
//    XComGame\Classes\XComGameState_AIPlayerData.uc  (UpdateForMindControlledUnit L306-335,
//                                                     UpdateForMindControlRemoval L339-372,
//                                                     RemoveFromCurrentGroup L374-392)
//    XComGame\Classes\XComGameState_AIGroup.uc       (m_arrMembers L35, m_arrDisplaced L38,
//                                                     TeamName L139, AddUnitToGroup L155,
//                                                     RemoveUnitFromGroup L156)
//    XComGame\Classes\XComGameState_Effect.uc        (ApplyEffectParameters L16,
//                                                     GetX2Effect L41)
//    XComGame\Classes\X2TacticalGameRuleset.uc       (SetupUnitActionsForGroupTurnBegin
//                                                     L4322-4357, IsWaitingForNewStates L5476)
//---------------------------------------------------------------------------------------

class X2TC_CoopMindControlGroup extends Object;

// Host: fixes at most one stranded unit. TurnTeam is the team whose turn it is. True if
// a change state was submitted.
static function bool FixOne(ETeam TurnTeam)
{
	local X2TacticalGameRuleset Rules;
	local XComGameStateHistory History;
	local array<XComGameState_AIGroup> Groups;
	local XComGameState_AIGroup GroupState, OwnGroup, JoinGroup, NewGroup;
	local XComGameState_Unit UnitState, NewUnit;
	local XComGameState NewGameState;
	local int i, j, k, ControllerID;
	local bool bClearPoints;
	local string Outcome;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_MC_GROUP))
	{
		return false;
	}
	Rules = `TACTICALRULES;
	if (Rules == none || !Rules.IsWaitingForNewStates() || Rules.BuildingLatentGameState
		|| class'XComGameStateVisualizationMgr'.static.VisualizerBusy())
	{
		return false;
	}
	History = `XCOMHISTORY;
	foreach History.IterateByClassType(class'XComGameState_AIGroup', GroupState)
	{
		Groups.AddItem(GroupState);
	}
	for (i = 0; i < Groups.Length; i++)
	{
		for (j = 0; j < Groups[i].m_arrMembers.Length; j++)
		{
			UnitState = XComGameState_Unit(History.GetGameStateForObjectID(Groups[i].m_arrMembers[j].ObjectID));
			if (UnitState == none || UnitState.IsDead() || UnitState.bRemovedFromPlay
				|| !UnitState.IsMindControlled() || UnitState.GetTeam() == Groups[i].TeamName)
			{
				continue;
			}
			// Is it also in a group of its own (new) team? The game adds it there.
			OwnGroup = none;
			for (k = 0; k < Groups.Length && OwnGroup == none; k++)
			{
				if (k != i && Groups[k].TeamName == UnitState.GetTeam()
					&& Groups[k].m_arrMembers.Find('ObjectID', UnitState.ObjectID) != INDEX_NONE)
				{
					OwnGroup = Groups[k];
				}
			}
			// 0.9.12: not in a group of its own team either (the 0.9.11 run: the game's add
			// to the hacker's group failed too, so the MEC never got XCOM-turn points).
			// Join the group that holds the unit controlling it.
			JoinGroup = none;
			ControllerID = 0;
			if (OwnGroup == none)
			{
				ControllerID = GetControllerID(UnitState);
				for (k = 0; k < Groups.Length && JoinGroup == none && ControllerID > 0; k++)
				{
					if (k != i && Groups[k].m_arrMembers.Find('ObjectID', ControllerID) != INDEX_NONE)
					{
						JoinGroup = Groups[k];
					}
				}
			}
			bClearPoints = TurnTeam != eTeam_None && TurnTeam != UnitState.GetTeam() && UnitState.NumAllActionPoints() > 0;
			if (OwnGroup == none && JoinGroup == none && !bClearPoints)
			{
				// No group to move it to: moving it out would leave it in no group at all,
				// so it stays; only its points are cleared, on the other team's turn.
				continue;
			}
			NewGameState = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("X2TC: mind-controlled unit leaves its old group");
			if (bClearPoints)
			{
				NewUnit = XComGameState_Unit(NewGameState.ModifyStateObject(class'XComGameState_Unit', UnitState.ObjectID));
				NewUnit.ActionPoints.Length = 0;
			}
			if (OwnGroup != none || JoinGroup != none)
			{
				NewGroup = XComGameState_AIGroup(NewGameState.ModifyStateObject(class'XComGameState_AIGroup', Groups[i].ObjectID));
				NewGroup.RemoveUnitFromGroup(UnitState.ObjectID, NewGameState);
				if (NewGroup.m_arrDisplaced.Find('ObjectID', UnitState.ObjectID) == INDEX_NONE)
				{
					NewGroup.m_arrDisplaced.AddItem(UnitState.GetReference());
				}
			}
			if (JoinGroup != none)
			{
				NewGroup = XComGameState_AIGroup(NewGameState.ModifyStateObject(class'XComGameState_AIGroup', JoinGroup.ObjectID));
				NewGroup.AddUnitToGroup(UnitState.ObjectID, NewGameState);
			}
			Rules.SubmitGameState(NewGameState);
			if (OwnGroup != none)
			{
				Outcome = "; moved out (displaced), its own group is" @ OwnGroup.ObjectID;
			}
			else if (JoinGroup != none)
			{
				Outcome = "; moved out (displaced) and joined the group of its controller (unit" @ ControllerID $ "), group" @ JoinGroup.ObjectID @ "of team" @ JoinGroup.TeamName;
			}
			else
			{
				Outcome = "; no group of its own team and none holds its controller (unit" @ ControllerID $ "), left there; groups:" @ GroupsText(Groups, ControllerID);
			}
			`log("Coop mind control (host): unit" @ UnitState.ObjectID @ "(" $ UnitState.GetMyTemplateName() $ ", team" @ UnitState.GetTeam()
				$ ") was still in group" @ Groups[i].ObjectID @ "of team" @ Groups[i].TeamName $ Outcome
				$ (bClearPoints ? "; action points cleared (team" @ TurnTeam $ "'s turn)" : "")
				@ "(frames now" @ History.GetNumGameStates() $ ")", , 'X2TC');
			return true;
		}
	}
	return false;
}

// The unit controlling a mind-controlled unit: the source of its X2Effect_MindControl
// effect (for a Haywire, the hacking Specialist). 0 if none is found.
static function int GetControllerID(XComGameState_Unit UnitState)
{
	local XComGameState_Effect EffectState;
	local StateObjectReference EffectRef;

	foreach UnitState.AffectedByEffects(EffectRef)
	{
		EffectState = XComGameState_Effect(`XCOMHISTORY.GetGameStateForObjectID(EffectRef.ObjectID));
		if (EffectState != none && X2Effect_MindControl(EffectState.GetX2Effect()) != none)
		{
			return EffectState.ApplyEffectParameters.SourceStateObjectRef.ObjectID;
		}
	}
	return 0;
}

// "ID:team:members" for every group, "+c" on one holding the controller (diagnostics).
static function string GroupsText(const out array<XComGameState_AIGroup> Groups, int ControllerID)
{
	local string Text;
	local int i;

	for (i = 0; i < Groups.Length; i++)
	{
		Text $= (i > 0 ? " " : "") $ Groups[i].ObjectID $ ":" $ Groups[i].TeamName $ ":" $ Groups[i].m_arrMembers.Length
			$ ((ControllerID > 0 && Groups[i].m_arrMembers.Find('ObjectID', ControllerID) != INDEX_NONE) ? "+c" : "");
	}
	return Text;
}
