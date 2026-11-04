// Mission m01-reach, the server: one container to throw at, and open ground.
call compile preprocessFileLineNumbers "acc_lib.sqf";
call compile preprocessFileLineNumbers "acc_throw.sqf";
private _site = [1500, 4000, 0];
private _o = createVehicle ["Land_Cargo20_military_green_F", _site, [], 0, "CAN_COLLIDE"];
_o setDir 0; _o setPosATL _site; _o enableSimulationGlobal false;
acc_targets = [["container20", "catch", _o, AGLToASL _site], ["ground", "miss", objNull, AGLToASL [1500, 3900, 0]]];
publicVariable "acc_targets";
if (!isMultiplayer) exitWith {};
[] spawn {
    private _all = [{ !isNil "acc_p1done" }, 900] call acc_fnc_poll;
    [_all] call compile preprocessFileLineNumbers "agh_done.sqf";
};
