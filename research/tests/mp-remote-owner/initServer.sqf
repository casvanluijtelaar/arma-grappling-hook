// Ends the run once every expected distinct request has reached AGHT_fnc_whoAmI: one per player and headless client,
// plus p1's forged request when there are two players or more.
private _run = call compile preprocessFileLineNumbers "aght_run.sqf";
private _players = _run get "clients";
private _expected = _players + (_run get "hcs") + ([0, 1] select (isMultiplayer && { _players >= 2 }));
[_expected] spawn {
    params ["_expected"];
    waitUntil { sleep 0.5; count (missionNamespace getVariable ["AGHT_owner_seen", []]) >= _expected };
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
