// @check CLB-04 Climbing drains stamina at half the sprint rate, out of it climbing up and walking the wall stop, holding recovers, load slows the climb, a hit leaves the climber on and going down releases them
// @tags backend backend-m02 backend-climb CLB-04 CLB-05 CLB-11 CLB-12 ROPE-06 US-020 US-022 US-032 FB-03
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Without ACE, whose advanced fatigue takes the game's stamina off (DEF-02), on the long rope down the stack of
// seven containers (docs/testing.md): climbing up drains half a second of stamina each second, the game's
// own drain of the climb state (addons/anims); with 3 s of climbing left
// climbing up stops at zero with the "out of stamina" refusal and a new climb up, a walk of the wall and a
// push off are refused, while climbing down still works; holding on recovers it, and once it is back climbing
// up works again. Load slows the climb up to agh_speedUp x max(agh_loadFloor, 1 - agh_loadSlowdown x load), with the
// multiplier at its default 0.5 and at 1. A
// hit of 0.3 leaves p1 on the rope (US-020); bullets and a grenade at the rope and its anchor leave it up
// (ROPE-06, US-032); unconscious, p1 is released and falls whole, and the rope is free (CLB-05).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
["p1", "agh_refused"] call skd_fnc_record;

["p1 gets on from below and climbs up 2 s: stamina drains half a second each second", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [-1] };
        [_u, 10] call (_s get "toLen");
        _u setStamina 30;
        [1] call (_s get "waitGame");
        private _s0 = getStamina _u;
        [_u, "up"] call agh_fnc_setClimbInput;
        [2] call (_s get "waitGame");
        [_u, "none"] call agh_fnc_setClimbInput;
        [(_s0 - getStamina _u) call (_s get "r")]
    }, [_p1, _a], 120] call skd_fnc_on;
    ["stamina used by 2 s of climbing up", _r] call skd_fnc_evidence;
    [_r select 0, "~=", [1, 0.2], "2 s of climbing up drain 1 s of sprint's stamina"] call skd_fnc_expect;
}] call skd_fnc_step;

["with 3 s of climbing's stamina left, climbing up stops at zero with noStamina and ends; while it is zero climbing up, walking and pushing off are refused; climbing down works; once any is back climbing up works", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        _u setStamina 1.5;
        private _len0 = agh_climb_hold get "len";
        [_u, "up"] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { (agh_climb_hold get "tired") || { diag_tickTime - _t > 15 } };
        private _input = agh_climb_hold get "input";
        [1] call (_s get "waitGame");
        private _lenA = agh_climb_hold get "len";
        [1] call (_s get "waitGame");
        private _stopped = abs ((agh_climb_hold get "len") - _lenA) < 0.01;
        // At zero, in one go so the engine recovers none in between: each move up or along is refused.
        private _zero = [];
        isNil {
            _u setStamina 0;
            agh_climb_hold set ["tired", true];
            [_u, "up"] call agh_fnc_setClimbInput;
            _zero pushBack (agh_climb_hold get "input");
            [_u, "left"] call agh_fnc_setSideInput;
            [_u, "none"] call agh_fnc_setSideInput;
            [_u] call agh_fnc_pushOff;
            _zero pushBack (agh_climb_hold get "pushing");
        };
        private _lenB = agh_climb_hold get "len";
        [_u, "down"] call agh_fnc_setClimbInput;
        [1] call (_s get "waitGame");
        [_u, "none"] call agh_fnc_setClimbInput;
        private _down = ((agh_climb_hold get "len") - _lenB) call (_s get "r");
        [0.5] call (_s get "waitGame");
        private _back = [getStamina _u, agh_climb_hold get "tired"];
        [_u, "up"] call agh_fnc_setClimbInput;
        private _upAgain = agh_climb_hold get "input";
        [_u, "none"] call agh_fnc_setClimbInput;
        [_input, (_len0 - _lenA) call (_s get "r"), _stopped, _zero, _down, ((1 - agh_loadSlowdown * load _u) max agh_loadFloor) min 1, _back, _upAgain]
    }, [_p1], 60] call skd_fnc_on;
    ["input on running out, climbed, stopped, [climb up's input, pushed] at zero, metres down, load factor, [stamina, tired] after 0.5 s holding, climb up's input then", _r] call skd_fnc_evidence;
    [_r select 0, "==", "none", "running out ends the climb up"] call skd_fnc_expect;
    [_r select 1, "~=", [3 * agh_speedUp * (_r select 5), 0.3], "p1 climbed 3 s at agh_speedUp slowed by the load p1 carries"] call skd_fnc_expect;
    [_r select 2, "==", true, "climbing up stopped"] call skd_fnc_expect;
    [_r select 3, "==", ["none", false], "at zero a new climb up and a push off are refused"] call skd_fnc_expect;
    [_r select 4, "~=", [agh_speedDown * (_r select 5), 0.2], "climbing down still works, at agh_speedDown slowed by the load"] call skd_fnc_expect;
    [((_r select 6) select 0) > 0 && { !((_r select 6) select 1) }, "==", true, "holding on, stamina comes back and p1 is no longer out of it"] call skd_fnc_expect;
    [_r select 7, "==", "up", "climbing up works again as soon as any stamina is back"] call skd_fnc_expect;
    private _reasons = (["p1", "agh_refused"] call skd_fnc_events) apply { (_x get "args") select 1 };
    [{ _x isEqualTo "noStamina" } count _reasons, ">=", 4, "each refusal is noStamina, the hint of FB-03"] call skd_fnc_expect;
}] call skd_fnc_step;

["holding on recovers stamina as standing still does, and climbing up works again", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        private _s0 = getStamina _u;
        [20] call (_s get "waitGame");
        private _s1 = getStamina _u;
        private _tired = agh_climb_hold get "tired";
        [_u, "up"] call agh_fnc_setClimbInput;
        private _in = agh_climb_hold get "input";
        [_u, "none"] call agh_fnc_setClimbInput;
        [_s0 call (_s get "r"), _s1 call (_s get "r"), _tired, _in]
    }, [_p1], 60] call skd_fnc_on;
    ["stamina before and after 20 s of holding, tired, climb up's input", _r] call skd_fnc_evidence;
    [(_r select 1) - (_r select 0), ">", 5, "20 s of holding recover stamina"] call skd_fnc_expect;
    [_r select 2, "==", false, "p1 is no longer out of stamina"] call skd_fnc_expect;
    [_r select 3, "==", "up", "climbing up works again"] call skd_fnc_expect;
}] call skd_fnc_step;

["load slows the climb up by the load slowdown multiplier, 0.5 by default and 1 set, no further than agh_loadFloor", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        _u setStamina 60;
        private _speed = {
            private _l0 = agh_climb_hold get "len";
            [_this, "up"] call agh_fnc_setClimbInput;
            [2] call (_s get "waitGame");
            [_this, "none"] call agh_fnc_setClimbInput;
            ((_l0 - (agh_climb_hold get "len")) / 2) call (_s get "r3")
        };
        private _k0 = agh_loadSlowdown;
        private _load0 = load _u;
        private _v0 = _u call _speed;
        _u addVest "V_PlateCarrierGL_rgr";
        _u addBackpack "B_Carryall_khk";
        for "_i" from 1 to 40 do { _u addItemToBackpack "30Rnd_65x39_caseless_mag" };
        private _load1 = load _u;
        private _v1 = _u call _speed;
        // The climber's own machine reads the setting, as CLB-01's test sets the climb speeds.
        agh_loadSlowdown = 1;
        private _v2 = _u call _speed;
        agh_loadSlowdown = _k0;
        [_k0, _load0 call (_s get "r"), _v0, _load1 call (_s get "r"), _v1, _v2]
    }, [_p1], 60] call skd_fnc_on;
    ["the load slowdown multiplier as set, load and speed unloaded, load and speed loaded, speed loaded with the multiplier at 1", _r] call skd_fnc_evidence;
    _r params ["_k0", "_l0", "_v0", "_l1", "_v1", "_v2"];
    [_k0, "==", 0.5, "the load slowdown multiplier is 0.5 by default"] call skd_fnc_expect;
    [_v0, "~=", [agh_speedUp * (((1 - 0.5 * _l0) max agh_loadFloor) min 1), 0.03], "the speed is agh_speedUp times (1 - 0.5 x load)"] call skd_fnc_expect;
    [_v1, "~=", [agh_speedUp * (((1 - 0.5 * _l1) max agh_loadFloor) min 1), 0.03], "loaded, the speed is agh_speedUp times (1 - 0.5 x load), at least the floor's"] call skd_fnc_expect;
    [_v2, "~=", [agh_speedUp * (((1 - _l1) max agh_loadFloor) min 1), 0.03], "with the multiplier at 1, the speed is agh_speedUp times (1 - load), at least the floor's"] call skd_fnc_expect;
    [_v1, "<", _v0, "a heavy load climbs slower"] call skd_fnc_expect;
    [_v2, "<", _v1, "a higher multiplier slows the same load more"] call skd_fnc_expect;
}] call skd_fnc_step;

["a hit leaves p1 on the rope; gunfire and a grenade at the rope leave it up", {
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        _u setHitPointDamage ["HitLegs", 0.3];
        _u setDamage 0.3;
        [1] call (_s get "waitGame");
        private _on = [_u getVariable ["agh_climbState", ""], alive _u];
        private _pts = _a getVariable ["agh_ropeDrawn", []];
        {
            private _p = _pts select (floor (count _pts / 3));
            private _from = _p vectorAdd [0, -15, 0];
            private _b = createVehicle ["B_65x39_Caseless", ASLToAGL _from, [], 0, "CAN_COLLIDE"];
            _b setPosASL _from;
            _b setVelocity ((vectorNormalized ((_p vectorAdd [0, 0, _x]) vectorDiff _from)) vectorMultiply 800);
        } forEach [0, 0.1, -0.1, 0.2, -0.2];
        // The grenade goes off on its fuse at the anchor, within its reach of the climber: the climber is kept
        // alive through it, as the rope, not the climber, is what US-032 holds. The rope and the climber are
        // read a second after it has gone off.
        private _lib = call skd_lib_backend_rope;
        [_u] call (_lib get "keepAlive");
        private _g = createVehicle ["GrenadeHand", ASLToAGL ((getPosASL _a) vectorAdd [0, -1, 0.3]), [], 0, "CAN_COLLIDE"];
        private _t = diag_tickTime;
        waitUntil { isNull _g || { diag_tickTime - _t > 15 } };
        [1] call (_s get "waitGame");
        private _after = [_u getVariable ["agh_climbState", ""], alive _u, lifeState _u, isNull _g];
        [_u] call (_lib get "stopKeepAlive");
        _u setDamage 0;
        _on + [!isNull _a, _a getVariable ["agh_rope_removed", false], _after]
    }, [_p1, _a], 60] call skd_fnc_on;
    ["state and alive after the hit, anchor there, removed, [state, alive, life state, grenade gone] after the grenade", _r] call skd_fnc_evidence;
    [((_r select 4) select 0) in ["HOLDING", "MOVING_SIDEWAYS"], "==", true, "p1 stays on the rope after the grenade"] call skd_fnc_expect;
    [(_r select 0) in ["HOLDING", "MOVING_SIDEWAYS"], "==", true, "p1 stays on the rope"] call skd_fnc_expect;
    [_r select 1, "==", true, "p1 is alive"] call skd_fnc_expect;
    [[_r select 2, _r select 3], "==", [true, false], "the rope is up"] call skd_fnc_expect;
    [[!isNull _a, agh_ropeCount, _a getVariable ["agh_holder", objNull]], "==", [true, 1, _p1], "the server keeps the rope, held by p1"] call skd_fnc_expect;
}] call skd_fnc_step;

["unconscious, p1 is released and falls whole; the rope is free", {
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "keepAlive"); (_this select 0) setUnconscious true; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" && { isNil "agh_climb_hold" } }, "p1 is released", 5, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1's body comes to rest", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { private _u = _this select 0; [_u] call (call skd_lib_backend_rope get "stopKeepAlive"); [_u] call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    ["p1", { lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 wakes", 20, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", { (_this select 0) setDamage 0; removeBackpack (_this select 0); true }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
