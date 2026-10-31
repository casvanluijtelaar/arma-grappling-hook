diag_log format ["AGHT_AUTO|fail|init|version=%1|cba=%2|ace=%3|isMultiplayer=%4|player=%5", productVersion, isClass (configFile >> "CfgPatches" >> "cba_main"), isClass (configFile >> "CfgPatches" >> "ace_main"), isMultiplayer, typeOf player];
[] spawn {
    sleep 3;
    diag_log "AGHT_AUTO|fail|ending|LOSER";
    endMission "LOSER";
};
