// The rope kit's code on p1 (acceptance/docs/shakedown-suite.md, "The rope kit"). Shakedown compiles this file on every
// machine as skd_lib_kit; a rope check runs it on p1 with ["p1", { call skd_lib_kit }] call skd_fnc_on, which defines
// the acc_fnc_ helpers there. Written from spec/07-tech-stack.md, section 6, and docs/placed-rope.md. What p1 hears of
// the mod is recorded by the check (skd_fnc_record), so nothing here listens to an event, and the "why" texts below
// leave the refusals out: the body adds them from the recorded agh_refused events.
acc_g = 9.81;
acc_ace = isClass (configFile >> "CfgPatches" >> "ace_medical");
// [{condition}, ceiling] call acc_fnc_poll: polls each frame until the condition holds or the ceiling passes.
acc_fnc_poll = {
    params ["_cond", "_ceil"];
    private _end = diag_tickTime + _ceil;
    waitUntil { (call _cond) || { diag_tickTime > _end } };
    call _cond
};
// unit call acc_fnc_hAbove: the height of the unit's feet above the first surface below it.
acc_fnc_hAbove = {
    private _p = getPosASL _this;
    private _hit = lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.05], _p vectorAdd [0, 0, -60], _this, objNull, true, 1, "GEOM", "NONE"];
    if (_hit isEqualTo []) then { (getPosATL _this) select 2 } else { (_p select 2) - (((_hit select 0) select 0) select 2) }
};
// unit call acc_fnc_heal: ACE's full heal with ACE, then no damage; waits until a living unit is awake.
acc_fnc_heal = {
    private _v = _this;
    if (acc_ace) then { [_v] call ace_medical_treatment_fnc_fullHealLocal };
    _v setDamage 0;
    if (alive _v) then { [{ lifeState _v in ["HEALTHY", "INJURED"] }, 5] call acc_fnc_poll };
};
// unit call acc_fnc_settle: true once the unit has rested on a surface for 15 frames; ceiling 12 s.
acc_fnc_settle = {
    private _u = _this;
    private _n = 0;
    private _end = diag_tickTime + 12;
    private _f = diag_frameNo;
    waitUntil {
        if (diag_frameNo != _f) then {
            _f = diag_frameNo;
            if (((_u call acc_fnc_hAbove) < 0.15 || { isTouchingGround _u }) && { vectorMagnitude velocity _u < 0.2 }) then { _n = _n + 1 } else { _n = 0 };
        };
        _n >= 15 || { diag_tickTime > _end }
    };
    _n >= 15
};
// unit call acc_fnc_damage: [damage, leg damage, every hit point's damage]
acc_fnc_damage = { [damage _this, _this getHitPointDamage "HitLegs", (getAllHitPointsDamage _this) param [2, []]] };
acc_letGos = 0;
// [] call acc_fnc_getOnTop: from the top, gets on (AT_TOP); [reached, why].
acc_fnc_getOnTop = {
    private _u = player;
    [_u, acc_a] call agh_fnc_getOn;
    private _r = [{ (_u getVariable ["agh_climbState", "OFF"]) == "AT_TOP" }, 8] call acc_fnc_poll;
    [_r, format ["state=%1 lifeState=%2 distanceToAnchor=%3", _u getVariable ["agh_climbState", "OFF"], lifeState _u, (_u distance acc_a) toFixed 2]]
};
// [height] call acc_fnc_descend: climbs down until the feet are at that height above the ground, then holds; [held, why].
acc_fnc_descend = {
    params ["_h"];
    private _u = player;
    [_u, "down"] call agh_fnc_setClimbInput;
    private _down = [{ (_u getVariable ["agh_climbState", "OFF"]) == "CLIMBING_DOWN" }, 3] call acc_fnc_poll;
    // Stops one frame of travel early, so a fast climb does not pass the height.
    [{ (_u call acc_fnc_hAbove) <= _h + 0.01 + (missionNamespace getVariable ["agh_speedDown", 0.5]) * (diag_deltaTime min 0.05) || { (_u getVariable ["agh_climbState", "OFF"]) in ["AT_END", "OFF", "HOLDING", "AT_TOP"] } }, 60] call acc_fnc_poll;
    [_u, "none"] call agh_fnc_setClimbInput;
    private _held = [{ (_u getVariable ["agh_climbState", "OFF"]) == "HOLDING" && { vectorMagnitude velocity _u < 0.05 } }, 5] call acc_fnc_poll;
    [_held, format ["sawClimbingDown=%1 height=%2 state=%3 lifeState=%4", _down, (_u call acc_fnc_hAbove) toFixed 2, _u getVariable ["agh_climbState", "OFF"], lifeState _u]]
};
// [how] call acc_fnc_letGo: lets go ("fn" calls agh_fnc_letGo, "key" the let go key's handler), samples every frame
// until the player is OFF and 5 cm lower, or 1 s of game time has passed (ceiling 10 s), and returns
// [state before, position, velocity before, height, frames to OFF, game seconds to OFF, game seconds to 5 cm lower,
//  first sample after OFF [frame, tick, position, velocity, state, time], key result, tick before, what the game showed].
acc_fnc_letGo = {
    params ["_how"];
    private _u = player;
    acc_samples = [];
    acc_sampleUnit = _u;
    private _s0 = _u getVariable ["agh_climbState", "OFF"];
    private _p0 = getPosASL _u;
    private _v0 = velocity _u;
    private _h0 = _u call acc_fnc_hAbove;
    private _f0 = diag_frameNo;
    private _t0 = diag_tickTime;
    private _g0 = time;
    private _fps0 = diag_fps;
    private _eh = addMissionEventHandler ["EachFrame", {
        acc_samples pushBack [diag_frameNo, diag_tickTime, getPosASL acc_sampleUnit, velocity acc_sampleUnit, acc_sampleUnit getVariable ["agh_climbState", "OFF"], time];
    }];
    private _keyRes = "-";
    if (_how == "key") then {
        _keyRes = [findDisplay 46, 45, false, true, false] call ((["Grappling hooks", "agh_letGo"] call CBA_fnc_getKeybind) select 3);
    } else {
        [_u] call agh_fnc_letGo;
    };
    acc_letGos = acc_letGos + 1;
    [{
        ((acc_samples findIf { (_x select 4) == "OFF" }) >= 0 && { (acc_samples findIf { ((_x select 2) select 2) <= (_p0 select 2) - 0.05 }) >= 0 })
            || { time - _g0 > 1 }
    }, 10] call acc_fnc_poll;
    removeMissionEventHandler ["EachFrame", _eh];
    private _iOff = acc_samples findIf { (_x select 4) == "OFF" };
    private _iDrop = acc_samples findIf { ((_x select 2) select 2) <= (_p0 select 2) - 0.05 };
    private _fOff = if (_iOff < 0) then { -1 } else { ((acc_samples select _iOff) select 0) - _f0 };
    private _tOff = if (_iOff < 0) then { -1 } else { ((acc_samples select _iOff) select 5) - _g0 };
    private _tDrop = if (_iDrop < 0) then { -1 } else { ((acc_samples select _iDrop) select 5) - _g0 };
    private _first = if (_iOff < 0) then { [] } else { acc_samples select _iOff };
    private _rDrop = if (_iDrop < 0) then { -1 } else { ((acc_samples select _iDrop) select 1) - _t0 };
    private _seen = format ["realSecondsTo5cmLower=%1 gameSecondsWaited=%2 realSecondsWaited=%3 fps=%4/%5 velocityAfter=%6 touchingGround=%7 anim=%8",
        _rDrop toFixed 3, (time - _g0) toFixed 3, (diag_tickTime - _t0) toFixed 3, round _fps0, round diag_fps, (velocity _u) apply { _x toFixed 2 }, isTouchingGround _u, animationState _u];
    [_s0, _p0, _v0, _h0, _fOff, _tOff, _tDrop, _first, _keyRes, _t0, _seen]
};
true
