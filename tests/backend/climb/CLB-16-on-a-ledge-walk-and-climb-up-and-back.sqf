// @check CLB-16 A climber standing tied on a ledge walks along it held back on their feet, and climbing up off it and back down stands them on it again
// @tags backend backend-m17 backend-climb CLB-16 US-079 M17-003 M17-004
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-16 and US-079 (docs/climbing.md, "Ground under the feet"), findings M17-003 and M17-004. A ledge of three 1 m
// cubes sticks out of the stack's face 8 m above the ground, under the long rope A, its front 0.09 m past the line the
// climber hangs on. p1 slides down from the top onto it and stands, ON_FOOT, its feet inside that front edge, where the
// ground was found, not where the hang was drawn out from the face. Pushed east along the ledge at 1.5 m/s for 2 s, past the
// rope's length, it stays ON_FOOT in every frame, its feet on the ledge. Back under the rope, climb up takes it onto
// the rope and 1.5 m above the ledge; climb down then stands it on the ledge again, ON_FOOT.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
private _cubes = [-1, 0, 1] apply {
    private _c = ["Land_VR_Shape_01_cube_1m_F", [(_onTop select 0) + _x, (_onTop select 1) - 0.9, _ground + 7], 0] call skd_fnc_create;
    _c enableSimulationGlobal false;
    _c setPosASL [(_onTop select 0) + _x, (_onTop select 1) - 0.9, _ground + 7];
    _c
};
private _topZ = ((_cubes select 1) modelToWorldWorld ((boundingBoxReal (_cubes select 1)) select 1)) select 2;
["the ledge's top", _topZ] call skd_fnc_evidence;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
["p1", "agh_onFootEnd"] call skd_fnc_record;

["p1 slides down onto the ledge and stands on it", {
    ["p1", {
        params ["_u", "_a"];
        [_u, _a] call ((call skd_lib_backend_swing) get "getOn");
        [_u, "slide"] call agh_fnc_setClimbInput;
        true
    }, [_p1, _a], 60] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "ON_FOOT" }, "p1 stands on the ledge, tied", 30, [_p1]] call skd_fnc_waitUntil;
    // The slide key let go: held, climb down or slide at the edge takes p1 back onto the rope (CLB-16).
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands still", 10] call skd_fnc_waitUntil;
    private _feet = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    private _front = ((_cubes select 1) modelToWorldWorld ((boundingBoxReal (_cubes select 1)) select 0)) select 1;
    ["p1's feet and the ledge's front", [_feet, _front]] call skd_fnc_evidence;
    [(_feet select 1) - _front, ">", 0, "p1's feet are inside the ledge's front edge"] call skd_fnc_expect;
    [["p1", { (_this select 0) getVariable ["agh_climbState", ""] }, [_p1]] call skd_fnc_on, "==", "ON_FOOT", "p1 still stands, tied"] call skd_fnc_expect;
}] call skd_fnc_step;

["pushed east along the ledge past the rope's length, p1 stays on its feet, tied", {
    private _r = ["p1", {
        params ["_u"];
        private _states = [];
        private _low = 1e9;
        private _t = diag_tickTime;
        waitUntil {
            _u setVelocity [1.5, 0, (velocity _u) select 2];
            _states pushBackUnique (_u getVariable ["agh_climbState", ""]);
            _low = _low min ((getPosASL _u) select 2);
            diag_tickTime - _t > 2
        };
        _u setVelocity [0, 0, 0];
        [_states, _low, getPosASL _u, if (isNil "agh_foot_hold") then { -1 } else { agh_foot_hold get "len" }]
    }, [_p1], 20] call skd_fnc_on;
    ["the climb states seen, the lowest the feet went, where p1 ends, the length on foot; how each hold on foot ended", [_r, (["p1", "agh_onFootEnd"] call skd_fnc_events) apply { _x get "args" }]] call skd_fnc_evidence;
    [_r select 0, "==", ["ON_FOOT"], "p1 stays ON_FOOT in every frame (M17-003)"] call skd_fnc_expect;
    [(_r select 1) - _topZ, ">=", -0.1, "its feet stay on the ledge"] call skd_fnc_expect;
}] call skd_fnc_step;

["back under the rope, p1 climbs up off the ledge and back down onto it, and stands on it again", {
    ["p1", [_onTop select 0, (_onTop select 1) - 0.6, _topZ], 180] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands under the rope", 10] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "up"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" && { ((getPosASL (_this select 0)) select 2) > (_this select 1) + 1.5 } }, "p1 climbs up onto the rope, 1.5 m above the ledge", 20, [_p1, _topZ]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "down"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "ON_FOOT" || { ((getPosASL (_this select 0)) select 2) < (_this select 1) - 1 } }, "p1 climbs back down to the ledge", 20, [_p1, _topZ]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    private _r = ["p1", { [(_this select 0) getVariable ["agh_climbState", ""], getPosASL (_this select 0)] }, [_p1]] call skd_fnc_on;
    ["the climb state and the feet after climbing back down", _r] call skd_fnc_evidence;
    [_r select 0, "==", "ON_FOOT", "p1 stands on the ledge again, tied (M17-004)"] call skd_fnc_expect;
    [abs (((_r select 1) select 2) - _topZ), "<", 0.15, "its feet on the ledge's top"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", _onTop, 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
