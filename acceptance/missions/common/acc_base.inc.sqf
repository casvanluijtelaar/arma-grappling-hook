// Included by each mission's acc_climber.sqf: the climber, the tolerance, the events it records, the end of the mission, the keybinds.
private _u = player;
private _g = 9.81;
private _tol = 0.0501;        // largest difference in damage or leg damage from the game's own fall from the same point: 0.05, and float rounding
// [let go's leg damage, leg damage of each of the game's falls that landed] call _aceLegsOk: with ACE, whose medical draws
// each fall's wound at random (from 5 m the legs read 0, 0.45, 0.5 or 0.95; from 8 m nearly always 0.95, now and then
// 0.45), the let go matches one of the game's falls, or lies within what they did: no more than the worst of them, and
// no wound only when one of them did none. The mod adds or removes nothing (CLB-02); a draw the ten falls missed is ACE's.
private _aceLegsOk = {
    params ["_leg", "_refLegs"];
    if (_refLegs isEqualTo []) exitWith { false };
    if ((_refLegs findIf { abs (_leg - _x) <= _tol }) >= 0) exitWith { true };
    private _max = selectMax _refLegs;
    private _min = selectMin _refLegs;
    _leg <= _max + _tol && { _leg > 0.001 || { _min <= 0.001 } }
};
acc_letGos = 0;
acc_hcLocal = [];
["agh_holderChanged", { acc_hcLocal pushBack [_this select 0, _this select 1] }] call CBA_fnc_addEventHandler;
acc_ropeUps = [];
["agh_ropeUp", { acc_ropeUps pushBack (_this select 0) }] call CBA_fnc_addEventHandler;
acc_refusals = [];
["agh_refused", { acc_refusals pushBack (_this select 1) }] call CBA_fnc_addEventHandler;

private _finish = {
    params ["_ok"];
    if (isMultiplayer) then {
        acc_p1done = [acc_letGos, missionNamespace getVariable ["acc_anchor", objNull], _u];
        publicVariable "acc_p1done";
    } else {
        [_ok] call compile preprocessFileLineNumbers "agh_done.sqf";
    };
};

// ---------------------------------------------------------------- CTL-01: the keybinds
private _kb = {
    private _r = ["Grappling hooks", _this] call CBA_fnc_getKeybind;
    if (isNil "_r") then { [] } else { _r }
};
private _kUp = "agh_climbUp" call _kb;
private _kDown = "agh_climbDown" call _kb;
private _kLet = "agh_letGo" call _kb;
