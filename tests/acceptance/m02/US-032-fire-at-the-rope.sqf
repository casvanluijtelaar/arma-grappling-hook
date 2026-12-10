// @check US-032 Rifle fire and an explosion at the middle of a rope leave it up with its climber on it, and no action of a player cuts it
// @tags acceptance acceptance-m02 US-032 ROPE-06 CLB-10
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-032 criteria 1 to 3, ROPE-06. p1 hangs low on the long rope on M00's face, its hands 9 m
// below the anchor. Ten 5.56 mm bullets (B_556x45_Ball, 900 m/s), made on the server 5 m out
// from the face, fly into the rope's middle, 6 m below the anchor; then a small explosion
// (HelicopterExploSmall) goes off on the rope 1 m below the anchor, with p1 1 m above the ground, 17 m
// from it (its damage to p1 read and not dealt). After each: the anchor stands, the server still has p1 as
// the holder and the rope's length as before, p1 is on the rope as it was, and p1's machine still
// draws the rope from the lip. Criterion 2's other side, falling unconscious or dying, is CLB-05's
// check and M00's CTL-02-3. Criterion 3: no scroll-menu action offered to p1, at the foot of the
// rope or on it, has "cut" in its title.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;

private _held = {
    params ["_what", "_anchor", "_unit", "_before"];
    ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_length", -1]] }, "==", [true, _unit, _before select 1], format ["%1: the rope stays up, held by p1, its length as before", _what], 3, [_anchor]] call skd_fnc_expectOn;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], (player getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0), ((getPosASL player) distance (_this select 1)) < 0.2, count ((_this select 0) getVariable ["agh_ropeDrawn", []]) > 1] }, "==", ["HOLDING", true, true, true], format ["%1: p1 stays on the rope where it was, and draws it", _what], 3, [_anchor, _before select 0]] call skd_fnc_expectOn;
};

["rifle fire at the rope's middle", {
    params ["_top", "_anchor", "_unit", "_held"];
    [_top - 9 - 1.6] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _before = [["p1", { getPosASL player }] call skd_fnc_on, ["server", { (_this select 0) getVariable ["agh_length", -1] }, [_anchor]] call skd_fnc_on];
    ["server", {
        params ["_top"];
        for "_i" from 0 to 9 do {
            private _at = [100 + 0.04 * (_i - 5), 124.35, _top - 6 + 0.04 * (_i - 5)];
            private _from = _at vectorAdd [0, -5, 0.5];
            private _b = createVehicle ["B_556x45_Ball", ASLToATL _from, [], 0, "CAN_COLLIDE"];
            _b setPosASL _from;
            _b setVelocity ((vectorNormalized (_at vectorDiff _from)) vectorMultiply 900);
        };
        true
    }, [_top]] call skd_fnc_on;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 1.5 }, "the bullets land", 5, [_t]] call skd_fnc_waitUntil;
    ["after rifle fire", _anchor, _unit, _before] call _held;
}, [_top, _anchor, _unit, _held]] call skd_fnc_step;

["an explosion on the rope", {
    params ["_top", "_anchor", "_unit", "_held"];
    // p1 goes down to 1 m above the ground, 17 m from the blast: ACE's medical, which the
    // recording of damage does not hold back, knocks out a climber 8 m from it.
    [getTerrainHeightASL [100, 122] + 1, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _before = [["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); getPosASL player }] call skd_fnc_on, ["server", { (_this select 0) getVariable ["agh_length", -1] }, [_anchor]] call skd_fnc_on];
    ["server", {
        params ["_top"];
        private _e = createVehicle ["HelicopterExploSmall", [100, 124.35, 0], [], 0, "CAN_COLLIDE"];
        _e setPosASL [100, 124.35, _top - 1];
        true
    }, [_top]] call skd_fnc_on;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "the explosion is over", 5, [_t]] call skd_fnc_waitUntil;
    ["after the explosion", _anchor, _unit, _before] call _held;
    private _hits = ["p1", { private _h = call ((call skd_lib_acceptance_m00) get "hits"); call ((call skd_lib_acceptance_m00) get "recStop"); _h }] call skd_fnc_on;
    ["the explosion's damage to p1, read and not dealt", _hits] call skd_fnc_evidence;
}, [_top, _anchor, _unit, _held]] call skd_fnc_step;

["no action cuts the rope", {
    private _cut = { ((actionIDs player) apply { (player actionParams _x) select 0 }) select { "cut" in toLower _x } };
    private _on = ["p1", _cut] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
    ["p1", [100, 123.6, getTerrainHeightASL [100, 123.6]], 0] call skd_fnc_place;
    private _foot = ["p1", _cut] call skd_fnc_on;
    ["actions with ""cut"" in the title: on the rope, at its foot", [_on, _foot]] call skd_fnc_evidence;
    [_on + _foot, "==", [], "no action of a player cuts the rope"] call skd_fnc_expect;
}] call skd_fnc_step;
