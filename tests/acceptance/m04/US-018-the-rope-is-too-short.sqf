// @check US-018 US-015 A hook that lands on an edge further away than its rope is long catches and its rope ends short of p1, out of p1's reach, thrown and fired alike, and the longer rope landing there reaches p1
// @tags acceptance acceptance-m04 acceptance-m07 US-018 US-015 ROPE-01 ROPE-02 THR-03 GUN-02
// @setups sp-cba
// @timeout 200
//
// US-018 criteria 1 to 4 and US-015 criterion 3. p1 throws from the ground 19 m from the edge of a block 1.9 m high, and
// "Retrieve rope" is offered where it stands only where the rope reaches back. It fires at M00's face, 18 m high, with
// the length the server sets for the gun's round at 15 m and at its 100 m, and "Get on rope" is offered at the foot only
// where the rope reaches it.

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");

// (body) The rope _a holds on an edge and is _length m long from the hook to its end, its coil among it.
private _whole = {
    params ["_a", "_length"];
    private _r = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
    [_r select 0, "==", true, "the hook catches on the edge"] call skd_fnc_expect;
    private _c = _r select 1;
    private _runs = 0;
    for "_i" from 1 to (count _c - 1) do { _runs = _runs + ((_c select _i) distance (_c select (_i - 1))) };
    [abs (_runs + (_r select 3) - _length), "<", 0.6, format ["the rope is %1 m long from the hook to its end", _length]] call skd_fnc_expect;
    _c select (count _c - 1)
};

private _g = getTerrainHeightASL [100, 122];
private _low = ["Land_VR_Block_04_F", [100, 130, _g - 7.1]] call ((call skd_lib_acceptance_m02) get "make");
{
    [_x select 0, {
        params ["_what", "_item", "_length", "_g", "_whole"];
        private _m14 = call skd_lib_acceptance_m14;
        private _from = [100, 105.7, getTerrainHeightASL [100, 105.7]];
        [_from] call ((call skd_lib_acceptance_m17) get "standAt");
        private _before = call (_m14 get "ropes");
        private _shot = [_item, [100, 125.05, _g + 1.9]] call (_m14 get "thrown");
        ["the throw", _shot] call skd_fnc_evidence;
        private _a = [_before] call (_m14 get "newRope");
        private _end = [_a, _length] call _whole;
        ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { (getPosASL player) distance (_this select 0) < 0.3 } }, "p1 stands where it threw from", 10, [_from]] call skd_fnc_waitUntil;
        [0.6] call ((call skd_lib_acceptance_m03) get "pass");
        if (_length < 19) then {
            [_end distance2D _from, ">", 3, "the rope ends short of p1"] call skd_fnc_expect;
            [_end select 1, "<", 124.75, "it runs back toward p1"] call skd_fnc_expect;
        };
        ["p1", { ["Retrieve rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", _length > 19, format ["whether the rope of %1 m reaches back to p1", _length], 3] call skd_fnc_expectOn;
        call (_m14 get "clean");
    }, _x + [_g, _whole]] call skd_fnc_step;
} forEach [["the hook of 15 m thrown", "agh_hook_short", 15], ["the hook of 30 m thrown", "agh_hook_long", 30]];
deleteVehicle _low;
["p1", { (nearestObjects [[100, 130, 0], ["Land_VR_Block_04_F"], 12]) isEqualTo [] }, "the low block is gone", 10] call skd_fnc_waitUntil;

private _top = call ((call skd_lib_acceptance_m00) get "scene");
{
    [format ["the gun's round with a rope of %1 m", _x], {
        params ["_length", "_top", "_whole"];
        private _m14 = call skd_lib_acceptance_m14;
        private _m17 = call skd_lib_acceptance_m17;
        private _g = _top - 18;
        ["agh_ropeLengthRound", _length] call ((call skd_lib_acceptance_m02) get "setting");
        [[100, 104, _g]] call (_m17 get "standAt");
        ["p1", { [["agh_gunhook_long"]] call ((call skd_lib_acceptance_m17) get "kit") }] call skd_fnc_on;
        call (_m17 get "load");
        private _before = call (_m14 get "ropes");
        ["the shot", [[100, 125.05, _top - 0.1]] call (_m17 get "fire")] call skd_fnc_evidence;
        private _a = [_before] call (_m14 get "newRope");
        private _end = ([_a, _length] call _whole) select 2;
        [[100, 123.6, _g]] call (_m17 get "standAt");
        [0.6] call ((call skd_lib_acceptance_m03) get "pass");
        if (_length < 18) then { [_end - _g, ">", 2, "the rope ends in the air"] call skd_fnc_expect } else { [_end - _g, "<", 0.6, "the rope reaches the ground"] call skd_fnc_expect };
        ["p1", { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", _length > 18, format ["whether p1 can get on the rope of %1 m from the ground", _length], 3] call skd_fnc_expectOn;
        call (_m14 get "clean");
    }, [_x, _top, _whole]] call skd_fnc_step;
} forEach [15, 100];
