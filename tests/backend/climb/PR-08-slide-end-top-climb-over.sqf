// @check PR-08 A climber slides to the short rope's end, climbs to the top, is refused a climb over with no room, and climbs over into a crouch
// @tags backend backend-m02 backend-climb PR-07 PR-08 CLB-01 CLB-06 CLB-07 CLB-08 US-006 US-007 US-023 US-024 US-005 FB-04
// @setups sp-cba sp-cba-ace
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// On the stack of seven containers, 18.5 m high (docs/testing.md), p1 places the short rope, 15 m, which ends
// above the ground, and gets on from the top: AT_TOP, the key hint naming the keys (FB-04). It slides down at
// agh_speedSlide to the rope's end, AT_END, and slide does nothing more; climbs up to the top at
// agh_speedUp, made fast for the check, AT_TOP straight below the anchor; with a container hung 0.6 m above
// the top by the lip, the climb over is refused with noRoom and p1 stays AT_TOP; without it p1 climbs over and
// ends crouched on the top, holding its weapon, and the rope is free (US-005, US-006, US-007, US-023, US-024).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_short", _scene get "onTopA", 180] call (bk_rope get "place");
["p1", "agh_refused"] call skd_fnc_record;

["p1 gets on from the top: AT_TOP, the key hint shows for 5 s", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { ["not on"] };
        private _hint = if (isNil "agh_climb_keyHint") then { "" } else { agh_climb_keyHint select 0 };
        [_u getVariable ["agh_climbState", ""], _hint]
    }, [_p1, _a], 30] call skd_fnc_on;
    ["the state and the key hint", _r] call skd_fnc_evidence;
    [_r select 0, "==", "AT_TOP", "p1 is AT_TOP"] call skd_fnc_expect;
    private _hint = _r select 1;
    {
        [(_hint find _x) >= 0, "==", true, format ["the key hint names %1", _x]] call skd_fnc_expect;
    } forEach ["Climb up the rope", "Climb down the rope", "Slide down the rope", "Let go of the rope", "Climb over", "Move left along the wall", "Move right along the wall", "Push off the wall", "Ctrl"];
}] call skd_fnc_step;

["p1 slides to the rope's end at agh_speedSlide: AT_END, where slide does nothing more", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        private _z0 = (getPosASL _u) select 2;
        private _g = time;
        [_u, "slide"] call agh_fnc_setClimbInput;
        private _seen = "";
        private _t = diag_tickTime;
        waitUntil {
            // The state the slide moves on to from AT_TOP, in the frames after the input.
            if (_seen isEqualTo "" && { (_u getVariable ["agh_climbState", ""]) isNotEqualTo "AT_TOP" }) then { _seen = _u getVariable ["agh_climbState", ""] };
            (_u getVariable ["agh_climbState", ""]) isEqualTo "AT_END" || { diag_tickTime - _t > 20 }
        };
        private _secs = time - _g;
        private _dz = _z0 - ((getPosASL _u) select 2);
        [1] call (_s get "waitGame");
        private _state = _u getVariable ["agh_climbState", ""];
        [_u, "none"] call agh_fnc_setClimbInput;
        [_seen, _state, _dz call (_s get "r"), _secs call (_s get "r")]
    }, [_p1], 60] call skd_fnc_on;
    ["slide: first state, state after, metres, seconds", _r] call skd_fnc_evidence;
    [_r select 0, "==", "SLIDING", "the climb state is SLIDING"] call skd_fnc_expect;
    [_r select 1, "==", "AT_END", "p1 holds at the rope's end"] call skd_fnc_expect;
    [(_r select 2) / (_r select 3), "~=", [agh_speedSlide, 0.4], "the slide runs at agh_speedSlide"] call skd_fnc_expect;
    [_a getVariable ["agh_holder", objNull], "==", _p1, "p1 is still on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 climbs up to the top: AT_TOP straight below the anchor", {
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        private _len = [_u, 0, 3] call (_s get "toLen");
        private _h = agh_climb_hold get "hands";
        private _t = agh_climb_hold get "top";
        [_u getVariable ["agh_climbState", ""], ([_h select 0, _h select 1] distance2D [_t select 0, _t select 1]) call (_s get "r")]
    }, [_p1, _a], 60] call skd_fnc_on;
    [_r select 0, "==", "AT_TOP", "p1 is AT_TOP"] call skd_fnc_expect;
    [_r select 1, "<", 0.05, "straight below the anchor"] call skd_fnc_expect;
}] call skd_fnc_step;

["with a container 0.6 m above the top by the lip, the climb over is refused with noRoom", {
    private _top = _scene get "onTopA";
    private _ground = _scene get "ground";
    private _pos = [(_top select 0), (_top select 1) + 0.4, (_scene get "topZ") + 0.6];
    private _c = ["Land_Cargo20_military_green_F", _pos, 0] call skd_fnc_create;
    _c enableSimulationGlobal false;
    _c setPosASL _pos;
    ["p1", { private _p = _this select 0; (lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.1], _p vectorAdd [0, 0, 3], objNull, objNull, true, 1, "GEOM", "VIEW"]) isNotEqualTo [] },
        "p1 has the container over the lip", 20, [_top vectorAdd [0, -0.3, 0]]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call agh_fnc_climbOver; true }, [_p1]] call skd_fnc_on;
    private _args = ["p1", "agh_refused", 10] call skd_fnc_waitEvent;
    [_args, "==", [_p1, "noRoom"], "the climb over is refused with noRoom"] call skd_fnc_expect;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "AT_TOP" }, "p1 stays AT_TOP", 5, [_p1]] call skd_fnc_waitUntil;
    [_a getVariable ["agh_holder", objNull], "==", _p1, "p1 still holds the rope"] call skd_fnc_expect;
    deleteVehicle _c;
    ["p1", { private _p = _this select 0; (lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.1], _p vectorAdd [0, 0, 3], objNull, objNull, true, 1, "GEOM", "VIEW"]) isEqualTo [] },
        "the container is gone on p1", 20, [_top vectorAdd [0, -0.3, 0]]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 climbs over and ends crouched on the top, holding its weapon; the rope is free", {
    private _weapon = ["p1", { currentWeapon (_this select 0) }, [_p1]] call skd_fnc_on;
    ["p1", { [_this select 0] call agh_fnc_climbOver; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "the climb over ends", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { stance (_this select 0) isEqualTo "CROUCH" }, "p1 is crouched", 5, [_p1]] call skd_fnc_waitUntil;
    private _end = ["p1", { [getPosASL (_this select 0), currentWeapon (_this select 0)] }, [_p1]] call skd_fnc_on;
    ["where p1 ends", _end] call skd_fnc_evidence;
    [abs (((_end select 0) select 2) - (_scene get "topZ")), "<", 0.2, "p1 is on the top"] call skd_fnc_expect;
    [_end select 1, "==", _weapon, "p1 holds its weapon"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
