// @check PR-07 A player gets on from below, climbs up and down, lets go 2 m up, and climbs down to the ground, seen alike on every machine
// @tags backend backend-m00 backend-climb PR-06 PR-07 PR-09 US-009 CLB-02 MP-01
// @setups sp-cba sp-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PR-06, PR-07 and PR-09 (docs/placed-rope.md, "Getting on, climbing and letting go"). p1 places the long
// rope; the climber, p2 on a dedicated server and p1 in singleplayer, is refused 12 m away with
// outOfReach, gets on from below, climbs up 3 m and down 1 m at the set speeds while every machine draws
// the rope through the hip it sees, lets go 2 m up at once with no damage (US-009 1), and gets on again
// and climbs down to the ground, which ends the climb standing.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _players = call (bk_rope get "players");
private _dedicated = (call skd_fnc_setup) get "mode" == "dedicated";
private _cm = ["p1", "p2"] select _dedicated;
private _scene = call (bk_rope get "scene");
private _cu = [_cm] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
["all", "agh_holderChanged"] call skd_fnc_record;
["all", "agh_refused"] call skd_fnc_record;
[_cm, { _this call (call skd_lib_backend_rope get "give") }, [_cu, []]] call skd_fnc_on;

["getting on from 12 m away is refused with outOfReach", {
    [_cm, (_scene get "belowA") vectorAdd [0, -12, 0], 0] call skd_fnc_place;
    [_cm, { _this call agh_fnc_getOn; true }, [_cu, _a]] call skd_fnc_on;
    private _args = [_cm, "agh_refused", 10] call skd_fnc_waitEvent;
    [_args, "==", [_cu, "outOfReach"], "agh_refused names the climber and outOfReach"] call skd_fnc_expect;
    [_a getVariable ["agh_holder", 0], "==", objNull, "nobody holds the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["getting on from below holds the climber, the holder on every machine", {
    [_cm, _scene get "belowA", 0] call skd_fnc_place;
    [_cm, { _this call agh_fnc_getOn; true }, [_cu, _a]] call skd_fnc_on;
    [_cm, { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "the climber is HOLDING", 10, [_cu]] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) && { ((_this select 1) getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0) } },
        "the server has the climber as the holder", 5, [_a, _cu]] call skd_fnc_waitUntil;
    [_a, _players] call (bk_rope get "expectAgree");
    {
        private _args = [_x, "agh_holderChanged", 10] call skd_fnc_waitEvent;
        [_args, "==", [_a, _cu], format ["agh_holderChanged reached %1 with the climber", _x]] call skd_fnc_expect;
    } forEach _players;
    [_a, _players, true] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

if (_dedicated) then {
    ["while it is held, another player is refused taken for getting on and for retrieving", {
        private _p1 = ["p1"] call skd_fnc_player;
        ["p1", (_scene get "belowA") vectorAdd [1, 0, 0], 0] call skd_fnc_place;
        ["p1", { _this call agh_fnc_getOn; _this call agh_fnc_retrieve; true }, [_p1, _a]] call skd_fnc_on;
        ["p1", "agh_refused", 10] call skd_fnc_waitEvent;
        ["p1", "agh_refused", 10, 1] call skd_fnc_waitEvent;
        [(["p1", "agh_refused"] call skd_fnc_events) apply { _x get "args" }, "==", [[_p1, "taken"], [_p1, "taken"]], "p1 is refused taken twice"] call skd_fnc_expect;
        [[_a getVariable ["agh_holder", objNull], agh_ropeCount], "==", [_cu, 1], "the rope stays, held by the climber"] call skd_fnc_expect;
    }] call skd_fnc_step;
};

private _bottom = [_cm, { (getPosASL (_this select 0)) select 2 }, [_cu]] call skd_fnc_on;

["the climber climbs 2 m up, drawn through the hip on every machine on the way", {
    // The climber's own machine stops the climb in the frame it is 2 m up, so a machine that answers late,
    // as one stalled for a moment does, never lets the climb run on; each machine's drawing is read with the
    // ceiling of 10 s of a loaded machine, while the climber climbs when every machine answers at once.
    [_cm, {
        params ["_u", "_bottom"];
        bk_climbTo = [_u, _bottom + 2];
        bk_climbToEh = addMissionEventHandler ["EachFrame", {
            bk_climbTo params ["_u", "_z"];
            if (((getPosASL _u) select 2) >= _z) then {
                [_u, "none"] call agh_fnc_setClimbInput;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
            };
        }];
        [_u, "up"] call agh_fnc_setClimbInput;
        true
    }, [_cu, _bottom]] call skd_fnc_on;
    [{
        if (!isNil "bk_climbToEh") then { removeMissionEventHandler ["EachFrame", bk_climbToEh] };
    }, [], _cm] call skd_fnc_cleanup;
    [_cm, { ((getPosASL (_this select 0)) select 2) > (_this select 1) + 1 }, "the climber is 1 m up", 10, [_cu, _bottom]] call skd_fnc_waitUntil;
    [_a, _players, true] call (bk_rope get "expectDrawn");
    [_cm, { ((getPosASL (_this select 0)) select 2) > (_this select 1) + 1.95 }, "the climber is 2 m up", 10, [_cu, _bottom]] call skd_fnc_waitUntil;
    [_a, _players, true] call (bk_rope get "expectDrawn");
    // The stop at 2 m goes with the climb: a stop left waiting would end the next climb up as it passes 2 m.
    [_cm, {
        [_this select 0, "none"] call agh_fnc_setClimbInput;
        if (!isNil "bk_climbToEh") then { removeMissionEventHandler ["EachFrame", bk_climbToEh]; bk_climbToEh = nil };
        true
    }, [_cu]] call skd_fnc_on;
    [_cm, { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" }, "the climber holds", 5, [_cu]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the climber climbs on to 3 m at agh_speedUp", {
    private _start = [_cm, { (getPosASL (_this select 0)) select 2 }, [_cu]] call skd_fnc_on;
    private _up = [_cm, { [_this select 0, "up", 3 - ((getPosASL (_this select 0)) select 2) + (_this select 1)] call (call skd_lib_backend_rope get "climb") }, [_cu, _bottom], 30] call skd_fnc_on;
    [_up select 0, "==", "CLIMBING_UP", "the climb state is CLIMBING_UP on the way up"] call skd_fnc_expect;
    // The hand climb is slowed by the load the climber carries (CLB-04).
    private _load = [_cm, { ((1 - agh_loadSlowdown * load (_this select 0)) max agh_loadFloor) min 1 }, [_cu]] call skd_fnc_on;
    ["the climb up: result, start and end above the bottom, the hold's length, range, tiredness and the load factor", [_up, _start - _bottom,
        [_cm, { params ["_u", "_b"]; [((getPosASL _u) select 2) - _b, agh_climb_hold get "len", agh_climb_hold get "lenTop", agh_climb_hold get "lenMax", agh_climb_hold get "tired", getStamina _u] }, [_cu, _bottom]] call skd_fnc_on, _load]] call skd_fnc_evidence;
    private _upWant = (3 - (_start - _bottom)) / (agh_speedUp * _load);
    [_up select 1, "~=", [_upWant, 1], format ["the rest of the 3 m up takes %1 s at agh_speedUp, slowed by the load", _upWant]] call skd_fnc_expect;
    [_cm, { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" }, "the climber holds at 3 m", 5, [_cu]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the climber climbs 1 m down at agh_speedDown", {
    private _down = [_cm, { [_this select 0, "down", 1] call (call skd_lib_backend_rope get "climb") }, [_cu], 20] call skd_fnc_on;
    [_down select 0, "==", "CLIMBING_DOWN", "the climb state is CLIMBING_DOWN on the way down"] call skd_fnc_expect;
    private _load = [_cm, { ((1 - agh_loadSlowdown * load (_this select 0)) max agh_loadFloor) min 1 }, [_cu]] call skd_fnc_on;
    [_down select 1, "~=", [1 / (agh_speedDown * _load), 0.5], "1 m down takes 1 / agh_speedDown s, slowed by the load"] call skd_fnc_expect;
    [_cm, { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" }, "the climber holds at 2 m", 5, [_cu]] call skd_fnc_waitUntil;
    [_cm, { ((getPosASL (_this select 0)) select 2) - (_this select 1) }, "~=", [2, 0.1], "the climber is 2 m up", 10, [_cu, _bottom]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["the climber lets go 2 m up: off the rope at once, falling, landing unhurt, the rope free on every machine", {
    private _off = [_cm, {
        params ["_u"];
        [_u] call agh_fnc_letGo;
        (_u getVariable ["agh_climbState", ""]) isEqualTo "OFF"
    }, [_cu]] call skd_fnc_on;
    [_off, "==", true, "the climb state is OFF in the frame of the let go"] call skd_fnc_expect;
    [_cm, { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "the climber lands", 15, [_cu]] call skd_fnc_waitUntil;
    [_cm, { [alive (_this select 0), damage (_this select 0), (_this select 0) getHitPointDamage "HitLegs"] }, "==", [true, 0, 0],
        "the climber is unhurt", 10, [_cu]] call skd_fnc_expectOn;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) && { isNull ((_this select 1) getVariable ["agh_onRope", objNull]) } },
        "the server frees the rope", 5, [_a, _cu]] call skd_fnc_waitUntil;
    [_a, _players] call (bk_rope get "expectAgree");
    {
        private _args = [_x, "agh_holderChanged", 10, 1] call skd_fnc_waitEvent;
        [_args, "==", [_a, objNull], format ["agh_holderChanged reached %1 with the rope freed", _x]] call skd_fnc_expect;
    } forEach _players;
    [_a, _players] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["getting on again and climbing down ends the climb on the ground, standing", {
    [_cm, (_scene get "belowA"), 0] call skd_fnc_place;
    [_cm, { _this call agh_fnc_getOn; true }, [_cu, _a]] call skd_fnc_on;
    [_cm, { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "the climber is HOLDING", 10, [_cu]] call skd_fnc_waitUntil;
    [_cm, { [_this select 0, "down"] call agh_fnc_setClimbInput; true }, [_cu]] call skd_fnc_on;
    [_cm, { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "the climb ends", 5, [_cu]] call skd_fnc_waitUntil;
    [_cm, { alive (_this select 0) }, "==", true, "the climber is alive", 10, [_cu]] call skd_fnc_expectOn;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the climber retrieves the rope from below", {
    [_cm, _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
