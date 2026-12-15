// @check US-022 Out of stamina on a rope, climbing up, walking the wall and push off stop with the "out of stamina" refusal, while holding, climbing down, sliding and letting go still work; held still, stamina recovers and climbing up works again once p1 could sprint again
// @tags acceptance acceptance-m02 US-022 US-066 US-067 CLB-04 CLB-11 CLB-12 FB-03
// @setups sp-cba dedicated-hc-cba
// @timeout 330
//
// US-022 criteria 1 to 3, US-066 criterion 5, US-067 criterion 6, CLB-04, without ACE advanced
// fatigue. The ACE setups run with ACE's advanced fatigue on, where ACE keeps the player's
// stamina and the mod leaves it alone (docs/climbing.md, "Stamina and load"); stamina on a rope
// under ACE is DEF-02's (plan/deferred/02-ace-fatigue-on-the-rope.md), so this check names the
// setups without ACE. Switching ACE's setting off for a check does not stop ACE's own fatigue
// loop, which went on setting p1's stamina (run r-20261210-163022-46).
// Rested, p1 climbs up 4 s and walks the wall 4 s: each drains about a second of stamina a second
// (getStamina, within 25 %); a push off drains about one second (0.6 to 1.5 s of stamina).
// On a rope the climber's machine keeps the stamina itself, so the check runs p1 out of breath
// the way a player does: from near the bottom it holds climb up until climbing up stops, climbing
// down 2 m each time it nears the top, so it runs out below the top (CLB-04 lets stamina recover
// at the top, and at the default 0.6 m/s of section 1 a rested climber reaches it first). Then
// p1 holds on (HOLDING, on the rope), its machine raises agh_refused [p1, "noStamina"], the
// reason whose hint is "Too tired to climb." (FB-03; the text is the user's in G7), and with the
// key held 2 s more it does not climb. Climbing down still works and keeps p1 out of breath;
// between two climbs down, push off and move right are refused with noStamina and do not move
// it. Sliding still works. Held still, its stamina recovers; below 10 s of stamina
// (docs/climbing.md, "Stamina and load"; spec/04-functional-requirements.md, "Out of stamina")
// climb up is still refused; at 10 s it climbs again. Last, climbed out of breath once more,
// p1 lets go: it still works.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;

private _hold = {
    params ["_key", "_secs"];
    private _s0 = ["p1", { getStamina player }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 held %2 s", _key, _secs], _secs + 5, [_t, _secs]] call skd_fnc_waitUntil;
    private _s1 = ["p1", { [getStamina player, diag_tickTime] }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    [_s0 - (_s1 select 0), (_s1 select 1) - _t]
};

["climbing up, walking the wall and push off drain stamina", {
    params ["_top", "_hold"];
    [_top - 8] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _up = ["agh_climbUp", 4] call _hold;
    private _walk = ["agh_moveRight", 4] call _hold;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    private _s0 = ["p1", { getStamina player }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "PUSHING_OFF", "p1 pushes off", 3] call skd_fnc_expectOn;
    private _push = _s0 - (["p1", { getStamina player }] call skd_fnc_on);
    ["stamina drained [s of stamina, s]: climbing up, walking the wall; one push off", [_up, _walk, _push]] call skd_fnc_evidence;
    [abs ((_up select 0) / (_up select 1) - 1), "<=", 0.25, "climbing up drains a second of stamina a second"] call skd_fnc_expect;
    [abs ((_walk select 0) / (_walk select 1) - 1), "<=", 0.25, "walking the wall drains stamina as climbing up does"] call skd_fnc_expect;
    [_push >= 0.6 && { _push <= 1.5 }, "==", true, format ["a push off costs the stamina of a second of climbing up (%1 s)", _push]] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
}, [_top, _hold]] call skd_fnc_step;

// p1 holds climb up until its machine refuses it with noStamina, and ends with the key held. At
// the default 0.6 m/s a rested climber reaches the top of the 18 m face before running out, and
// the top lets stamina recover (CLB-04), so whenever p1's feet come within 4 m of the top, _top
// ASL, it lets climb up go, holds climb down for 2 m, which drains stamina as climbing up does,
// and holds climb up again: out of breath on the rope below the top, as a player who climbs up
// and down it is.
private _outOfBreath = {
    params ["_top"];
    ["p1", { acc_m02_refused = []; true }] call skd_fnc_on;
    private _out = false;
    for "_i" from 1 to 20 do {
        if (_out) exitWith {};
        ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
        ["p1", { (acc_m02_refused findIf { ((_x select 1) select 1) isEqualTo "noStamina" }) >= 0 || { ((getPosASL player) select 2) >= (_this select 0) - 4 } }, "p1 climbs up until it runs out of stamina or nears the top", 60, [_top]] call skd_fnc_waitUntil;
        _out = ["p1", { (acc_m02_refused findIf { ((_x select 1) select 1) isEqualTo "noStamina" }) >= 0 }] call skd_fnc_on;
        if (!_out) then {
            ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
            private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
            ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
            ["p1", { ((getPosASL player) select 2) <= (_this select 0) - 2 }, "p1 climbs down 2 m", 10, [_z]] call skd_fnc_waitUntil;
            ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
        };
    };
    [_out, "==", true, "climbing up and down runs p1 out of stamina and its machine raises agh_refused noStamina"] call skd_fnc_expect;
};

["out of stamina, climbing up stops and p1 holds on", {
    params ["_outOfBreath", "_top"];
    [getTerrainHeightASL [100, 122] + 1, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    [_top] call _outOfBreath;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s more with the key held", 8, [_t]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t"];
        private _rows = [_t] call ((call skd_lib_acceptance_m02) get "since");
        [(_rows apply { _x select 1 }) select { _x isNotEqualTo "HOLDING" }, (((_rows select (count _rows - 1)) select 2) select 2) - (((_rows select 0) select 2) select 2), acc_m02_refused apply { _x select 1 }, getStamina player, count (_rows select { !(_x select 5) })]
    }, [_t]] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["out of stamina with climb up held 2 s more: states off HOLDING, height gained, refusals, stamina, frames off the rope", _r] call skd_fnc_evidence;
    [_r select 0, "==", [], "climbing up stops and p1 holds on"] call skd_fnc_expect;
    [_r select 1, "<", 0.05, "p1 does not climb up out of stamina"] call skd_fnc_expect;
    [_r select 4, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
    [((_r select 2) select 0) select 0, "==", ["p1"] call skd_fnc_player, "the refusal names p1"] call skd_fnc_expect;
}, [_outOfBreath, _top]] call skd_fnc_step;

private _down = {
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_DOWN", "out of stamina, climb down puts p1 CLIMBING_DOWN", 3] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 0.4 }, "out of stamina, p1 climbs down", 6, [_z]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
};

["out of stamina, climbing down works, and push off and walking the wall are refused", {
    params ["_down"];
    call _down;
    {
        ["p1", { acc_m02_refused = []; call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        private _s = ["p1", { getStamina player }] call skd_fnc_on;
        if (_x isEqualTo "agh_pushOff") then { ["p1", "Grappling hooks", _x] call skd_fnc_pressKey } else { ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey };
        ["p1", { (acc_m02_refused findIf { ((_x select 1) select 1) isEqualTo "noStamina" }) >= 0 }, format ["%1 is refused with noStamina", _x], 3] call skd_fnc_waitUntil;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 1 }, "1 s passes", 5, [_t]] call skd_fnc_waitUntil;
        if (_x isNotEqualTo "agh_pushOff") then { ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey };
        private _r = ["p1", {
            private _p0 = (acc_m02_log select 0) select 2;
            [(acc_m02_log apply { _x select 1 }) select { _x in ["MOVING_SIDEWAYS", "PUSHING_OFF"] }, selectMax (acc_m02_log apply { (_x select 2) distance _p0 })]
        }] call skd_fnc_on;
        [format ["%1 out of stamina (%2 s of stamina at the press): states MOVING_SIDEWAYS or PUSHING_OFF, the most p1 moved", _x, _s], _r] call skd_fnc_evidence;
        [_s, "<", 10, "p1 is still out of breath at the press"] call skd_fnc_expect;
        [count (_r select 0), "==", 0, format ["%1 does not act out of stamina", _x]] call skd_fnc_expect;
        [_r select 1, "<", 0.05, format ["%1 does not move p1 out of stamina", _x]] call skd_fnc_expect;
        call _down;
    } forEach ["agh_pushOff", "agh_moveRight"];
}, [_down]] call skd_fnc_step;

["out of stamina, sliding works", {
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_slide", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "SLIDING", "out of stamina, slide puts p1 SLIDING", 3] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 0.3 }, "out of stamina, p1 slides down", 5, [_z]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_slide", "up"] call skd_fnc_pressKey;
}] call skd_fnc_step;

["held still, stamina recovers, and climbing up works again at 10 s", {
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    private _s0 = ["p1", { [getStamina player, diag_tickTime] }] call skd_fnc_on;
    ["p1", { getStamina player >= 5 }, "p1's stamina recovers to 5 s while it holds still", 30] call skd_fnc_waitUntil;
    private _s1 = ["p1", { [getStamina player, diag_tickTime] }] call skd_fnc_on;
    ["p1", { acc_m02_refused = []; call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 1 }, "1 s with climb up held", 5, [_t]] call skd_fnc_waitUntil;
    private _early = ["p1", { [getStamina player, (acc_m02_log apply { _x select 1 }) select { _x isEqualTo "CLIMBING_UP" }, acc_m02_refused apply { (_x select 1) select 1 }] }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["stamina recovering: [s, tick] at rest and at 5 s; climb up held 1 s then: stamina, CLIMBING_UP frames, refusals", [_s0, _s1, _early]] call skd_fnc_evidence;
    [_early select 0, "<", 10, "the climb up is tried below 10 s of stamina"] call skd_fnc_expect;
    [count (_early select 1), "==", 0, "below 10 s of stamina climbing up stays blocked"] call skd_fnc_expect;
    ["p1", { getStamina player >= 10.5 }, "p1's stamina recovers past 10 s", 30] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_UP", "with 10 s of stamina p1 climbs up again", 3] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
}] call skd_fnc_step;

["out of stamina, let go still works", {
    params ["_outOfBreath", "_top"];
    [_top] call _outOfBreath;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "p1 lets go out of stamina", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}, [_outOfBreath, _top]] call skd_fnc_step;
