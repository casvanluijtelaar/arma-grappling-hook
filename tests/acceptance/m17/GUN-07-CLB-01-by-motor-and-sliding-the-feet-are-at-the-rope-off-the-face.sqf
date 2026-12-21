// @check GUN-07 Climbing by motor up and down, and sliding, on the wall, the climber's feet are at the rope below the hip and off the face; holding still between, they are on the wall
// @tags acceptance acceptance-m17 GUN-07 CLB-01 CLB-03 US-003 M17-017
// @setups sp-cba
// @timeout 150
//
// GUN-07: climbing by motor "plays a pose of its own, on the wall and off it alike ... sat in the
// harness under the rope, the knees bent and the lower legs hanging, the feet together either side
// of the rope below the seat and off the face"; CLB-01: a slide, "on the wall and off it alike, is
// a fast-roper's slide ... the legs together below the hip and the rope running between the boots,
// which press it from both sides, off the face"; CLB-03: with a wall to stand on the feet stay on
// it "while they hold still and in every move but a slide and a climb by motor, whose legs are at
// the rope"; US-003 criterion 2. The contract gives these poses no bar in centimetres, so the
// check reads them as tests/acceptance/docs/m17-suite.md, "The legs at the rope", says: each foot's
// drawn joint (selectionPosition of leftfoot and rightfoot, as M02 and M05 read the feet) lies
// below the hip, more than 0.3 m out from the face, beyond the 0.3 m within which M05 reads a foot
// on the wall, and nearer the rope, the line agh_fnc_ropePose gives at the foot's height, than the
// face. p1, with the gun in hand, hangs on the long placed rope of M00's 18 m face, facing it:
// 1. at rest with 7 m of rope above its hip, its feet are on the wall (M05's reading);
// 2. climbing down by motor 2.5 s, from 0.5 s after it begins, in every frame, its feet are at the
//    rope off the face; then at rest, on the wall again;
// 3. climbing up by motor 2.5 s, the same;
// 4. sliding 1.2 s, from 0.5 s after it begins, the same; then at rest, on the wall again.

private _m17 = call skd_lib_acceptance_m17;
([[], false] call (_m17 get "placed")) params ["_top", "_a"];
[_top - 7 - 1] call ((call skd_lib_acceptance_m02) get "holdAt");

// (body) The feet now, as [out from the face, m] of each, checked as on the wall.
private _onWall = {
    params ["_what"];
    private _f = ["p1", { ["leftfoot", "rightfoot"] apply { 124.75 - ((player modelToWorldVisualWorld (player selectionPosition _x)) select 1) } }] call skd_fnc_on;
    [format ["holding still %1: the feet out from the face, m [left, right]", _what], _f] call skd_fnc_evidence;
    [(_f findIf { _x > 0.3 || { _x < -0.02 } }), "==", -1, format ["holding still %1, p1's feet are on the wall", _what]] call skd_fnc_expect;
};

// (body) p1 moves with the input _how for _secs s with the gun in hand, and each frame from 0.5 s
// after it went into _state the feet are read against the rope and the face.
private _move = {
    params ["_how", "_state", "_secs", "_a"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, format ["p1 is at rest before %1", _how], 20] call skd_fnc_waitUntil;
    ["p1", {
        params ["_how", "_state", "_a"];
        acc_m17_feet = [];
        acc_m17_feetArgs = [_state, _a, -1];
        if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh] };
        acc_m17_watchEh = addMissionEventHandler ["EachFrame", {
            acc_m17_feetArgs params ["_state", "_a", "_t0"];
            private _s = player getVariable ["agh_climbState", "OFF"];
            if (_s isNotEqualTo _state) exitWith {};
            if (_t0 < 0) then { acc_m17_feetArgs set [2, diag_tickTime]; _t0 = diag_tickTime };
            if (diag_tickTime < _t0 + 0.5 || { count acc_m17_feet > 2000 }) exitWith {};
            private _pose = [_a] call agh_fnc_ropePose;
            private _hip = ((getPosASLVisual player) select 2) + 1;
            private _row = [diag_tickTime - _t0, animationState player, _hip];
            {
                private _j = player modelToWorldVisualWorld (player selectionPosition _x);
                private _z = _j select 2;
                // The rope at the foot's height: the drawn rope's point there, between the two
                // points around it, or its lowest point below them all.
                private _at = _pose select (count _pose - 1);
                for "_i" from 1 to (count _pose - 1) do {
                    private _p = _pose select (_i - 1);
                    private _q = _pose select _i;
                    if ((_p select 2) >= _z && { (_q select 2) <= _z } && { (_p select 2) > (_q select 2) }) exitWith {
                        _at = _p vectorAdd ((_q vectorDiff _p) vectorMultiply (((_p select 2) - _z) / ((_p select 2) - (_q select 2))));
                    };
                };
                _row pushBack [124.75 - (_j select 1), _j distance2D _at, _hip - _z];
            } forEach ["leftfoot", "rightfoot"];
            acc_m17_feet pushBack _row;
        }];
        [player, _how] call agh_fnc_setClimbInput;
        true
    }, [_how, _state, _a]] call skd_fnc_on;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["p1 is %1", _state], 3] call skd_fnc_expectOn;
    ["p1", { (acc_m17_feetArgs select 2) > 0 && { diag_tickTime > (acc_m17_feetArgs select 2) + (_this select 0) } }, format ["p1 %1 for %2 s", _state, _secs], _secs + 5, [_secs]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        [player, "none"] call agh_fnc_setClimbInput;
        removeMissionEventHandler ["EachFrame", acc_m17_watchEh]; acc_m17_watchEh = nil;
        // Each foot: off the face beyond 0.3 m, nearer the rope than the face, below the hip.
        private _bad = acc_m17_feet select { private _r = _x; ([_r select 3, _r select 4] findIf { (_x select 0) <= 0.3 || { (_x select 1) >= (_x select 0) } || { (_x select 2) <= 0 } }) >= 0 };
        private _feet = [];
        { _feet append [_x select 3, _x select 4] } forEach acc_m17_feet;
        private _st = acc_m17_feet apply { _x select 1 };
        [count acc_m17_feet, count _bad, _bad select [0, 5], if (_feet isEqualTo []) then { [] } else { [selectMin (_feet apply { _x select 0 }), selectMax (_feet apply { _x select 1 }), selectMin (_feet apply { _x select 2 })] }, _st arrayIntersect _st]
    }] call skd_fnc_on;
    [format ["%1: [frames read, frames with a foot not at the rope off the face, the first five of them [s, state, hip ASL, [out, to the rope, under the hip] left, right], [least out from the face, most from the rope, least under the hip], states]", _how], _r] call skd_fnc_evidence;
    [_r select 0, ">", 10, format ["the feet are read in more than ten frames of %1", _state]] call skd_fnc_expect;
    [_r select 1, "==", 0, format ["%1, in every frame p1's feet are below the hip, more than 0.3 m off the face and nearer the rope than the face", _how]] call skd_fnc_expect;
};

["at rest, the feet on the wall", { ["at first"] call (_this select 0) }, [_onWall]] call skd_fnc_step;
["climbing down by motor", {
    params ["_move", "_onWall", "_a"];
    ["down", "CLIMBING_DOWN", 2.5, _a] call _move;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["after the climb down"] call _onWall;
}, [_move, _onWall, _a]] call skd_fnc_step;
["climbing up by motor", {
    params ["_move", "_onWall", "_a"];
    ["up", "CLIMBING_UP", 2.5, _a] call _move;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["after the climb up"] call _onWall;
}, [_move, _onWall, _a]] call skd_fnc_step;
["sliding", {
    params ["_move", "_onWall", "_a"];
    ["slide", "SLIDING", 1.2, _a] call _move;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["after the slide"] call _onWall;
}, [_move, _onWall, _a]] call skd_fnc_step;
