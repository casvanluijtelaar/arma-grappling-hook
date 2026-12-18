// @check CLB-05 A climber knocked unconscious against a face is released and drops at its foot, not flung off the wall
// @tags backend backend-m03 backend-climb CLB-05 US-032 US-020 M02-001 M02-010
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-05, US-032 2, findings M02-001 and M02-010. p1 gets on the long rope A from the foot of the stack's face
// and climbs until its feet hang 3 m above the ground, at rest against the face. It is knocked unconscious, by
// ACE's own state where ACE is loaded, else the game's. Within 0.5 s it is off the rope, in the first frame off
// it no more than 0.3 m across the ground from where it hung and not nearer the face (a unit that goes down is
// put a little out from the face, never toward it, since the engine throws a body out of a face it starts in:
// M02-010, M02-013), within 2 s the server has freed the rope, and its body
// comes to rest within 1 m across the ground of below where it hung. Woken, it stands.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

private _hung = [];
["p1 gets on from the foot of the face and climbs until its feet hang 3 m above the ground", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    _hung = ["p1", {
        params ["_u", "_a", "_ground"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [] };
        [_u, (agh_climb_hold get "lenMax") - 3] call (_s get "toLen");
        getPosASL _u
    }, [_p1, _a, _scene get "ground"], 60] call skd_fnc_on;
    ["p1's feet as it hangs", _hung] call skd_fnc_evidence;
    [count _hung, "==", 3, "p1 hangs on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["knocked unconscious, p1 is off the rope at once and the server frees it", {
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        // Where p1 is in the first frame it is off the rope.
        bk_offAt = [];
        bk_offEh = addMissionEventHandler ["EachFrame", {
            if (isNil "agh_climb_hold") then {
                bk_offAt = getPosASL player;
                removeMissionEventHandler ["EachFrame", bk_offEh];
            };
        }];
        bk_downAt = diag_tickTime;
        if (!isNil "ace_medical_fnc_setUnconscious") then { [_u, true] call ace_medical_fnc_setUnconscious } else { _u setUnconscious true };
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { isNil "agh_climb_hold" && { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" } }, "p1 is off the rope", 0.5, [_p1]] call skd_fnc_waitUntil;
    private _off = ["p1", { bk_offAt }] call skd_fnc_on;
    private _moved = if (_off isEqualTo []) then { -1 } else { [_off select 0, _off select 1, 0] distance [_hung select 0, _hung select 1, 0] };
    // Out from the face is the rope's facing; a negative share is toward the face.
    private _facing = ["server", { (_this select 0) getVariable ["agh_facing", 0] }, [_a]] call skd_fnc_on;
    private _outward = if (_off isEqualTo []) then { -1 } else { (_off vectorDiff _hung) vectorDotProduct [sin _facing, cos _facing, 0] };
    ["where p1 is in its first frame off the rope, how far across the ground from where it hung, and how far of that out from the face", [_off, _moved, _outward]] call skd_fnc_evidence;
    // A climber with their feet on the wall is put 0.25 m out from it as they go down (CLB-05, M02-013), never toward it.
    [_moved >= 0 && { _moved <= 0.3 } && { _outward >= -0.02 }, "==", true, "in its first frame off the rope p1 is within 0.3 m across the ground of where it hung, and not nearer the face"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 2, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1's body comes to rest at the foot of the face; woken, p1 stands there", {
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1's body comes to rest", 20, [_p1]] call skd_fnc_waitUntil;
    private _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    private _across = [_at select 0, _at select 1, 0] distance [_hung select 0, _hung select 1, 0];
    ["where p1's body lies, and how far across the ground from below where it hung", [_at, _across]] call skd_fnc_evidence;
    [_across, "<=", 1, "p1 lies within 1 m across the ground of below where it hung"] call skd_fnc_expect;
    ["p1", { private _u = _this select 0; [_u] call (call skd_lib_backend_rope get "stopKeepAlive"); [_u] call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    ["p1", { lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 wakes", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
