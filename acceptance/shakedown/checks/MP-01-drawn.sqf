// @check MP-01 Every machine with a player draws the rope as the server's rope, free, held, moving and freed
// @tags MP-01 MP-01-drawn PR-05 PR-07 m00
// @setups dedicated-cba
// @timeout 300

// Ported from the M00 suite's MP-01-drawn (acceptance/README.md; PR-05 step 4, PR-07 step 5). The server's rope is
// [anchor, [anchor] call agh_fnc_ropeHands] call agh_fnc_ropePose on the server (spec/07-tech-stack.md, section 6.5).
// Each game client's agh_ropeDrawn has every point within 1 m of the server's rope and the server's rope every point
// within 1 m of it; it hangs the same way: its top within 1 m of the anchor, every point more than 0.5 m above the
// ground within 1 m across of the line straight down from its top, and its lowest point on the ground; and no point
// lies within 100 m of the map origin. Sampled with the rope free, held at AT_TOP and 12 m up, while climbing down and
// up at 2 m/s, and freed after each let go. A still rope may take 3 s to agree; a moving one is compared once, as the
// server's rope arrives. The late joiner's case waits for Shakedown's MCH-01.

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

([] call _rope) params ["_a", "_topPos"];
[] call _fast;
// Every game client gets MP-01's bar: [anchor, server's points] call acc_fnc_drawBar returns [holds, what it read].
["clients", {
    acc_fnc_segDist = {
        params ["_p", "_a", "_b"];
        private _ab = _b vectorDiff _a;
        private _l2 = _ab vectorDotProduct _ab;
        if (_l2 < 1e-9) exitWith { _p distance _a };
        private _t = (((_p vectorDiff _a) vectorDotProduct _ab) / _l2) max 0 min 1;
        _p distance (_a vectorAdd (_ab vectorMultiply _t))
    };
    // [points, line] call acc_fnc_ropeOff: how far the furthest of the points lies from the polyline through line.
    acc_fnc_ropeOff = {
        params ["_pts", "_line"];
        private _worst = 0;
        {
            private _p = _x;
            private _d = 1e9;
            if (count _line == 1) then { _d = _p distance (_line select 0) } else {
                for "_i" from 0 to (count _line - 2) do { _d = _d min ([_p, _line select _i, _line select (_i + 1)] call acc_fnc_segDist) };
            };
            _worst = _worst max _d;
        } forEach _pts;
        _worst
    };
    acc_fnc_drawBar = {
        params ["_anchor", "_srv"];
        private _pts = _anchor getVariable ["agh_ropeDrawn", []];
        private _n = count _pts;
        private _atOrigin = { ((_x select 0) ^ 2 + (_x select 1) ^ 2) < 10000 } count (_pts + _srv);
        private _offA = if (_n > 0 && { count _srv > 0 }) then { [_pts, _srv] call acc_fnc_ropeOff } else { 1e9 };
        private _offB = if (_n > 1 && { count _srv > 0 }) then { [_srv, _pts] call acc_fnc_ropeOff } else { 1e9 };
        private _top = _pts param [0, [0, 0, 0]];
        private _topOff = _top distance (getPosASL _anchor);
        private _across = 0;
        private _low = 1e9;
        {
            private _gz = getTerrainHeightASL _x;
            if ((_x select 2) > _gz + 0.5) then { _across = _across max (_x distance2D _top) };
            _low = _low min ((_x select 2) - _gz);
        } forEach _pts;
        private _ok = _n > 1 && { _atOrigin == 0 } && { _offA <= 1 } && { _offB <= 1 } && { _topOff <= 1 } && { _across <= 1 } && { abs _low <= 0.3 };
        [_ok, format ["points=%1 serverPoints=%2 worstOffServer=%3 worstServerOff=%4 topToAnchor=%5 worstAcross=%6 lowestAboveGround=%7 atOrigin=%8",
            _n, count _srv, _offA toFixed 3, _offB toFixed 3, _topOff toFixed 2, _across toFixed 2, _low toFixed 2, _atOrigin]]
    };
    true
}] call skd_fnc_onEach;
// No case here is about damage. A cleanup runs on the server, so the body puts p1's damage back at its end.
["p1", { player allowDamage false }] call skd_fnc_on;

private _moving = [];
// [label, kind] call _drawn: the server's rope now, against every client's drawn rope.
private _drawn = {
    params ["_label", "_kind"];
    private _srv = [_a, [_a] call agh_fnc_ropeHands] call agh_fnc_ropePose;
    if (_kind == "still") then {
        private _seen = ["clients", { private _b = _this call acc_fnc_drawBar; if (_b select 0) then { "holds" } else { _b select 1 } },
            "==", "holds", "MP-01, the rope " + _label + ": every client draws it as the server's rope", 3, [_a, _srv]] call skd_fnc_expectEach;
        [_label, _seen] call skd_fnc_evidence;
    } else {
        private _seen = ["clients", { _this call acc_fnc_drawBar }, [_a, _srv], 5] call skd_fnc_onEach;
        [_label, _seen] call skd_fnc_evidence;
        { if !(_y select 0) then { _moving pushBack format ["%1 on %2: %3", _label, _x, _y select 1] } } forEach _seen;
    };
};
private _letGo = {
    ["p1", { ["fn"] call acc_fnc_letGo }, [], 15] call skd_fnc_on;
    ["p1", { player call acc_fnc_settle }, [], 15] call skd_fnc_on;
};

["free", { ["free", "still"] call _drawn }] call skd_fnc_step;

["held at the top and freed", {
    [] call _getOnTop;
    ["held at AT_TOP", "still"] call _drawn;
    [] call _letGo;
    ["freed after the let go at AT_TOP", "still"] call _drawn;
}] call skd_fnc_step;

{
    _x params ["_input", "_state"];
    [format ["held 12 m up, %1 and freed", _state], {
        params ["_input", "_state"];
        [] call _getOnTop;
        [12] call _descendTo;
        [format ["held 12 m up, before %1", _state], "still"] call _drawn;
        ["p1", { [player, _this select 0] call agh_fnc_setClimbInput }, [_input]] call skd_fnc_on;
        ["p1", { (player getVariable ["agh_climbState", ""]) == (_this select 0) && { abs ((velocity player) select 2) > 0.2 } },
            format ["p1 is %1 and moving", _state], 4, [_state]] call skd_fnc_waitUntil;
        [format ["moving, %1", _state], "moving"] call _drawn;
        [] call _letGo;
        [format ["freed after the let go while %1", _state], "still"] call _drawn;
    }, _x] call skd_fnc_step;
} forEach [["down", "CLIMBING_DOWN"], ["up", "CLIMBING_UP"]];

["p1", { player allowDamage true }] call skd_fnc_on;

["the moving rope agreed", {
    [_moving, "==", [], "MP-01, the moving rope: the clients that did not draw it as the server's rope"] call skd_fnc_expect;
}] call skd_fnc_step;
