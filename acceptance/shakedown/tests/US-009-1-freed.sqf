// @check US-009 After each let go the rope reads free on the climber's machine and on every other machine with a player
// @tags US-009 US-009-1-freed PR-09 m00
// @setups sp-cba dedicated-cba
// @timeout 300

// Ported from the M00 suite's US-009-1-freed (acceptance/README.md; PR-09 step 3): p1 lets go at the top, while
// climbing down and while climbing up; after each, on every game client agh_holder of the anchor and agh_onRope of
// p1's unit are objNull, and the client heard one agh_holderChanged to p1 and one to objNull per let go. The late
// joiner's case waits for Shakedown's MCH-01. The climb speeds are at their highest, 2 m/s.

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
private _u = ["p1"] call skd_fnc_player;
// Every game client records what it hears of the rope's holder from here on.
["clients", {
    if (isNil "acc_ehHolder") then { acc_ehHolder = ["agh_holderChanged", { acc_hc pushBack [_this select 0, _this select 1] }] call CBA_fnc_addEventHandler };
    acc_hc = [];
    true
}] call skd_fnc_onEach;
// No case here is about damage. A cleanup runs on the lead machine, which on a dedicated session is the server, so the
// body itself puts p1's damage back at its end; in singleplayer the cleanup does it too, should the check stop early.
["p1", { player allowDamage false }] call skd_fnc_on;
if (((call skd_fnc_setup) get "mode") == "singleplayer") then { [{ player allowDamage true }] call skd_fnc_cleanup };

// [n] call _freed: every client reads the rope free, and heard n holds and n frees.
private _freed = {
    params ["_n", "_label"];
    private _seen = ["clients", {
        params ["_a", "_u"];
        [
            (_a getVariable ["agh_holder", "unset"]) isEqualTo objNull,
            (_u getVariable ["agh_onRope", "unset"]) isEqualTo objNull,
            { (_x select 0) isEqualTo _a && { !isNull (_x select 1) } } count acc_hc,
            { (_x select 0) isEqualTo _a && { isNull (_x select 1) } } count acc_hc
        ]
    }, "==", [true, true, _n, _n], format ["after the let go %1, every client reads [holder free, p1 off the rope, holds heard, frees heard]", _label], 5, [_a, _u]] call skd_fnc_expectEach;
    [_label, _seen] call skd_fnc_evidence;
};
private _letGo = {
    ["p1", { ["fn"] call acc_fnc_letGo }, [], 15] call skd_fnc_on;
    ["p1", { player call acc_fnc_settle }, [], 15] call skd_fnc_on;
};

["let go at the top", {
    [] call _getOnTop;
    [] call _letGo;
    [1, "at AT_TOP"] call _freed;
}] call skd_fnc_step;

{
    _x params ["_input", "_state", "_n"];
    [format ["let go while %1", _state], {
        params ["_input", "_state", "_n"];
        [] call _getOnTop;
        [12] call _descendTo;
        ["p1", { [player, _this select 0] call agh_fnc_setClimbInput }, [_input]] call skd_fnc_on;
        ["p1", { (player getVariable ["agh_climbState", ""]) == (_this select 0) && { abs ((velocity player) select 2) > 0.2 } },
            format ["p1 is %1 and moving", _state], 4, [_state]] call skd_fnc_waitUntil;
        [] call _letGo;
        [_n, "while " + _state] call _freed;
    }, _x] call skd_fnc_step;
} forEach [["down", "CLIMBING_DOWN", 2], ["up", "CLIMBING_UP", 3]];

["p1", { player allowDamage true }] call skd_fnc_on;
