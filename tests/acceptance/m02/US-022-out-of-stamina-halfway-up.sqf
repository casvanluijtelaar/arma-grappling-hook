// @check US-022 On a rope climbing up, climbing down, walking the wall and a push off drain half a second of stamina a second, holding on gives it back and sliding keeps it; out of stamina, climbing up, walking the wall and push off stop with the "out of stamina" refusal, holding, climbing down, sliding and letting go still work, and climbing up works again as soon as some stamina is back
// @tags acceptance acceptance-m02 US-022 US-066 US-067 CLB-04 CLB-11 CLB-12 FB-03
// @setups sp-cba dedicated-hc-cba
// @timeout 300
//
// US-022 criteria 1 to 3, US-066 criterion 5, US-067 criterion 6, CLB-04, without ACE advanced
// fatigue. The ACE setups run with ACE's advanced fatigue on, where the game's stamina is off and
// the mod drains and blocks nothing (docs/climbing.md, "Stamina and load"); stamina on a rope
// under ACE is DEF-02's (plan/deferred/02-ace-fatigue-on-the-rope.md), so this check names the
// setups without ACE.
// 1. The rates (spec/04-functional-requirements.md, section 1, "Climbing stamina rates"), each read
//    from p1's frame log (getStamina) from 1 s after the key is pressed, once the state of the move
//    plays, over the game's mission time, with p1 set to 20 s of stamina at the press, so that no
//    reading runs into an empty or a full stamina bar: climbing up, climbing down and walking the wall drain 0.5 s of stamina a second, within
//    25 %; holding on gives it back at the rate standing still on the ground does (CLB-04), within
//    10 %, which step 7 reads the same way with the same load; sliding changes it by no more than 0.1 a
//    second; a push off drains 0.5 a second within 25 % for as long as it lasts.
// 2. Stamina on the rope is the game's own, which a script may set: p1, with 3 s of stamina left,
//    holds climb up until it runs out. It holds on (HOLDING, on the rope), its machine raises
//    agh_refused [p1, "noStamina"], the reason whose hint is "Too tired to climb." (FB-03; the text
//    is the user's in G7), and with the key held 2 s more it does not climb.
// 3. Climbing down works and takes stamina back to zero. Still holding climb down, which keeps it
//    there, push off and move right are each refused with noStamina and do not act. Sliding works.
// 4. Held still until 1 s of stamina is back, p1 climbs up again.
// 5. At zero, with the game's stamina turned off for p1 (enableStamina false), the block is off and
//    p1 climbs up (CLB-04).
// 6. Out of stamina once more, p1 lets go: it still works.
// 7. Off the rope p1 stands still, and its stamina comes back as it did holding on. The game gives
//    a soldier more or less of it a second by their load, so both are read with one load.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten"); player enableStamina true }, [], "p1"] call skd_fnc_cleanup;

// (body) The stamina a second p1 gains (negative: loses) with _key held ("" holds on), from 1 s
// after the press over _secs s. Returns [a second, over s, climb states meanwhile].
private _rate = {
    params ["_key", "_secs"];
    private _t = ["p1", { player setStamina 20; diag_tickTime }] call skd_fnc_on;
    if (_key isNotEqualTo "") then { ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey };
    ["p1", { diag_tickTime > (_this select 0) + 1 + (_this select 1) }, format ["%1 s of %2", _secs, _key], _secs + 8, [_t, _secs]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t"];
        private _rows = [_t + 1] call ((call skd_lib_acceptance_m02) get "since");
        private _a = _rows select 0;
        private _b = _rows select (count _rows - 1);
        private _states = [];
        { _states pushBackUnique (_x select 1) } forEach _rows;
        private _dt = ((_b select 6) - (_a select 6)) max 0.001;
        [((_b select 3) - (_a select 3)) / _dt, _dt, _states]
    }, [_t]] call skd_fnc_on;
    if (_key isNotEqualTo "") then { ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey };
    _r
};

["the stamina rates on the rope", {
    params ["_top", "_rate"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    [_top - 8] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _up = ["agh_climbUp", 5] call _rate;
    private _down = ["agh_climbDown", 5] call _rate;
    private _walk = ["agh_moveRight", 5] call _rate;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    private _t0 = ["p1", { player setStamina 20; diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 5 }, "the push off ends", 10, [_t0]] call skd_fnc_waitUntil;
    private _push = ["p1", {
        params ["_t0"];
        private _rows = ([_t0] call ((call skd_lib_acceptance_m02) get "since")) select { (_x select 1) isEqualTo "PUSHING_OFF" };
        if (count _rows < 5) exitWith { [0, 0] };
        private _a = _rows select 0;
        private _b = _rows select (count _rows - 1);
        private _dt = ((_b select 6) - (_a select 6)) max 0.001;
        [((_b select 3) - (_a select 3)) / _dt, _dt]
    }, [_t0]] call skd_fnc_on;
    private _hold = ["", 4] call _rate;
    private _slide = ["agh_slide", 1] call _rate;
    ["stamina a second, over s: climbing up, climbing down, walking the wall, a push off, holding on, sliding", [_up, _down, _walk, _push, _hold, _slide]] call skd_fnc_evidence;
    {
        _x params ["_what", "_r"];
        [abs ((_r select 0) + 0.5), "<=", 0.125, format ["%1 drains half a second of stamina a second, %2 a second", _what, _r select 0]] call skd_fnc_expect;
    } forEach [["climbing up", _up], ["climbing down", _down], ["walking the wall", _walk], ["a push off, while it lasts,", _push]];
    [_hold select 0, ">", 0.5, "holding on gives stamina back"] call skd_fnc_expect;
    acc_m02_holdRate = [_hold select 0, ["p1", { load player }] call skd_fnc_on];
    [_slide select 2, "==", ["SLIDING"], "p1 slides all the while its stamina is read"] call skd_fnc_expect;
    [abs (_slide select 0), "<=", 0.1, format ["sliding keeps stamina, %1 a second", _slide select 0]] call skd_fnc_expect;
}, [_top, _rate]] call skd_fnc_step;

// (body) p1, at rest 8 m below the top, is left 3 s of stamina and holds climb up until its
// machine refuses it with noStamina. Ends with the key held.
private _outOfBreath = {
    params ["_top"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    [_top - 8] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", { acc_m02_refused = []; player setStamina 3; true }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_UP", "with 3 s of stamina p1 climbs up", 3] call skd_fnc_expectOn;
    private _out = ["p1", { (acc_m02_refused findIf { ((_x select 1) select 1) isEqualTo "noStamina" }) >= 0 }, "p1 climbs up until it runs out of stamina", 25] call skd_fnc_tryWaitUntil;
    [_out, "==", true, "climbing up runs p1 out of stamina and its machine raises agh_refused noStamina"] call skd_fnc_expect;
};

["out of stamina, climbing up stops and p1 holds on", {
    params ["_outOfBreath", "_top"];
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

// (body) p1, left at most 2 s of stamina, holds climb down until its stamina is zero. Ends with the
// key held, so it stays zero.
private _downToZero = {
    private _z = ["p1", { player setStamina (2 min getStamina player); (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_DOWN", "climb down puts p1 CLIMBING_DOWN", 3] call skd_fnc_expectOn;
    ["p1", { getStamina player <= 0 }, "climbing down takes p1's stamina to zero", 25] call skd_fnc_waitUntil;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 0.4 }, "p1 climbs down", 6, [_z]] call skd_fnc_waitUntil;
};

["out of stamina, climbing down works, and push off and walking the wall are refused", {
    params ["_downToZero"];
    call _downToZero;
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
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
            [(acc_m02_log apply { _x select 1 }) select { _x in ["MOVING_SIDEWAYS", "PUSHING_OFF"] }, selectMax (acc_m02_log apply { (_x select 2) distance2D _p0 }), selectMax (acc_m02_log apply { _x select 3 })]
        }] call skd_fnc_on;
        [format ["%1 out of stamina (%2 s of stamina at the press): states MOVING_SIDEWAYS or PUSHING_OFF, the most p1 moved across the ground, the most stamina", _x, _s], _r] call skd_fnc_evidence;
        [_r select 2, "<=", 0, "p1's stamina stays zero"] call skd_fnc_expect;
        [count (_r select 0), "==", 0, format ["%1 does not act out of stamina", _x]] call skd_fnc_expect;
        [_r select 1, "<", 0.05, format ["%1 does not move p1 out of stamina", _x]] call skd_fnc_expect;
    } forEach ["agh_pushOff", "agh_moveRight"];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], ((getPosASL player) select 2) < (_this select 0) - 0.2] }, "==", ["CLIMBING_DOWN", true], "p1 still climbs down out of stamina", 3, [_z]] call skd_fnc_expectOn;
}, [_downToZero]] call skd_fnc_step;

["out of stamina, sliding works", {
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_slide", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "SLIDING", "out of stamina, slide puts p1 SLIDING", 3] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 0.3 }, "out of stamina, p1 slides down", 5, [_z]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_slide", "up"] call skd_fnc_pressKey;
}] call skd_fnc_step;

["held still, stamina recovers, and climbing up works again at once", {
    params ["_top", "_downToZero"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    [_top - 8] call ((call skd_lib_acceptance_m02) get "holdAt");
    call _downToZero;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", { getStamina player >= 1 }, "held still, p1's stamina comes back to 1 s", 10] call skd_fnc_waitUntil;
    private _s = ["p1", { acc_m02_refused = []; getStamina player }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_UP", format ["with %1 s of stamina back p1 climbs up again", _s], 2] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["stamina when p1 pressed climb up again, s", _s] call skd_fnc_evidence;
    [_s, "<", 5, "p1 climbs up again with little stamina back"] call skd_fnc_expect;
}, [_top, _downToZero]] call skd_fnc_step;

["with the game's stamina turned off the block is off", {
    params ["_top", "_downToZero"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    [_top - 8] call ((call skd_lib_acceptance_m02) get "holdAt");
    call _downToZero;
    private _z = ["p1", { player enableStamina false; acc_m02_refused = []; (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 2) > (_this select 0) + 0.5 }, "with enableStamina false p1 climbs up 0.5 m from where its stamina was zero", 10, [_z]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _r = ["p1", { private _r = [getStamina player, isStaminaEnabled player, acc_m02_refused apply { (_x select 1) select 1 }]; player enableStamina true; _r }] call skd_fnc_on;
    ["with the game's stamina off: [getStamina, isStaminaEnabled, refusals]", _r] call skd_fnc_evidence;
    [_r select 2, "==", [], "with the game's stamina off nothing is refused for stamina"] call skd_fnc_expect;
}, [_top, _downToZero]] call skd_fnc_step;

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

["standing still on the ground gives stamina back as holding on does", {
    ["p1", [100, 112, getTerrainHeightASL [100, 112]], 0] call skd_fnc_place;
    private _t = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); player setStamina 20; diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 5 }, "p1 stands still 5 s", 12, [_t]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        private _rows = [(_this select 0) + 1] call ((call skd_lib_acceptance_m02) get "since");
        private _a = _rows select 0;
        private _b = _rows select (count _rows - 1);
        [((_b select 3) - (_a select 3)) / (((_b select 6) - (_a select 6)) max 0.001), load player]
    }, [_t]] call skd_fnc_on;
    ["stamina a second, and the load: standing still, holding on", [_r, acc_m02_holdRate]] call skd_fnc_evidence;
    [_r select 1, "==", acc_m02_holdRate select 1, "p1 carries the same load in both"] call skd_fnc_expect;
    [abs ((acc_m02_holdRate select 0) - (_r select 0)), "<=", 0.1 * (_r select 0), format ["holding on gives back %1 s of stamina a second, as standing still does, %2", acc_m02_holdRate select 0, _r select 0]] call skd_fnc_expect;
}] call skd_fnc_step;
