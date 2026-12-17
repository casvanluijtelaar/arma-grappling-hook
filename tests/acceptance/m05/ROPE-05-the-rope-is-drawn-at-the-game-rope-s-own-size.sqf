// @check ROPE-05 From near and from far away p1's machine draws a rope with the game's own rope segment model at its own size, never scaled up
// @tags acceptance acceptance-m05 ROPE-05 US-011 US-013
// @setups sp-cba sp-cba-ace
// @timeout 60
//
// ROPE-05, US-011 criterion 3: a rope is drawn at the thickness of the game's own rope at every
// distance, with the game's own rope segment model at its own size, and never thicker to show from
// farther away. The long rope hangs down M00's face. With p1 at 8 m, 60 m and 450 m from it, each
// after p1's machine has had 2 s there, the objects p1's machine draws the rope with, the simple
// objects within 3 m of the rope's line across the ground whose model is a rope's, are at least 50,
// each of them the game's \A3\Data_F\proxies\Rope\rope.p3d (docs/placed-rope.md, "The objects"),
// and each at scale 1 within 1 % (getObjectScale). How thick and from how near the rope shows is the
// user's look in G7.

private _m0 = call skd_lib_acceptance_m00;
call (_m0 get "cleanup");
private _top = call (_m0 get "scene");
private _anchor = [_top] call (_m0 get "putUp");

{
    _x params ["_what", "_at"];
    [format ["seen from %1", _what], {
        params ["_what", "_at"];
        ["p1", [_at select 0, _at select 1, getTerrainHeightASL _at], 0] call skd_fnc_place;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s pass", 6, [_t]] call skd_fnc_waitUntil;
        private _r = ["p1", {
            private _segs = (allSimpleObjects []) select { (_x distance2D [100, 124.2]) < 3 && { "rope" in toLower ((getModelInfo _x) select 1) } };
            private _models = [];
            { _models pushBackUnique toLower ((getModelInfo _x) select 1) } forEach _segs;
            private _scales = _segs apply { getObjectScale _x };
            [count _segs, _models, if (_segs isEqualTo []) then { [0, 0] } else { [selectMin _scales, selectMax _scales] }, player distance2D [100, 124.2]]
        }] call skd_fnc_on;
        [format ["from %1: [segments, models, [least, most scale], p1 from the rope m]", _what], _r] call skd_fnc_evidence;
        [_r select 0, ">=", 50, format ["from %1 p1's machine draws the rope in segments", _what]] call skd_fnc_expect;
        [(_r select 1) findIf { !("data_f\proxies\rope\rope.p3d" in _x) }, "==", -1, format ["from %1 every segment is the game's own rope model", _what]] call skd_fnc_expect;
        [((_r select 2) select 0) >= 0.99 && { ((_r select 2) select 1) <= 1.01 }, "==", true, format ["from %1 every segment is drawn at its own size, scales %2", _what, _r select 2]] call skd_fnc_expect;
    }, [_what, _at]] call skd_fnc_step;
} forEach [["8 m", [100, 116]], ["60 m", [100, 64]], ["450 m", [550, 124]]];
call (_m0 get "takeDown");
