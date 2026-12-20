// @check US-077-6 Tied on foot, the shooter who gets into a vehicle or falls unconscious frees the rope at once, and the rope stays up
// @tags acceptance acceptance-m17 US-077 GUN-02 ROPE-05
// @setups sp-cba
// @timeout 240
//
// US-077 criterion 6 for a vehicle and for unconsciousness (the game's own, setUnconscious, as
// sp-cba has no ACE); dying is checked on a dedicated server only, as a singleplayer death ends
// the mission (tests/acceptance/docs/m04-suite.md). p1 is tied on foot to the short hook's rope
// 10 m south of the 9 m face (the "wall" scene):
// 1. It gets into a quad bike beside it as its driver (moveInDriver, as the game's Get in does):
//    within 1 s the server has the rope free, p1 is OFF, and the rope is still up. It gets out.
// 2. Tied again by a second shot, it
//    falls unconscious: within 1 s the rope is free and still up, p1 OFF.

private _m17 = call skd_lib_acceptance_m17;
(["agh_gunhook_short", 10] call (_m17 get "tied")) params ["_top", "_fy", "_g", "_a"];

["a vehicle frees the rope", {
    params ["_a", "_fy"];
    private _quad = ["B_Quadbike_01_F", [103, _fy - 10, getTerrainHeightASL [103, _fy - 10]], 0] call skd_fnc_create;
    ["p1", { !isNull (_this select 0) }, "p1 has the quad", 10, [_quad]] call skd_fnc_waitUntil;
    private _t = ["p1", { player moveInDriver (_this select 0); diag_tickTime }, [_quad]] call skd_fnc_on;
    private _freed = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 1, [_a]] call skd_fnc_tryWaitUntil;
    ["p1", { vehicle player isNotEqualTo player }, "p1 is in the quad", 5] call skd_fnc_waitUntil;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], vehicle player isNotEqualTo player] }] call skd_fnc_on;
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull]] }, [_a]] call skd_fnc_on;
    ["in the quad: p1 [climb state, in a vehicle]; the rope [up, holder]", [_r, _s]] call skd_fnc_evidence;
    [_freed, "==", true, "the rope is free within 1 s of p1 getting in"] call skd_fnc_expect;
    [_r select 0, "==", "OFF", "p1 is off the rope"] call skd_fnc_expect;
    [_s, "==", [true, objNull], "the rope stays up, free"] call skd_fnc_expect;
    ["p1", { moveOut player; true }] call skd_fnc_on;
    ["p1", { vehicle player isEqualTo player }, "p1 gets out", 5] call skd_fnc_waitUntil;
    deleteVehicle _quad;
}, [_a, _fy]] call skd_fnc_step;

["falling unconscious frees the rope", {
    params ["_top", "_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ([_top, _fy] call (_m17 get "catch")) params ["_b"];
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "ON_FOOT", "p1 is tied on foot again", 3] call skd_fnc_expectOn;
    [{ player setUnconscious false }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { player setUnconscious true; true }] call skd_fnc_on;
    private _freed = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 1, [_b]] call skd_fnc_tryWaitUntil;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], lifeState player] }] call skd_fnc_on;
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull]] }, [_b]] call skd_fnc_on;
    ["unconscious: p1 [climb state, life state]; the rope [up, holder]", [_r, _s]] call skd_fnc_evidence;
    [_freed, "==", true, "the rope is free within 1 s of p1 falling unconscious"] call skd_fnc_expect;
    [_r select 0, "==", "OFF", "p1 is off the rope"] call skd_fnc_expect;
    [_s, "==", [true, objNull], "the rope stays up, free"] call skd_fnc_expect;
    ["p1", { player setUnconscious false; true }] call skd_fnc_on;
}, [_top, _fy]] call skd_fnc_step;
