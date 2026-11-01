// AGHT engine test: player-leaves-rope, the scroll actions of a manual run (run-test.ps1 -Manual).
// How a held unit looks unconscious, dead or hurt: three agents hung 6 m up 10 m ahead (part 2 of leave.sqf),
// and the player held 6 m up, falling unconscious (vanilla, or ACE when ACE medical is loaded) and waking.
call compile preprocessFileLineNumbers "aght_manual.sqf";

player setDir 0;
AGHT_leaveGround = getPosATL player;

// Holds a unit 6 m up on a hidden helper in the ladder pose; returns the helper.
AGHT_fnc_leaveHold = {
    params ["_u"];
    private _helper = createVehicle ["Land_Can_V3_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _helper hideObjectGlobal true;
    _helper setPosASL ((getPosASL _u) vectorAdd [0, 0, 6]);
    _helper setDir getDir _u;
    _u attachTo [_helper, [0, 0, 0]];
    _u setDir 0;
    _u switchMove ["LadderCivilStatic"];
    _helper
};

["Agents: hang three at 6 m, then unconscious / killed / legs hurt", {
    private _agents = ["unconscious", "killed", "hurt"] apply {
        private _pos = AGHT_leaveGround vectorAdd [(["unconscious", "killed", "hurt"] find _x) * 3 - 3, 10, 0];
        _pos set [2, 0];
        private _u = createAgent ["B_Soldier_F", _pos, [], 0, "CAN_COLLIDE"];
        _u setDir 180;
        [_u] call AGHT_fnc_leaveHold;
        _u setVariable ["AGHT_how", _x];
        _u
    };
    hint "Three agents 10 m ahead, left to right: unconscious, killed, legs hurt. They change in 3 s.";
    sleep 3;
    {
        switch (_x getVariable "AGHT_how") do {
            case "unconscious": { _x setUnconscious true; };
            case "killed": { _x setDamage 1; };
            case "hurt": { _x setHitPointDamage ["HitLegs", 0.6]; };
        };
    } forEach _agents;
    sleep 2;
    { diag_log format ["AGHT_LEAVE manual agent %1 attachedTo=%2 lifeState=%3 anim=%4", _x getVariable "AGHT_how", attachedTo _x, lifeState _x, animationState _x]; } forEach _agents;
}] call AGHT_fnc_manualAction;

["Me: hang 6 m up", {
    if (!isNil "AGHT_leaveHelper") exitWith {};
    AGHT_leaveHelper = [player] call AGHT_fnc_leaveHold;
}] call AGHT_fnc_manualAction;

["Me: fall unconscious while hanging, wake after 20 s", {
    if (isNil "AGHT_leaveHelper") then { AGHT_leaveHelper = [player] call AGHT_fnc_leaveHold; sleep 2; };
    private _ace = isClass (configFile >> "CfgPatches" >> "ace_medical_status");
    diag_log format ["AGHT_LEAVE manual player unconscious ace=%1", _ace];
    if (_ace) then { [player, true, 20] call ace_medical_fnc_setUnconscious; }
    else { player setUnconscious true; };
    sleep 3;
    diag_log format ["AGHT_LEAVE manual player attachedTo=%1 lifeState=%2 anim=%3", attachedTo player, lifeState player, animationState player];
    sleep 17;
    if (!_ace) then { player setUnconscious false; };
    sleep 3;
    diag_log format ["AGHT_LEAVE manual player woke attachedTo=%1 lifeState=%2 anim=%3", attachedTo player, lifeState player, animationState player];
}] call AGHT_fnc_manualAction;

["Me: let go", {
    if (isNil "AGHT_leaveHelper") exitWith {};
    detach player;
    player switchMove [""];
    deleteVehicle AGHT_leaveHelper;
    AGHT_leaveHelper = nil;
}] call AGHT_fnc_manualAction;

["Me: die while hanging (ends the mission)", {
    if (isNil "AGHT_leaveHelper") then { AGHT_leaveHelper = [player] call AGHT_fnc_leaveHold; sleep 2; };
    player setDamage 1;
}] call AGHT_fnc_manualAction;

["Run the scripted test (leave.sqf)", { [] execVM "leave.sqf"; }] call AGHT_fnc_manualAction;
hint "Manual run: the agent and 'Me' actions are in the scroll menu. Third person: Numpad Enter.";
