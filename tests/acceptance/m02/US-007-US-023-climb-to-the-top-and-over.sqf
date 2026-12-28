// @check US-007 At the top p1 hangs until it chooses climb over, is told when there is no room, and with room ends crouched on the top with the weapon it held; the same at a window too low to stand in, and at a low top beside the rope's foot
// @tags acceptance acceptance-m02 US-007 US-023 US-070 US-071 CLB-06 CLB-08 CLB-15 FB-03 M02-008 M06-011
// @setups sp-cba
// @timeout 300
//
// US-007 criteria 1 to 3, US-023 criteria 1 and 2, US-070 criterion 4. How the climb over plays is the user's
// to judge; the check holds where it ends.

private _m2 = call skd_lib_acceptance_m02;
private _m14 = call skd_lib_acceptance_m14;
[[], ["hgun_P07_F"]] call (_m14 get "begin");
(call (_m2 get "onRope")) params ["_top", "_anchor"];
private _g = _top - 18;
["p1", { player setVariable ["acc_m14_weapon", currentWeapon player]; call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;

["with no room above the edge, climb over is refused and p1 can still go down", {
    params ["_top"];
    private _m14 = call skd_lib_acceptance_m14;
    private _lid = ["Land_VR_Block_04_F", [100, 130, _top + 0.6]] call ((call skd_lib_acceptance_m02) get "make");
    call (_m14 get "over");
    ["p1", { acc_m02_refused apply { _x select 1 } }, "==", [[["p1"] call skd_fnc_player, "noRoom"]], "climb over is refused for no room", 5] call skd_fnc_expectOn;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 stays hanging at the top", 2] call skd_fnc_expectOn;
    ["agh_climbDown", ["CLIMBING_DOWN"], 3] call (_m14 get "until");
    deleteVehicle _lid;
    ["p1", { isNull (_this select 0) }, "the lid is gone", 10, [_lid]] call skd_fnc_waitUntil;
}, [_top]] call skd_fnc_step;

["with room, p1 hangs at the top until it chooses to climb over", {
    params ["_top", "_anchor"];
    private _m14 = call skd_lib_acceptance_m14;
    private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_anchor]] call skd_fnc_on;
    [_top - 5] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "climbing up stops at the top", 30] call skd_fnc_expectOn;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 3 }, "3 s pass with the key held", 6, [_t]] call skd_fnc_waitUntil;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 does not climb over by itself", 1] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    call (_m14 get "over");
    private _now = [_anchor, _top, _was, "over the top"] call (_m14 get "offOnto");
    [_now select 2, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
    [(_now select 1) select 1, ">", 124.75, "p1 is behind the edge"] call skd_fnc_expect;
    ["p1", { currentWeapon player isEqualTo (player getVariable "acc_m14_weapon") }, "==", true, "p1 holds the weapon it held on the rope", 3] call skd_fnc_expectOn;
}, [_top, _anchor]] call skd_fnc_step;

["at a window too low to stand in, climb over takes p1 in, crouched on its sill", {
    params ["_g"];
    private _m14 = call skd_lib_acceptance_m14;
    [190, 140, _g] call (_m14 get "block");
    [190, 140, _g + 10.4] call (_m14 get "block");
    private _a = [[190, 135.6, _g + 19.4], 180] call (_m14 get "place");
    [_a, [190, 135.6, _g + 19.4], 180] call (_m14 get "getOn");
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") && { ((getPosASL player) select 2) < (_this select 0) } }, "climb over is offered at the sill", 60, [_g + 12]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
    call (_m14 get "over");
    private _now = [_a, _g + 9, _was, "in at the window"] call (_m14 get "offOnto");
    [_now select 2, "==", "CROUCH", "p1 ends crouched in the window"] call skd_fnc_expect;
    [(_now select 1) select 1, ">", 134.75, "p1 is in through the window"] call skd_fnc_expect;
}, [_g]] call skd_fnc_step;

["at the rope's foot, a 1 m high top beside it is offered where the edge drop allows it", {
    params ["_g", "_anchor"];
    { ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _g]] call ((call skd_lib_acceptance_m02) get "make") } forEach [101.2, 102.2];
    acc_m14_offers = [];
    {
        ["agh_edgeDrop", _x] call ((call skd_lib_acceptance_m02) get "setting");
        [_anchor, 100] call ((call skd_lib_acceptance_m06) get "getOn");
        {
            ["p1", { _this call ((call skd_lib_acceptance_m02) get "feetTo") }, [_g + _x, "up"]] call skd_fnc_on;
            ["p1", { isNil "acc_m02_goEh" }, format ["p1's feet are %1 m up", _x], 15] call skd_fnc_waitUntil;
            acc_m14_offers pushBack (["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered", 2] call skd_fnc_tryWaitUntil);
        } forEach [0.2, 0.5];
        ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 10] call skd_fnc_waitUntil;
    } forEach [0.5, 1.5];
    [acc_m14_offers, "==", [true, true, false, false], "climb over is offered at an edge drop of 0.5 m, and not at 1.5 m"] call skd_fnc_expect;
}, [_g, _anchor]] call skd_fnc_step;
