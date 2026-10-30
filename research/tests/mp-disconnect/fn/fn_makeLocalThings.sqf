// Runs on the client that will disconnect.
[rope1, player] remoteExecCall ["AGHT_fnc_claim", 2];

private _pos = player getPos [5, getDir player];
AGHT_localCan = createVehicle ["Land_Can_V3_F", _pos, [], 0, "CAN_COLLIDE"];
private _a = createVehicle ["Land_Can_V3_F", _pos vectorAdd [0, 0, 5], [], 0, "CAN_COLLIDE"];
_a enableSimulationGlobal false;
AGHT_localRope = ropeCreate [_a, [0, 0, 0], AGHT_localCan, [0, 0, 0], 6];
missionNamespace setVariable ["AGHT_clientThings", [AGHT_localCan, _a, AGHT_localRope], true];
diag_log format ["AGHT_DC created can=%1 anchor=%2 rope=%3 by clientOwner=%4",
    AGHT_localCan, _a, AGHT_localRope, clientOwner];
