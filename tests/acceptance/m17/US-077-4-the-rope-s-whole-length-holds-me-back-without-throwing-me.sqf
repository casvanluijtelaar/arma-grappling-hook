// @check US-077-4 Tied on foot, the shooter who walks out the rope's whole length is held there as by a wall, without being thrown back, can still go any way that keeps within it, and stays tied
// @tags acceptance acceptance-m17 US-077 GUN-02 CLB-14 AUTH-06 M17-002
// @setups sp-cba
// @timeout 240
//
// US-077 criterion 4, GUN-02's hold and spec/04, section 1, "Length on foot": a shooter tied to
// the gun's rope is held at the rope's whole length, within 0.1 m. p1 is tied on foot to the
// short hook's rope (15 m) 10 m south of the 9 m face (the "wall" scene) and walks south, away
// from the wall, by the game's own movement for 12 s:
// 1. From its rope top (0.71 m out from the lip) to its hip, 1 m above its feet, it never gets
//    further than the rope's length and 0.1 m, and it is held there: in the last 3 s of the walk
//    that distance is within 0.1 m of the rope's length. It is never thrown back: between two
//    frames it never moves more than 0.1 m toward the wall, and it stays ON_FOOT.
// 2. Still at the limit it walks east, along the arc, for 3 s: it moves at least 1.5 m east,
//    its distance never more than the rope's length and 0.1 m, ON_FOOT.

private _m17 = call skd_lib_acceptance_m17;
(["agh_gunhook_short", 10] call (_m17 get "tied")) params ["_top", "_fy", "_g", "_a"];
private _len = ["server", { (_this select 0) getVariable ["agh_length", -1] }, [_a]] call skd_fnc_on;

["walking away p1 is held at the rope's whole length", {
    params ["_a", "_len"];
    private _m17 = call skd_lib_acceptance_m17;
    ([180, { false }, 12] call (_m17 get "walkUntil")) params ["", "_log"];
    private _r = ["p1", {
        params ["_a", "_log"];
        private _topR = [_a] call ((call skd_lib_acceptance_m17) get "ropeTop");
        private _d = _log apply { [_x select 0, ((_x select 1) vectorAdd [0, 0, 1]) distance _topR] };
        private _t1 = (_log select (count _log - 1)) select 0;
        private _late = (_d select { (_x select 0) >= _t1 - 3 }) apply { _x select 1 };
        private _back = 0;
        private _at = 1;
        // The wall is to the north, so a move toward it is a gain in y.
        for "_i" from 1 to (count _log - 1) do {
            private _b = (((_log select _i) select 1) select 1) - (((_log select (_i - 1)) select 1) select 1);
            if (_b > _back) then { _back = _b; _at = _i };
        };
        private _states = _log apply { _x select 2 };
        private _around = [];
        for "_i" from ((_at - 3) max 0) to ((_at + 3) min (count _log - 1)) do {
            _around pushBack [(_log select _i) select 0, (_log select _i) select 1, (_d select _i) select 1, (_log select _i) select 2];
        };
        [selectMax (_d apply { _x select 1 }), selectMin _late, selectMax _late, _back, _states arrayIntersect _states, (_log select (count _log - 1)) select 1, (_log select _at) select 0, (_log select 0) select 0, _around]
    }, [_a, _log]] call skd_fnc_on;
    ["walking away: [most hip-to-top m, least and most in the last 3 s, most moved toward the wall in a frame, climb states, feet at the end, time of that frame, time of the first frame, the frames around it as [time, feet, hip-to-top, state]]; the rope's length", [_r, _len]] call skd_fnc_evidence;
    [_r select 0, "<=", _len + 0.1, format ["p1 gets no further than the rope's length, %1 m, and 0.1 m", _len]] call skd_fnc_expect;
    [_r select 3, "<=", 0.1, "p1 is never thrown back toward the wall"] call skd_fnc_expect;
    [_r select 4, "==", ["ON_FOOT"], "p1 stays tied on foot"] call skd_fnc_expect;
    missionNamespace setVariable ["acc_m17_hold", _r];
}, [_a, _len]] call skd_fnc_step;

["at the limit p1 walks along the arc", {
    params ["_a", "_len"];
    private _m17 = call skd_lib_acceptance_m17;
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    ([90, { false }, 3] call (_m17 get "walkUntil")) params ["", "_log"];
    private _r = ["p1", {
        params ["_a", "_log"];
        private _topR = [_a] call ((call skd_lib_acceptance_m17) get "ropeTop");
        private _states = _log apply { _x select 2 };
        [selectMax (_log apply { ((_x select 1) vectorAdd [0, 0, 1]) distance _topR }), getPosASL player, _states arrayIntersect _states]
    }, [_a, _log]] call skd_fnc_on;
    ["along the arc: [most hip-to-top m, feet at the end, climb states]; feet before", [_r, _p0]] call skd_fnc_evidence;
    [((_r select 1) select 0) - (_p0 select 0), ">=", 1.5, "p1 walks east along the arc"] call skd_fnc_expect;
    [_r select 0, "<=", _len + 0.1, "p1 stays within the rope's length"] call skd_fnc_expect;
    [_r select 2, "==", ["ON_FOOT"], "p1 stays tied on foot"] call skd_fnc_expect;
}, [_a, _len]] call skd_fnc_step;

["p1 was held at the rope's whole length", {
    params ["_len"];
    private _r = missionNamespace getVariable ["acc_m17_hold", [0, 0, 0]];
    [abs ((_r select 1) - _len) <= 0.1 && { abs ((_r select 2) - _len) <= 0.1 }, "==", true, format ["p1 is held at the rope's whole length, %1 m, within 0.1 m", _len]] call skd_fnc_expect;
}, [_len]] call skd_fnc_step;
