if (!hasInterface) exitWith {};
call compile preprocessFileLineNumbers "acc_lib.sqf";
if (!isMultiplayer || { profileName == "p1" }) then {
    [] execVM "acc_climber.sqf";
} else {
    [] execVM "acc_watcher.sqf";
};
