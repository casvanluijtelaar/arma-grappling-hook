// Mission m00-keys, the climber's machine: the keybinds of CTL-01, and what they do on a rope and off it.
// Checks: CTL-01-keys, CTL-01-defaults, CTL-01-hold, and US-009-1 and US-009-1-freed for the let go key (case "key").
// Written from spec/07-tech-stack.md, section 6, docs/placed-rope.md and CTL-01. The climb speeds are the defaults.
#include "acc_base.inc.sqf"

[
    "CTL-01-keys",
    (count _kUp > 6) && { count _kDown > 6 } && { count _kLet > 6 },
    format ["climbUp=%1 climbDown=%2 letGo=%3", _kUp param [2, "none"], _kDown param [2, "none"], _kLet param [2, "none"]]
] call acc_fnc_log;

if (["CTL-01-defaults"] call acc_fnc_want) then {
    // The engine's encoding of a key with one modifier in actionKeys: the modifier's DIK code in the high byte.
    private _enc = {
        params ["_dik", "_mods"];
        _mods params ["_shift", "_ctrl", "_alt"];
        private _m = [];
        if (_shift) then { _m pushBack 42 };
        if (_ctrl) then { _m pushBack 29 };
        if (_alt) then { _m pushBack 56 };
        if (_m isEqualTo []) exitWith { _dik };
        if (count _m > 1) exitWith { -1 };
        (_m select 0) * 16777216 + _dik
    };
    private _defUp = (_kUp param [5, [-1, [false, false, false]]]);
    private _defDown = (_kDown param [5, [-1, [false, false, false]]]);
    private _defLet = (_kLet param [5, [-1, [false, false, false]]]);
    private _upOk = (_defUp select 0) in (actionKeys "MoveForward") && { (_defUp select 1) isEqualTo [false, false, false] };
    private _downOk = (_defDown select 0) in (actionKeys "MoveBack") && { (_defDown select 1) isEqualTo [false, false, false] };
    // Not Shift+V, Alt+V, V or Shift+X (DIK V = 47, X = 45).
    private _forbidden = [[47, [true, false, false]], [47, [false, false, true]], [47, [false, false, false]], [45, [true, false, false]]];
    private _letNotForbidden = !(_defLet in _forbidden) && { (_defLet select 0) > 0 };
    // No binding in the game's default key mapping.
    private _code = _defLet call _enc;
    private _clash = [];
    {
        private _a = configName _x;
        if (_code in (actionKeys _a)) then { _clash pushBack _a };
    } forEach configProperties [configFile >> "CfgDefaultKeysPresets" >> "Arma3" >> "Mappings"];
    [
        "CTL-01-defaults",
        _upOk && _downOk && _letNotForbidden && { _code >= 0 } && { _clash isEqualTo [] },
        format ["climbUp=%1 moveForward=%2 climbDown=%3 moveBack=%4 letGo=%5 letGoCode=%6 boundTo=%7", _defUp, actionKeys "MoveForward", _defDown, actionKeys "MoveBack", _defLet, _code, _clash]
    ] call acc_fnc_log;
};

private _ropeIds = ["CTL-01-hold", "US-009-1", "US-009-1-freed"];
#include "acc_rope.inc.sqf"

// ---------------------------------------------------------------- CTL-01-hold: the keys act while held, and only on a rope
if ([["CTL-01-hold", "US-009-1", "US-009-1-freed"], "key"] call acc_fnc_wantCase) then {
    _u allowDamage false;
    if !(call _getOnTop) exitWith { [["CTL-01-hold", "US-009-1"], "get on from the top did not reach AT_TOP: " + acc_getOnInfo] call _fail };
    private _disp = findDisplay 46;
    private _r1 = [_disp, 31, false, false, false] call (_kDown select 3);
    private _s1 = [{ (_u getVariable ["agh_climbState", ""]) == "CLIMBING_DOWN" }, 3] call acc_fnc_poll;
    private _z1 = (getPosASL _u) select 2;
    [{ ((getPosASL _u) select 2) < _z1 - 0.5 }, 5] call acc_fnc_poll;
    private _moved1 = ((getPosASL _u) select 2) < _z1 - 0.5;
    private _r2 = [_disp, 31, false, false, false] call (_kDown select 4);
    private _s2 = [{ (_u getVariable ["agh_climbState", ""]) == "HOLDING" }, 3] call acc_fnc_poll;
    private _r3 = [_disp, 17, false, false, false] call (_kUp select 3);
    private _s3 = [{ (_u getVariable ["agh_climbState", ""]) == "CLIMBING_UP" }, 3] call acc_fnc_poll;
    private _z3 = (getPosASL _u) select 2;
    [{ ((getPosASL _u) select 2) > _z3 + 0.15 }, 5] call acc_fnc_poll;
    private _moved3 = ((getPosASL _u) select 2) > _z3 + 0.15;
    private _r4 = [_disp, 17, false, false, false] call (_kUp select 4);
    private _s4 = [{ (_u getVariable ["agh_climbState", ""]) == "HOLDING" }, 3] call acc_fnc_poll;
    private _lg = ["key"] call _letGo;
    [_lg, "key at HOLDING"] call _logAtOnce;
    private _r5 = _lg select 8;
    // Off the rope every key passes through to the game and changes nothing.
    private _o1 = [_disp, 17, false, false, false] call (_kUp select 3);
    private _o2 = [_disp, 31, false, false, false] call (_kDown select 3);
    private _o3 = [_disp, 45, false, true, false] call (_kLet select 3);
    private _sOff = _u getVariable ["agh_climbState", "OFF"];
    [
        "CTL-01-hold",
        _r1 isEqualTo true && _s1 && _moved1 && _s2 && { _r3 isEqualTo true } && _s3 && _moved3 && _s4 && { _r5 isEqualTo true } && { (_lg select 5) >= 0 }
            && { _o1 isEqualTo false } && { _o2 isEqualTo false } && { _o3 isEqualTo false } && { _sOff == "OFF" },
        format ["onRope: downKey=%1 climbingDown=%2 moved=%3 released->holding=%4 upKey=%5 climbingUp=%6 moved=%7 released->holding=%8 letGoKey=%9 off=%10; offRope: up=%11 down=%12 letGo=%13 state=%14",
            _r1, _s1, _moved1, _s2, _r3, _s3, _moved3, _s4, _r5, (_lg select 5) >= 0, _o1, _o2, _o3, _sOff]
    ] call acc_fnc_log;
    // The player is still falling; it lands before damage counts again, so the mission does not end in a death.
    _u call acc_fnc_settle;
    _u allowDamage true;
};

[true] call _finish;
