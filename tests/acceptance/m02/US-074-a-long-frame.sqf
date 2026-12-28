// @check US-074 When p1's game holds a frame half a second in a climb, a slide and a swing, p1 moves no further in it than a short frame takes it, goes on as before and stays on the rope
// @tags acceptance acceptance-m02 US-074 CLB-14 PERF-03
// @setups sp-cba
// @timeout 120
//
// US-074 criteria 1 and 3. The fastest of the three, a slide, moves 3 m a second, 0.15 m in the 0.05 s a long
// frame counts as (spec/04, section 1, "The climber's swing").

private _m2 = call skd_lib_acceptance_m02;
[] call ((call skd_lib_acceptance_m14) get "begin");
(call (_m2 get "onRope")) params ["_top"];

{
    [format ["a half-second frame in a %1", _x select 0], {
        params ["_what", "_key", "_held", "_most", "_top"];
        private _m14 = call skd_lib_acceptance_m14;
        [_top - 7] call ((call skd_lib_acceptance_m02) get "holdAt");
        private _t = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
        if (_held) then { ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey } else { ["p1", "Grappling hooks", _key] call skd_fnc_pressKey };
        ["p1", {
            acc_m02_hitchAt = diag_tickTime + 0.4;
            addMissionEventHandler ["EachFrame", {
                if (diag_tickTime < acc_m02_hitchAt) exitWith {};
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                private _t = diag_tickTime;
                for "_i" from 0 to 1e9 do { if (diag_tickTime - _t >= 0.5) exitWith {} };
            }];
            true
        }] call skd_fnc_on;
        [1.5] call ((call skd_lib_acceptance_m03) get "pass");
        if (_held) then { ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey };
        private _r = ["p1", {
            private _rows = [_this select 0] call ((call skd_lib_acceptance_m02) get "since");
            private _i = 1;
            for "_k" from 1 to (count _rows - 1) do { if (((_rows select _k) select 0) - ((_rows select (_k - 1)) select 0) > ((_rows select _i) select 0) - ((_rows select (_i - 1)) select 0)) then { _i = _k } };
            private _a = _rows select (_i - 1);
            private _b = _rows select _i;
            private _c = _rows select ((_i + 10) min (count _rows - 1));
            [(_b select 0) - (_a select 0), (_b select 2) distance (_a select 2), (_c select 2) distance (_b select 2)]
        }, [_t]] call skd_fnc_on;
        ["[the long frame s, m moved in it, m moved in the ten after it]", _r] call skd_fnc_evidence;
        [_r select 0, ">=", 0.45, "one frame took half a second"] call skd_fnc_expect;
        [_r select 1, "<=", _most, format ["p1 is not flung in it (%1)", _what]] call skd_fnc_expect;
        [_r select 2, ">", 0.01, format ["p1 goes on after it (%1)", _what]] call skd_fnc_expect;
        [_t, _what] call (_m14 get "stayedOn");
        call (_m14 get "rest");
    }, _x + [_top]] call skd_fnc_step;
} forEach [["climb", "agh_climbUp", true, 0.1], ["slide", "agh_slide", true, 0.3], ["swing", "agh_pushOff", false, 0.3]];
