// @check US-072-1 Swinging back into the wall after a push off and after a wall walk, as p1's legs come up to the wall no boot goes into it
// @tags acceptance acceptance-m05 US-072 CLB-01 CLB-14 M05-002
// @setups sp-cba sp-cba-ace
// @timeout 150
//
// US-072 criterion 1: "I stop against it with my feet on it, with no part of me through it".
// acceptance/m02/US-072-1-swing-back-into-the-wall holds p1's drawn joints out of the face; a joint
// lies inside the boot, so this check reads the boots themselves. p1 hangs on M00's face with 6 m
// of rope above its hip. Each frame p1's machine casts rays along the face, 0.015, 0.02, 0.03,
// 0.04, 0.06 and 0.08 m inside it, 0.03 m apart from 0.12 m below p1's lowest foot or toe joint to
// 0.12 m above its highest, against p1's own body (its fire geometry, which moves with the drawn
// limbs), the two blocks of the wall ignored. The deepest that meets p1 is how far a boot is in the
// wall. At rest, where the soles may touch it by 0.01 m (docs/milestones/m05.md), none meets it;
// and none may through a push off and its swing back, and from the release of a walk far along the
// wall until p1 rests.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
[_top - 6 - 1.0] call (_acc get "holdAt");

private _wall = ["p1", {
    // The blocks of M00's face, which the rays pass over.
    acc_m05_wall = [];
    {
        private _h = lineIntersectsSurfaces [[100.4, 123.5, _x], [100.4, 126, _x], player, objNull, true, 1, "GEOM", "VIEW"];
        if (_h isNotEqualTo []) then { acc_m05_wall pushBackUnique ((_h select 0) select 2) };
    } forEach [((getPosASL player) select 2) + 0.5, 7];
    acc_m05_wall params [["_w1", objNull], ["_w2", objNull]];
    acc_m05_w1 = _w1;
    acc_m05_w2 = _w2;
    acc_m05_boots = [];
    acc_m05_bootsEh = addMissionEventHandler ["EachFrame", {
        if (count acc_m05_boots < 20000) then {
            private _j = ["leftfoot", "rightfoot", "lefttoebase", "righttoebase"] apply { player modelToWorldVisualWorld (player selectionPosition _x) };
            private _xs = _j apply { _x select 0 };
            private _zs = _j apply { _x select 2 };
            private _x0 = selectMin _xs - 0.4;
            private _x1 = selectMax _xs + 0.4;
            private _in = 0;
            {
                private _y = 124.75 + _x;
                private _hit = false;
                for "_z" from (selectMin _zs - 0.12) to (selectMax _zs + 0.12) step 0.03 do {
                    if (((lineIntersectsSurfaces [[_x0, _y, _z], [_x1, _y, _z], acc_m05_w1, acc_m05_w2, true, 5, "FIRE", "GEOM"]) findIf { (_x select 2) isEqualTo player }) >= 0) exitWith { _hit = true };
                };
                if (!_hit) exitWith {};
                _in = _x;
            } forEach [0.015, 0.02, 0.03, 0.04, 0.06, 0.08];
            acc_m05_boots pushBack [diag_tickTime, _in, animationState player, _j apply { 124.75 - (_x select 1) }];
        };
    }];
    count acc_m05_wall
}] call skd_fnc_on;
[{ if (!isNil "acc_m05_bootsEh") then { removeMissionEventHandler ["EachFrame", acc_m05_bootsEh]; acc_m05_bootsEh = nil } }, [], "p1"] call skd_fnc_cleanup;
[_wall, ">=", 1, "the face p1 hangs on is found"] call skd_fnc_expect;

// The same rays do meet p1's boots where there are any: 0.06 m out of the face, at rest.
private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
["p1", { diag_tickTime > (_this select 0) + 1 }, "1 s at rest", 5, [_t]] call skd_fnc_waitUntil;
private _seen = ["p1", {
    private _p = player modelToWorldVisualWorld (player selectionPosition "leftfoot");
    private _n = 0;
    for "_z" from ((_p select 2) - 0.12) to ((_p select 2) + 0.12) step 0.03 do {
        if (((lineIntersectsSurfaces [[(_p select 0) - 0.4, 124.69, _z], [(_p select 0) + 0.4, 124.69, _z], acc_m05_w1, acc_m05_w2, true, 5, "FIRE", "GEOM"]) findIf { (_x select 2) isEqualTo player }) >= 0) then { _n = _n + 1 };
    };
    _n
}] call skd_fnc_on;
[_seen, ">", 0, "rays 0.06 m out of the face meet p1's boots at rest"] call skd_fnc_expect;

// (body) The deepest a boot was in the wall since _t0, m.
private _judge = {
    params ["_what", "_t0"];
    private _r = ["p1", {
        params ["_t0"];
        private _most = [0, "", 0, []];
        private _over = 0;
        private _last = -1;
        private _n = 0;
        {
            _x params ["_t", "_in", "_state", "_out"];
            if (_t >= _t0) then {
                _n = _n + 1;
                if (_in > (_most select 0)) then { _most = [_in, _state, _t - _t0, _out] };
                if (_in > 0 && { _last >= 0 }) then { _over = _over + (_t - _last) };
                _last = _t;
            };
        } forEach acc_m05_boots;
        [_most, _over, _n]
    }, [_t0]] call skd_fnc_on;
    [format ["%1: [[the deepest a boot was in the wall m, state, s, [left foot, right foot, left toe, right toe joint out of the face m]], s spent in it, frames]", _what], _r] call skd_fnc_evidence;
    (_r select 0) select 0
};

["no boot goes into the wall", {
    params ["_judge", "_t"];
    private _acc = call skd_lib_acceptance_m02;
    private _rest = ["at rest", _t] call _judge;
    ([[], 4] call (_acc get "push")) params ["_t1"];
    private _push = ["after a push off", _t1] call _judge;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    private _t2 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 3 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 walks until gravity holds it", 40, [_t2]] call skd_fnc_waitUntil;
    private _t3 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 3 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 swings back and comes to rest", 35, [_t3]] call skd_fnc_waitUntil;
    private _walk = ["after a wall walk", _t3] call _judge;
    [_rest, "==", 0, "at rest no boot is in the wall by more than the soles touch it"] call skd_fnc_expect;
    [_push, "==", 0, "swinging back from a push off no boot goes into the wall"] call skd_fnc_expect;
    [_walk, "==", 0, "swinging back from a wall walk no boot goes into the wall"] call skd_fnc_expect;
}, [_judge, _t]] call skd_fnc_step;
