// Mission m01-forged, the player's machine as a modified client: it sends its own landing reports to the server's
// agh_fnc_srvLanding, as from the debug console (spec/07-tech-stack.md, section 6.5: a malicious-intent check calls
// the server functions directly with forged arguments). Checks: US-061-1 to US-061-4, AUTH-03-malformed, and
// AUTH-03-logged (judged by the runner from the server's log against the count this mission sends,
// AGH_INFO|AUTH-03-expected). Written from US-061, AUTH-03, PR-01, PR-04 and section 1 of
// spec/04-functional-requirements.md ("Throw a landing report belongs to", "Report tolerance"), and
// docs/thrown-hook.md, "The server's decision".
private _u = player;
_u allowDamage false;
acc_ropeUps = [];
["agh_ropeUp", { acc_ropeUps pushBack (_this select 0) }] call CBA_fnc_addEventHandler;
_u addEventHandler ["Fired", acc_fnc_firedEH];
private _throwMags = [];
{ _throwMags append getArray (configFile >> "CfgWeapons" >> "Throw" >> _x >> "magazines") } forEach (getArray (configFile >> "CfgWeapons" >> "Throw" >> "muzzles"));
{ if !(_x in ["agh_hook_short", "agh_hook_long"]) then { _u removeMagazines _x } } forEach (_throwMags arrayIntersect _throwMags);
_u addBackpack "B_Carryall_khk";
clearAllItemsFromBackpack _u;
for "_i" from 1 to 6 do { _u addItemToBackpack "agh_hook_short" };
[{ !isNil "acc_targets" }, 60] call acc_fnc_poll;
private _tgt = { private _c = _this; acc_targets select (acc_targets findIf { (_x#0) == _c }) };
private _info = { if (isMultiplayer) then { acc_info = _this; publicVariableServer "acc_info" } else { diag_log text _this } };
private _drops = 0;            // reports the server must drop, each with one log line (AUTH-03)

private _near = ("near" call _tgt) select 2;
private _far = ("far" call _tgt) select 2;
private _wall = ("wall" call _tgt) select 2;
// The lip of each container on its south side (model side 2), and a point on its top 0.6 m behind it.
private _topBehind = {
    params ["_o", ["_along", 0]];
    private _l = (([_o, 3, [2]] call acc_fnc_lips) select { (_x#6) == 2 }) param [0, []];
    if (_l isEqualTo []) exitWith { [] };
    private _lip = _l#0; private _out = _l#1;
    _lip = _lip vectorAdd ([_out#1, -(_out#0), 0] vectorMultiply _along);
    private _p = _lip vectorAdd (_out vectorMultiply -0.6);
    private _r = [_p vectorAdd [0, 0, 0.6], _p vectorAdd [0, 0, -0.6]] call acc_fnc_ray;
    if (_r isEqualTo []) then { [] } else { [_r#0, _r#1, _lip, _out] }
};
private _tNear = [_near] call _topBehind;
private _tFar = [_far] call _topBehind;
// The wall's south face, 1.5 m above the ground: 2.5 m below its top, no edge there.
private _wc = getPosASL _wall;
private _wf = [[_wc#0, (_wc#1) - 5, (getTerrainHeightASL _wc) + 1.5], [_wc#0, (_wc#1) + 5, (getTerrainHeightASL _wc) + 1.5]] call acc_fnc_ray;
diag_log text format ["AGH_INFO|forged|targets near=%1 far=%2 wallFace=%3", _tNear, _tFar, _wf];

// Where the forger stands: on open ground 10 m south of the near container, facing away from it, so its real hooks
// land on open ground behind it.
private _P = [1500, 4990, getTerrainHeightASL [1500, 4990]];
private _stand = {
    _u setVelocity [0, 0, 0];
    _u setPosASL _P; _u setDir 180;
    _u call acc_fnc_settle;
    _u call acc_fnc_serverHasMe
};
private _origin = _P vectorAdd [0, 0, 1.5];
private _arrive = [0, 8, -6];

// [state before, ceiling] call _since: what the server decided and put up from that state on, after the ceiling. A
// forged report must leave nothing, so the wait runs to its ceiling: the 2 s a report may wait for its throw
// (spec/04-functional-requirements.md, section 1) and the time the answer takes to come back.
private _state = { [count acc_decs, missionNamespace getVariable ["agh_ropeCount", 0], count acc_ropeUps, count (allMissionObjects "agh_hook_holder")] };
private _since = {
    params ["_s0", "_ceil"];
    private _end = diag_tickTime + _ceil;
    waitUntil { diag_tickTime > _end };
    private _s1 = call _state;
    [(acc_decs select [_s0#0]) select { (_x#1) isEqualTo _u }, (_s1#1) - (_s0#1), (_s1#2) - (_s0#2), (_s1#3) - (_s0#3)]
};
// [report] call _forgeOnThrow: throws a real hook and sends the forged report in the frame it leaves the hand.
private _forgeOnThrow = {
    params ["_rep"];
    acc_forged = _rep;
    acc_onFired = { acc_forged remoteExecCall ["agh_fnc_srvLanding", 2] };
    private _s0 = call _state;
    private _R = [_u, getPosASL _u, getDir _u, "agh_hook_short"] call acc_fnc_throw;
    // The real hook's own report, which no throw is left to answer, is dropped too.
    _drops = _drops + 1;
    [_R, [_s0, 3] call _since]
};

call _stand;
// ---------------------------------------------------------------- US-061-1: a landing beyond the item's reach
if (["US-061-1"] call acc_fnc_want && { _tFar isNotEqualTo [] }) then {
    call _stand;
    private _r = [[_u, "agh_hook_short", _origin, _tFar#0, _tFar#1, _far, _arrive]] call _forgeOnThrow;
    _r params ["_R", "_q"];
    _q params ["_decs", "_dRopes", "_dUps"];
    private _ok = count _decs == 1 && { ((_decs#0)#3) == "miss" } && { ((_decs#0)#4) == "outOfReach" } && { _dRopes == 0 } && { _dUps == 0 };
    ["US-061-1", _ok, format ["reported=%1 m from the origin, short hook decisions=%2 ropesUp=%3 ropeUps=%4 thrown=%5", (_origin distance (_tFar#0)) toFixed 2, _decs apply { _x select [2, 3] }, _dRopes, _dUps, _R get "thrown"]] call acc_fnc_log;
    if (count (_R get "rows") > 3) then { acc_model = [_R get "rows", _R get "feet", getDir _u] call acc_fnc_fit };
};
// ---------------------------------------------------------------- US-061-2: an origin more than 5 m from the player
if (["US-061-2"] call acc_fnc_want && { _tNear isNotEqualTo [] }) then {
    call _stand;
    // 8 m east of the player, and the near container's top within 15 m of it.
    private _o2 = _origin vectorAdd [8, 0, 0];
    private _r = [[_u, "agh_hook_short", _o2, _tNear#0, _tNear#1, _near, _arrive]] call _forgeOnThrow;
    _r params ["_R", "_q"];
    _q params ["_decs", "_dRopes", "_dUps"];
    ["US-061-2", _dRopes == 0 && { _dUps == 0 } && { (_decs findIf { (_x#3) == "catch" }) < 0 }, format ["originOffPlayer=%1 originToTouched=%2 decisions=%3 ropesUp=%4 ropeUps=%5 thrown=%6",
        (_o2 distance _origin) toFixed 2, (_o2 distance (_tNear#0)) toFixed 2, _decs apply { _x select [2, 3] }, _dRopes, _dUps, _R get "thrown"]] call acc_fnc_log;
};
// ---------------------------------------------------------------- US-061-3: an edge where the server's check finds none
if (["US-061-3"] call acc_fnc_want) then {
    {
        _x params ["_label", "_pt", "_obj"];
        if (_pt isEqualTo []) then { ["US-061-3", false, format ["%1 no point to report", _label]] call acc_fnc_log; continue };
        call _stand;
        private _r = [[_u, "agh_hook_short", _origin, _pt, [0, 0, 1], _obj, _arrive]] call _forgeOnThrow;
        _r params ["_R", "_q"];
        _q params ["_decs", "_dRopes", "_dUps"];
        ["US-061-3", _dRopes == 0 && { _dUps == 0 } && { (_decs findIf { (_x#3) == "catch" }) < 0 }, format ["%1 reportedAsTop=%2 originToTouched=%3 decisions=%4 ropesUp=%5 ropeUps=%6 thrown=%7",
            _label, _pt call acc_fnc_v2, (_origin distance _pt) toFixed 2, _decs apply { _x select [2, 3] }, _dRopes, _dUps, _R get "thrown"]] call acc_fnc_log;
    } forEach [["wallFace", if (_wf isEqualTo []) then { [] } else { _wf#0 }, _wall], ["midAir", if (_tNear isEqualTo []) then { [] } else { (_tNear#0) vectorAdd [0, 0, 1.5] }, objNull]];
};
// ---------------------------------------------------------------- US-061-4: a hook never thrown, and the same landing again
if (["US-061-4"] call acc_fnc_want && { _tNear isNotEqualTo [] }) then {
    call _stand;
    // Never thrown: no throw of the player is waiting.
    private _s0 = call _state;
    [_u, "agh_hook_short", _origin, _tNear#0, _tNear#1, _near, _arrive] remoteExecCall ["agh_fnc_srvLanding", 2];
    _drops = _drops + 1;
    ([_s0, 4] call _since) params ["_decs", "_dRopes", "_dUps", "_dHold"];
    ["US-061-4", _decs isEqualTo [] && { _dRopes == 0 } && { _dUps == 0 } && { _dHold == 0 }, format ["neverThrown decisions=%1 ropesUp=%2 ropeUps=%3 missedHooks=%4", _decs apply { _x select [2, 3] }, _dRopes, _dUps, _dHold]] call acc_fnc_log;
    // An item that was not thrown: a long hook reported while a short one flies.
    private _r = [[_u, "agh_hook_long", _origin, _tNear#0, _tNear#1, _near, _arrive]] call _forgeOnThrow;
    _r params ["_R", "_q"];
    _q params ["_decs", "_dRopes", "_dUps", "_dHold"];
    ["US-061-4", (_decs findIf { (_x#2) == "agh_hook_long" }) < 0 && { _dRopes == 0 } && { _dUps == 0 } && { _dHold <= 1 } && { (_decs select { (_x#2) == "agh_hook_short" }) findIf { (_x#3) == "catch" } < 0 },
        format ["itemNotThrown decisions=%1 ropesUp=%2 ropeUps=%3 missedHooks=%4 (one for the short hook's own miss)", _decs apply { _x select [2, 3] }, _dRopes, _dUps, _dHold]] call acc_fnc_log;
    // The same landing again: a real throw that catches on the near container, then its report sent once more.
    if (acc_model isNotEqualTo []) then {
        private _t4 = [_near, 1.5] call _topBehind;
        private _sol = [_t4#0, [(_t4#3) vectorMultiply -1] call acc_fnc_az, "top"] call acc_fnc_solve;
        private _R = [_u, _sol#0, _sol#1, "agh_hook_short"] call acc_fnc_throw;
        private _c = _R get "contact";
        private _rows = _R get "rows";
        private _again = [_u, "agh_hook_short", (_R get "fired") param [1, _origin], _c param [1, _t4#0], _c param [3, [0, 0, 1]], _c param [2, _near], ((_rows param [count _rows - 1, [0, [0, 0, 0], _arrive]])#2)];
        private _s1 = call _state;
        _again remoteExecCall ["agh_fnc_srvLanding", 2];
        _drops = _drops + 1;
        ([_s1, 4] call _since) params ["_decs2", "_dRopes2", "_dUps2", "_dHold2"];
        ["US-061-4", (_R get "result") == "catch" && { _decs2 isEqualTo [] } && { _dRopes2 == 0 } && { _dUps2 == 0 } && { _dHold2 == 0 },
            format ["sameLandingAgain first=%1 then decisions=%2 ropesUp=%3 ropeUps=%4 missedHooks=%5", _R get "result", _decs2 apply { _x select [2, 3] }, _dRopes2, _dUps2, _dHold2]] call acc_fnc_log;
    } else { ["US-061-4", false, "sameLandingAgain: no throw model, the first real throw did not fly"] call acc_fnc_log };
};
// ---------------------------------------------------------------- AUTH-03: malformed reports
if (["AUTH-03-malformed", "AUTH-03-logged"] call acc_fnc_want && { _tNear isNotEqualTo [] }) then {
    call _stand;
    private _T = _tNear#0;
    private _bad = [
        ["count", [_u, "agh_hook_short", _origin]],
        ["originNotNumbers", [_u, "agh_hook_short", "here", _T, [0, 0, 1], _near, _arrive]],
        ["touchedNotFinite", [_u, "agh_hook_short", _origin, [1e39, 0, 0], [0, 0, 1], _near, _arrive]],
        ["normalShort", [_u, "agh_hook_short", _origin, _T, [0, 1], _near, _arrive]],
        ["notAHook", [_u, "HandGrenade", _origin, _T, [0, 0, 1], _near, _arrive]],
        ["noUnit", [objNull, "agh_hook_short", _origin, _T, [0, 0, 1], _near, _arrive]]
    ];
    if (isMultiplayer) then {
        private _other = (allPlayers select { name _x == "p2" }) param [0, objNull];
        if (!isNull _other) then { _bad pushBack ["anotherPlayersUnit", [_other, "agh_hook_short", _origin, _T, [0, 0, 1], _near, _arrive]] };
    };
    {
        _x params ["_label", "_rep"];
        private _s0 = call _state;
        _rep remoteExecCall ["agh_fnc_srvLanding", 2];
        _drops = _drops + 1;
        ([_s0, 3] call _since) params ["_decs", "_dRopes", "_dUps", "_dHold"];
        private _anyDec = (acc_decs select [_s0#0]);
        ["AUTH-03-malformed", _anyDec isEqualTo [] && { _dRopes == 0 } && { _dUps == 0 } && { _dHold == 0 }, format ["%1 decisions=%2 ropesUp=%3 ropeUps=%4 missedHooks=%5", _label, _anyDec apply { _x select [2, 3] }, _dRopes, _dUps, _dHold]] call acc_fnc_log;
    } forEach _bad;
};
format ["AGH_INFO|AUTH-03-expected|%1", _drops] call _info;
if (acc_clockStopped) then { diag_log text "AGH_CHECK|acc-clock|FAIL|the game's clock stood still during a throw: the run is rerun with the stream connected" };
if (isMultiplayer) then { acc_p1done = true; publicVariable "acc_p1done" } else { [true] call compile preprocessFileLineNumbers "agh_done.sqf" };
