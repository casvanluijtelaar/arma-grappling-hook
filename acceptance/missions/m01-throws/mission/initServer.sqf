// Mission m01-throws, the server: the targets of ROPE-03 (spec/04-functional-requirements.md), each on its own site
// on VR, set straight with its simulation off, as SPK-03 ran them; the trees and bushes are their models as simple
// objects, as vanilla has no class for them. On a dedicated server it starts the late client once a rope is up and
// ends the mission when the thrower and the watchers are done.
call compile preprocessFileLineNumbers "acc_lib.sqf";
call compile preprocessFileLineNumbers "acc_throw.sqf";
// [case, class or model, kind]: kind "catch" (US-025-3), "spk03" (a target SPK-03 left failing in part), "miss".
private _list = [
    ["container20", "Land_Cargo20_military_green_F", "catch"],
    ["container40", "Land_Cargo40_military_green_F", "catch"],
    ["cncwall", "Land_CncWall4_F", "catch"],
    ["milwall", "Land_Mil_WallBig_4m_F", "catch"],
    ["house02", "Land_i_House_Big_02_V1_F", "catch"],
    ["shop", "Land_i_Shop_01_V1_F", "spk03"],
    ["hq", "Land_Cargo_HQ_V1_F", "spk03"],
    ["patrol", "Land_Cargo_Patrol_V1_F", "spk03"],
    ["cargotower", "Land_Cargo_Tower_V1_F", "spk03"],
    ["rockwall", "Land_BluntRock_wallH", "spk03"],
    ["monolith", "Land_SharpRock_monolith", "spk03"],
    ["face", "Land_Mil_WallBig_4m_F", "miss"],
    ["ground", "", "miss"],
    ["slope", "Land_VR_Slope_01_F", "miss"],
    ["pitched", "Land_i_House_Small_01_V1_F", "miss"],
    ["mrap", "B_MRAP_01_F", "miss"],
    ["truck", "B_Truck_01_transport_F", "miss"],
    ["person", "B_Soldier_F", "miss"],
    ["ficus", "a3\plants_f\tree\t_ficusb1s_f.p3d", "miss"],
    ["pine", "a3\plants_f\tree\t_pinuss2s_f.p3d", "miss"],
    ["bushficus", "a3\plants_f\bush\b_ficusc1s_f.p3d", "miss"],
    ["nerium", "a3\plants_f\bush\b_neriumo2s_f.p3d", "miss"],
    ["wiredfence", "Land_New_WiredFence_5m_F", "miss"],
    ["wirefence", "Land_Wired_Fence_4m_F", "miss"]
];
// Built apart and published whole: in singleplayer the thrower starts while this loop still runs.
private _targets = [];
{
    _x params ["_case", "_cls", "_kind"];
    private _site = [1000 + 120 * (_forEachIndex mod 9), 2000 + 160 * floor (_forEachIndex / 9), 0];
    private _o = objNull;
    switch (true) do {
        case (_cls == ""): {};
        case ((".p3d" in _cls)): { _o = createSimpleObject [_cls, AGLToASL _site] };
        case (_cls isKindOf "Man"): {
            _o = (createGroup [civilian, true]) createUnit [_cls, _site, [], 0, "CAN_COLLIDE"];
            _o disableAI "ALL"; _o allowDamage false; _o setDir 0; _o setPosATL _site;
        };
        case (_cls isKindOf "AllVehicles"): {
            _o = createVehicle [_cls, _site, [], 0, "CAN_COLLIDE"];
            _o allowDamage false; _o setDir 0; _o setPosATL _site; _o lock 2;
        };
        default {
            _o = createVehicle [_cls, _site, [], 0, "CAN_COLLIDE"];
            _o setDir 0; _o setPosATL _site; _o enableSimulationGlobal false;
        };
    };
    // Open ground lies well away from every other site.
    if (_case == "ground") then { _site = [2600, 2600, 0] };
    _targets pushBack [_case, _kind, _o, AGLToASL _site];
} forEach _list;
acc_targets = _targets;
publicVariable "acc_targets";
if (!isMultiplayer) exitWith {};
[] spawn {
    private _up = [{ (missionNamespace getVariable ["agh_ropeCount", 0]) > 0 || { !isNil "acc_p1done" } }, 600] call acc_fnc_poll;
    if ((missionNamespace getVariable ["agh_ropeCount", 0]) > 0) then { diag_log text "AGH_TEST|START|p3" };
    private _all = [{ !isNil "acc_p1done" }, 1500] call acc_fnc_poll;
    if !(_all) then { diag_log text "AGH_CHECK|acc-flow|FAIL|thrower not done machine=server" };
    [_all] call compile preprocessFileLineNumbers "agh_done.sqf";
};
