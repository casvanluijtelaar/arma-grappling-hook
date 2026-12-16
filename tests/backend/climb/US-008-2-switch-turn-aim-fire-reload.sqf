// @check US-008-2 On the rope a climber switches between rifle and sidearm, turns, uses the sights, fires and reloads, and stays on the rope
// @tags backend backend-m05 backend-climb US-008 CLB-03 CLB-14
// @setups sp-cba sp-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-008 2, CLB-03 (docs/climbing.md, "Weapons on the rope"). p1 hangs at rest on the long rope with 12 m of
// rope above its hands, the MX up. It switches to the P07 with the game's own weapon switch: the mod's switch
// state plays and it ends in agh_rope_pst with the P07 in hand. It turns 45 degrees on the rope: it faces that
// way and the rope is drawn through the hands in front of it; turning on toward its back, at rest against the
// face, it stops side on to the face, short of putting its body into it (CLB-14). It looks through the
// sights, fires a round and reloads an empty P07, and switches back to the MX and fires it; it holds the rope
// throughout.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
["p1's rifle and sidearm", _kit] call skd_fnc_evidence;

["p1 gets on with the MX up and hangs at rest with 12 m of rope above its hands", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_w"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _w] call (_k get "take")) exitWith { "not taken" };
        if !([_u, _a] call (_s get "getOn")) exitWith { "not on" };
        [_u, 12] call (_s get "toLen");
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        [_u, ["agh_rope_rfl"], 5] call (_k get "waitAnim")
    }, [_p1, _a, _kit select 0], 60] call skd_fnc_on;
    [_r, "==", "agh_rope_rfl", "p1 hangs with the MX up"] call skd_fnc_expect;
}] call skd_fnc_step;

["holding still with no input, over the sights and not and firing, p1 does not turn on the rope", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        private _t0 = agh_climb_hold getOrDefault ["turn", 0];
        private _far = 0;
        private _t = time;
        waitUntil {
            _far = _far max abs ((agh_climb_hold getOrDefault ["turn", 0]) - _t0);
            time - _t > 3
        };
        _u switchCamera "GUNNER";
        private _farSights = 0;
        _t = time;
        waitUntil {
            _farSights = _farSights max abs ((agh_climb_hold getOrDefault ["turn", 0]) - _t0);
            time - _t > 3
        };
        // Three shots of the MX, whose kick the game turns the unit by.
        private _w = currentWeapon _u;
        private _mode = (getArray (configFile >> "CfgWeapons" >> _w >> "modes")) select 0;
        private _a0 = _u ammo _w;
        for "_i" from 1 to 3 do {
            _u forceWeaponFire [_w, _mode];
            [0.4] call (_s get "waitGame");
        };
        [1] call (_s get "waitGame");
        private _fired = _a0 - (_u ammo _w);
        private _afterShots = abs ((agh_climb_hold getOrDefault ["turn", 0]) - _t0);
        _u switchCamera "INTERNAL";
        [_t0 call (_s get "r3"), _far call (_s get "r3"), _farSights call (_s get "r3"), _fired, _afterShots call (_s get "r3"), animationState _u]
    }, [_p1], 30] call skd_fnc_on;
    ["turn at the start, greatest change over 3 s, and over 3 s in the sights, rounds fired, change after the shots, state", _r] call skd_fnc_evidence;
    [_r select 1, "<", 0.01, "the turn about the rope stays where it is"] call skd_fnc_expect;
    [_r select 2, "<", 0.01, "in the sights too"] call skd_fnc_expect;
    [_r select 3, "==", 3, "p1 fired three rounds"] call skd_fnc_expect;
    [_r select 4, "<", 0.01, "the shots' kick does not turn p1 on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 switches to the P07 through the mod's switch state", {
    private _r = ["p1", {
        params ["_u", "_w"];
        private _seen = [];
        _u selectWeapon _w;
        private _t = diag_tickTime;
        waitUntil {
            private _s = animationState _u;
            if !(_s in _seen) then { _seen pushBack _s };
            (_s isEqualTo "agh_rope_pst" && { currentWeapon _u isEqualTo _w }) || { diag_tickTime - _t > 10 }
        };
        [_seen, currentWeapon _u, _u getVariable ["agh_climbState", ""]]
    }, [_p1, _kit select 1], 30] call skd_fnc_on;
    ["states seen, weapon in hand, climb state", _r] call skd_fnc_evidence;
    _r params ["_seen", "_w", "_state"];
    [_seen select (count _seen - 1), "==", "agh_rope_pst", "p1 ends in the mod's sidearm state"] call skd_fnc_expect;
    [_w, "==", _kit select 1, "the P07 is in hand"] call skd_fnc_expect;
    [({ _x in ["agh_rope_rfl_pst", "agh_rope_rfl_pst_end"] } count _seen) > 0, "==", true, "the mod's switch state played"] call skd_fnc_expect;
    [({ (_x select [0, 9]) isNotEqualTo "agh_rope_" } count _seen), "==", 0, "p1 never left the mod's states"] call skd_fnc_expect;
    [_state, "in", ["HOLDING", "AT_END"], "p1 still holds on"] call skd_fnc_expect;
}] call skd_fnc_step;

["the switch leaves p1 facing the face, turned by nothing", {
    private _r = ["p1", { [(agh_climb_hold getOrDefault ["turn", 0]) call ((call skd_lib_backend_swing) get "r3")] }, [], 30] call skd_fnc_on;
    ["turn after the switch", _r] call skd_fnc_evidence;
    [abs (_r select 0), "<", 0.01, "a weapon switch turns p1 by nothing"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 turns 45 degrees on the rope, the rope through its hands in front of it; turning on, it stops side on to the face", {
    private _r = ["p1", {
        params ["_u", "_a"];
        private _facing = agh_climb_hold get "facing";
        private _turned = [_u, 45] call agh_fnc_ropeTurn;
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 1 };
        private _dir = ((getDir _u) - (_facing + 180) + 720) mod 360;
        private _drawn = _a getVariable ["agh_ropeDrawn", []];
        private _hands = [_a] call agh_fnc_ropeHands;
        private _face = vectorDir _u;
        private _front = ((_hands vectorDiff (getPosASL _u)) vectorDotProduct [_face select 0, _face select 1, 0]);
        for "_i" from 1 to 30 do { [_u, 10] call agh_fnc_ropeTurn };
        private _end = agh_climb_hold get "turn";
        private _t2 = diag_tickTime;
        waitUntil { diag_tickTime - _t2 > 0.5 };
        [_turned, _dir, _front, _end, count _drawn, _u getVariable ["agh_climbState", ""], [_u] call (call skd_lib_backend_weapons get "bodyRoom"), isNull attachedTo _u]
    }, [_p1, _a], 30] call skd_fnc_on;
    ["turn asked, direction against facing the face, hands ahead of the origin, turn at the end, drawn points, state, the body's room, hangs from nothing", _r] call skd_fnc_evidence;
    _r params ["_turned", "_dir", "_front", "_end", "_drawn", "_state", "_room", "_free"];
    [_turned, "~=", [45, 0.01], "the turn is 45 degrees"] call skd_fnc_expect;
    [_dir, "~=", [45, 3], "p1 faces 45 degrees from the face"] call skd_fnc_expect;
    [_front, "~=", [0.55, 0.1], "the rope is drawn through the hands 0.55 m in front of p1"] call skd_fnc_expect;
    [_end, ">=", 80, "turning on, p1 comes side on to the face"] call skd_fnc_expect;
    [_end, "<=", 100, "p1 does not turn its back toward the face"] call skd_fnc_expect;
    [_room, ">=", 0.25, "the body, side on, keeps the keep-out off the face"] call skd_fnc_expect;
    [_free, "==", true, "p1 hangs from nothing, so the player's own mouse and keys reach it (C3)"] call skd_fnc_expect;
    [_state, "in", ["HOLDING", "AT_END"], "p1 still holds on"] call skd_fnc_expect;
}] call skd_fnc_step;

["the game turns p1 toward the face as the player's mouse does: p1 turns round the rope and stops side on, its body off the face", {
    private _r = ["p1", {
        params ["_u"];
        // Back to facing the face, then the game's own turn, as the mouse gives it with the weapon up: the
        // unit's direction is set, a few degrees a frame, toward its back to the face.
        [_u, -(agh_climb_hold get "turn")] call agh_fnc_ropeTurn;
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 0.3 };
        private _least = 9;
        private _frame = diag_frameNo;
        _t = diag_tickTime;
        waitUntil {
            if (diag_frameNo > _frame) then {
                _frame = diag_frameNo;
                _u setDir ((getDir _u) + 4);
                _least = _least min ([_u] call (call skd_lib_backend_weapons get "bodyRoom"));
            };
            diag_tickTime - _t > 3
        };
        [agh_climb_hold get "turn", _least, _u getVariable ["agh_climbState", ""]]
    }, [_p1], 30] call skd_fnc_on;
    ["turn at the end, least room of the body seen, state", _r] call skd_fnc_evidence;
    _r params ["_end", "_least", "_state"];
    [abs _end, ">=", 80, "the game's turn turns p1 round the rope until side on"] call skd_fnc_expect;
    [abs _end, "<=", 100, "and no further"] call skd_fnc_expect;
    [_least, ">=", 0.25, "the body never comes into the face"] call skd_fnc_expect;
    [_state, "in", ["HOLDING", "AT_END"], "p1 still holds on"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 looks through the sights, fires a round, reloads the empty P07 and switches back to fire the MX", {
    private _r = ["p1", {
        params ["_u", "_rfl", "_pst"];
        private _k = call skd_lib_backend_weapons;
        private _t = diag_tickTime;
        _u switchCamera "GUNNER";
        waitUntil { cameraView isEqualTo "GUNNER" || { diag_tickTime - _t > 5 } };
        private _sights = cameraView;
        _u switchCamera "INTERNAL";
        private _before = _u ammo _pst;
        _u forceWeaponFire [_pst, currentWeaponMode _u];
        _t = diag_tickTime;
        waitUntil { (_u ammo _pst) < _before || { diag_tickTime - _t > 5 } };
        private _fired = _before - (_u ammo _pst);
        _u setAmmo [_pst, 0];
        // The reload is ordered again each second, as a player presses the key again when the game has not
        // started it, until the P07 has rounds or the ceiling.
        _t = diag_tickTime;
        private _order = -1;
        waitUntil {
            if (diag_tickTime - _order > 1) then { _order = diag_tickTime; reload _u };
            (_u ammo _pst) > 0 || { diag_tickTime - _t > 10 }
        };
        private _reloaded = _u ammo _pst;
        private _back = [_u, _rfl] call (_k get "take");
        private _anim = [_u, ["agh_rope_rfl"], 10] call (_k get "waitAnim");
        private _b2 = _u ammo _rfl;
        // The trigger is pulled again each half second, as a player does while the switch's end lets the
        // rifle settle at the shoulder, until a round goes or the ceiling.
        _t = diag_tickTime;
        private _pull = -1;
        waitUntil {
            if (diag_tickTime - _pull > 0.5) then { _pull = diag_tickTime; _u forceWeaponFire [_rfl, currentWeaponMode _u] };
            (_u ammo _rfl) < _b2 || { diag_tickTime - _t > 5 }
        };
        [_sights, _fired, _reloaded, _back, _anim, _b2 - (_u ammo _rfl), _u getVariable ["agh_climbState", ""], !isNull (_u getVariable ["agh_onRope", objNull])]
    }, [_p1, _kit select 0, _kit select 1], 60] call skd_fnc_on;
    ["sights, P07 rounds fired, P07 rounds after reload, MX back in hand, state, MX rounds fired, climb state, on the rope", _r] call skd_fnc_evidence;
    _r params ["_sights", "_fired", "_reloaded", "_back", "_anim", "_firedRfl", "_state", "_on"];
    [_sights, "==", "GUNNER", "p1 looks through the sights"] call skd_fnc_expect;
    [_fired, "==", 1, "the P07 fires a round"] call skd_fnc_expect;
    [_reloaded, ">", 0, "the empty P07 reloads"] call skd_fnc_expect;
    [_back, "==", true, "the MX is back in hand"] call skd_fnc_expect;
    [_anim, "==", "agh_rope_rfl", "p1 is back in the mod's rifle state"] call skd_fnc_expect;
    [_firedRfl, "==", 1, "the MX fires a round"] call skd_fnc_expect;
    [_state, "in", ["HOLDING", "AT_END"], "p1 still holds on"] call skd_fnc_expect;
    [_on, "==", true, "p1 is still on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", {
        params ["_u"];
        [_u] call agh_fnc_letGo;
        [_u] call (call skd_lib_backend_rope get "stopKeepAlive");
        [_u] call (call skd_lib_backend_rope get "heal");
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
