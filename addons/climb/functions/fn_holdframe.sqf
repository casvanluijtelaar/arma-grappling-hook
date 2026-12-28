// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// One frame of the hold (PR-07), on the climber's machine: releases a unit that is down (CLB-05), whose
// rope is gone or that was moved off it; turns the keys into the rate the rope above the hip changes at and the wall-walk push,
// with stamina and load (CLB-01, CLB-04, CLB-11); runs one step of the swing (agh_fnc_swingStep, CLB-14);
// sets the climb state; turns the climber on the rope as the player turns (CLB-03); puts the unit itself where
// it hangs, moving with the swing (C3, agh_fnc_holdMove), and draws its rope there; keeps the server told of the
// length of rope above the hip; and, while a face is within the wall reach, looks for a top to step off onto at most
// twice a second (CLB-15).
#include "..\script_component.hpp"

private _m = agh_climb_hold;
private _unit = _m get "unit";
if (!alive _unit || {!(lifeState _unit in ["HEALTHY", "INJURED"])}) exitWith { [_unit, "down"] call agh_fnc_holdEnd };
private _anchor = _m get "anchor";
if (isNull _anchor || {_anchor getVariable ["agh_rope_removed", false]}) exitWith { [_unit, "removed"] call agh_fnc_holdEnd };

private _frame = diag_deltaTime;
// Put into a vehicle, or moved further from where the last frame put it than the engine moves it in a frame: a mission, an
// admin or another mod took the climber off the rope, and the hold does not pull them back (CLB-10, MP-02).
if (!isNull objectParent _unit || { ((getPosASL _unit) distance (_m getOrDefault ["putAt", getPosASL _unit])) > AGH_MOVED_FAR + _frame * vectorMagnitude (_m get "vel") }) exitWith { [_unit, "moved"] call agh_fnc_holdEnd };
private _now = time;
private _fatigue = isStaminaEnabled _unit && { !(missionNamespace getVariable ["ace_advanced_fatigue_enabled", false]) };
// Load slows the hand climb and the walk along the face by the load slowdown multiplier, never below the floor (CLB-04).
private _load = ((1 - agh_loadSlowdown * load _unit) max agh_loadFloor) min 1;
private _len = _m get "len";
private _lenTop = _m get "lenTop";
private _lenMax = _m get "lenMax";
private _bottomZ = _m get "bottomZ";
private _out = _m get "out";

// Stamina (CLB-04) is the game's own: the stamina value of each rope state drains or recovers it, as on the
// ground (addons/anims). The mod only blocks, which the game does not do for its states: while stamina is
// zero, climbing up, walking the wall and push off are refused, and free again as soon as any has come back.
// Running out ends the climb up and the walk along the wall, so the climber holds on and recovers. Without
// the game's stamina, ACE advanced fatigue's or a mission's enableStamina false, nothing is blocked (DEF-02).
private _stamina = getStamina _unit;
if (_fatigue && { _stamina <= 0 }) then {
    if !(_m get "tired") then {
        _m set ["tired", true];
        // The grapple gun's motor climbs up at zero stamina (GUN-07).
        private _up = (_m get "input") isEqualTo "up" && { currentWeapon _unit isNotEqualTo "agh_gun" };
        if (_up || { (_m get "side") isNotEqualTo "none" }) then {
            ["agh_refused", [_unit, "noStamina"]] call CBA_fnc_localEvent;
            if (_unit isEqualTo player) then { ["noStamina"] call agh_fnc_hint };
        };
        if (_up) then { _m set ["input", "none"]; _m set ["menuLen", -1] };
        _m set ["side", "none"];
        _m set ["menuSide", []];
    };
} else {
    _m set ["tired", false];
};
private _tired = _m get "tired";

// The scroll menu's moves (CTL-02): climb up or down 1 m, and slide until the bottom or a key.
private _input = _m get "input";
private _menuLen = _m getOrDefault ["menuLen", -1];
if (_menuLen >= 0 && { (_input isEqualTo "up" && { _len <= _menuLen }) || { _input isEqualTo "down" && { _len >= _menuLen } } }) then {
    _input = "none";
    _m set ["input", "none"];
    _m set ["menuLen", -1];
};
if (_m get "menuSlide") then { _input = "slide" };
// With the grapple gun in hand, loaded or empty, its motor climbs up and down: at the motor speed, with no load
// factor, and at zero stamina too, starting and stopping as the gun comes into and leaves the hand (GUN-07).
private _motor = currentWeapon _unit isEqualTo "agh_gun";
_m set ["motor", _motor];
if (_input isEqualTo "up" && { _tired } && { !_motor }) then { _input = "none" };
private _rate = switch (_input) do {
    case "up": { [-agh_speedUp * _load, -agh_speedMotor] select _motor };
    case "down": { [agh_speedDown * _load, agh_speedMotor] select _motor };
    case "slide": { agh_speedSlide };
    default { 0 };
};
_m set ["lenRate", _rate];

// The wall: measured each frame while the climber moves, for the feet to stay on it, else ten times a second.
private _side = _m get "side";
private _menuSide = _m get "menuSide";
if (_menuSide isNotEqualTo []) then { _side = _menuSide select 0 };
private _pushing = _m get "pushing";
private _wall = _m get "wall";
if (_side isNotEqualTo "none" || { _pushing } || { !(_m get "atRest") } || { _now - (_m get "wallAt") >= 0.1 }) then {
    _wall = [_m] call agh_fnc_wallDist;
    _m set ["wall", _wall];
    _m set ["wallAt", _now];
};
private _atTop = _len <= _lenTop + 0.001 && { _rate <= 0 };
private _sideOn = _side isNotEqualTo "none" && { !_atTop } && { _wall >= 0 } && { !_tired } && { !_pushing };
// Right as the climber sees it, facing the face.
private _right = [-(_out select 1), _out select 0, 0];
_m set ["sideDir", [[0, 0, 0], _right vectorMultiply ([-1, 1] select (_side isEqualTo "right"))] select _sideOn];
_m set ["sideMax", agh_speedSide * _load];

// The swing; at the top the climber hangs still straight below the edge (CLB-06).
if (_atTop) then {
    _m set ["len", _lenTop];
    _m set ["hang", _m get "topHang"];
    _m set ["vel", [0, 0, 0]];
} else {
    [_m, _frame] call agh_fnc_swingStep;
};
_len = _m get "len";
private _hang = _m get "hang";
private _vel = _m get "vel";

// The walk of the scroll menu ends after 1 m along the face, or once gravity holds the climber.
if (_menuSide isNotEqualTo []) then {
    _menuSide params ["", "_from", "_at"];
    private _along = (_hang vectorDiff _from) vectorDotProduct _right;
    if (abs _along >= 1 || { _now - _at > 0.5 && { abs (_vel vectorDotProduct _right) < AGH_REST_SPEED } } || { _now - _at > 10 } || { !_sideOn && { _now - _at > 0.2 } }) then {
        _m set ["menuSide", []];
    };
};

// The player turns on the rope with the mouse, as they turn standing still, but for free look and an open
// dialog (CLB-03, agh_fnc_ropeTurn). With a weapon up the game turns the unit itself, as Advanced Urban
// Rappelling leaves its player to (research/01-advanced-grappling.md, section 8.10): that turn, since the
// direction this machine last set, is taken as the climber's turn about the rope. With none up, where the game
// does not turn the unit, the mouse's aim input is. A shot's kick turns the unit too; within
// AGH_KICK_TIME of a shot, and with no aim input, that turn is not taken, so a climber who fires without turning
// keeps facing where they faced (CLB-03).
private _set = _m getOrDefault ["dirSet", -1];
private _gameTurn = [0, (((getDir _unit) - _set + 540) mod 360) - 180] select (_set >= 0);
private _ammo = _unit ammo currentWeapon _unit;
if (_ammo < (_m getOrDefault ["ammo", _ammo]) && { currentWeapon _unit isEqualTo (_m getOrDefault ["ammoOf", ""]) }) then { _m set ["shotAt", _now] };
_m set ["ammo", _ammo];
_m set ["ammoOf", currentWeapon _unit];
if (_now - (_m getOrDefault ["shotAt", -1e9]) < AGH_KICK_TIME && { (inputAction "AimRight") + (inputAction "AimLeft") == 0 }) then { _gameTurn = 0 };
if (_unit isEqualTo player && { isNull findDisplay 602 } && { inputAction "lookAround" == 0 }) then {
    private _yaw = [((inputAction "AimRight") - (inputAction "AimLeft")) * AGH_TURN_GAIN, _gameTurn] select (abs _gameTurn > 0.01);
    if (_yaw != 0) then { [_unit, _yaw] call agh_fnc_ropeTurn };
};
// The player's own keys for the primary weapon and the sidearm take that weapon in hand on its press, from the grapple
// gun as from any weapon, holding on and climbing alike (CLB-03, GUN-07, agh_fnc_weaponKey).
if (_unit isEqualTo player && { isNull findDisplay 602 }) then {
    private _keys = [inputAction "SwitchPrimary" > 0, inputAction "SwitchHandgun" > 0];
    (_m getOrDefault ["weaponKeys", [true, true]]) params ["_wasP", "_wasH"];
    if ((_keys select 0) && { !_wasP }) then { [_unit, "primary"] call agh_fnc_weaponKey };
    if ((_keys select 1) && { !_wasH }) then { [_unit, "handgun"] call agh_fnc_weaponKey };
    _m set ["weaponKeys", _keys];
};
// The climber faces the way they turned and hangs by the hip, straight above the unit's origin.
private _dir = [_m] call agh_fnc_ropeFace;
private _feet = _hang vectorAdd [0, 0, -AGH_HIP_UP];

// Reaching the part's bottom where it lies on something ends the climb standing: the climber is put on what is below their
// feet first, in the same frame (US-009, CLB-07), or, where the part comes down on a ledge so narrow that they hang out
// past it, on that ledge. With nothing there to stand on they fall from where they are.
if ((_len >= _lenMax - 0.001 || { _feet select 2 <= _bottomZ }) && { _m get "ground" } && { _input in ["down", "slide"] }) exitWith {
    private _foot = ((_m get "part") get "way") select -1;
    private _at = [];
    {
        private _p = _x;
        // The held rope and its coil lie on this line: they are skipped.
        private _hit = (lineIntersectsSurfaces [[_p select 0, _p select 1, (_bottomZ + 1) max (_feet select 2) + 0.1], [_p select 0, _p select 1, _bottomZ - 0.6], _unit, objNull, true, 32, "GEOM", "VIEW"])
            select { isNull (_x select 2) || { !(((getModelInfo (_x select 2)) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) } };
        if (_hit isNotEqualTo [] && { ((_hit select 0) select 1) select 2 >= agh_edgeTopNormal }) exitWith { _at = (_hit select 0) select 0 };
    } forEach [_feet, _foot vectorDiff (_out vectorMultiply 0.2), _foot vectorDiff (_out vectorMultiply 0.4)];
    if (_at isEqualTo []) exitWith { [_unit, "letGo"] call agh_fnc_holdEnd };
    [_unit, _at, _dir, [0, 0, 0]] call agh_fnc_holdMove;
    [_unit, "ground"] call agh_fnc_holdEnd;
};

// Solid ground under the feet other than the ground at the rope's foot, in a frame the climber moves down or swings,
// takes them off the rope onto their feet on it, standing or crouched, as the ground at the rope's foot does, and the
// rope stays where it is (CLB-16). The ground they got on the rope from is skipped until their feet have been 0.5 m
// above or below it, so a climber who gets on from a ledge climbs or slides off it, and one who climbs up off a ledge
// and back down onto it stands on it again (M17-004).
private _skip = _m getOrDefault ["feetSkip", []];
if (_skip isNotEqualTo [] && { abs ((_feet select 2) - (_skip select 0)) >= 0.5 }) then { _m set ["feetSkip", []] };
// Climbing up is neither: it stops below a surface over the head (agh_fnc_swingStep).
if ((_rate > 0 || { _rate == 0 && { !(_m get "atRest") } }) && { _len > _lenTop + 0.01 }) then {
    ([_m, _feet] call agh_fnc_feetGround) params ["_found", ["_at", []], ["_crouch", false]];
    if (_found) then { _m set ["footAt", [_at, _crouch]] };
};
if (!isNil { _m get "footAt" }) exitWith {
    (_m get "footAt") params ["_at", "_crouch"];
    [_unit, _at, _dir, [0, 0, 0]] call agh_fnc_holdMove;
    [_unit, "ground", _crouch, _at] call agh_fnc_holdEnd;
};

// Push off lasts until the climber is back within the wall reach, moving toward the face (CLB-12).
if (_pushing && { _now - (_m get "pushAt") > 0.3 } && { _wall >= 0 } && { (_vel vectorDotProduct _out) <= 0 }) then {
    _pushing = false;
    _m set ["pushing", false];
};

private _state = switch (true) do {
    case (_pushing): { "PUSHING_OFF" };
    case (_input isEqualTo "up" && { _len > _lenTop }): { "CLIMBING_UP" };
    case (_input isEqualTo "down" && { _len < _lenMax }): { "CLIMBING_DOWN" };
    case (_input isEqualTo "slide" && { _len < _lenMax }): { "SLIDING" };
    case (_len <= _lenTop + 0.001): { "AT_TOP" };
    case (_len >= _lenMax - 0.001 && { !(_m get "ground") }): { "AT_END" };
    case (_sideOn): { "MOVING_SIDEWAYS" };
    default { "HOLDING" };
};
if (_state isEqualTo "SLIDING" && { _input isEqualTo "slide" } && { _len >= _lenMax - 0.001 }) then { _m set ["menuSlide", false] };
if (_state isNotEqualTo (_m get "state")) then {
    _m set ["state", _state];
    _unit setVariable ["agh_climbState", _state];
};
// The animation state follows the climb state and the weapon in hand each frame (CLB-03, CLB-09).
private _drawOut = [_m, _state, _frame] call agh_fnc_wallPose;
[_unit, _state] call agh_fnc_holdAnim;

// The unit is put where the swing has it each frame, moving with the swing (C3, agh_fnc_holdMove), and as much
// further out from the face as its feet need to rest on it.
_feet = _feet vectorAdd (_out vectorMultiply _drawOut);
_m set ["dirSet", [_unit, _feet, _dir, _vel] call agh_fnc_holdMove];
_m set ["putAt", _feet];
// A sill or a step in the face the body passes on the rope is passed without the game pushing the body out of it (US-072
// criterion 5, M17-006); a surface over the head or under the feet stops the climb itself (agh_fnc_swingStep).
[_m, _feet] call agh_fnc_bodyPass;
// Their own rope is drawn now, at the hip this frame draws, and not where the last frame left it (ROPE-01).
[_anchor] call agh_fnc_ropeDraw;

// At rest once slower than AGH_REST_SPEED for AGH_REST_TIME (CLB-14).
if (vectorMagnitude _vel < AGH_REST_SPEED) then {
    if ((_m get "slowSince") < 0) then { _m set ["slowSince", _now] };
    _m set ["atRest", _now - (_m get "slowSince") >= AGH_REST_TIME];
} else {
    _m set ["slowSince", -1];
    _m set ["atRest", false];
};

// The server is told the length of rope above the hip, as the length of the part from the hip down to the hip's
// lowest point on it, at most four times a second and on every change of state (PR-07 step 5).
if ((abs (_len - (_m get "sentLen")) > 0.1 && { diag_tickTime - (_m get "sentAt") >= 0.25 }) || { _state isNotEqualTo (_m get "sentState") }) then {
    _m set ["sentLen", _len];
    _m set ["sentAt", diag_tickTime];
    _m set ["sentState", _state];
    [_unit, _lenMax - _len] remoteExecCall ["agh_fnc_srvHeight", 2];
};

// The look for a top to step off onto, while a face is within the wall reach (CLB-15). Each look goes on where the
// last one stopped for its budget (PERF-02, SPK-08), or starts at the way that found a top.
if (_now - (_m get "lookAt") >= AGH_LOOK_EVERY) then {
    _m set ["lookAt", _now];
    private _look = [false, [], 0, 0];
    if (_state isNotEqualTo "AT_TOP" && { _wall >= 0 }) then { _look = [_unit, _m get "lookFrom"] call agh_fnc_findStepTop };
    _m set ["stepTop", _look select 0];
    _m set ["lookFrom", _look select 3];
};
