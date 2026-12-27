// @check US-081-2 What the Workshop page tells a new player to do works as it says: a grappling hook thrown as a grenade at a roof's edge, get on its rope from the scroll menu, and the hook back in the inventory, from the rope's foot and from the top
// @tags acceptance acceptance-m06 US-081 DOC-03 RET-01 THR-01 CTL-01 CTL-02
// @setups sp-cba
// @timeout 120
//
// US-081 criterion 2: the description "says what the release does". This check reads no document: it
// does what tools/media/page/description.md told its reader on 2026-12-27, "How to start" and "Take
// your hook back". The rest of what the page says is held by the checks
// tests/acceptance/docs/m06-suite.md, "The Workshop page and the change note", names.
// 1. The hooks to throw show in the Arsenal, public, under a name that begins "Grappling hook",
//    and with one as its only throwable the game's throwable selection holds it.
// 2. Thrown at the edge of a flat roof (Land_i_Shop_01_V1_F) it catches. p1 stands at the rope's
//    foot, chooses "Get on rope" in the scroll menu and is on it.
// 3. Every key of the mod is in CBA's controls under "Grappling hooks", eight of them. The hint that
//    names them is the user's look (G7).
// 4. Off the rope again, p1 chooses "Retrieve rope" at its foot: the rope is down and the hook
//    thrown is in p1's inventory.
// 5. A rope p1 placed from a roof it retrieves standing at the top: the rope is down and the hook
//    placed is in p1's inventory.

private _m1 = call skd_lib_acceptance_m01;
private _m0 = call skd_lib_acceptance_m00;
call (_m1 get "cleanup");
["server", "agh_decided"] call skd_fnc_record;

private _n = ["p1", { ["agh_hook_short", "agh_hook_long"] apply { private _c = configFile >> "CfgMagazines" >> _x; [getNumber (_c >> "scope"), (getText (_c >> "displayName")) find "Grappling hook"] } }] call skd_fnc_on;
[_n, "==", [[2, 0], [2, 0]], "the hooks to throw are public and named Grappling hook"] call skd_fnc_expect;
["p1", { [["agh_hook_short"]] call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
["p1", { (currentThrowable player) param [0, ""] }, "==", "agh_hook_short", "the game's throwable selection holds the hook", 5] call skd_fnc_expectOn;

private _keys = ["p1", { ["agh_climbUp", "agh_climbDown", "agh_slide", "agh_letGo", "agh_climbOver", "agh_moveLeft", "agh_moveRight", "agh_pushOff"] select { isNil { ["Grappling hooks", _x] call CBA_fnc_getKeybind } } }] call skd_fnc_on;
[_keys, "==", [], "every key of the mod is under Grappling hooks in CBA's controls"] call skd_fnc_expect;

private _r = ["agh_hook_short", "Land_i_Shop_01_V1_F", 270, true, 0.5] call (_m1 get "catchAt");
_r params ["_anchor", "", "_lip", "", "_dec"];
["the throw at the roof's edge: the lip, the server's decision", [_lip, _dec]] call skd_fnc_evidence;
[isNull _anchor, "==", false, "the hook catches on the roof's edge and its rope hangs"] call skd_fnc_expect;

["p1 gets on the rope from the scroll menu and retrieves it at its foot", {
    params ["_anchor"];
    private _u = ["p1"] call skd_fnc_player;
    private _s = ["server", { params ["_a"]; [_a getVariable "agh_bottomASL", _a getVariable "agh_facing"] }, [_anchor]] call skd_fnc_on;
    _s params ["_b", "_f"];
    private _foot = [(_b select 0) + 0.6 * sin _f, (_b select 1) + 0.6 * cos _f];
    _foot pushBack (getTerrainHeightASL _foot);
    ["the rope's bottom, the way it faces, where p1 stands", [_b, _f, _foot]] call skd_fnc_evidence;
    ["p1", _foot, _f + 180] call skd_fnc_place;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands at the rope's foot", 10] call skd_fnc_waitUntil;
    ["p1", _u, "Get on rope", 10] call skd_fnc_useAction;
    ["p1", { [(player getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0), (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF"] }, "==", [true, true], "p1 is on the rope it threw", 10, [_anchor]] call skd_fnc_expectOn;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { call ((call skd_lib_acceptance_m00) get "landed") } }, "p1 is off the rope on the ground", 10] call skd_fnc_waitUntil;
    ["p1", _foot, _f + 180] call skd_fnc_place;
    [["p1", { { _x find "agh_" == 0 } count (magazines player) }] call skd_fnc_on, "==", 0, "p1 carries no hook"] call skd_fnc_expect;
    ["p1", _u, "Retrieve rope", 10] call skd_fnc_useAction;
    ["p1", { (magazines player) select { _x find "agh_" == 0 } }, "==", ["agh_hook_short"], "the hook thrown is in p1's inventory again", 5] call skd_fnc_expectOn;
    ["server", { count (allMissionObjects "agh_anchor") }, "==", 0, "the rope is down", 5] call skd_fnc_expectOn;
}, [_anchor]] call skd_fnc_step;

["p1 retrieves a rope it placed from the top", {
    private _m0 = call skd_lib_acceptance_m00;
    call (_m0 get "cleanup");
    private _top = call (_m0 get "scene");
    [_top] call (_m0 get "putUp");
    [["p1", { "agh_placed_long" in items player }] call skd_fnc_on, "==", false, "p1 has placed its hook"] call skd_fnc_expect;
    ["p1", ["p1"] call skd_fnc_player, "Retrieve rope", 10] call skd_fnc_useAction;
    ["p1", { "agh_placed_long" in items player }, "==", true, "the hook placed is in p1's inventory again", 5] call skd_fnc_expectOn;
    ["server", { count (allMissionObjects "agh_anchor") }, "==", 0, "the rope is down", 5] call skd_fnc_expectOn;
    [["p1", { (getPosASL player) select 2 }] call skd_fnc_on, ">", _top - 0.5, "p1 stands on the top still"] call skd_fnc_expect;
}] call skd_fnc_step;
