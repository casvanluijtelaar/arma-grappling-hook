// Zeus: added by the test mission to each curator logic on the curator's machine.
params ["_curator", "_entity"];
if (typeOf _entity != "AGHT_RopeHelper") exitWith {};
private _r = [getPosASL _entity, vectorDir _entity, _entity] call AGHT_fnc_snapEdge;
diag_log format ["AGHT_EDEN zeus placed %1 edge=%2 clientOwner=%3", _entity, _r, clientOwner];
if (_r isEqualTo []) then {
    [objNull, "No edge a hook can catch here"] call BIS_fnc_showCuratorFeedbackMessage;
    deleteVehicle _entity;
};
