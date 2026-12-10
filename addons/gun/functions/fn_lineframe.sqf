// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// One frame of a ride on the grapple gun's line (GUN-02, GUN-07), on the rider's machine: releases a unit that
// is down (CLB-05) or whose line is gone; climb up moves it up the line, climb down and slide down it, each at
// the motor speed whatever it carries, and with no key it holds still; the scroll menu's climb up and climb
// down move 1 m (CTL-02). At the top it hangs in AT_TOP until it climbs over, goes down or lets go; reaching
// where it fired from going down ends the ride standing there. Its stamina stays as it was when it got on
// (without ACE advanced fatigue). Sets the climb state: HOLDING, MOTOR_UP, MOTOR_DOWN or AT_TOP. Moves the
// helper the unit hangs from with setVelocityTransformation and the line's velocity (C3).
#include "..\script_component.hpp"

private _m = agh_climb_hold;
private _unit = _m get "unit";
if (!alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith { [_unit, "down"] call agh_fnc_holdEnd };
private _line = _m get "anchor";
if (isNull _line || {_line getVariable ["agh_rope_removed", false]}) exitWith { [_unit, "removed"] call agh_fnc_holdEnd };

private _dt = (diag_deltaTime min 0.1) max 0.0001;
private _len = _m get "len";
private _lenMax = _m get "lenMax";
private _out = _m get "out";

private _input = _m get "input";
private _menuLen = _m getOrDefault ["menuLen", -1];
if (_menuLen >= 0 && { (_input isEqualTo "up" && { _len <= _menuLen }) || { _input isEqualTo "down" && { _len >= _menuLen } } }) then {
    _input = "none";
    _m set ["input", "none"];
    _m set ["menuLen", -1];
};
if (_m get "menuSlide") then { _input = "slide" };
private _rate = switch (_input) do {
    case "up": { -agh_speedMotor };
    case "down";
    case "slide": { agh_speedMotor };
    default { 0 };
};
private _lenNew = ((_len + _rate * _dt) max 0) min _lenMax;
private _hands = (_m get "top") vectorAdd ((_m get "along") vectorMultiply _lenNew);
private _vel = (_m get "along") vectorMultiply ((_lenNew - _len) / _dt);
_m set ["len", _lenNew];
_m set ["lenRate", _rate];
_m set ["hands", _hands];
_m set ["vel", _vel];

private _feet = (_hands vectorAdd (_out vectorMultiply AGH_ROPE_HANDS_OUT)) vectorAdd [0, 0, -AGH_ROPE_HANDS_UP];
private _dir = [-(_out select 0), -(_out select 1), 0];

// Back where they fired from, going down: the ride ends standing on what is below the feet (GUN-03).
if (_lenNew >= _lenMax - 0.001 && { _input in ["down", "slide"] }) exitWith {
    private _hit = lineIntersectsSurfaces [_feet vectorAdd [0, 0, 1], _feet vectorAdd [0, 0, -3], _unit, attachedTo _unit, true, 1, "GEOM", "VIEW"];
    if (_hit isNotEqualTo []) then { _feet = (_hit select 0) select 0 };
    (_m get "helper") setVelocityTransformation [_feet, _feet, [0, 0, 0], [0, 0, 0], _dir, _dir, [0, 0, 1], [0, 0, 1], 1];
    [_unit, "ground"] call agh_fnc_holdEnd;
};

private _state = switch (true) do {
    case (_input isEqualTo "up" && { _lenNew > 0 }): { "MOTOR_UP" };
    case (_input in ["down", "slide"] && { _lenNew < _lenMax }): { "MOTOR_DOWN" };
    case (_lenNew <= 0.001): { "AT_TOP" };
    default { "HOLDING" };
};
if (_state isNotEqualTo (_m get "state")) then {
    _m set ["state", _state];
    _unit setVariable ["agh_climbState", _state];
    [_unit, _state] call agh_fnc_holdAnim;
};

// The line costs no stamina and gives none back (GUN-07); ACE's advanced fatigue is its own (DEF-02).
if !(missionNamespace getVariable ["ace_advanced_fatigue_enabled", false]) then { _unit setStamina (_m get "stamina") };

(_m get "helper") setVelocityTransformation [_feet, _feet, _vel, _vel, _dir, _dir, [0, 0, 1], [0, 0, 1], 1];
