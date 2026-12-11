//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopRoomBackdrop
//
//  What it changes (1.0.16; restyled 1.0.17, Kc: "as similar as possible to the new game
//    interface"): the co-op room's panel on the main menu: a see-through dark box with the
//    game's decorative border, like the Select Difficulty pop-up, with the menu scene still
//    visible around it (no full-screen darkening since 1.0.17). Compact (bTall=false) on a
//    room without a last mission; tall (bTall=true) when the last mission's panel
//    (X2TC_CoopLastMissionScreen) sits inside it. It is the bottom layer of the room; no
//    input of its own; X2TC_CoopRoom opens and closes it. Positions are in the 1920x1080
//    movie space, unanchored, the same space as the mission panel's Flash.
//
//  Relies on (paths in Development\SrcOrig):
//    XComGame\Classes\UIUtilities_Controls.uc (MC_X2Background L14)
//    XComGame\Classes\UIPanel.uc              (InitPanel, SetSize, SetPosition, SetAlpha L471)
//---------------------------------------------------------------------------------------

class X2TC_CoopRoomBackdrop extends UIScreen;

const PANEL_LEFT = 540;     // 840 wide, centred on 960
const PANEL_WIDTH = 840;
const COMPACT_TOP = 330;     // 1.0.18: no shield, so shorter
const COMPACT_HEIGHT = 300;
const TALL_TOP = 20;
const TALL_HEIGHT = 1040;
const BOX_ALPHA = 0.9;

var bool bTall;   // set by X2TC_CoopRoom.Open before the push
var UIPanel Box;

simulated function InitScreen(XComPlayerController InitController, UIMovie InitMovie, optional name InitName)
{
	super.InitScreen(InitController, InitMovie, InitName);

	Box = Spawn(class'UIPanel', self).InitPanel('X2TC_RoomBox', class'UIUtilities_Controls'.const.MC_X2Background);
	Box.SetPosition(PANEL_LEFT, bTall ? TALL_TOP : COMPACT_TOP);
	Box.SetSize(PANEL_WIDTH, bTall ? TALL_HEIGHT : COMPACT_HEIGHT);
	Box.SetAlpha(BOX_ALPHA);
}

defaultproperties
{
	InputState = eInputState_None;
	bHideOnLoseFocus = false;
}
