// @check US-018 A hook that lands on an edge further away than its rope is long catches and its rope hangs in the air for its whole length, out of p1's reach, thrown and fired alike, and the long version landing there reaches the ground
// @tags acceptance acceptance-m04 US-018 ROPE-01 ROPE-02 THR-03 GUN-02
// @setups sp-cba
// @timeout 200
//
// US-018 criteria 1 to 4. M00's face, 18 m high: the short rope is 15 m. p1 throws from a block beside the
// face and fires from the ground; "Get on rope" is offered at the foot only where the rope reaches it.

private _m14 = call skd_lib_acceptance_m14;
[["agh_gunhook_short", "agh_gunhook_long"], ["agh_gun"]] call (_m14 get "begin");
private _top = call ((call skd_lib_acceptance_m00) get "scene");

{
    [_x select 0, {
        params ["_what", "_item", "_length", "_top"];
        private _m14 = call skd_lib_acceptance_m14;
        private _m17 = call skd_lib_acceptance_m17;
        private _g = _top - 18;
        private _before = call (_m14 get "ropes");
        private _aim = [100, 125.05, _top - 0.1];
        private _shot = if (_item find "gunhook" > 0) then {
            [[100, 104, _g]] call (_m17 get "standAt");
            ["p1", { [[_this select 0]] call ((call skd_lib_acceptance_m17) get "kit") }, [_item]] call skd_fnc_on;
            call (_m17 get "load");
            [_aim] call (_m17 get "fire")
        } else {
            private _block = (["p1", _aim, 180, 7, 1.5] call ((call skd_lib_acceptance_m01) get "stand")) select 1;
            private _s = ([_item, _aim] call (_m14 get "thrown")) select 0;
            if (!isNull _block) then { deleteVehicle _block };
            _s
        };
        ["the shot", _shot] call skd_fnc_evidence;
        private _a = [_before] call (_m14 get "newRope");
        private _r = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
        [_r select 0, "==", true, "the hook catches on the edge"] call skd_fnc_expect;
        private _end = ((_r select 1) select (count (_r select 1) - 1)) select 2;
        private _hangs = 0;
        for "_i" from 1 to (count (_r select 1) - 1) do { _hangs = _hangs + (((_r select 1) select _i) distance ((_r select 1) select (_i - 1))) };
        [abs (_hangs + (_r select 3) - _length), "<", 0.6, format ["the rope is %1 m long from the hook to its end", _length]] call skd_fnc_expect;
        ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 stands on the ground", 15] call skd_fnc_waitUntil;
        [[100, 123.6, _g]] call (_m17 get "standAt");
        [0.6] call ((call skd_lib_acceptance_m03) get "pass");
        if (_length < 18) then {
            [_end - _g, ">", 2, "the rope ends in the air"] call skd_fnc_expect;
            ["p1", { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", false, "p1 cannot get on it from the ground", 2] call skd_fnc_expectOn;
        } else {
            [_end - _g, "<", 0.6, "the long rope reaches the ground"] call skd_fnc_expect;
            ["p1", { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", true, "p1 can get on it", 3] call skd_fnc_expectOn;
        };
        call (_m14 get "clean");
    }, _x + [_top]] call skd_fnc_step;
} forEach [
    ["the short hook thrown", "agh_hook_short", 15],
    ["the long hook thrown", "agh_hook_long", 30],
    ["the short hook fired", "agh_gunhook_short", 15],
    ["the long hook fired", "agh_gunhook_long", 30]
];
