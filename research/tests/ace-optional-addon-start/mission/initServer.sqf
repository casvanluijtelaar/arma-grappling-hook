// Run by research/tests/run-test.ps1: logs which test addons and markers the server loaded, waits for the
// client to do the same, and ends the run.
private _check = {
    ["aght_t09_noskip", "aght_t09_skip"] apply {
        [_x, isClass (configFile >> "CfgPatches" >> _x), isClass (configFile >> "CfgVehicles" >> format ["AGHT_t09_%1_marker", _x select [9]])]
    }
};
AGHT_t09_check = _check;
publicVariable "AGHT_t09_check";
diag_log format ["AGHT_T09 server %1 ace=%2", call _check, isClass (configFile >> "CfgPatches" >> "ace_main")];
[] spawn {
    private _t = diag_tickTime;
    waitUntil { sleep 1; !isNil "AGHT_t09_client" || { diag_tickTime - _t > 180 } };
    [!isNil "AGHT_t09_client"] call compile preprocessFileLineNumbers "aght_done.sqf";
};
