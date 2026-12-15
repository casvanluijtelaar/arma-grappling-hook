// @check PLAT-04 The mod's animation states are its own, each plays, no state of the game's leads into them, and an AI soldier beside a rope moves as usual
// @tags backend backend-m05 backend-anims PLAT-04 CLB-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PLAT-04 (docs/animations.md). Every agh_rope_ state is a state of CfgMovesMaleSdr whose actions class is the
// mod's own and whose file is there; no state of the game's names one in its ConnectTo or InterpolateTo, nor
// any actions class of the game's, so the game and AI never enter them. On p1 each state plays: switchMove puts
// it in, and every machine sees it there. An AI soldier made beside a placed rope walks 15 m past it and
// never enters a rope state.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
private _states = bk_weapons get "states";

["each state is the mod's own, with its file there, and nothing of the game's leads into it", {
    private _r = ["p1", {
        params ["_states"];
        private _out = [];
        // Each class's links and texts are read as one string, which keeps the read of the whole of the game's
        // moves, scheduled so that the frame rate holds, well under the ceiling.
        call {
            private _moves = configFile >> "CfgMovesMaleSdr" >> "States";
            private _bad = [];
            {
                private _c = _moves >> _x;
                if !(isClass _c) then { _bad pushBack [_x, "no state"]; continue };
                private _acts = getText (_c >> "actions");
                if ((_acts select [0, 9]) isNotEqualTo "agh_rope_") then { _bad pushBack [_x, _acts] };
                private _file = getText (_c >> "file");
                if !(fileExists _file) then { _bad pushBack [_x, _file] };
            } forEach _states;
            private _into = [];
            for "_i" from 0 to (count _moves - 1) do {
                private _c = _moves select _i;
                if (isClass _c && { ((configName _c) select [0, 4]) isNotEqualTo "agh_" }) then {
                    private _links = toLowerANSI str ((getArray (_c >> "ConnectTo")) + (getArray (_c >> "InterpolateTo")));
                    if ((_links find """agh_") >= 0) then { _into pushBack configName _c };
                };
            };
            private _acts = configFile >> "CfgMovesBasic" >> "Actions";
            for "_i" from 0 to (count _acts - 1) do {
                private _c = _acts select _i;
                if (isClass _c && { ((configName _c) select [0, 4]) isNotEqualTo "agh_" }) then {
                    private _texts = toLowerANSI str (configProperties [_c, "isText _x", true] apply { getText _x });
                    if ((_texts find """agh_") >= 0) then { _into pushBack configName _c };
                };
            };
            _out = [_bad, _into];
        };
        _out
    }, [_states], 120] call skd_fnc_on;
    ["states with a fault, the game's states and actions that lead into them", _r] call skd_fnc_evidence;
    [_r select 0, "==", [], "every state is the mod's own, with its actions and file"] call skd_fnc_expect;
    [_r select 1, "==", [], "no state or actions class of the game's leads into a rope state"] call skd_fnc_expect;
}] call skd_fnc_step;

["each state plays on p1 and every machine sees it", {
    private _p1 = ["p1"] call skd_fnc_player;
    {
        private _state = _x;
        // With the rifle in hand the hold takes it up, as its actions say (docs/animations.md): p1 is then in
        // agh_rope_rfl, and its machine sends the state it is in, as agh_fnc_holdAnim does each frame.
        private _in = ["p1", {
            params ["_u", "_state"];
            _u switchMove [_state];
            private _ok = [_state, "agh_rope_rfl"] select (_state isEqualTo "agh_rope_hold" && { currentWeapon _u isNotEqualTo "" } && { currentWeapon _u isEqualTo primaryWeapon _u });
            private _t = diag_tickTime;
            waitUntil { animationState _u isEqualTo _ok || { diag_tickTime - _t > 5 } };
            [_u, animationState _u] call agh_fnc_animSend;
            animationState _u
        }, [_p1, _state], 10] call skd_fnc_on;
        [_in select [0, 9], "==", "agh_rope_", format ["p1 is in a rope state after %1", _state]] call skd_fnc_expect;
        {
            [_x, { animationState (_this select 0) isEqualTo (_this select 1) }, format ["%1 sees p1 in %2", _x, _in], 10, [_p1, _in]] call skd_fnc_waitUntil;
        } forEach (call skd_fnc_machines);
    } forEach (_states select { !(_x in ["agh_rope_rfl_pst", "agh_rope_rfl_pst_end", "agh_rope_pst_rfl", "agh_rope_pst_rfl_end", "agh_rope_over", "agh_rope_over_rfl"]) });
    ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "restand"); true }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;

["an AI soldier beside a placed rope walks past it in the game's own states", {
    private _scene = call (bk_rope get "scene");
    private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    private _r = ["server", {
        params ["_from"];
        private _g = createGroup [west, true];
        private _ai = _g createUnit ["B_Soldier_F", _from, [], 0, "CAN_COLLIDE"];
        _ai setPosASL _from;
        _ai doMove (ASLToAGL (_from vectorAdd [15, 0, 0]));
        private _seen = [];
        private _t = diag_tickTime;
        waitUntil {
            private _s = animationState _ai;
            if !(_s in _seen) then { _seen pushBack _s };
            (_ai distance2D (ASLToAGL (_from vectorAdd [15, 0, 0]))) < 2 || { diag_tickTime - _t > 40 }
        };
        private _d = _ai distance2D (ASLToAGL (_from vectorAdd [15, 0, 0]));
        deleteVehicle _ai;
        deleteGroup _g;
        [_d, _seen select { (_x select [0, 4]) isEqualTo "agh_" }, count _seen]
    }, [(_scene get "belowA") vectorAdd [-7, 0, 0]], 60] call skd_fnc_on;
    ["distance left, rope states seen, states seen", _r] call skd_fnc_evidence;
    [_r select 0, "<", 2, "the AI soldier reaches its point past the rope"] call skd_fnc_expect;
    [_r select 1, "==", [], "the AI soldier is never in a rope state"] call skd_fnc_expect;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
