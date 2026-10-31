// Run by research/tests/run-test.ps1: the client logs which test addons and markers it loaded.
[] spawn {
    waitUntil { !isNil "AGHT_t09_check" };
    diag_log format ["AGHT_T09 client %1 ace=%2", call AGHT_t09_check, isClass (configFile >> "CfgPatches" >> "ace_main")];
    AGHT_t09_client = true; publicVariableServer "AGHT_t09_client";
};
