// @check US-048-1 Climbing up, down and sliding past sills in the face too shallow to stand on, p1's feet pass over them and p1 is on the rope in every frame
// @tags acceptance acceptance-m06 US-048 CLB-10 CLB-14
// @setups sp-cba
// @timeout 150
//
// US-048 criterion 1, "I climb past a ledge, a window sill or a roof overhang, when my feet touch
// it, then I stay on the rope", as CLB-10, CLB-14 and CLB-16 bound it: a surface with room under
// the feet takes the climber onto their feet (US-080), and a roof over the head stops the climb
// (US-072-5); "a sill or a step in the face too shallow to stand on they climb and slide past".
// Two rows of 1 m cubes sunk in M00's face under the rope, x 98 to 102, stick out of it 0.15 m
// with their tops 4 m above the ground and 0.3 m with their tops 7 m above it, less than the 0.4 m the
// ground under the feet goes on for (spec/04, section 1, "Ground under the feet"). p1 climbs from
// the foot past both until its feet are 10 m up, down past both to 2 m, up again and slides past
// both. Held: p1 passes each sill each time, in no frame off the rope; how near its feet came to
// each sill's top, the feet of its body as drawn, is in the evidence.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _g = _top - 18;
{
    _x params ["_out", "_h"];
    { ["Land_VR_Shape_01_cube_1m_F", [_x, 125.25 - _out, _g + _h - 1]] call ((call skd_lib_acceptance_m02) get "make") } forEach [98, 99, 100, 101, 102];
} forEach [[0.15, 4], [0.3, 7]];
[] call (_m3 get "getOnFoot");
["p1", { call ((call skd_lib_acceptance_m02) get "rested"); [player] call ((call skd_lib_acceptance_m02) get "limbs"); call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;

{
    _x params ["_what", "_h", "_how"];
    [_what, {
        params ["_what", "_z", "_how"];
        ["p1", { player setStamina 60; _this call ((call skd_lib_acceptance_m02) get "feetTo") }, [_z, _how]] call skd_fnc_on;
        ["p1", { isNil "acc_m02_goEh" }, format ["p1 comes to feet at %1 m ASL", _z], 40] call skd_fnc_waitUntil;
        private _r = ["p1", { [(getPosASL player) select 2, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
        [format ["%1: [feet m ASL, climb state], the goal", _what], [_r, _z]] call skd_fnc_evidence;
        [abs ((_r select 0) - _z), "<", 0.6, format ["p1 passes both sills (%1)", _what]] call skd_fnc_expect;
        [_r select 1, "!=", "OFF", format ["p1 is on the rope past them (%1)", _what]] call skd_fnc_expect;
    }, [_what, _g + _h, _how]] call skd_fnc_step;
} forEach [["up past the sills", 10, "up"], ["down past the sills", 2, "down"], ["up again", 10, "up"], ["sliding past the sills", 2, "slide"]];

private _r = ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
private _near = ["p1", {
    params ["_g"];
    removeMissionEventHandler ["EachFrame", acc_m02_limbsEh]; acc_m02_limbsEh = nil;
    [4, 7] apply {
        private _z = _g + _x;
        private _least = 1e9;
        { { if ((_x select 0) in ["leftfoot", "rightfoot"]) then { _least = _least min ((abs (((_x select 1) select 2) - _z)) + (0 max ((124.75 - ([0.15, 0.3] select (_z > _g + 5))) - ((_x select 1) select 1)))) } } forEach (_x select 1) } forEach acc_m02_limbs;
        _least
    }
}, [_g]] call skd_fnc_on;
["[frames, frames off the rope, states, feet at the start, lowest, highest, last, long frames]; how near a foot came to each sill's top, m up plus m out", [_r, _near]] call skd_fnc_evidence;
[_r select 1, "==", 0, "p1 is on the rope in every frame"] call skd_fnc_expect;
[selectMax _near, "<", 0.3, "p1's feet pass at each sill"] call skd_fnc_expect;
