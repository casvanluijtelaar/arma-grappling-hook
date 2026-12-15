// @check US-072 The drawn body of a climber, from the feet to the hands, stays off the face at rest, through a push off and through a walk of the wall
// @tags backend backend-m03 backend-climb US-072 CLB-14 M02-002
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-072 1 and CLB-14, finding M02-002. p1 gets on the long rope A from the foot of the stack's face and
// climbs to 6 m of rope above the hands. Each frame, p1's machine reads where the game draws p1's hands,
// feet, head, pelvis and chest (selectionPosition through modelToWorldVisualWorld) and how far each is out
// of the face, by a ray across the ground toward the face at that part's height that passes through the
// drawn rope the feet hold. At rest for 2 s, through a push off and its swing back, and through 2 s of
// walking the wall to the right and the swing back, no
// part comes closer to the face than 0.25 m, the keep-out of 0.3 m less what the pose's sway takes: the
// keep-out holds the drawn body, not only the unit's position.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
[{ if (!isNil "bk_bodyEh") then { removeMissionEventHandler ["EachFrame", bk_bodyEh]; bk_bodyEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["p1 gets on from the foot of the face and climbs to 6 m of rope above the hands", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above the hands"] call skd_fnc_expect;
}] call skd_fnc_step;

// The nearest any drawn part comes to the face over a stretch, per part: [part, metres out].
private _watch = {
    params ["_what", "_mode"];
    private _r = ["p1", {
        params ["_mode"];
        private _s = call skd_lib_backend_swing;
        bk_bodyMin = createHashMap;
        bk_bodyEh = addMissionEventHandler ["EachFrame", {
            if (isNil "agh_climb_hold") exitWith {};
            private _u = agh_climb_hold get "unit";
            private _out = agh_climb_hold get "out";
            {
                private _p = _u modelToWorldVisualWorld (_u selectionPosition _x);
                private _far = _p vectorAdd (_out vectorMultiply 3);
                private _hit = (lineIntersectsSurfaces [_far, _p vectorAdd (_out vectorMultiply -1), _u, objNull, true, 5, "GEOM", "VIEW"]) select { ((getModelInfo (_x select 2)) select 0) != "rope.p3d" };
                private _d = if (_hit isEqualTo []) then { 1 } else { (_p vectorDiff ((_hit select 0) select 0)) vectorDotProduct _out };
                bk_bodyMin set [_x, (bk_bodyMin getOrDefault [_x, 1]) min _d];
            } forEach ["lefthand", "righthand", "leftfoot", "rightfoot", "head", "pelvis", "spine3"];
        }];
        private _u = agh_climb_hold get "unit";
        switch (_mode) do {
            case "push": { [_u] call agh_fnc_pushOff };
            case "walk": {
                [_u, "right"] call agh_fnc_setSideInput;
                [2] call (_s get "waitGame");
                [_u, "none"] call agh_fnc_setSideInput;
            };
        };
        private _t = diag_tickTime;
        [[2, 1] select (_mode isNotEqualTo "rest")] call (_s get "waitGame");
        waitUntil { isNil "agh_climb_hold" || { agh_climb_hold get "atRest" } || { diag_tickTime - _t > 20 } };
        removeMissionEventHandler ["EachFrame", bk_bodyEh];
        bk_bodyEh = nil;
        private _min = 1;
        private _parts = [];
        { _parts pushBack [_x, _y call (_s get "r")]; _min = _min min _y } forEach bk_bodyMin;
        private _model = ["lefthand", "righthand", "leftfoot", "rightfoot", "pelvis"] apply { [_x, (_u selectionPosition _x) apply { _x call (_s get "r") }] };
        [_min call (_s get "r"), _parts, _model, (vectorDir _u) apply { _x call (_s get "r") }, (agh_climb_hold get "out") apply { _x call (_s get "r") }, animationState _u]
    }, [_mode], 60] call skd_fnc_on;
    [format ["%1: nearest to the face, and each part's nearest", _what], _r] call skd_fnc_evidence;
    [_r select 0, ">=", 0.25, format ["%1, every drawn part of p1 from its feet to its hands stays about 0.3 m off the face", _what]] call skd_fnc_expect;
};

["at rest for 2 s", { ["at rest", "rest"] call _watch }] call skd_fnc_step;
["through a push off and its swing back", { ["a push off", "push"] call _watch }] call skd_fnc_step;
["through 2 s of walking the wall to the right and the swing back", { ["a walk", "walk"] call _watch }] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
