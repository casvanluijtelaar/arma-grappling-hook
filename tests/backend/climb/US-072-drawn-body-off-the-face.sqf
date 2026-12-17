// @check US-072 The drawn body of a climber never enters the face, at rest with the feet on it, through a push off and through a walk of the wall
// @tags backend backend-m03 backend-climb US-072 CLB-14 M02-002
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-072 1 and CLB-14, finding M02-002. p1 gets on the long rope A from the foot of the stack's face and
// climbs to 6 m of rope above the hip. Each frame, p1's machine reads how far every joint of the drawn body from
// the toes to the head, less what the body reaches round it, is off the face (bodyRoom,
// tests/_lib/backend_weapons.sqf). At rest for 2 s the feet are on the face, the
// nearest joint within 8 cm, and none is more than 2 cm in it, the depth of a boot's tread. Climbing, through a
// push off and its swing back, and through 2 s of walking the wall to the right and the swing back, none is more
// than 5 cm in it: a boot passes 2 to 4 cm in for about 0.1 s as the legs come up to the wall from hanging.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
[{ if (!isNil "bk_bodyEh") then { removeMissionEventHandler ["EachFrame", bk_bodyEh]; bk_bodyEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["p1 gets on from the foot of the face and climbs to 6 m of rope above the hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above the hip"] call skd_fnc_expect;
}] call skd_fnc_step;

// The nearest the drawn body comes to the face over a stretch, and the joint and state it did in.
private _watch = {
    params ["_what", "_mode"];
    private _r = ["p1", {
        params ["_mode"];
        private _s = call skd_lib_backend_swing;
        bk_bodyMin = [9, "", ""];
        bk_bodyEh = addMissionEventHandler ["EachFrame", {
            if (isNil "agh_climb_hold") exitWith {};
            private _u = agh_climb_hold get "unit";
            private _room = [_u] call (call skd_lib_backend_weapons get "bodyRoom");
            if (_room select 0 < bk_bodyMin select 0) then { bk_bodyMin = _room + [animationState _u] };
        }];
        private _u = agh_climb_hold get "unit";
        switch (_mode) do {
            case "push": { [_u] call agh_fnc_pushOff };
            case "climb": { [_u, 4] call (_s get "toLen"); [_u, 6] call (_s get "toLen") };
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
        [(bk_bodyMin select 0) call (_s get "r"), bk_bodyMin select 1, bk_bodyMin select 2, animationState _u]
    }, [_mode], 60] call skd_fnc_on;
    [format ["%1: least metres off the face, joint, state then, state at the end", _what], _r] call skd_fnc_evidence;
    [_r select 0, ">=", [-0.05, -0.02] select (_mode isEqualTo "rest"), format ["%1, no drawn part of p1 is in the face", _what]] call skd_fnc_expect;
    if (_mode isEqualTo "rest") then { [_r select 0, "<=", 0.08, "at rest p1's feet are on the face"] call skd_fnc_expect };
};

["at rest for 2 s", { ["at rest", "rest"] call _watch }] call skd_fnc_step;
["climbing up 2 m and down 2 m", { ["climbing", "climb"] call _watch }] call skd_fnc_step;
["through a push off and its swing back", { ["a push off", "push"] call _watch }] call skd_fnc_step;
["through 2 s of walking the wall to the right and the swing back", { ["a walk", "walk"] call _watch }] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
