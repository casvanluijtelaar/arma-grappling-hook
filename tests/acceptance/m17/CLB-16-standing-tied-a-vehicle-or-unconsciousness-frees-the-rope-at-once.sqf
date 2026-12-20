// @check CLB-16 Standing tied on a ledge, the climber who gets into a vehicle or falls unconscious frees the rope within a second, and the rope stays up
// @tags acceptance acceptance-m17 CLB-16 CLB-05 US-079 M17-012
// @setups sp-cba
// @timeout 240
//
// CLB-16's holder on foot, freed as docs/climbing.md, "On foot", says ("A vehicle,
// unconsciousness, death, a disconnect and letting go end the hold, and the server frees the
// rope, which stays up", PR-09, MP-02), within spec/04, section 1, "The grapple gun as a check
// times it": "a hold on foot (CLB-16) that ends, ends on the server within 1 s". Unconsciousness
// is the game's own, setUnconscious, as sp-cba has no ACE; dying is checked on a dedicated server
// only, as a singleplayer death ends the mission (tests/acceptance/docs/m04-suite.md); letting go
// is US-079-1's. p1 stands tied on the ledge of US-079 (M00's 18 m face, the ledge 8 m up, lib
// "ledge"):
// 1. It gets into a quad bike on the ground as its driver (moveInDriver, as the game's Get in
//    does): within 1 s the server has the rope free, p1 is OFF, and the rope is still up.
// 2. Back on the ledge, tied again by climbing down onto it from the top, it falls unconscious:
//    within 1 s the rope is free and still up, p1 OFF.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["a vehicle frees the rope", {
    params ["_a", "_g"];
    private _quad = ["B_Quadbike_01_F", [106, 110, getTerrainHeightASL [106, 110]], 0] call skd_fnc_create;
    ["p1", { !isNull (_this select 0) }, "p1 has the quad", 10, [_quad]] call skd_fnc_waitUntil;
    ["p1", { player moveInDriver (_this select 0); true }, [_quad]] call skd_fnc_on;
    private _freed = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 1, [_a]] call skd_fnc_tryWaitUntil;
    ["p1", { vehicle player isNotEqualTo player }, "p1 is in the quad", 5] call skd_fnc_waitUntil;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], vehicle player isNotEqualTo player] }] call skd_fnc_on;
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_onFoot", false]] }, [_a]] call skd_fnc_on;
    ["in the quad: p1 [climb state, in a vehicle]; the rope [up, holder, on foot]", [_r, _s]] call skd_fnc_evidence;
    [_freed, "==", true, "the rope is free within 1 s of p1 getting in"] call skd_fnc_expect;
    [_r select 0, "==", "OFF", "p1 is off the rope"] call skd_fnc_expect;
    [_s, "==", [true, objNull, false], "the rope stays up, free"] call skd_fnc_expect;
    ["p1", { moveOut player; true }] call skd_fnc_on;
    ["p1", { vehicle player isEqualTo player }, "p1 gets out", 5] call skd_fnc_waitUntil;
    deleteVehicle _quad;
}, [_a, _g]] call skd_fnc_step;

["falling unconscious frees the rope", {
    params ["_top", "_g", "_a"];
    private _m17 = call skd_lib_acceptance_m17;
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    private _d = [_g + 6] call (_m17 get "downTo");
    ["climbed down onto the ledge again: [climb state, feet, climb states seen]", _d] call skd_fnc_evidence;
    [_d select 0, "==", "ON_FOOT", "p1 stands tied on the ledge again (the check's staging)"] call skd_fnc_expect;
    [{ player setUnconscious false }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { player setUnconscious true; true }] call skd_fnc_on;
    private _freed = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 1, [_a]] call skd_fnc_tryWaitUntil;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], lifeState player] }] call skd_fnc_on;
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_onFoot", false]] }, [_a]] call skd_fnc_on;
    ["unconscious: p1 [climb state, life state]; the rope [up, holder, on foot]", [_r, _s]] call skd_fnc_evidence;
    [_freed, "==", true, "the rope is free within 1 s of p1 falling unconscious"] call skd_fnc_expect;
    [_r select 0, "==", "OFF", "p1 is off the rope"] call skd_fnc_expect;
    [_s, "==", [true, objNull, false], "the rope stays up, free"] call skd_fnc_expect;
    ["p1", { player setUnconscious false; true }] call skd_fnc_on;
}, [_top, _g, _a]] call skd_fnc_step;
