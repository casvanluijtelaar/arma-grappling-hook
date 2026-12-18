// @check US-020 Hit by a bullet and still awake, p1 stays on the rope at the same height and can climb up, climb down, slide and let go
// @tags acceptance acceptance-m02 US-020 CLB-05 CLB-10
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-020 criteria 1 and 2, CLB-05's first sentence. p1 hangs halfway down the face, at rest. A
// 9 mm bullet (B_9x21_Ball, 390 m/s), made on p1's machine 3 m behind it, flies into its drawn
// pelvis, where the legs join it. The check reads that p1 was hit (its damage rose, HitPart or HandleDamage, read on p1's
// machine) and is alive and awake (lifeState, and with ACE ace_isUnconscious); then within 2 s
// p1 is still on the rope, HOLDING, its feet within 0.05 m of where they were, and the server
// still has it as the holder. It then climbs up, climbs down and slides, each 0.3 m at least
// while its key is held, and lets go.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;

["a bullet in the leg", {
    params ["_top", "_anchor", "_unit"];
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _r = ["p1", {
        acc_m02_hits = [];
        acc_m02_hitEh = player addEventHandler ["HandleDamage", { acc_m02_hits pushBack [_this select 1, _this select 2, _this select 4]; nil }];
        private _p0 = getPosASL player;
        // The drawn body hangs from the hip, leant back with the thighs level (CLB-01), so the shot
        // aims at the drawn pelvis, where the legs join it, read as M02's "limbs" reads the joints.
        private _leg = player modelToWorldVisualWorld (player selectionPosition "pelvis");
        private _from = _leg vectorAdd [0, -3, 0];
        private _b = createVehicleLocal ["B_9x21_Ball", ASLToATL _from, [], 0, "CAN_COLLIDE"];
        _b setPosASL _from;
        _b setVelocity ((vectorNormalized (_leg vectorDiff _from)) vectorMultiply 390);
        private _to = _leg vectorAdd ((vectorNormalized (_leg vectorDiff _from)) vectorMultiply 2);
        acc_m02_shotPath = [_from, _leg, (lineIntersectsSurfaces [_from, _to, objNull, objNull, true, 5, "FIRE", "GEOM"]) apply { [_x select 0, typeOf (_x select 2), ((_x select 2) isEqualTo player) || { (_x select 3) isEqualTo player }] }];
        [_p0, damage player]
    }] call skd_fnc_on;
    private _hit = ["p1", { count acc_m02_hits > 0 }, "the bullet hits p1", 3] call skd_fnc_tryWaitUntil;
    ["the shot: [from, the leg aimed at, what the fire geometry meets on the path: [point, type, p1]]", ["p1", { acc_m02_shotPath }] call skd_fnc_on] call skd_fnc_evidence;
    [_hit, "==", true, "the bullet hits p1"] call skd_fnc_expect;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s pass", 5, [_t]] call skd_fnc_waitUntil;
    private _after = ["p1", {
        player removeEventHandler ["HandleDamage", acc_m02_hitEh];
        [acc_m02_hits, damage player, alive player, lifeState player, player getVariable ["ACE_isUnconscious", false], player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull]), getPosASL player]
    }] call skd_fnc_on;
    ["the hit: [feet before, damage before]; [hits (selection, damage, ammo), damage, alive, life state, ACE unconscious, state, on rope, feet]", [_r, _after]] call skd_fnc_evidence;
    _after params ["_hits", "_damage", "_alive", "_life", "_aceUnc", "_state", "_on", "_p"];
    [(_alive && { !(_life in ["INCAPACITATED", "DEAD", "DEAD-RESPAWN", "DEAD-SWITCHING"]) } && { !_aceUnc }), "==", true, "p1 is alive and awake after the hit"] call skd_fnc_expect;
    [[_state, _on], "==", ["HOLDING", true], "p1 stays on the rope, holding"] call skd_fnc_expect;
    [_p distance (_r select 0), "<", 0.05, "p1 stays at the same height"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, "the server still has p1 as the holder", 2, [_anchor]] call skd_fnc_expectOn;
}, [_top, _anchor, _unit]] call skd_fnc_step;

["wounded, p1 climbs up, climbs down, slides and lets go", {
    {
        _x params ["_key", "_state", "_sign"];
        private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["wounded, %1 puts p1 %2", _key, _state], 2] call skd_fnc_expectOn;
        ["p1", { ((((getPosASL player) select 2) - (_this select 0)) * (_this select 1)) >= 0.3 }, format ["wounded, p1 moves 0.3 m with %1", _key], 6, [_z, _sign]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    } forEach [["agh_climbUp", "CLIMBING_UP", 1], ["agh_climbDown", "CLIMBING_DOWN", -1], ["agh_slide", "SLIDING", -1]];
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "wounded, p1 lets go", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}] call skd_fnc_step;
