// @check US-009 Letting go drops the player at once, from every state a player lets go in
// @tags US-009 US-009-1 m00
// @setups sp-cba
// @timeout 420

// Ported from the M00 suite's US-009-1 (acceptance/README.md): letting go with the key while holding, with
// agh_fnc_letGo at the top, while climbing down and while climbing up, and while holding 2, 3, 5, 8, 10 and 15 m up
// drops the player at once: OFF within two frames (or 0.1 s), and 5 cm lower within 0.2 s of when a free fall from the
// velocity the player had would be (0.3 s from rest), both in game time. The climb speeds are at their highest, 2 m/s:
// the let gos while climbing keep the larger velocity, and a let go while holding starts from rest whatever the speed
// that reached the hold. Every case is tried; the check fails at its end naming each case that did not hold.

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
// [result of acc_fnc_letGo, label] call _atOnce: US-009-1 for one let go.
private _atOnce = {
    params ["_r", "_label"];
    _r params ["_s0", "_p0", "_v0", "_h0", "_fOff", "_tOff", "_tDrop", "_first", "_k", "_t0", "_seen"];
    private _offOk = _fOff >= 0 && { _fOff <= 2 || { _tOff <= 0.1 } };
    private _vz = _v0 select 2;
    private _tFree = (_vz + sqrt (_vz * _vz + 2 * 9.81 * 0.05)) / 9.81;
    private _dropOk = _tDrop >= 0 && { _tDrop <= _tFree + 0.2 };
    private _detail = format ["%1 from=%2 height=%3 framesToOff=%4 gameSecondsToOff=%5 gameSecondsTo5cmLower=%6 freeFallSeconds=%7 keyResult=%8 %9",
        _label, _s0, _h0 toFixed 2, _fOff, _tOff toFixed 3, _tDrop toFixed 3, _tFree toFixed 3, _k, _seen];
    [_label, _detail] call skd_fnc_evidence;
    if !(_offOk && _dropOk) then { _failed pushBack _detail };
};
// [label, how] call _letGo: p1 lets go and lands.
private _letGo = {
    params ["_label", "_how"];
    private _r = ["p1", { _this call acc_fnc_letGo }, [_how], 15] call skd_fnc_on;
    [_r, _label] call _atOnce;
    ["p1", { player call acc_fnc_settle }, [], 15] call skd_fnc_on;
};

["the let go key while holding", {
    [] call _getOnTop;
    [14] call _descendTo;
    ["key at HOLDING", "key"] call _letGo;
}] call skd_fnc_step;

["agh_fnc_letGo at the top", {
    [] call _getOnTop;
    ["fn at AT_TOP", "fn"] call _letGo;
}] call skd_fnc_step;

{
    _x params ["_input", "_state"];
    [format ["agh_fnc_letGo while %1", _state], {
        params ["_input", "_state"];
        [] call _getOnTop;
        [12] call _descendTo;
        ["p1", { [player, _this select 0] call agh_fnc_setClimbInput }, [_input]] call skd_fnc_on;
        ["p1", { (player getVariable ["agh_climbState", ""]) == (_this select 0) && { abs ((velocity player) select 2) > 0.2 } },
            format ["p1 is %1 and moving", _state], 4, [_state]] call skd_fnc_waitUntil;
        [format ["fn while %1", _state], "fn"] call _letGo;
    }, _x] call skd_fnc_step;
} forEach [["down", "CLIMBING_DOWN"], ["up", "CLIMBING_UP"]];

{
    [format ["agh_fnc_letGo holding %1 m up", _x], {
        params ["_h"];
        [] call _getOnTop;
        [_h] call _descendTo;
        [format ["fn at HOLDING h=%1", _h], "fn"] call _letGo;
    }, [_x]] call skd_fnc_step;
} forEach [2, 3, 5, 8, 10, 15];

["every let go dropped the player at once", {
    [_failed, "==", [], "the let gos that did not drop the player at once"] call skd_fnc_expect;
}] call skd_fnc_step;
