// AGHT engine test: player-hold-methods, the scroll actions of a manual run (run-test.ps1 -Manual).
// The climber (the singleplayer player, or p1) gets the three hold methods, the climb speeds of
// research/13-defaults-and-spec-gaps.md section 1 with the method last chosen, and the ladder states.
// Any other player gets an action that puts them 15 m from the climber, facing the wall.
call compile preprocessFileLineNumbers "aght_manual.sqf";
AGHT_holdBusy = false;
AGHT_manualMethod = "svt";

// Runs hold.sqf once at a time.
AGHT_fnc_manualHold = {
    params ["_method", ["_speed", 0.5], ["_down", false], ["_anim", ""]];
    if (AGHT_holdBusy) exitWith { hint "Still moving; wait for the end."; };
    AGHT_holdBusy = true;
    if (!isNil "AGHT_ladderHelper") then { private _h = ["off"] execVM "ladder-states.sqf"; waitUntil { scriptDone _h }; };
    hint format ["Method %1, %2 m/s %3", _method, _speed, ["up", "down"] select _down];
    private _h = [_method, _speed, _down, _anim] execVM "hold.sqf";
    waitUntil { scriptDone _h };
    AGHT_holdBusy = false;
};

if (!isMultiplayer || { name player == "p1" }) then {
    {
        [format ["Hold: climb 10 m with %1 (and use it for the speeds)", _x], {
            AGHT_manualMethod = _this;
            [_this] call AGHT_fnc_manualHold;
        }, _x] call AGHT_fnc_manualAction;
    } forEach ["attach", "svt", "setpos"];
    {
        _x params ["_title", "_speed", "_down", "_anim"];
        [_title, { ([AGHT_manualMethod] + _this) call AGHT_fnc_manualHold; }, [_speed, _down, _anim]] call AGHT_fnc_manualAction;
    } forEach [
        ["Speed: climb up at 0.3 m/s", 0.3, false, ""],
        ["Speed: climb down at 0.5 m/s", 0.5, true, ""],
        ["Speed: slide down at 3 m/s", 3, true, "LadderCivilStatic"],
        ["Speed: motor up at 1.0 m/s", 1, false, "LadderCivilStatic"]
    ];
    // A ladder pose hides the scroll menu, so this one plays every pose in turn and then lets go.
    ["Ladder states: show all, 8 s each, then back down", {
        if (AGHT_holdBusy) exitWith { hint "Still moving; wait for the end."; };
        AGHT_holdBusy = true;
        AGHT_ladderIndex = -1;
        private _h = ["next"] execVM "ladder-states.sqf";
        waitUntil { scriptDone _h };
        for "_i" from 2 to count AGHT_ladderStates do { sleep 8; ["next"] execVM "ladder-states.sqf"; };
        sleep 8;
        ["off"] execVM "ladder-states.sqf";
        AGHT_holdBusy = false;
    }] call AGHT_fnc_manualAction;
    ["Ladder states: hang and show the next one", {
        if (AGHT_holdBusy) exitWith { hint "Still moving; wait for the end."; };
        ["next"] execVM "ladder-states.sqf";
    }] call AGHT_fnc_manualAction;
    ["Ladder states: back to the ground", { ["off"] execVM "ladder-states.sqf"; }] call AGHT_fnc_manualAction;
    hint "Manual run: the hold methods, speeds and ladder states are in the scroll menu.";
} else {
    ["Watch: stand 15 m from the climber", {
        private _climber = (allPlayers select { name _x == "p1" }) param [0, objNull];
        if (isNull _climber) exitWith { hint "p1 is not in."; };
        // Behind the climber and a little to the side, so the wall face is in view.
        private _pos = _climber getRelPos [15, 160];
        _pos set [2, 0];
        player setPosATL _pos;
        player setDir (player getDir _climber);
    }] call AGHT_fnc_manualAction;
    hint "Manual run: 'Watch' in the scroll menu puts you 15 m from the climber.";
};
