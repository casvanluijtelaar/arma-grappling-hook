// A client that joins in progress runs the logger itself, as client 2 does from its debug console in the
// manual steps, and tells the server when it is done.
params ["_player", "_didJIP"];
if (!_didJIP || { !hasInterface }) exitWith {};
[] spawn {
    waitUntil { !isNil "AGHT_syncRope" };
    private _h = [] execVM "rope-sync-log.sqf";
    waitUntil { scriptDone _h };
    AGHT_syncDone = name player;
    publicVariableServer "AGHT_syncDone";
};
