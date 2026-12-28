// @check US-061 A landing a modified client makes up, on an arc or at a speed its hook could not fly, from an origin far from the player, on an edge that is not there, for no throw, sent twice or malformed, puts no rope on an edge the hook never reached
// @tags acceptance acceptance-m01 US-061 AUTH-03 THR-02 THR-03 ROPE-03
// @setups dedicated-hc-cba
// @timeout 240
//
// US-061 criteria 1 to 4. p1's machine sends the report itself at the top of a real throw, before the hook
// touches anything ("throw" of M01 with a forge), so the forged report answers the throw and the mod's own,
// which follows, finds none left. The container is 20 m north of p1.

private _m1 = call skd_lib_acceptance_m01;
[["agh_hook_short"]] call ((call skd_lib_acceptance_m14) get "begin");
call (_m1 get "cleanup");
["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
([20] call (_m1 get "forgeScene")) params ["_obj", "_lip", "_top"];

// (body) p1 throws and sends the report _args, [origin or [] for the hand, touched, object, arrival], or runs the
// code _sqf. Returns [the shot, the tick it was sent, the decision, [ropes, missed hooks, decisions]].
acc_m01_forged = {
    params ["_args", ["_sqf", ""]];
    private _m1 = call skd_lib_acceptance_m01;
    call ((call skd_lib_acceptance_m14) get "clean");
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    ["p1", { acc_m01_forgeArgs = _this; [["agh_hook_short"]] call ((call skd_lib_acceptance_m01) get "kit"); true }, _args] call skd_fnc_on;
    if (_sqf isEqualTo "") then { _sqf = "params ['_p', '_o']; acc_m01_forgeArgs params ['_from', '_to', '_obj', '_v']; if (_from isEqualTo []) then { _from = _o }; acc_m01_shot set ['forged', [['agh_hook_short', _from, _to, [0, 0, 1], _obj, _v]] call ((call skd_lib_acceptance_m01) get 'forge')]" };
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", [], _sqf] call (_m1 get "throw");
    private _dec = [_seen, 25] call (_m1 get "decided");
    private _t = ["p1", { acc_m01_shot getOrDefault ["forged", -1] }] call skd_fnc_on;
    private _now = [["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on] call (_m1 get "nothingComes");
    ["the throw, the forged report's tick, the decision, [ropes, missed hooks, decisions]", [_shot, _t, _dec, _now]] call skd_fnc_evidence;
    [_t > 0 && { _t < ((_shot select 1) select 0) }, "==", true, "the report is sent before the hook touches anything"] call skd_fnc_expect;
    [_now select 2, "==", 1, "the throw is decided once"] call skd_fnc_expect;
    [_shot, _t, _dec, _now]
};
[{ acc_m01_forged = nil }, [], "server"] call skd_fnc_cleanup;

{
    _x params ["_what", "_args"];
    [format ["a landing %1", _what], {
        params ["_what", "_args"];
        (_args call acc_m01_forged) params ["", "", "_dec", "_now"];
        [_dec select [1, 3], "==", ["agh_hook_short", "miss", "outOfReach"], format ["the server refuses a landing %1", _what]] call skd_fnc_expect;
        [_now select 0, "==", 0, "no rope goes up"] call skd_fnc_expect;
    }, [_what, [_args]]] call skd_fnc_step;
} forEach [
    ["on an arc that does not pass its origin", [[], _top, _obj, [0, 8, -5]]],
    ["at twice the speed the hook leaves at", [[], _top, _obj, [0, 28, -3.5]]],
    ["from an origin 16 m from p1", [_lip vectorAdd [0, -4, 0.5], _top, _obj, [0, 10, -3.3]]]
];

["an edge reported in the empty air", {
    params ["_m1"];
    private _at = [_m1 get "X", (_m1 get "Y") - 30];
    ["p1", _at + [getTerrainHeightASL _at], 180] call skd_fnc_place;
    private _z = getTerrainHeightASL _at;
    private _edge = [_at select 0, (_at select 1) - 4, _z + 2.5];
    ([[[], _edge, objNull, [0, -8, -0.5]]] call acc_m01_forged) params ["", "", "_dec", "_now"];
    private _tops = ["server", {
        private _out = [];
        { private _a = _x; { _out pushBack ((_x select 0) select 2) } forEach (_a getVariable ["agh_parts", []]); _out pushBack (_a getVariable ["agh_caught", false]) } forEach (allMissionObjects "agh_anchor");
        _out
    }] call skd_fnc_on;
    ["the parts' tops and whether the hook holds", _tops] call skd_fnc_evidence;
    [_dec select 2, "in", ["rest", "miss"], "the server decides no catch"] call skd_fnc_expect;
    [_tops select { _x isEqualTo true || { _x isEqualType 0 && { _x > _z + 1.5 } } }, "==", [], "no rope holds on or hangs from the edge that is not there"] call skd_fnc_expect;
}, [_m1]] call skd_fnc_step;

["malformed reports", {
    params ["_m1"];
    private _sqf = "params ['_p', '_o']; private _t = _o vectorAdd [0, 6, -1]; private _nan = sqrt -1; { _x remoteExecCall ['agh_fnc_srvLanding', 2] } forEach [[player, 'agh_hook_short', _o], [player, 'agh_hook_short', 'origin', _t, [0,0,1], objNull, [0,0,-5]], [player, 'agh_hook_short', _o, [_t select 0, _nan, _t select 2], [0,0,1], objNull, [0,0,-5]], [player, 'agh_hook_short', _o, _t, [0,1], objNull, [0,0,-5]], [player, 'HandGrenade', _o, _t, [0,0,1], objNull, [0,0,-5]], [player, 'agh_hook_short', _o, _t, [0,0,1], objNull]]; acc_m01_shot set ['forged', diag_tickTime]";
    ([[], _sqf] call acc_m01_forged) params ["", "", "_dec", "_now"];
    [_dec select [1, 2], "==", ["agh_hook_short", "rest"], "the throw is decided by its own report, and its hook lies on the ground"] call skd_fnc_expect;
    [_now select [0, 2], "==", [1, 0], "its rope is the only thing that comes of it"] call skd_fnc_expect;
}, [_m1]] call skd_fnc_step;

["a report for no throw, and one sent twice", {
    params ["_top", "_obj", "_m1"];
    call ((call skd_lib_acceptance_m14) get "clean");
    (["p1", _top, 180, 6, 1.5] call (_m1 get "stand")) params ["", "_block"];
    ["p1", { [["agh_hook_short"]] call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
    private _had = ["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on;
    ["p1", { params ["_t", "_o"]; [["agh_hook_short", (eyePos player) vectorAdd [0, 0, -0.2], _t, [0, 0, 1], _o, [0, 8, -5]]] call ((call skd_lib_acceptance_m01) get "forge") }, [_top, _obj]] call skd_fnc_on;
    [[_had] call (_m1 get "nothingComes"), "==", _had, "a report for a hook never thrown makes nothing"] call skd_fnc_expect;

    (["agh_hook_short", _top] call ((call skd_lib_acceptance_m14) get "thrown")) params ["_shot", "_dec"];
    [_dec select 2, "==", "catch", "a real throw catches on the container"] call skd_fnc_expect;
    ["server", { count (allMissionObjects "agh_anchor") == 1 }, "its rope is up", 10] call skd_fnc_waitUntil;
    _had = ["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on;
    (_shot select 1) params ["", "", "_pos", "_normal", "_hit", "_vel"];
    ["p1", { [_this] call ((call skd_lib_acceptance_m01) get "forge") }, ["agh_hook_short", (_shot select 0) select 1, _pos, _normal, _hit, _vel]] call skd_fnc_on;
    [[_had] call (_m1 get "nothingComes"), "==", _had, "the same report again makes nothing"] call skd_fnc_expect;
    if (!isNull _block) then { deleteVehicle _block };
}, [_top, _obj, _m1]] call skd_fnc_step;
