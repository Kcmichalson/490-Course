//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopVisualWatcher
//
//  What it changes: while connected in co-op, two visuals that the game skips because the
//  engine reports multiplayer are done as in single player, on both PCs, by watching the
//  current visualization tree. It
//  changes no game state, template or class; it only adds a fog viewer, forced
//  visibility, and a camera, as the stock actions would.
//    - Fog (switch "Rules: reveal shooters in the fog"): an executing X2Action_ExitCover whose
//      fog reveal was skipped (ShouldRevealFOW returns false in multiplayer,
//      X2Action_ExitCover.uc L500-505) gets what HideFOW (L401-422) does: a 3 m fog viewer
//      at the unit, and the unit forced visible. The viewer is this watcher's own (not the
//      AI player's), destroyed when the same context's X2Action_EnterCover has finished
//      (whose RestoreFOW, X2Action_EnterCover.uc L342-356, clears the forced visibility in
//      every mode) or when the action has left the tree.
//    - Camera (switch "Camera: follow moves", plus "Camera: smart follow"):
//      an X2Action_CameraFollowUnit that finished without a camera (ShouldCameraFrameAction
//      false in multiplayer, X2Action_CameraFollowUnit.uc L47-61), while its move hasn't
//      ended, gets the camera its Begin label (L63-81) would have made: an
//      X2Camera_FollowMovingUnit with the action's tag. The stock X2Action_CameraRemove at
//      the move's end removes it by tag (X2VisualizerHelpers.uc L382-386). When smart
//      follow is on, plain non-attack moves by this PC's own soldiers aren't yanked;
//      partner moves, moving attacks, and visible enemy moves are followed.
//      1.0.9: with "Camera: follow moves" OFF, the stock action still makes its own camera
//      for a concealed friendly soldier (L52-58); that camera is removed once the action
//      has completed (not before: the action waits for it to arrive, and an outside
//      removal doesn't mark it arrived, X2Camera_FollowMovingUnit.uc L68-72, L244-248).
//      1.0.13: with it ON and smart follow on, that same stock camera is removed for the
//      moves smart follow skips (this PC's own plain moves), so concealed moves match.
//      Differences from stock: the stock action waits for its camera to arrive before the
//      move goes on (L77-80); the watcher can't hold the action. A unit newly selected by
//      the player is skipped, as in the stock action.
//      1.0.18 (Kc: "Tab needs to cancel any camera tug that's in queue"): a plain move by
//      this PC's own soldier is followed only while that soldier is still the selected
//      one. Its camera isn't added (or the game's own is removed) when another soldier
//      was selected first (the move's frame comes back from the host a moment after the
//      click), and a camera following it is removed when another soldier is selected.
//      Partner moves, enemies and moving attacks are unchanged.
//  Its tick also drives the partner's lag samples (X2TC_CoopSession.LagTick,
//  X2TC_CoopLagLog, 4 times a second), and through them catch-up and skip-ahead
//  (X2TC_CoopCatchUp, X2TC_CoopSkipAhead), so it matters beyond logging.
//  One log line per handled action (capped per map). Spawned once per co-op map by
//  X2TC_CoopSession (with the map cleanup actor); does nothing outside a session.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\XComGameStateVisualizationMgr.uc (VisualizationTree L117,
//                                                       GetNodesOfType L459)
//    XComGame\Classes\X2Action.uc                      (StateChangeContext L25, Metadata L26,
//                                                       Unit/UnitPawn L44-45, bNewUnitSelected L54,
//                                                       bCompleted L55)
//    XComGame\Classes\X2Action_ExitCover.uc            (bSkipExitCoverVisualization L23,
//                                                       bSkipFOWReveal L26, HideFOW L401-422,
//                                                       Begin L540-555)
//    XComGame\Classes\X2Action_CameraFollowUnit.uc     (AbilityToFrame, bLockFloorZ, FollowCamera,
//                                                       CameraTag; Begin L63-81)
//    XComGame\Classes\XComWorldData.uc                 (CreateFOWViewer L749, DestroyFOWViewer
//                                                       L750, WORLD_FloorHeight L56)
//    XComGame\Classes\XGUnitNativeBase.uc              (SetForceVisibility L1689)
//---------------------------------------------------------------------------------------

class X2TC_CoopVisualWatcher extends Actor dependson(X2GameRulesetVisibilityInterface, X2AbilityTemplate);

const MAX_LOG_LINES = 300; // 1.0.13: was 30; lines appear only with Verbose on

struct CoopFogReveal
{
	var X2Action ExitAction;
	var XComGameStateContext Context;
	var XGUnit RevealUnit;
	var Actor Viewer;
};

// 1.0.18: a follow camera on this PC's own soldier's plain move, still on the stack.
struct CoopOwnFollow
{
	var X2Camera Cam;
	var int UnitID;
};

var array<CoopFogReveal> Reveals;     // fog viewers this watcher made, still up
var array<X2Action> HandledExits;      // exit-cover actions already looked at
var array<X2Action> HandledCameras;    // camera actions already looked at
var array<X2Action> DroppedCameras;    // 1.0.9: stock follow actions already looked at while OFF
var int LogLines;
var array<CoopOwnFollow> OwnFollows; // 1.0.18
var int LastSelectedID;              // 1.0.18

// One watcher in this map (called by X2TC_CoopSession at HOST and when the guest's
// follower is installed).
static function EnsureInMap()
{
	local WorldInfo World;
	local X2TC_CoopVisualWatcher Existing;

	World = class'WorldInfo'.static.GetWorldInfo();
	if (World == none)
	{
		return;
	}
	foreach World.DynamicActors(class'X2TC_CoopVisualWatcher', Existing)
	{
		return;
	}
	if (World.Spawn(class'X2TC_CoopVisualWatcher') == none)
	{
		`log("Coop watcher: couldn't spawn the visual watcher", , 'X2TC');
	}
	else
	{
		`log("Coop watcher: visual watcher ready (fog reveal, camera)", , 'X2TC');
	}
}

event Tick(float DeltaTime)
{
	local XComGameStateVisualizationMgr VisMgr;
	local XComEngine Engine;
	local X2Action Tree;

	super.Tick(DeltaTime);
	Engine = `XENGINE;
	if (Engine == none || !Engine.IsMultiPlayerGame() || !class'X2TC_CoopSession'.static.IsSessionActive())
	{
		RemoveAllReveals();
		return;
	}
	// The lag lines sample the partner's screen from here (logging only).
	class'X2TC_CoopSession'.static.FindSession().LagTick();
	// Goal 12: keep read-only greyed-out HUD and hidden pathing when inspecting the other player's unit.
	class'X2TC_CoopSession'.static.UpdateReadOnlyInspectionUI();
	VisMgr = `XCOMVISUALIZATIONMGR;
	Tree = VisMgr != none ? VisMgr.VisualizationTree : none;
	UpdateReveals(VisMgr, Tree);
	if (Tree == none)
	{
		HandledExits.Length = 0;
		HandledCameras.Length = 0;
		DroppedCameras.Length = 0;
		OwnFollows.Length = 0;
		return;
	}
	DropOwnFollowsOnSelect();
	if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_FOG_REVEAL))
	{
		WatchExitCover(VisMgr, Tree);
	}
	if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_WATCHER_CAMERA))
	{
		WatchCamera(VisMgr, Tree);
	}
	else
	{
		DropStockFollowCameras(VisMgr, Tree); // 1.0.9
	}
}

// Fog: an exit-cover action that started and would have revealed in single player.
function WatchExitCover(XComGameStateVisualizationMgr VisMgr, X2Action Tree)
{
	local array<X2Action> Nodes;
	local X2Action_ExitCover ExitAction;
	local CoopFogReveal Reveal;
	local vector RevealLocation;
	local int i;

	VisMgr.GetNodesOfType(Tree, class'X2Action_ExitCover', Nodes);
	for (i = 0; i < Nodes.Length; i++)
	{
		ExitAction = X2Action_ExitCover(Nodes[i]);
		if (ExitAction == none || HandledExits.Find(ExitAction) != INDEX_NONE || !ExitAction.IsInState('Executing'))
		{
			continue;
		}
		HandledExits.AddItem(ExitAction);
		if (ExitAction.bSkipExitCoverVisualization || ExitAction.bSkipFOWReveal || ExitAction.Unit == none || ExitAction.UnitPawn == none)
		{
			continue; // single player wouldn't reveal either
		}
		RevealLocation = ExitAction.UnitPawn.Location;
		RevealLocation.Z += class'XComWorldData'.const.WORLD_FloorHeight;
		Reveal.ExitAction = ExitAction;
		Reveal.Context = ExitAction.StateChangeContext;
		Reveal.RevealUnit = ExitAction.Unit;
		Reveal.Viewer = `XWORLD.CreateFOWViewer(RevealLocation, 3); // 3 meters, as HideFOW
		ExitAction.Unit.SetForceVisibility(eForceVisible);
		ExitAction.UnitPawn.UpdatePawnVisibility();
		Reveals.AddItem(Reveal);
		WatchLog("fog reveal for unit" @ ExitAction.Unit.ObjectID @ "(viewer" @ (Reveal.Viewer != none) $ ")");
	}
}

// Fog viewers end when the same context's enter-cover has finished, or the exit-cover
// action has left the tree.
function UpdateReveals(XComGameStateVisualizationMgr VisMgr, X2Action Tree)
{
	local array<X2Action> Nodes, EnterNodes;
	local int i, j;
	local bool bDone;

	if (Reveals.Length == 0)
	{
		return;
	}
	if (Tree != none)
	{
		VisMgr.GetNodesOfType(Tree, class'X2Action_ExitCover', Nodes);
		VisMgr.GetNodesOfType(Tree, class'X2Action_EnterCover', EnterNodes);
	}
	for (i = Reveals.Length - 1; i >= 0; i--)
	{
		bDone = Reveals[i].ExitAction == none || Nodes.Find(Reveals[i].ExitAction) == INDEX_NONE;
		for (j = 0; !bDone && j < EnterNodes.Length; j++)
		{
			if (EnterNodes[j] != none && EnterNodes[j].bCompleted && EnterNodes[j].Unit == Reveals[i].RevealUnit
				&& EnterNodes[j].StateChangeContext == Reveals[i].Context)
			{
				bDone = true;
			}
		}
		if (bDone)
		{
			if (Reveals[i].Viewer != none)
			{
				`XWORLD.DestroyFOWViewer(Reveals[i].Viewer);
			}
			Reveals.Remove(i, 1);
		}
	}
}

function RemoveAllReveals()
{
	local int i;

	for (i = 0; i < Reveals.Length; i++)
	{
		if (Reveals[i].Viewer != none)
		{
			`XWORLD.DestroyFOWViewer(Reveals[i].Viewer);
		}
	}
	Reveals.Length = 0;
}

// Camera: a follow-camera action that completed without adding its own camera while its
// move is still running (X2Action_CameraFollowUnit.uc L47-61 skips it when
// IsMultiPlayerGame() is true). With Goal 11b this replaces the class override completely.
function WatchCamera(XComGameStateVisualizationMgr VisMgr, X2Action Tree)
{
	local array<X2Action> Nodes, RemoveNodes;
	local X2Action_CameraFollowUnit CameraAction;
	local X2Camera_FollowMovingUnit FollowCamera;
	local X2AbilityTemplate AbilityTemplate;
	local XComGameState_Unit SourceUnit;
	local bool bMoveOver;
	local int i, j;

	VisMgr.GetNodesOfType(Tree, class'X2Action_CameraFollowUnit', Nodes);
	for (i = 0; i < Nodes.Length; i++)
	{
		CameraAction = X2Action_CameraFollowUnit(Nodes[i]);
		if (CameraAction == none || HandledCameras.Find(CameraAction) != INDEX_NONE || !CameraAction.bCompleted)
		{
			continue;
		}
		HandledCameras.AddItem(CameraAction);
		if (CameraAction.FollowCamera != none)
		{
			if (!DropUnselectedOwnCamera(VisMgr, Tree, CameraAction)) // 1.0.18
			{
				DropSkippedStockCamera(VisMgr, Tree, CameraAction); // 1.0.13
			}
			continue;
		}
		if (CameraAction.bNewUnitSelected || CameraAction.AbilityToFrame == none)
		{
			continue;
		}
		bMoveOver = false;
		VisMgr.GetNodesOfType(Tree, class'X2Action_CameraRemove', RemoveNodes);
		for (j = 0; j < RemoveNodes.Length; j++)
		{
			if (RemoveNodes[j] != none && RemoveNodes[j].bCompleted && RemoveNodes[j].StateChangeContext == CameraAction.StateChangeContext)
			{
				bMoveOver = true;
			}
		}
		if (bMoveOver || XGUnit(CameraAction.Metadata.VisualizeActor) == none)
		{
			continue;
		}
		AbilityTemplate = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager().FindAbilityTemplate(CameraAction.AbilityToFrame.InputContext.AbilityTemplateName);
		SourceUnit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(CameraAction.AbilityToFrame.InputContext.SourceObject.ObjectID));
		if (class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SMART_CAMERA))
		{
			if (ShouldSkipSmartCamera(SourceUnit, AbilityTemplate))
			{
				continue;
			}
		}
		// 1.0.18: not for a soldier of ours that is no longer selected.
		if (IsOwnPlainMove(SourceUnit, AbilityTemplate) && SourceUnit.ObjectID != SelectedUnitID())
		{
			WatchLog("camera: own move of unit" @ SourceUnit.ObjectID @ "not followed (unit" @ SelectedUnitID() @ "selected)");
			continue;
		}
		// as X2Action_CameraFollowUnit's Begin (L66-73)
		FollowCamera = new class'X2Camera_FollowMovingUnit';
		FollowCamera.Unit = XGUnit(CameraAction.Metadata.VisualizeActor);
		FollowCamera.MoveAbility = CameraAction.AbilityToFrame;
		if (AbilityTemplate != none)
		{
			FollowCamera.Priority = AbilityTemplate.CameraPriority;
		}
		FollowCamera.bLockFloorZ = CameraAction.bLockFloorZ;
		FollowCamera.CameraTag = CameraAction.CameraTag;
		`CAMERASTACK.AddCamera(FollowCamera);
		if (IsOwnPlainMove(SourceUnit, AbilityTemplate))
		{
			RememberOwnFollow(FollowCamera, SourceUnit.ObjectID);
		}
		WatchLog("follow camera added for unit" @ CameraAction.AbilityToFrame.InputContext.SourceObject.ObjectID @ "(tag" @ CameraAction.CameraTag $ ")");
	}
}

// 1.0.9: FOLLOW CAM OFF. The stock follow action still frames a concealed friendly
// soldier's move in multiplayer (X2Action_CameraFollowUnit.uc L52-58), so the camera
// followed until the squad was revealed (1.0.8 run). Remove that camera once the action
// has completed, while its move is still running; XCOM soldiers only.
function DropStockFollowCameras(XComGameStateVisualizationMgr VisMgr, X2Action Tree)
{
	local array<X2Action> Nodes, RemoveNodes;
	local X2Action_CameraFollowUnit CameraAction;
	local XComGameState_Unit SourceUnit;
	local bool bMoveOver;
	local int i, j;

	VisMgr.GetNodesOfType(Tree, class'X2Action_CameraFollowUnit', Nodes);
	for (i = 0; i < Nodes.Length; i++)
	{
		CameraAction = X2Action_CameraFollowUnit(Nodes[i]);
		if (CameraAction == none || !CameraAction.bCompleted || DroppedCameras.Find(CameraAction) != INDEX_NONE)
		{
			continue;
		}
		DroppedCameras.AddItem(CameraAction);
		if (CameraAction.FollowCamera == none || CameraAction.AbilityToFrame == none || `CAMERASTACK == none)
		{
			continue; // the stock action made no camera
		}
		SourceUnit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(CameraAction.AbilityToFrame.InputContext.SourceObject.ObjectID));
		if (SourceUnit == none || SourceUnit.GetTeam() != eTeam_XCom)
		{
			continue; // enemy moves keep their camera
		}
		bMoveOver = false;
		VisMgr.GetNodesOfType(Tree, class'X2Action_CameraRemove', RemoveNodes);
		for (j = 0; j < RemoveNodes.Length; j++)
		{
			if (RemoveNodes[j] != none && RemoveNodes[j].bCompleted && RemoveNodes[j].StateChangeContext == CameraAction.StateChangeContext)
			{
				bMoveOver = true;
			}
		}
		if (bMoveOver)
		{
			continue; // the stock remove already took it off the stack
		}
		`CAMERASTACK.RemoveCamera(CameraAction.FollowCamera);
		WatchLog("follow cam off: removed the game's own follow camera for unit" @ SourceUnit.ObjectID);
	}
}

// 1.0.13: FOLLOW CAM ON with "Camera: skip following own moves" on. The game still makes
// its own follow camera for a concealed friendly soldier in multiplayer
// (X2Action_CameraFollowUnit.uc L52-58), so the skip didn't apply to concealed moves.
// Remove that camera for the moves the skip covers, unless the stock remove already ran.
function DropSkippedStockCamera(XComGameStateVisualizationMgr VisMgr, X2Action Tree, X2Action_CameraFollowUnit CameraAction)
{
	local array<X2Action> RemoveNodes;
	local X2AbilityTemplate AbilityTemplate;
	local XComGameState_Unit SourceUnit;
	local int j;

	if (!class'X2TC_CoopFixes'.static.IsOn(class'X2TC_CoopFixes'.const.FIX_SMART_CAMERA)
		|| CameraAction.AbilityToFrame == none || `CAMERASTACK == none)
	{
		return;
	}
	SourceUnit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(CameraAction.AbilityToFrame.InputContext.SourceObject.ObjectID));
	AbilityTemplate = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager().FindAbilityTemplate(CameraAction.AbilityToFrame.InputContext.AbilityTemplateName);
	if (!ShouldSkipSmartCamera(SourceUnit, AbilityTemplate))
	{
		WatchLog("game's own follow camera kept for unit" @ CameraAction.AbilityToFrame.InputContext.SourceObject.ObjectID @ "(" $ CameraAction.AbilityToFrame.InputContext.AbilityTemplateName $ ")");
		return;
	}
	VisMgr.GetNodesOfType(Tree, class'X2Action_CameraRemove', RemoveNodes);
	for (j = 0; j < RemoveNodes.Length; j++)
	{
		if (RemoveNodes[j] != none && RemoveNodes[j].bCompleted && RemoveNodes[j].StateChangeContext == CameraAction.StateChangeContext)
		{
			return; // the stock remove already took it off the stack
		}
	}
	`CAMERASTACK.RemoveCamera(CameraAction.FollowCamera);
	WatchLog("skip own moves: removed the game's own follow camera for unit" @ SourceUnit.ObjectID @ "(" $ CameraAction.AbilityToFrame.InputContext.AbilityTemplateName $ ", concealed=" $ SourceUnit.IsConcealed() $ ")");
}

// 1.0.18: the game's own follow camera (concealed soldiers, X2Action_CameraFollowUnit.uc
// L52-58) on a plain move by a soldier of ours: removed when that soldier is no longer
// selected; otherwise remembered, so selecting another soldier removes it. True when removed.
function bool DropUnselectedOwnCamera(XComGameStateVisualizationMgr VisMgr, X2Action Tree, X2Action_CameraFollowUnit CameraAction)
{
	local array<X2Action> RemoveNodes;
	local X2AbilityTemplate AbilityTemplate;
	local XComGameState_Unit SourceUnit;
	local int j;

	if (CameraAction.AbilityToFrame == none || `CAMERASTACK == none)
	{
		return false;
	}
	SourceUnit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(CameraAction.AbilityToFrame.InputContext.SourceObject.ObjectID));
	AbilityTemplate = class'X2AbilityTemplateManager'.static.GetAbilityTemplateManager().FindAbilityTemplate(CameraAction.AbilityToFrame.InputContext.AbilityTemplateName);
	if (!IsOwnPlainMove(SourceUnit, AbilityTemplate))
	{
		return false;
	}
	VisMgr.GetNodesOfType(Tree, class'X2Action_CameraRemove', RemoveNodes);
	for (j = 0; j < RemoveNodes.Length; j++)
	{
		if (RemoveNodes[j] != none && RemoveNodes[j].bCompleted && RemoveNodes[j].StateChangeContext == CameraAction.StateChangeContext)
		{
			return true; // the stock remove already took it off the stack
		}
	}
	if (SourceUnit.ObjectID == SelectedUnitID())
	{
		RememberOwnFollow(CameraAction.FollowCamera, SourceUnit.ObjectID);
		return false;
	}
	`CAMERASTACK.RemoveCamera(CameraAction.FollowCamera);
	WatchLog("camera: own move of unit" @ SourceUnit.ObjectID @ "not followed (unit" @ SelectedUnitID() @ "selected; the game's own camera removed)");
	return true;
}

function RememberOwnFollow(X2Camera Cam, int UnitID)
{
	local CoopOwnFollow Entry;

	Entry.Cam = Cam;
	Entry.UnitID = UnitID;
	OwnFollows.AddItem(Entry);
}

// 1.0.18: another soldier was selected (Tab, NEXT SOLDIER, a click): cameras still
// following plain moves of our other soldiers are removed at once. A camera its own move
// already removed is no longer on the stack; removing it again changes nothing
// (X2CameraStack.RemoveCamera L267).
function DropOwnFollowsOnSelect()
{
	local int Selected, i;

	Selected = SelectedUnitID();
	if (Selected == LastSelectedID)
	{
		return;
	}
	LastSelectedID = Selected;
	for (i = OwnFollows.Length - 1; i >= 0; i--)
	{
		if (OwnFollows[i].UnitID == Selected)
		{
			continue;
		}
		if (OwnFollows[i].Cam != none && `CAMERASTACK != none)
		{
			`CAMERASTACK.RemoveCamera(OwnFollows[i].Cam);
			WatchLog("camera: stopped following unit" @ OwnFollows[i].UnitID @ "(unit" @ Selected @ "selected)");
		}
		OwnFollows.Remove(i, 1);
	}
}

function int SelectedUnitID()
{
	local XComTacticalController TacticalController;

	TacticalController = XComTacticalController(class'WorldInfo'.static.GetWorldInfo().GetALocalPlayerController());
	return TacticalController != none ? TacticalController.GetActiveUnitStateRef().ObjectID : 0;
}

// 1.0.18: a plain move (not an attack) by a soldier this PC's player controls.
function bool IsOwnPlainMove(XComGameState_Unit SourceUnit, X2AbilityTemplate AbilityTemplate)
{
	return IsLocalOwnSoldier(SourceUnit) && IsPlainMove(AbilityTemplate);
}

function bool IsPlainMove(X2AbilityTemplate AbilityTemplate)
{
	return AbilityTemplate != none
		&& (AbilityTemplate.bSkipFireAction || AbilityTemplate.Hostility == eHostility_Movement || AbilityTemplate.Hostility == eHostility_Neutral);
}

// A soldier owned by this PC's player (ownership on). With ownership off every soldier is
// shared, and none counts as this PC's own.
function bool IsLocalOwnSoldier(XComGameState_Unit SourceUnit)
{
	local X2TC_CoopSession Session;
	local int OwnerValue;

	if (SourceUnit == none || SourceUnit.GetTeam() != eTeam_XCom)
	{
		return false;
	}
	Session = class'X2TC_CoopSession'.static.FindSession();
	if (Session == none || !Session.IsActive() || !Session.OwnershipOn())
	{
		return false;
	}
	OwnerValue = class'X2TC_CoopOwnership'.static.GetOwner(SourceUnit);
	if (Session.Role == eCoopRole_Host)
	{
		return OwnerValue != class'X2TC_CoopOwnership'.const.OWNER_GUEST;
	}
	return Session.Role == eCoopRole_Guest && OwnerValue == class'X2TC_CoopOwnership'.const.OWNER_GUEST;
}

// 1.0.7 smart follow: skip plain non-attack moves by the local player's own units (you
// already clicked the tile); follow partner moves, moving attacks, and visible enemies.
function bool ShouldSkipSmartCamera(XComGameState_Unit SourceUnit, X2AbilityTemplate AbilityTemplate)
{
	local X2TC_CoopSession Session;
	local bool bIsLocalOwnUnit, bIsPlainMove;
	local int OwnerValue;

	if (SourceUnit == none || SourceUnit.GetTeam() != eTeam_XCom)
	{
		return false; // follow enemies / Lost / Chosen
	}
	Session = class'X2TC_CoopSession'.static.FindSession();
	if (Session == none || !Session.IsActive())
	{
		return false;
	}
	if (!Session.OwnershipOn())
	{
		return false; // no owners: every soldier is shared, so follow them all
	}
	else
	{
		OwnerValue = class'X2TC_CoopOwnership'.static.GetOwner(SourceUnit);
		if (Session.Role == eCoopRole_Host)
		{
			bIsLocalOwnUnit = (OwnerValue != class'X2TC_CoopOwnership'.const.OWNER_GUEST);
		}
		else if (Session.Role == eCoopRole_Guest)
		{
			bIsLocalOwnUnit = (OwnerValue == class'X2TC_CoopOwnership'.const.OWNER_GUEST);
		}
	}
	if (!bIsLocalOwnUnit)
	{
		return false; // always follow partner's actions
	}
	// Skip plain moves (StandardMove / Grapple / Evac etc.), still follow moving melee/attacks.
	bIsPlainMove = AbilityTemplate != none
		&& (AbilityTemplate.bSkipFireAction || AbilityTemplate.Hostility == eHostility_Movement || AbilityTemplate.Hostility == eHostility_Neutral);
	return bIsPlainMove;
}

function WatchLog(string Text)
{
	if (LogLines < MAX_LOG_LINES)
	{
		LogLines++;
		if (class'X2TC_CoopFixes'.static.Verbose()) `log("Coop watcher:" @ Text, , 'X2TC');
	}
}

event Destroyed()
{
	RemoveAllReveals();
	super.Destroyed();
}

defaultproperties
{
	bHidden = true
}
