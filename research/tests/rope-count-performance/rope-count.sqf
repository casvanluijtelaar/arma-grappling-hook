// AGHT engine test: rope-count-performance. See README.md.
// Run on the dedicated server from the debug console (Server Exec):
//   [25] execVM "rope-count.sqf";
// Creates N free-hanging 30 m ropes, samples server and client FPS for 30 s, then deletes them.

params [["_count", 10]];
if (!isServer) exitWith { diag_log "AGHT_PERF must run on the server"; };

private _sample = {
    params ["_label"];
    private _fps = [];
    for "_i" from 1 to 30 do { _fps pushBack diag_fps; sleep 1; };
    private _avg = 0; { _avg = _avg + _x; } forEach _fps; _avg = _avg / count _fps;
    diag_log format ["AGHT_PERF server %1 ropes=%2 avgFps=%3 minFps=%4 fpsmin=%5", _label, _count, _avg, selectMin _fps, diag_fpsmin];
};

// Clients log their own FPS over the same 30 s.
AGHT_perfClient = {
    params ["_label", "_count"];
    private _fps = [];
    for "_i" from 1 to 30 do { _fps pushBack diag_fps; sleep 1; };
    private _avg = 0; { _avg = _avg + _x; } forEach _fps; _avg = _avg / count _fps;
    diag_log format ["AGHT_PERF client %1 %2 ropes=%3 avgFps=%4 minFps=%5", name player, _label, _count, _avg, selectMin _fps];
};
publicVariable "AGHT_perfClient";

private _p = allPlayers select { alive _x } select 0;
private _origin = AGLToASL (_p getRelPos [20, 0]);

[["before", _count], { _this spawn AGHT_perfClient }] remoteExec ["call", -2];
["before"] call _sample;

private _made = [];
private _side = ceil sqrt _count;
for "_i" from 0 to (_count - 1) do {
    private _a = createVehicle ["C_Quadbike_01_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _a allowDamage false;
    _a setPosASL (_origin vectorAdd [(_i mod _side) * 5, floor (_i / _side) * 5, 15]);
    _a enableSimulationGlobal false;
    private _r = ropeCreate [_a, [0, 0, 0], 30];
    _made pushBack [_a, _r];
};
private _segTotal = 0; { _segTotal = _segTotal + count ropeSegments (_x # 1); } forEach _made;
diag_log format ["AGHT_PERF created %1 ropes, %2 segments, version %3", _count, _segTotal, productVersion];

sleep 10;
[["with ropes", _count], { _this spawn AGHT_perfClient }] remoteExec ["call", -2];
["with ropes"] call _sample;

{ ropeDestroy (_x # 1); deleteVehicle (_x # 0); } forEach _made;
sleep 5;
[["after delete", _count], { _this spawn AGHT_perfClient }] remoteExec ["call", -2];
["after delete"] call _sample;
diag_log "AGHT_PERF done";
