// @check GUN-02 A grapple gun catch hangs a free rope from the lip, as a thrown hook's catch does, ties the shooter to nothing, and the shooter gets on it at the wall
// @tags backend backend-m17 backend-gun GUN-02 GUN-03 ROPE-11 ROPE-05 PR-02
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-02 and GUN-03 (docs/grapple-gun.md, "A catch"). p1 stands 8 m below lip A with the long gun hook in the gun and
// fires at the face: the hook catches, the rope shows the bare hook on its lip hanging down the face, the rope is held
// by nobody and p1 is OFF, and no loose rope of a hook in flight is left. Walking away from the face for 3 s, p1 stays
// OFF and the rope stays free. At the face's foot p1 gets on the rope as on any free rope (PR-02), HOLDING, and lets go.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

["p1 fires at the face: the hook catches and the rope hangs free from the lip", {
    (["p1", _scene] call (bk_gun get "catch")) params ["_a"];
    private _seen = ["p1", {
        params ["_a"];
        private _e = agh_rope_drawn getOrDefault [netId _a, []];
        private _hook = _e param [7, objNull];
        [isNull _hook, if (isNull _hook) then { [] } else { vectorUp _hook }, count ((values agh_loose) select { (_x get "state") isNotEqualTo "lying" })]
    }, [_a]] call skd_fnc_on;
    ["the lip's bare hook: missing, its up vector; the loose ropes of a hook in flight left", _seen] call skd_fnc_evidence;
    [_seen select 0, "==", false, "the rope shows the bare hook on its lip (ROPE-05)"] call skd_fnc_expect;
    [((_seen select 1) param [2, 0]), "<", -0.9, "its shank hangs down the face"] call skd_fnc_expect;
    [_seen select 2, "==", 0, "the rope that went up took the loose rope's place (ROPE-11)"] call skd_fnc_expect;

    private _r = ["p1", {
        params ["_u", "_a"];
        private _t = diag_tickTime;
        private _states = [];
        waitUntil {
            _u setVelocity [0, -1.5, (velocity _u) select 2];
            _states pushBackUnique (_u getVariable ["agh_climbState", "OFF"]);
            diag_tickTime - _t > 3
        };
        [_states, isNil "agh_foot_hold", isNil "agh_climb_hold"]
    }, [_p1, _a], 20] call skd_fnc_on;
    ["the states seen walking away, no hold on foot, no hold on the rope", _r] call skd_fnc_evidence;
    [_r select 0, "==", ["OFF"], "walking away p1 stays OFF, tied to nothing"] call skd_fnc_expect;
    [(_r select 1) && (_r select 2), "==", true, "p1 holds no rope"] call skd_fnc_expect;
    [["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, [_a]] call skd_fnc_on, "==", true, "the rope stays free"] call skd_fnc_expect;

    private _b = _scene get "belowA";
    ["p1", [_b select 0, (_b select 1) + 0.3, _b select 2], 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands at the face's foot", 10] call skd_fnc_waitUntil;
    private _on = ["p1", { _this call ((call skd_lib_backend_swing) get "getOn") }, [_p1, _a], 20] call skd_fnc_on;
    [_on, "==", true, "p1 gets on the gun's rope as on any free rope (PR-02)"] call skd_fnc_expect;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the server has p1 the holder", 5, [_a, _p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free again", 5, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;
