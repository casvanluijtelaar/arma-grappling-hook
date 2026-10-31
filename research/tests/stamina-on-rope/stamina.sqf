// AGHT engine test: stamina-on-rope. See README.md.
// Singleplayer, player is a loaded rifleman (e.g. B_Soldier_F). Run: [] execVM "stamina.sqf";

private _log = {
    params ["_tag", "_data"];
    private _line = format ["AGHT_STAM %1 %2 t=%3", _tag, _data, time];
    diag_log _line;
    systemChat _line;
};
["version", productVersion] call _log;

// Stamina parameters and per-state stamina values.
private _fat = configFile >> "CfgMovesFatigue";
["CfgMovesFatigue", ["staminaDuration", getNumber (_fat >> "staminaDuration"), "staminaRestoration", getNumber (_fat >> "staminaRestoration"), "staminaCooldown", getNumber (_fat >> "staminaCooldown")]] call _log;
["maxSoldierLoad", getNumber (configFile >> "CfgInventoryGlobalVariable" >> "maxSoldierLoad")] call _log;
private _moves = configFile >> getText (configOf player >> "moves") >> "States";
{
    [format ["stamina %1", _x], [isClass (_moves >> _x), getNumber (_moves >> _x >> "stamina"), getNumber (_moves >> _x >> "speed")]] call _log;
} forEach ["AmovPercMevaSrasWrflDf", "AmovPercMevaSlowWrflDf", "AmovPercMrunSrasWrflDf", "AmovPercMwlkSrasWrflDf", "AmovPercMstpSrasWrflDnon", "AmovPercMstpSnonWnonDnon", "LadderCivilUpLoop", "LadderCivilDownLoop", "LadderCivilStatic", "LadderRifleUpLoop", "LadderRifleStatic"];

private _sample = {
    params ["_phase", "_secs"];
    for "_i" from 1 to _secs do {
        sleep 1;
        [_phase, ["stamina", getStamina player, "fatigue", getFatigue player, "load", load player, "anim", animationState player, "staminaEnabled", isStaminaEnabled player,
            "aceAe1", missionNamespace getVariable ["ace_advanced_fatigue_ae1Reserve", "n/a"], "aceAe2", missionNamespace getVariable ["ace_advanced_fatigue_ae2Reserve", "n/a"]]] call _log;
    };
};

hint "Phase 1: sprint on the ground for 20 s (sprint animation replayed by script)";
AGHT_stamMove = "AmovPercMevaSrasWrflDf";
// Every frame, so the sprint is not interrupted between replays.
AGHT_stamMover = addMissionEventHandler ["EachFrame", { if (animationState player != toLower AGHT_stamMove) then { player playMoveNow AGHT_stamMove; }; }];
["sprint-ground", 20] call _sample;
hint "Phase 2: stand still for 20 s";
AGHT_stamMove = "AmovPercMstpSrasWrflDnon";
["stand-ground", 20] call _sample;

removeMissionEventHandler ["EachFrame", AGHT_stamMover];
// Nearly empty, so phases 3 and 4 show whether stamina comes back while attached.
player setStamina 5;
private _helper = createVehicle ["Land_Can_V3_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_helper hideObjectGlobal true;
_helper setPosASL ((getPosASL player) vectorAdd [0, 0, 2]);
player attachTo [_helper, [0, 0, 0]];

hint "Phase 3: attached, LadderCivilUpLoop (do not touch keys)";
player switchMove ["LadderCivilUpLoop"];
["attached-upLoop", 25] call _sample;
hint "Phase 4: attached, LadderCivilStatic";
player switchMove ["LadderCivilStatic"];
["attached-static", 25] call _sample;

detach player;
deleteVehicle _helper;
player switchMove [""];
hint "done";
["done", ""] call _log;
