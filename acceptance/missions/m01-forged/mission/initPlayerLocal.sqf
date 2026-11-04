call compile preprocessFileLineNumbers "acc_lib.sqf";
call compile preprocessFileLineNumbers "acc_throw.sqf";
if (!isMultiplayer || { profileName == "p1" }) then {
    [] execVM "acc_thrower.sqf";
} else {
    // Another player: compares its drawn ropes when asked (acc_fnc_cmp in acc_throw.sqf) until the thrower is done.
    missionNamespace setVariable ["acc_ready_" + profileName, true, true];
};
