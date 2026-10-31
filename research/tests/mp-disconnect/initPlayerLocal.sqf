// Each client tells the server its name and machine ID once it has its unit and rope1.
[] spawn {
    waitUntil { !isNull player && { !isNil "rope1" } };
    [name player, clientOwner, player] remoteExecCall ["AGHT_fnc_hello", 2];
};
