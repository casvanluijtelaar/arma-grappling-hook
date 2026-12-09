// @check US-025-1 A hook thrown at a flat wall face, open ground, a slope, a vehicle, a person, a tree, a bush or a wire fence misses
// @tags acceptance acceptance-m01 US-025 ROPE-03 THR-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300
//
// US-025 criterion 1 on ROPE-03's miss targets, the objects SPK-03 ran (spec/04-functional-
// requirements.md, ROPE-03): a flat wall face that runs on far above the catch height (a VR
// block's face 2 m up, 7 m below its top), open ground, the slope Land_VR_Slope_01_F from below
// and 45 degrees either side of below (ROPE-03 says why not from its side), the vehicle B_MRAP_01_F on its roof and its side, the person B_Soldier_F,
// the tree model t_ficusb1s_f and the bush model b_ficusc1s_f as simple objects (vanilla has no
// tree class), and the wire fence Land_New_WiredFence_5m_F. Each throw must be a miss: the
// server decides "miss", no rope goes up and a missed hook with the short hook lies on the
// ground. Every target is thrown at before the check judges.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
private _x0 = _acc get "X";
private _y0 = _acc get "Y";
private _g = getTerrainHeightASL [_x0, _y0];
private _rows = [];
private _ray = _acc get "surface";

["a flat wall face, 7 m below its top", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    private _o = ["Land_VR_Block_04_F", [_x0, _y0, _g], 0] call skd_fnc_create;
    private _t = [[_x0, _y0 - 12, _g + 2], [_x0, _y0, _g + 2], _o] call _ray;
    _rows pushBack (["flat wall face", _o, _t, 180, 2] call (_acc get "throwOnce"));
    deleteVehicle _o;
    ["server", { isNull (_this select 0) }, "the target is gone before the next is built", 5, [_o]] call skd_fnc_waitUntil;
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["open ground", {
    params ["_acc", "_rows", "_x0", "_y0", "_g"];
    _rows pushBack (["open ground", objNull, [_x0, _y0, _g], 180, 2, 8] call (_acc get "throwOnce"));
}, [_acc, _rows, _x0, _y0, _g]] call skd_fnc_step;

["a slope, from below and 45 degrees either side of below", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    private _o = ["Land_VR_Slope_01_F", [_x0, _y0, _g], 0] call skd_fnc_create;
    private _hs = [[_x0, _y0 - 4, _g + 10], [_x0, _y0 - 4, _g - 1], _o] call _ray;
    private _hn = [[_x0, _y0 + 4, _g + 10], [_x0, _y0 + 4, _g - 1], _o] call _ray;
    // The low end is the one whose surface lies lower; the hook comes from there.
    private _low = [0, 180] select ((_hs select 2) < (_hn select 2));
    private _t = [[_x0, _y0, _g + 10], [_x0, _y0, _g - 1], _o] call _ray;
    // The slope is a top of about 22 degrees with upright sides: dragged back to a side within
    // the catch depth a hook meets a lip, as on any top (ROPE-03). The bar holds it to miss
    // dragged back down the slope: from below, and from 45 degrees either side of below.
    _rows pushBack (["slope, from below", _o, _t, _low, 1.5] call (_acc get "throwOnce"));
    _rows pushBack (["slope, from 45 degrees left of below", _o, _t, _low + 45, 1.5] call (_acc get "throwOnce"));
    _rows pushBack (["slope, from 45 degrees right of below", _o, _t, _low - 45, 1.5] call (_acc get "throwOnce"));
    deleteVehicle _o;
    ["server", { isNull (_this select 0) }, "the target is gone before the next is built", 5, [_o]] call skd_fnc_waitUntil;
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["a vehicle, its roof and its side", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    // Away from where the other targets stood: a vehicle made where an object is still being
    // deleted is thrown up by the engine's physics and wrecked.
    private _o = ["B_MRAP_01_F", [_x0, _y0 + 25, _g + 0.1], 0] call skd_fnc_create;
    ["server", { vectorMagnitude velocity (_this select 0) < 0.05 }, "the vehicle stands still", 10, [_o]] call skd_fnc_waitUntil;
    private _p = getPosASL _o;
    private _roof = [[_p select 0, _p select 1, _g + 10], [_p select 0, _p select 1, _g - 1], _o] call _ray;
    private _side = [[(_p select 0) + 12, _p select 1, _g + 1.2], [_p select 0, _p select 1, _g + 1.2], _o] call _ray;
    // Thrown from a hand 1 m above the roof, aimed 0.1 m into it, so the hook comes down onto
    // the rounded roof and does not skim over it.
    _rows pushBack (["vehicle roof", _o, _roof vectorAdd [0, 0, -0.1], 90, 0.5] call (_acc get "throwOnce"));
    _rows pushBack (["vehicle side", _o, _side, 90, 1] call (_acc get "throwOnce"));
    deleteVehicle _o;
    ["server", { isNull (_this select 0) }, "the target is gone before the next is built", 5, [_o]] call skd_fnc_waitUntil;
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["a person", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    private _o = ["B_Soldier_F", [_x0, _y0, _g], 0] call skd_fnc_create;
    ["server", { (_this select 0) disableAI "ALL"; true }, [_o]] call skd_fnc_on;
    private _t = [_o, 180, _g + 1.2, _g + 1.6] call (_acc get "aimPoint");
    _rows pushBack (["person", _o, _t, 180, 1] call (_acc get "throwOnce"));
    deleteVehicle _o;
    ["server", { isNull (_this select 0) }, "the target is gone before the next is built", 5, [_o]] call skd_fnc_waitUntil;
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["a tree and a bush", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    {
        _x params ["_label", "_model", "_h"];
        private _o = ["server", { createSimpleObject [_this select 0, _this select 1] }, [_model, [_x0, _y0, _g]]] call skd_fnc_on;
        // The model's origin is not its foot: the foot is put on the ground.
        ["server", { params ["_o", "_x0", "_y0", "_g"]; _o setPosASL [_x0, _y0, _g - (((boundingBoxReal _o) select 0) select 2)]; true }, [_o, _x0, _y0, _g]] call skd_fnc_on;
        private _t = [_o, 180, _g + 0.3, _g + 4.5] call (_acc get "aimPoint");
        _rows pushBack ([_label, _o, _t, 180, 1] call (_acc get "throwOnce"));
        ["server", { deleteVehicle (_this select 0); true }, [_o]] call skd_fnc_on;
    } forEach [["tree", "a3\plants_f\tree\t_ficusb1s_f.p3d", 1.5], ["bush", "a3\plants_f\bush\b_ficusc1s_f.p3d", 0.7]];
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["a wire fence", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    private _o = ["Land_New_WiredFence_5m_F", [_x0, _y0, _g], 0] call skd_fnc_create;
    private _t = [_o, 180, _g + 0.9, _g + 1.5] call (_acc get "aimPoint");
    _rows pushBack (["wire fence", _o, _t, 180, 1] call (_acc get "throwOnce"));
    deleteVehicle _o;
    ["server", { isNull (_this select 0) }, "the target is gone before the next is built", 5, [_o]] call skd_fnc_waitUntil;
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["every throw touched its target and missed", {
    params ["_rows"];
    ["throws: [target, contact, decision, missed hooks, ropes, touched the target]", _rows] call skd_fnc_evidence;
    // A projectile goes through the foliage of a bush or a tree and the mesh of a wire fence,
    // where they are not solid to it, and lands beyond: that hook misses too, as US-025 promises,
    // so those three are held to the miss alone (tests/acceptance/docs/m01-suite.md).
    [_rows select { !(_x select 5) && { !((_x select 0) in ["tree", "bush", "wire fence"]) } }, "==", [], "every throw touches the object it is aimed at (the check's aim)"] call skd_fnc_expect;
    [_rows select { ((_x select 2) select 2) isNotEqualTo "miss" || { (_x select 4) > 0 } }, "==", [], "every throw is a miss and leaves no rope (US-025 criterion 1)"] call skd_fnc_expect;
    [_rows select { (_x select 3) != 1 }, "==", [], "every miss leaves one missed hook with the short hook"] call skd_fnc_expect;
}, [_rows]] call skd_fnc_step;
