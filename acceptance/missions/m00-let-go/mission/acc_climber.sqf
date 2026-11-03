// Mission m00-let-go, the climber's machine: let go at the top, while climbing down and while climbing up.
// Checks: US-009-1, US-009-1-freed (cases "top", "down", "up"), CLB-02-velocity (cases "down", "up").
// Written from spec/07-tech-stack.md, section 6, docs/placed-rope.md, US-009 and CLB-02. cba_settings.sqf sets the climb
// speeds to their highest, 2 m/s: no check here is about a speed, and the let go while climbing keeps a larger velocity.
#include "acc_base.inc.sqf"
private _ropeIds = ["US-009-1", "US-009-1-freed", "CLB-02-velocity"];
#include "acc_rope.inc.sqf"

// ---------------------------------------------------------------- US-009-1 at the top, CLB-02-velocity climbing down and up
if (["US-009-1", "US-009-1-freed", "CLB-02-velocity"] call acc_fnc_want) then {
    _u allowDamage false;
    if ([["US-009-1", "US-009-1-freed"], "top"] call acc_fnc_wantCase) then {
        if (call _getOnTop) then {
            private _r = ["fn"] call _letGo;
            [_r, "fn at AT_TOP"] call _logAtOnce;
        } else { [["US-009-1"], "get on from the top did not reach AT_TOP: " + acc_getOnInfo] call _fail };
    };

    {
        _x params ["_input", "_state", "_label"];
        if !([["US-009-1", "US-009-1-freed", "CLB-02-velocity"], _input] call acc_fnc_wantCase) then { continue };
        if !(call _getOnTop) then { [["US-009-1", "CLB-02-velocity"], "get on from the top did not reach AT_TOP: " + acc_getOnInfo] call _fail; continue };
        [12] call _descend;
        [_u, _input] call agh_fnc_setClimbInput;
        private _moving = [{ (_u getVariable ["agh_climbState", ""]) == _state && { abs ((velocity _u) select 2) > 0.2 } }, 4] call acc_fnc_poll;
        private _r = ["fn"] call _letGo;
        [_r, _label] call _logAtOnce;
        _r params ["_s0", "_p0", "_v0", "_h0", "_fOff", "_tOff", "_tDrop", "_first", "_k", "_t0"];
        if (_first isEqualTo []) then {
            ["CLB-02-velocity", false, format ["%1 never OFF", _label]] call acc_fnc_log;
        } else {
            private _dt = (_first select 1) - _t0;
            private _v1 = _first select 3;
            private _expZ = (_v0 select 2) - _g * _dt;
            private _dz = abs ((_v1 select 2) - _expZ);
            private _dxy = vectorMagnitude ([(_v1 select 0) - (_v0 select 0), (_v1 select 1) - (_v0 select 1), 0]);
            ["CLB-02-velocity", _moving && { _dz <= 0.35 } && { _dxy <= 0.35 },
                format ["%1 state=%2 velocityBefore=%3 velocityFirstFrameOff=%4 after=%5s expectedZ=%6 offZ=%7 offXY=%8", _label, _s0, _v0, _v1, _dt toFixed 3, _expZ toFixed 2, _dz toFixed 2, _dxy toFixed 2]] call acc_fnc_log;
        };
    } forEach [["down", "CLIMBING_DOWN", "fn while CLIMBING_DOWN"], ["up", "CLIMBING_UP", "fn while CLIMBING_UP"]];
    // The player is still falling; it lands before damage counts again, so the mission does not end in a death.
    _u call acc_fnc_settle;
    _u allowDamage true;
};

[true] call _finish;
