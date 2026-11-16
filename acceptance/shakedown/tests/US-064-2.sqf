// @check US-064 A let go 15 m up does what the game's own fall from that point does
// @tags US-064 US-064-2 CLB-02 m00
// @setups sp-cba sp-cba-ace
// @timeout 300

// Ported from the M00 suite's US-064-2 (acceptance/README.md; CLB-02): a let go 15 m up does what the game's own
// fall from that point does, and both land. Without ACE: alive or dead alike, damage and leg damage within 0.05.
// With ACE, whose 15 m falls end healthy, incapacitated or dead at random, the let go's leg damage is held to up to
// ten of the game's falls from that point as in US-009-2; the end states are kept as evidence. The game's fall is the
// player's unit if it lived, else the unit the session hands the player at once, 3 m along the face so it does not
// land on the body; every fall lands as the player (finding M00-004). The climb speeds are at their highest, 2 m/s;
// the let go starts from a still hold.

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

([] call _rope) params ["_a", "_topPos"];
[] call _fast;

["get on and hold 15 m up", {
    [] call _getOnTop;
    [15] call _descendTo;
}] call skd_fnc_step;

private _r = ["let go, and the game's own fall from the same point", {
    ["p1", {
        private _tol = 0.0501;
        private _u = player;
        _u call acc_fnc_heal;
        private _r = ["fn"] call acc_fnc_letGo;
        private _p0 = _r select 1;
        private _h0 = _r select 3;
        private _s1 = _u call acc_fnc_settle;
        [{ !alive _u }, 3] call acc_fnc_poll;
        private _alive1 = alive _u;
        private _d1 = _u call acc_fnc_damage;
        private _life1 = lifeState _u;
        private _refs = [];
        private _refLegs = [];
        private _hit = false;
        for "_i" from 1 to ([1, 10] select acc_ace) do {
            [{ alive player }, 5] call acc_fnc_poll;
            private _ref = player;
            _ref call acc_fnc_heal;
            _ref setPosASL (if (_ref isEqualTo _u) then { _p0 } else { _p0 vectorAdd [0, 3, 0] });
            _ref setVelocity [0, 0, 0];
            private _s2 = _ref call acc_fnc_settle;
            [{ !alive _ref }, 3] call acc_fnc_poll;
            private _legs2 = _ref getHitPointDamage "HitLegs";
            private _dam2 = damage _ref;
            _refs pushBack [alive _ref, lifeState _ref, ["new unit", "same unit"] select (_ref isEqualTo _u), _dam2 toFixed 3, _legs2 toFixed 3, _s2];
            _hit = _s1 && { _s2 } && { abs (_legs2 - (_d1 select 1)) <= _tol } && { acc_ace || { (alive _ref) isEqualTo _alive1 && { abs (_dam2 - (_d1 select 0)) <= _tol } } };
            if (_s2) then { _refLegs pushBack _legs2 };
            if (_hit) exitWith {};
        };
        if (acc_ace) then {
            private _leg = _d1 select 1;
            _hit = _s1 && { _refLegs isNotEqualTo [] } && {
                ((_refLegs findIf { abs (_leg - _x) <= _tol }) >= 0) || { _leg <= (selectMax _refLegs) + _tol && { _leg > 0.001 || { (selectMin _refLegs) <= 0.001 } } }
            };
        };
        [{ alive player }, 5] call acc_fnc_poll;
        player call acc_fnc_heal;
        [_hit, format ["h=%1 letGo: alive=%2 lifeState=%3 damage=%4 legs=%5 settled=%6 ace=%7; gameFall [alive, lifeState, unit, damage, legs, settled]: %8",
            _h0 toFixed 2, _alive1, _life1, (_d1 select 0) toFixed 3, (_d1 select 1) toFixed 3, _s1, acc_ace, _refs]]
    }, [], 200] call skd_fnc_on
}] call skd_fnc_step;
["h=15", _r select 1] call skd_fnc_evidence;

["the let go did the game's own fall", {
    [_r select 0, "==", true, "the let go 15 m up did what the game's own fall does: " + (_r select 1)] call skd_fnc_expect;
}] call skd_fnc_step;
