// AGHT engine test: rope-mp-sync, server part. See README.md.
// Run on the dedicated server from the debug console (Server Exec):
//   [] execVM "rope-sync-server.sqf";

if (!isServer) exitWith { diag_log "AGHT_SYNC server script must run on the server"; };

private _p = allPlayers select { alive _x } select 0;
private _origin = AGLToASL (_p getRelPos [10, 0]);

private _anchor = createVehicle ["C_Quadbike_01_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_anchor allowDamage false;
_anchor setPosASL (_origin vectorAdd [0, 0, 12]);
_anchor enableSimulationGlobal false;

private _rope = ropeCreate [_anchor, [0, 0, 0], 30];
AGHT_syncAnchor = _anchor;
AGHT_syncRope = _rope;
publicVariable "AGHT_syncAnchor";
publicVariable "AGHT_syncRope";

diag_log format ["AGHT_SYNC server created rope=%1 anchor=%2 ownerRope=%3 ownerAnchor=%4 version=%5",
    _rope, _anchor, owner _rope, owner _anchor, productVersion];

// Start the logger on the server and on every client now connected.
[[], "rope-sync-log.sqf"] remoteExec ["execVM", 0];
