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
// tests/_lib/kit.sqf defines the acc_fnc_ helpers on p1 once _rope runs it there; tests/_lib/rope.sqf holds the body's
// helpers, taken here under the names they call one another by (acceptance/docs/shakedown-suite.md, "The rope kit").
private _ropeKit = call skd_lib_rope;
private _rope = _ropeKit get "rope";
private _standTop = _ropeKit get "standTop";
private _getOnTop = _ropeKit get "getOnTop";
private _descendTo = _ropeKit get "descendTo";
private _fast = _ropeKit get "fast";
private _refusals = _ropeKit get "refusals";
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
