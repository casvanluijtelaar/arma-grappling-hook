// Mission start (and Zeus placement on the curator's machine): the server decides.
params ["_o"];
diag_log format ["AGHT_EDEN init %1 isServer=%2 local=%3 time=%4 posASL=%5 dir=%6", _o, isServer, local _o, time, getPosASL _o, getDir _o];
if (!isServer) exitWith {};
private _r = [getPosASL _o, vectorDir _o, _o] call AGHT_fnc_snapEdge;
if (_r isEqualTo []) then {
    diag_log format ["AGHT_EDEN removed %1: no edge", _o];
    deleteVehicle _o;
} else {
    diag_log format ["AGHT_EDEN kept %1 lip=%2 host=%3", _o, _r select 0, _r select 1];
};
