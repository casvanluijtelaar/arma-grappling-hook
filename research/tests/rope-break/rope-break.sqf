// AGHT engine test: rope-break. See README.md.
// Singleplayer, VR map, run from the debug console: [] execVM "rope-break.sqf";
// Writes lines starting "AGHT_BREAK" to the RPT.

AGHT_log = {
    params ["_tag", "_data"];
    private _line = format ["AGHT_BREAK %1 %2 t=%3", _tag, _data, time];
    diag_log _line;
    systemChat _line;
};

["version", productVersion] call AGHT_log;

private _newAnchor = {
    params ["_posASL"];
    private _a = createVehicle ["C_Quadbike_01_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _a allowDamage false;
    _a setPosASL _posASL;
    _a enableSimulationGlobal false;
    _a
};

private _watch = {
    params ["_name", "_anchor", "_rope"];
    _anchor addEventHandler ["RopeBreak", { ["EH RopeBreak on anchor", _this] call AGHT_log; }];
    _rope addEventHandler ["RopeBreak", { ["EH RopeBreak on rope", _this] call AGHT_log; }];
    _rope addEventHandler ["Killed", { ["EH Killed on rope", _this] call AGHT_log; }];
    _rope addEventHandler ["Deleted", { ["EH Deleted on rope", _this] call AGHT_log; }];
    _rope addEventHandler ["HandleDamage", { ["EH HandleDamage on rope", _this select [0, 5]] call AGHT_log; }];
    _rope setVariable ["AGHT_name", _name];
    [_name, ["rope", _rope, "segments", count ropeSegments _rope, "isDamageAllowed", isDamageAllowed _rope]] call AGHT_log;
};

private _origin = AGLToASL (player getRelPos [12, 0]);

// R1: plain rope, for the player to shoot.
private _a1 = [_origin vectorAdd [0, 0, 15]] call _newAnchor;
private _r1 = ropeCreate [_a1, [0, 0, 0], 20];
["R1-shoot", _a1, _r1] call _watch;

// R2: plain rope, explosive at its middle.
private _a2 = [_origin vectorAdd [8, 0, 15]] call _newAnchor;
private _r2 = ropeCreate [_a2, [0, 0, 0], 20];
["R2-explosive", _a2, _r2] call _watch;

// R3: rope and its segments set to allowDamage false, explosive at its middle.
private _a3 = [_origin vectorAdd [16, 0, 15]] call _newAnchor;
private _r3 = ropeCreate [_a3, [0, 0, 0], 20];
_r3 allowDamage false;
{ _x allowDamage false; } forEach ropeSegments _r3;
["R3-noDamage-explosive", _a3, _r3] call _watch;

// R4: overstretch. Heavy cargo on the ground, anchor 30 m up, rope wound in to 1 m.
private _a4 = [_origin vectorAdd [24, 0, 30]] call _newAnchor;
private _load = createVehicle ["B_Slingload_01_Cargo_F", ASLToAGL (_origin vectorAdd [24, 0, 0]), [], 0, "CAN_COLLIDE"];
["R4 load", ["class", typeOf _load, "mass", getMass _load, "ropeAttachEnabled", ropeAttachEnabled _load]] call AGHT_log;
private _r4 = ropeCreate [_a4, [0, 0, 0], _load, [0, 0, 0], 32];
["R4-overstretch", _a4, _r4] call _watch;

sleep 10;

// The middle of a rope, as ASL, from its two end positions. ropeEndPosition gives positions above ground (AGL):
// free ends rest at 0.2 to 0.4 on flat ground (rope-hang-and-rest). A segment object's own
// position does not give it: the middle segment of R2 and R3 reported [0,0,-5] ATL in the first run.
AGHT_ropeMid = {
    params ["_r"];
    private _ends = ropeEndPosition _r;
    AGLToASL ((_ends select 0) vectorAdd (((_ends select 1) vectorDiff (_ends select 0)) vectorMultiply 0.5))
};

// Explosives at the middle of R2 and R3.
{
    _x params ["_r", "_a"];
    if (!isNull _r) then {
        private _mid = [_r] call AGHT_ropeMid;
        ["rope middle", [_r getVariable "AGHT_name", "ends", ropeEndPosition _r, "mid", _mid, "anchorASL", getPosASL _a,
            "midSegmentASL", ((ropeSegments _r) apply { getPosASL _x }) param [floor (count ropeSegments _r / 2), []]]] call AGHT_log;
        private _bomb = createVehicle ["DemoCharge_Remote_Ammo_Scripted", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _bomb setPosASL _mid;
        _bomb setDamage 1;
        ["explosive set off at", [_r getVariable "AGHT_name", getPosASL _bomb]] call AGHT_log;
    };
} forEach [[_r2, _a2], [_r3, _a3]];

// Wind R4 in to 1 m at 2 m/s.
if (!isNull _r4) then { ropeUnwind [_r4, 2, 1]; };

for "_i" from 1 to 40 do {
    {
        _x params ["_name", "_r", "_a"];
        [_name, ["isNull", isNull _r, "damage", if (isNull _r) then {-1} else {damage _r}, "length", if (isNull _r) then {-1} else {ropeLength _r}, "attachedToAnchor", ropeAttachedObjects _a, "ropesOnAnchor", count ropes _a, "loadHeightATL", (getPosATL _load) select 2]] call AGHT_log;
    } forEach [["R1", _r1, _a1], ["R2", _r2, _a2], ["R3", _r3, _a3], ["R4", _r4, _a4]];
    sleep 1;
};

["done", "explosives and overstretch; scripted gunfire follows"] call AGHT_log;

// Gunfire in place of the player's rifle: 30 rifle bullets, one every 0.5 s, from the player's eye at the
// middle of R1, then of R4 if it still stands. Each bullet is created 1 m in front of the eye.
{
    _x params ["_name", "_r"];
    for "_i" from 1 to 30 do {
        if (isNull _r || { count ropeSegments _r == 0 }) exitWith { [format ["%1 gone before shot", _name], _i] call AGHT_log; };
        private _mid = [_r] call AGHT_ropeMid;
        private _from = eyePos player;
        private _dir = vectorNormalized (_mid vectorDiff _from);
        private _b = createVehicle ["B_65x39_Caseless", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        _b setPosASL (_from vectorAdd _dir);
        _b setVelocity (_dir vectorMultiply 900);
        [_b, [player, player]] remoteExecCall ["setShotParents", 2];
        sleep 0.5;
        [format ["%1 shot", _name], [_i, "isNull", isNull _r, "segments", if (isNull _r) then {-1} else {count ropeSegments _r}, "damage", if (isNull _r) then {-1} else {damage _r}]] call AGHT_log;
    };
} forEach [["R1", _r1], ["R4", _r4]];
["shooting done", ""] call AGHT_log;
