// @check US-009 A let go 2 m up does no damage, and from 3 to 10 m the damage is the game's own fall from that point
// @tags US-009 US-009-2 CLB-02 m00
// @setups sp-cba sp-cba-ace
// @timeout 600

// Ported from the M00 suite's US-009-2 (acceptance/README.md): a let go 2 m up does no damage; from 3, 5, 8 and 10 m
// the damage and the leg damage are the game's own fall from the same point, the same unit at rest there, within 0.05,
// and both falls landed. With ACE, whose falls are random, the let go's leg damage matches one of up to ten of the
// game's falls from that point, or lies within what they did: no more than the worst, and no wound only if one of
// them did none (finding M00-001). Every fall lands as the player: the session hands a player who dies a new unit at
// once, so no fall needs to land as AI (finding M00-004). The climb speeds are at their highest, 2 m/s; each let go
// starts from a still hold.

// ---------------------------------------------------------------- the rope kit
// The same block opens every rope check of this suite: a check takes no #include (acceptance/docs/shakedown-suite.md).
// _kit is sent to p1 and defines the acc_ functions there. _rope, in the body, builds the castle tower, finds its east
// lip, has p1 place agh_placed_long there, and returns [anchor, the point p1 stands on at the lip]. Written from
// spec/07-tech-stack.md, section 6, and docs/placed-rope.md.
private _kit = {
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
    // What this machine hears of the mod. One handler of each per mission; each check empties the lists.
    if (isNil "acc_ehHolder") then { acc_ehHolder = ["agh_holderChanged", { acc_hc pushBack [_this select 0, _this select 1] }] call CBA_fnc_addEventHandler };
    if (isNil "acc_ehRefused") then { acc_ehRefused = ["agh_refused", { acc_refusals pushBack (_this select 1) }] call CBA_fnc_addEventHandler };
    acc_hc = [];
    acc_refusals = [];
    acc_letGos = 0;
    // [] call acc_fnc_getOnTop: from the top, gets on (AT_TOP); [reached, why].
    acc_fnc_getOnTop = {
        private _u = player;
        acc_refusals = [];
        [_u, acc_a] call agh_fnc_getOn;
        private _r = [{ (_u getVariable ["agh_climbState", "OFF"]) == "AT_TOP" }, 8] call acc_fnc_poll;
        [_r, format ["state=%1 refusals=%2 lifeState=%3 distanceToAnchor=%4", _u getVariable ["agh_climbState", "OFF"], acc_refusals, lifeState _u, (_u distance acc_a) toFixed 2]]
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
        [_held, format ["sawClimbingDown=%1 height=%2 state=%3 refusals=%4 lifeState=%5", _down, (_u call acc_fnc_hAbove) toFixed 2, _u getVariable ["agh_climbState", "OFF"], acc_refusals, lifeState _u]]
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
};
private _rope = {
    private _tower = ["Land_Castle_01_tower_F", AGLToASL [1300, 500, 0], 0] call skd_fnc_create;
    ["p1", _kit, [], 5] call skd_fnc_on;
    // On a dedicated session p1 sees a just-created object a moment later, first as no object or where the engine made it.
    ["p1", { private _t = _this select 0; !isNull _t && { ((getPosASL _t) distance2D [1300, 500]) < 0.1 } }, "p1 sees the tower in place", 15, [_tower]] call skd_fnc_waitUntil;
    // p1 finds the lip walking east from the middle of the top, and packs the placed hook.
    private _lip = ["p1", {
        params ["_tower"];
        if (isNull _tower || { ((getPosASL _tower) distance2D [1300, 500]) >= 0.1 }) exitWith { [] };
        private _c = getPosASL _tower;
        private _gz = getTerrainHeightASL _c;
        private _top = 0; private _lipX = 0;
        for "_d" from 0 to 15 step 0.05 do {
            private _p = _c vectorAdd [_d, 0, 0];
            private _h = lineIntersectsSurfaces [_p vectorAdd [0, 0, 80], _p vectorAdd [0, 0, -5], objNull, objNull, true, 1, "GEOM", "NONE"];
            private _z = if (_h isEqualTo []) then { _gz } else { ((_h select 0) select 0) select 2 };
            if (_d == 0) then { _top = _z };
            if (abs (_z - _top) < 0.3) then { _lipX = _d } else { if (_z < _top - 3) exitWith {} };
        };
        private _u = player;
        _u call acc_fnc_heal;
        _u addBackpack "B_Carryall_khk";
        clearAllItemsFromBackpack _u;
        _u addItemToBackpack "agh_placed_long";
        [_c vectorAdd [_lipX - 0.3, 0, _top - (_c select 2) + 0.02], _top - _gz, _c vectorAdd [_lipX, 0, _top - (_c select 2)]]
    }, [_tower], 15] call skd_fnc_on;
    [count _lip, "==", 3, "p1 finds the tower's lip, the tower in place there"] call skd_fnc_expect;
    _lip params ["_topPos", "_topAGL", "_lipPos"];
    ["lip", [_topPos, _topAGL]] call skd_fnc_evidence;
    [_topAGL, ">", 10, "the tower's top lies more than 10 m above the ground"] call skd_fnc_expect;
    [_topPos] call _standTop;
    // p1 places the hook; the rope is up once p1 has an anchor with its state and draws it.
    private _a = ["p1", {
        params ["_lipPos"];
        acc_refusals = [];
        [player, "agh_placed_long"] call agh_fnc_placeHook;
        private _found = { (nearestObjects [ASLToAGL _lipPos, ["agh_anchor"], 6]) select { !isNil { _x getVariable "agh_length" } } };
        [{ count (call _found) > 0 && { count (((call _found) select 0) getVariable ["agh_ropeDrawn", []]) > 1 } }, 15] call acc_fnc_poll;
        acc_a = (call _found) param [0, objNull];
        acc_topPos = _lipPos;
        [acc_a, acc_refusals]
    }, [_lipPos], 20] call skd_fnc_on;
    if (isNull (_a select 0)) then { [format ["no rope: placing agh_placed_long at the tower's lip made no anchor p1 draws; refusals=%1", _a select 1]] call skd_fnc_fail };
    [_a select 0, _topPos]
};
// [topPos] call _standTop: puts p1 on the top at the lip, facing out, at rest; up to three tries.
private _standTop = {
    params ["_topPos"];
    private _on = false;
    for "_try" from 1 to 3 do {
        ["p1", _topPos, 90, 10] call skd_fnc_place;
        _on = ["p1", {
            private _u = player;
            _u setVelocity [0, 0, 0];
            (_u call acc_fnc_settle) && { abs (((getPosASL _u) select 2) - ((_this select 0) select 2)) < 0.3 } && { isTouchingGround _u }
        }, [_topPos], 15] call skd_fnc_on;
        if (_on) exitWith {};
    };
    [_on, "==", true, "p1 stands at rest on the top at the lip"] call skd_fnc_expect;
};
// [] call _getOnTop: p1 stands on the top and gets on from there (AT_TOP).
private _getOnTop = {
    [_topPos] call _standTop;
    private _r = ["p1", { [] call acc_fnc_getOnTop }, [], 12] call skd_fnc_on;
    [_r select 0, "==", true, "get on from the top reaches AT_TOP: " + (_r select 1)] call skd_fnc_expect;
};
// [height] call _descendTo: p1 climbs down to that height and holds.
private _descendTo = {
    params ["_h"];
    private _r = ["p1", { _this call acc_fnc_descend }, [_h], 70] call skd_fnc_on;
    [_r select 0, "==", true, format ["p1 holds %1 m up: ", _h] + (_r select 1)] call skd_fnc_expect;
};
// [] call _fast: the climb speeds at their highest, 2 m/s (spec/04-functional-requirements.md, section 1), put back after the check.
private _fast = {
    [{ { [_x, nil, 0, "server"] call CBA_settings_fnc_set } forEach ["agh_speedDown", "agh_speedUp"] }] call skd_fnc_cleanup;
    { [_x, 2, 1, "server"] call CBA_settings_fnc_set } forEach ["agh_speedDown", "agh_speedUp"];
    ["clients", { [missionNamespace getVariable ["agh_speedDown", 0], missionNamespace getVariable ["agh_speedUp", 0]] }, "==", [2, 2], "the climb speeds read 2 m/s", 10] call skd_fnc_expectEach;
};
// ---------------------------------------------------------------- end of the rope kit

// ---------------------------------------------------------------- the fall, the same block in US-009-2 and US-064-1
// [height] call _fall: p1, holding that high, is healed and lets go; once it lies still, the game's own fall from the
// same point: the player's unit, healed, put at rest at that point with no rope, as the player. A unit that died is
// replaced by the unit the session hands the player at once. Without ACE the game's fall is the same each time and one
// fall is the reference; with ACE, whose medical draws each fall's wound at random, the unit falls again until one
// fall matches the let go, at most ten times. Returns [match, legs match, the let go lies within the falls with ACE,
// what was read]. Tolerance 0.05 on damage and leg damage, and float rounding.
private _fall = {
    params ["_h"];
    [] call _getOnTop;
    [_h] call _descendTo;
    ["p1", {
        params ["_h"];
        private _tol = 0.0501;
        private _u = player;
        _u call acc_fnc_heal;
        private _r = ["fn"] call acc_fnc_letGo;
        private _p0 = _r select 1;
        private _h0 = _r select 3;
        private _s1 = _u call acc_fnc_settle;
        private _d1 = _u call acc_fnc_damage;
        private _alive1 = alive _u;
        _d1 params ["_dam1", "_leg1", "_all1"];
        // A fall is compared only when it landed: two units left in the air both read no damage.
        private _isMatch = { _s1 && { _this select 4 } && { if (acc_ace) then { abs (_leg1 - (_this select 1)) <= _tol } else { (_this select 3) isEqualTo _alive1 && { abs (_dam1 - (_this select 0)) <= _tol } && { abs (_leg1 - (_this select 1)) <= _tol } } } };
        private _isLegMatch = { _s1 && { _this select 4 } && { acc_ace || { (_this select 3) isEqualTo _alive1 } } && { abs (_leg1 - (_this select 1)) <= _tol } && { ((_this select 1) > 0) isEqualTo (_leg1 > 0) } };
        private _refs = [];
        private _match = -1;
        private _legMatch = -1;
        if (_h > 2) then {
            for "_i" from 1 to ([1, 10] select acc_ace) do {
                [{ alive player }, 5] call acc_fnc_poll;
                private _ref = player;
                _ref call acc_fnc_heal;
                _ref setPosASL _p0;
                _ref setVelocity [0, 0, 0];
                private _s2 = _ref call acc_fnc_settle;
                private _o = (_ref call acc_fnc_damage) + [alive _ref, _s2];
                _refs pushBack _o;
                if (_match < 0 && { _o call _isMatch }) then { _match = count _refs - 1 };
                if (_legMatch < 0 && { _o call _isLegMatch }) then { _legMatch = count _refs - 1 };
                if (_match >= 0 && { _legMatch >= 0 }) exitWith {};
            };
        };
        // The player is healed for the next height, whoever they are now.
        [{ alive player }, 5] call acc_fnc_poll;
        player call acc_fnc_heal;
        // With ACE the let go matches one of the game's falls, or lies within what they did: no more than the worst
        // of them, and no wound only when one of them did none (finding M00-001, CLB-02).
        private _within = false;
        if (acc_ace) then {
            private _refLegs = (_refs select { _x select 4 }) apply { _x select 1 };
            _within = _s1 && { _refLegs isNotEqualTo [] } && {
                ((_refLegs findIf { abs (_leg1 - _x) <= _tol }) >= 0) || { _leg1 <= (selectMax _refLegs) + _tol && { _leg1 > 0.001 || { (selectMin _refLegs) <= 0.001 } } }
            };
        };
        private _noDamage = _s1 && { _alive1 } && { _dam1 < 0.001 } && { (_all1 findIf { _x >= 0.001 }) < 0 };
        [_match >= 0, _legMatch >= 0, _within, _noDamage, acc_ace,
            format ["h=%1 letGo: damage=%2 legs=%3 alive=%4 settled=%5 hitPoints=%6 velocityBefore=%7 ace=%8; gameFall [damage, legs, alive, settled]: %9",
                _h0 toFixed 2, _dam1 toFixed 3, _leg1 toFixed 3, _alive1, _s1, _all1 apply { _x toFixed 2 }, (_r select 2) apply { _x toFixed 2 }, acc_ace,
                _refs apply { [(_x select 0) toFixed 3, (_x select 1) toFixed 3, _x select 3, _x select 4] }]]
    }, [_h], 200] call skd_fnc_on
};

([] call _rope) params ["_a", "_topPos"];
[] call _fast;

private _failed = [];
{
    [format ["let go holding %1 m up", _x], {
        params ["_h"];
        private _r = [_h] call _fall;
        _r params ["_match", "_legMatch", "_within", "_noDamage", "_ace", "_detail"];
        [format ["h=%1", _h], _detail] call skd_fnc_evidence;
        private _ok = if (_h <= 2) then { _noDamage } else { [_match, _within] select _ace };
        if (!_ok) then { _failed pushBack (([ "as the game's fall: ", "no damage at 2 m: " ] select (_h <= 2)) + _detail) };
    }, [_x]] call skd_fnc_step;
} forEach [2, 3, 5, 8, 10];

["every let go did the game's own fall", {
    [_failed, "==", [], "the let gos whose damage was not the game's own fall"] call skd_fnc_expect;
}] call skd_fnc_step;
