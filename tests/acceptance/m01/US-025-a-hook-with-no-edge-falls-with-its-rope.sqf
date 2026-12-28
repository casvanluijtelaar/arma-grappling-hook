// @check US-025-1 A hook thrown at a bare wall, open ground, a slope, a vehicle, a person, a tree, a bush or a fence holds nowhere: it falls until it lies, its rope is laid from there, and neither rests on the vehicle, the person, the tree, the bush or the fence
// @tags acceptance acceptance-m01 US-025 THR-03 ROPE-03 ROPE-01 M01-006
// @setups sp-cba
// @timeout 420
//
// US-025 criteria 1 and 2. Where a hook that hits a thing falls beside it is a matter of look, so
// the check holds only that the hook and its rope lie on the ground. A hook goes through what is not solid to it, the leaves of a bush
// or the mesh of a fence, and is held to the same there.

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
acc_m14_rows = [];

{
    [format ["a hook thrown at %1", _x select 0], {
        params ["_what", "_class", "_height", "_onGround"];
        private _m1 = call skd_lib_acceptance_m01;
        private _m14 = call skd_lib_acceptance_m14;
        // Each target on ground of its own: a vehicle made where another object is still being deleted is thrown about.
        private _at = [130 + 25 * (count acc_m14_rows), 130];
        private _g = getTerrainHeightASL _at;
        private _pos = [_at select 0, _at select 1, _g];
        private _obj = objNull;
        if ((_class find ".p3d") > 0) then {
            _obj = createSimpleObject [_class, _pos];
            _obj setPosASL [_at select 0, _at select 1, _g - (((boundingBoxReal _obj) select 0) select 2)];
        } else {
            if (_class isNotEqualTo "") then { _obj = [_class, _pos] call skd_fnc_create };
        };
        if (_obj isKindOf "CAManBase") then { _obj disableAI "ALL" };
        if (_obj isKindOf "LandVehicle") then { ["server", { vectorMagnitude velocity (_this select 0) < 0.05 }, "the vehicle stands still", 10, [_obj]] call skd_fnc_waitUntil };
        // From the south, 7 m off, at _height above the ground; onto open ground, at the ground.
        private _aim = if (isNull _obj) then { _pos } else { [_obj, 180, _g + _height, _g + _height + 1.5] call (_m1 get "aimPoint") };
        if (_aim isEqualTo []) then { _aim = _pos vectorAdd [0, 0, _height] };
        [[_aim select 0, (_aim select 1) - 7, getTerrainHeightASL _at]] call ((call skd_lib_acceptance_m17) get "standAt");
        private _before = call (_m14 get "ropes");
        (["agh_hook_long", _aim] call (_m14 get "thrown")) params ["_shot", "_dec"];
        private _a = [_before, 5, false] call (_m14 get "newRope");
        private _r = if (isNull _a) then { [] } else { ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on };
        private _pose = if (isNull _a) then { [] } else { ["server", { [_this select 0] call agh_fnc_ropePose }, [_a]] call skd_fnc_on };
        // How far above the ground the hook and the highest of its rope lie.
        private _high = [selectMax (_pose apply { (_x select 2) - getTerrainHeightASL _x }), 1e9] select (_pose isEqualTo []);
        acc_m14_rows pushBack [_what, (_shot select 1) select [1, 4], _dec select 2, _r param [0, true], _high, _onGround, _r param [1, []]];
        call (_m14 get "clean");
        deleteVehicle _obj;
    }, _x] call skd_fnc_step;
} forEach [
    ["a bare wall", "Land_VR_Block_04_F", 2, true],
    ["open ground", "", 0, true],
    ["a slope", "Land_VR_Slope_01_F", 0.5, false],
    ["a vehicle", "B_MRAP_01_F", 1.2, true],
    ["a person", "B_Soldier_F", 1.2, true],
    ["a tree", "a3\plants_f\tree\t_ficusb1s_f.p3d", 1, true],
    ["a bush", "a3\plants_f\bush\b_ficusc1s_f.p3d", 0.4, true],
    ["a wire fence", "Land_New_WiredFence_5m_F", 1, true]
];

["every hook fell and left its rope from where it lies", {
    ["the throws: [at, touched, decision, holds on an edge, highest above the ground m, to lie on the ground, corners]", acc_m14_rows] call skd_fnc_evidence;
    [acc_m14_rows select { (_x select 2) isNotEqualTo "rest" } apply { [_x select 0, _x select 2] }, "==", [], "every hook lies with no edge, and is decided so"] call skd_fnc_expect;
    [acc_m14_rows select { _x select 3 } apply { _x select 0 }, "==", [], "every hook leaves a rope that holds on no edge"] call skd_fnc_expect;
    [acc_m14_rows select { (_x select 5) && { (_x select 4) > 0.4 } } apply { [_x select 0, _x select 4] }, "==", [], "the hook and its rope lie on the ground, on nothing they hit"] call skd_fnc_expect;
}] call skd_fnc_step;
