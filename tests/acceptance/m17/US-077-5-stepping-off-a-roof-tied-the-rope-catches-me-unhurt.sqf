// @check US-077-5 Tied on foot, the shooter who steps off a roof and falls further than the rope's slack is caught by it, hangs at its end unhurt and can climb or let go; one whose fall reaches the ground first lands as without a rope and stays tied
// @tags acceptance acceptance-m17 US-077 GUN-02 CLB-14 CLB-05 FB-03
// @setups sp-cba
// @timeout 300
//
// US-077 criterion 5, GUN-02's "a fall caught" and spec/04, section 1, "Length on foot": once the
// rope is taut and the holder falls faster than 2 m/s or has been off the ground 0.25 s, they are
// within a frame on the rope, HOLDING or AT_END, and take no damage.
// 1. Across an 11 m gap from M00's 18 m face, p1 stands on a 9 m roof (a VR block at [100, 108.5],
//    its north face y = 113.75) at y = 113, fires the short hook at the face 0.3 m below the lip
//    and, tied, walks north off the roof: it goes onto the rope (HOLDING or AT_END) before its
//    feet are 3 m under the roof, never touches the ground, comes to rest on the rope within 20 s
//    and has taken no damage. It climbs up by motor 1 s (CLIMBING_UP) and lets go.
// 2. The roof sunk to 2.5 m above the ground, p1 fires the long hook from y = 113 at the face and
//    walks off: it lands on the ground, is ON_FOOT still 1 s after, its damage as a 2.5 m fall
//    without a rope leaves it, under 0.1.

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short", "agh_gunhook_long"]] call (_m17 get "begin");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
private _g = _top - 18;
private _fy = 124.75;

["a fall the rope catches", {
    params ["_top", "_g", "_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    private _roof = ["Land_VR_Block_04_F", [100, 108.5, _g]] call ((call skd_lib_acceptance_m02) get "make");
    missionNamespace setVariable ["acc_m17_roof", _roof];
    ["p1", { { if (_x isEqualTo "agh_gunhook_long") then { player removeMagazine _x } } forEach (magazines player); true }] call skd_fnc_on;
    [[100, 113, _g + 9], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ([_top, _fy] call (_m17 get "catch")) params ["_a"];
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "ON_FOOT", "p1 is tied on foot on the roof (the check's staging)", 3] call skd_fnc_expectOn;
    ["p1", { player setDamage 0; call ((call skd_lib_acceptance_m02) get "log"); true }] call skd_fnc_on;
    private _w = [0, { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] || { ((getPosASL player) select 2) < (_this select 0) - 3 } }, 10, [_g + 9]] call (_m17 get "walkUntil");
    private _at = ["p1", { [player getVariable ["agh_climbState", "OFF"], getPosASL player] }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest on the rope", 20] call skd_fnc_tryWaitUntil;
    private _r = ["p1", {
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _lowest = selectMin (acc_m02_log apply { ((_x select 2) select 2) - getTerrainHeightASL (_x select 2) });
        [player getVariable ["agh_climbState", "OFF"], damage player, getPosASL player, _lowest]
    }] call skd_fnc_on;
    ["the fall: [climb state, feet] when caught or 3 m down; at rest [climb state, damage, feet, lowest feet over the ground]", [_at, _r]] call skd_fnc_evidence;
    [(_at select 0) in ["HOLDING", "AT_END"], "==", true, "the rope catches p1 before it falls 3 m"] call skd_fnc_expect;
    [_r select 0, "in", ["HOLDING", "AT_END"], "p1 hangs on the rope"] call skd_fnc_expect;
    [_r select 3, ">", 0.3, "p1 never reaches the ground"] call skd_fnc_expect;
    [_r select 1, "==", 0, "p1 is unhurt"] call skd_fnc_expect;
    private _up = ["agh_climbUp", 1, ["CLIMBING_UP"]] call (_m17 get "climb");
    ["climbing up after the catch: [rate, states, stamina]", _up] call skd_fnc_evidence;
    ["CLIMBING_UP" in (_up select 1) || { ((_up select 0) select 3) > 0 }, "==", true, "p1 climbs up the rope after the catch"] call skd_fnc_expect;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 lets go", 3] call skd_fnc_waitUntil;
    // The first rope stays up, free; the second shot puts up another.
}, [_top, _g, _fy]] call skd_fnc_step;

["a fall that reaches the ground first", {
    params ["_top", "_g", "_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    deleteVehicle (missionNamespace getVariable ["acc_m17_roof", objNull]);
    ["Land_VR_Block_04_F", [100, 108.5, _g - 6.5]] call ((call skd_lib_acceptance_m02) get "make");
    ["p1", { player addMagazine "agh_gunhook_long"; { if (_x isEqualTo "agh_gunhook_short") then { player removeMagazine _x } } forEach (magazines player); true }] call skd_fnc_on;
    [[100, 113, _g + 2.5], 0] call (_m17 get "standAt");
    private _in = call (_m17 get "load");
    [_in, "==", ["agh_gunhook_long"], "the gun holds the long hook"] call skd_fnc_expect;
    ([_top, _fy] call (_m17 get "catch")) params ["_a"];
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "ON_FOOT", "p1 is tied on foot on the low roof (the check's staging)", 3] call skd_fnc_expectOn;
    ["p1", { player setDamage 0; true }] call skd_fnc_on;
    [0, { ((getPosASL player) select 2) < (_this select 0) - 1.5 }, 10, [_g + 2.5]] call (_m17 get "walkUntil");
    ["p1", { isTouchingGround player && { ((getPosASL player) select 2) < (_this select 0) + 0.3 } }, "p1 lands on the ground", 5, [_g]] call skd_fnc_waitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], damage player, getPosASL player] }] call skd_fnc_on;
    ["landed: [climb state, damage, feet]", _r] call skd_fnc_evidence;
    [_r select 0, "==", "ON_FOOT", "p1 stays tied on foot after landing"] call skd_fnc_expect;
    [_r select 1, "<", 0.1, "p1 lands a 2.5 m fall as without a rope"] call skd_fnc_expect;
}, [_top, _g, _fy]] call skd_fnc_step;
