//---------------------------------------------------------------------------------------
//  X2TacticalCoop: X2TC_CoopRoomState
//
//  What it changes (1.0.15, co-op room R2): nothing on screen. It keeps, for this launch
//    only, what the co-op room needs across a map change:
//    - that the partner's co-op mission just ended (X2TC_CoopSession.LeaveAsGuest), so the
//      next main menu opens the room (X2TC_CoopMenuBar);
//    - the last address used with JOIN BY IP, for the room's REJOIN LAST HOST. It is never
//      logged or shown.
//    The values are config variables this class never saves (no SaveConfig or
//    StaticSaveConfig), as in X2TC_CoopFixes, so they last until the game closes.
//
//  Relies on (paths in Development\SrcOrig): nothing beyond Core\Classes\Object.uc.
//---------------------------------------------------------------------------------------

class X2TC_CoopRoomState extends Object config(X2TacticalCoopFixes);

var config bool bLandInRoom;     // the next main menu opens the room
var config string LandWhy;       // why (for the log)
var config string LastAddress;   // the last JOIN BY IP address (launch only)

static function SetLanding(string Why)
{
	default.bLandInRoom = true;
	default.LandWhy = Why;
	`log("Coop room: the next main menu opens the room (" $ Why $ ")", , 'X2TC');
}

// True once after SetLanding; clears the flag.
static function bool TakeLanding(out string Why)
{
	if (!default.bLandInRoom)
	{
		return false;
	}
	default.bLandInRoom = false;
	Why = default.LandWhy;
	default.LandWhy = "";
	return true;
}

static function SetLastAddress(string Address)
{
	default.LastAddress = Address;
}

static function string GetLastAddress()
{
	return default.LastAddress;
}

static function bool HasLastAddress()
{
	return default.LastAddress != "";
}
