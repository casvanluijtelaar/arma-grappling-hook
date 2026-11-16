// @check CLB-02 A let go while climbing keeps the velocity the player had
// @tags CLB-02 CLB-02-velocity m00
// @setups sp-cba
// @timeout 180

// Ported from the M00 suite's CLB-02-velocity (acceptance/README.md): a let go while climbing down or up, 12 m up at
// the highest climb speed, 2 m/s, keeps the velocity the player had: the first frame off the rope is within 0.35 m/s
// of that velocity under gravity, up and down and across.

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
// No case here is about damage.
["p1", { player allowDamage false }] call skd_fnc_on;
[{ player allowDamage true }] call skd_fnc_cleanup;

private _failed = [];
{
    _x params ["_input", "_state"];
    [format ["let go while %1", _state], {
        params ["_input", "_state"];
        [] call _getOnTop;
        [12] call _descendTo;
        ["p1", { [player, _this select 0] call agh_fnc_setClimbInput }, [_input]] call skd_fnc_on;
        ["p1", { (player getVariable ["agh_climbState", ""]) == (_this select 0) && { abs ((velocity player) select 2) > 0.2 } },
            format ["p1 is %1 and moving", _state], 4, [_state]] call skd_fnc_waitUntil;
        private _r = ["p1", { ["fn"] call acc_fnc_letGo }, [], 15] call skd_fnc_on;
        ["p1", { player call acc_fnc_settle }, [], 15] call skd_fnc_on;
        _r params ["_s0", "_p0", "_v0", "_h0", "_fOff", "_tOff", "_tDrop", "_first", "_k", "_t0"];
        if (_first isEqualTo []) exitWith { _failed pushBack format ["while %1: never OFF", _state] };
        private _dt = (_first select 1) - _t0;
        private _v1 = _first select 3;
        private _expZ = (_v0 select 2) - 9.81 * _dt;
        private _dz = abs ((_v1 select 2) - _expZ);
        private _dxy = vectorMagnitude ([(_v1 select 0) - (_v0 select 0), (_v1 select 1) - (_v0 select 1), 0]);
        private _detail = format ["while %1 state=%2 velocityBefore=%3 velocityFirstFrameOff=%4 after=%5s expectedZ=%6 offZ=%7 offXY=%8",
            _state, _s0, _v0, _v1, _dt toFixed 3, _expZ toFixed 2, _dz toFixed 2, _dxy toFixed 2];
        [_state, _detail] call skd_fnc_evidence;
        if !(_dz <= 0.35 && { _dxy <= 0.35 }) then { _failed pushBack _detail };
    }, _x] call skd_fnc_step;
} forEach [["down", "CLIMBING_DOWN"], ["up", "CLIMBING_UP"]];

["each let go kept its velocity", {
    [_failed, "==", [], "the let gos that did not keep the velocity the player had"] call skd_fnc_expect;
}] call skd_fnc_step;
