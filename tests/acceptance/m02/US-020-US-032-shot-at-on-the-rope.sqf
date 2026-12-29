// @check US-020 A bullet that wounds p1 leaves it on the rope at its height, able to climb and slide; rifle fire and a blast at the rope leave it up with p1 on it; and knocked out, p1 falls off to the foot of the wall below where it hung and the rope is free
// @tags acceptance acceptance-m02 US-020 US-032 CLB-05 CLB-10 ROPE-06 CMP-01 M02-001 M02-010 M02-013
// @setups sp-cba sp-cba-ace
// @timeout 180
//
// US-020 criteria 1 and 2 and US-032 criteria 1 to 3. The damage of the blast and of the fall is read and not dealt.
// CLB-05 has a player who goes down "released and fall"; in every frame from the knock out until p1 is awake, its
// body is within 1 m across the ground of where it hung, the bar of M02-010 and M02-013.

private _m2 = call skd_lib_acceptance_m02;
private _m0 = call skd_lib_acceptance_m00;
[] call ((call skd_lib_acceptance_m14) get "begin");
(call (_m2 get "onRope")) params ["_top", "_anchor"];
private _g = _top - 18;

// (body) p1 holds the rope where it was at _p, and the server has it there.
private _stays = {
    params ["_what", "_anchor", "_p"];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], (player getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0), (getPosASL player) distance (_this select 1) < 0.1] }, "==", ["HOLDING", true, true], format ["%1: p1 hangs where it hung", _what], 3, [_anchor, _p]] call skd_fnc_expectOn;
    ["server", { [isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull]] }, "==", [false, ["p1"] call skd_fnc_player], format ["%1: the rope is up with p1 on it", _what], 3, [_anchor]] call skd_fnc_expectOn;
};

["a bullet hits p1, which stays on and climbs on", {
    params ["_top", "_anchor", "_stays"];
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _p = ["p1", {
        acc_m02_hits = [];
        acc_m02_hitEh = player addEventHandler ["HandleDamage", { acc_m02_hits pushBack (_this select 2); nil }];
        private _to = player modelToWorldVisualWorld (player selectionPosition "pelvis");
        private _from = _to vectorAdd [0, -3, 0];
        private _b = createVehicleLocal ["B_9x21_Ball", ASLToATL _from, [], 0, "CAN_COLLIDE"];
        _b setPosASL _from;
        _b setVelocity ((vectorNormalized (_to vectorDiff _from)) vectorMultiply 390);
        getPosASL player
    }] call skd_fnc_on;
    [{ if (!isNil "acc_m02_hitEh") then { player removeEventHandler ["HandleDamage", acc_m02_hitEh]; acc_m02_hitEh = nil } }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { acc_m02_hits isNotEqualTo [] && { alive player } }, "the bullet hits p1, which lives", 3] call skd_fnc_waitUntil;
    ["wounded", _anchor, _p] call _stays;
    { [_x select 0, [_x select 1], 3] call ((call skd_lib_acceptance_m14) get "until") } forEach [["agh_climbUp", "CLIMBING_UP"], ["agh_climbDown", "CLIMBING_DOWN"], ["agh_slide", "SLIDING"]];
}, [_top, _anchor, _stays]] call skd_fnc_step;

["the rope is shot at and blasted at its middle", {
    params ["_top", "_g", "_anchor", "_stays"];
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    // Unhurt in this step: ACE knocks out a wounded climber in a blast, who then falls off (CLB-05).
    [{ player allowDamage true }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { player allowDamage false; true }] call skd_fnc_on;
    [_g + 1, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _p = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", {
        params ["_top"];
        for "_i" from 0 to 9 do {
            private _at = [100 + 0.04 * (_i - 5), 124.35, _top - 6 + 0.04 * (_i - 5)];
            private _from = _at vectorAdd [0, -5, 0.5];
            private _b = createVehicle ["B_556x45_Ball", ASLToATL _from, [], 0, "CAN_COLLIDE"];
            _b setPosASL _from;
            _b setVelocity ((vectorNormalized (_at vectorDiff _from)) vectorMultiply 900);
        };
        private _e = createVehicle ["HelicopterExploSmall", [100, 124.35, 0], [], 0, "CAN_COLLIDE"];
        _e setPosASL [100, 124.35, _top - 1];
        true
    }, [_top]] call skd_fnc_on;
    [2] call ((call skd_lib_acceptance_m03) get "pass");
    ["shot at", _anchor, _p] call _stays;
    ["p1", { player allowDamage true; true }] call skd_fnc_on;
    ["p1", { ((actionIDs player) apply { toLower ((player actionParams _x) select 0) }) select { "cut" in _x } }, "==", [], "no action cuts the rope", 2] call skd_fnc_expectOn;
}, [_top, _g, _anchor, _stays]] call skd_fnc_step;

["knocked out, p1 falls off and the rope is free", {
    params ["_g", "_anchor"];
    [_g + 3] call ((call skd_lib_acceptance_m02) get "holdAt");
    [{ if (!isNil "ace_medical_fnc_setUnconscious") then { [player, false] call ace_medical_fnc_setUnconscious } else { player setUnconscious false } }, [], "p1"] call skd_fnc_cleanup;
    private _hung = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); [diag_tickTime, getPosASL player] }] call skd_fnc_on;
    ["p1", { if (!isNil "ace_medical_fnc_setUnconscious") then { [player, true, 30, true] call ace_medical_fnc_setUnconscious } else { player setUnconscious true }; true }] call skd_fnc_on;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "p1 is off the rope", 1] call skd_fnc_expectOn;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the rope is free", 2, [_anchor]] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) + 0.5 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 falls to the ground and lies still", 15, [_g]] call skd_fnc_waitUntil;
    ["p1", { if (!isNil "ace_medical_fnc_setUnconscious") then { [player, false] call ace_medical_fnc_setUnconscious } else { player setUnconscious false }; true }] call skd_fnc_on;
    ["p1", { lifeState player in ["HEALTHY", "INJURED"] && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" } }, "p1 wakes, off any rope", 20] call skd_fnc_waitUntil;
    private _fall = ["p1", {
        params ["_t", "_p"];
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _next = 0;
        private _rows = ([_t] call ((call skd_lib_acceptance_m02) get "since")) apply { [(_x select 0) - _t, _x select 2, (_x select 2) distance2D _p] };
        [selectMax (_rows apply { _x select 2 }), (getPosASL player) distance2D _p, _rows select { if ((_x select 0) >= _next) then { _next = (_x select 0) + 0.2; true } else { false } }]
    }, _hung] call skd_fnc_on;
    ["knocked out: the farthest from below where p1 hung, m; awake, m; the fall [s, feet, m] every 0.2 s", _fall] call skd_fnc_evidence;
    [_fall select 0, "<", 1, "p1 falls to the foot of the wall, below where it hung, m"] call skd_fnc_expect;
}, [_g, _anchor]] call skd_fnc_step;
["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
