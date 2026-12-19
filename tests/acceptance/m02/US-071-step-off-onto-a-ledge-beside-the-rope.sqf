// @check US-071 A ledge beside the rope, reached by walking the wall or climbing down: climb over is offered while the feet are in reach and steps p1 off onto it crouched, the rope free and hanging; under an overhang it is refused for no room and p1 stays on; with no top in reach it is not offered and its key does nothing
// @tags acceptance acceptance-m02 US-071 CLB-15 CLB-08 CLB-09 CTL-02 FB-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300
//
// US-071 criteria 1 to 7 but a window sill (US-070-2) and a lower roof, which is a ledge as the
// edge check sees it. On M00's face, two 1 m VR cubes stick out of the wall side by side, a ledge
// x 102 to 104, its top 15 m above the sea, to p1's right; a third cube floats 0.5 m above the
// ledge's west half, an overhang with no room for a crouching player under it. Another cube,
// x 100.7 to 101.7, top 11 m above the sea, is a ledge below p1, beside the rope.
// 1. p1 hangs with 6.85 m of rope above its hip, its feet about 0.25 m above the ledge's top, so
//    the lip lies well inside the reach to step off (0.5 m below the feet at most) and well outside
//    the ground under the feet (0.1 m, CLB-16), and the overhang's own top over 1.0 m above them,
//    out of reach; on the plain face climb over is not offered and its key does nothing (US-071-6).
// 2. It holds move right: within 20 s climb over is offered, its feet within 1.0 m of the ledge's
//    lip across the ground. Pressed: refused, agh_refused [p1, "noRoom"] on p1's machine (the
//    reason of the "no room" hint, FB-03; the text is the user's in G7), p1 stays on the rope.
// 3. The overhang is taken away. Pressed again, still walking: p1 climbs over and ends crouched
//    on the ledge (feet within 0.3 m of its top, over it), holding the weapon it held, off the
//    rope; the server reads the rope free and the drawn rope hangs from the anchor.
// 4. p1 gets on again from the top and climbs down toward the lower ledge: climb over is
//    offered once its feet are in reach, and pressed steps it off onto that ledge, crouched.
// On a dedicated server the server decides each (US-071-7): the refusal and the step off are its.

private _acc = call skd_lib_acceptance_m02;
["Land_VR_Shape_01_cube_1m_F", [102.5, 124.25, 14]] call (_acc get "make");
["Land_VR_Shape_01_cube_1m_F", [103.5, 124.25, 14]] call (_acc get "make");
private _over = ["Land_VR_Shape_01_cube_1m_F", [102.5, 124.25, 15.5]] call (_acc get "make");
["Land_VR_Shape_01_cube_1m_F", [101.2, 124.25, 10]] call (_acc get "make");
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;
private _weapon = ["p1", { currentWeapon player }] call skd_fnc_on;

["on the plain face, climb over is not offered and does nothing", {
    params ["_top"];
    [_top - 6.85 - 1.0] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "==", false, "climb over is not offered on a plain face", 2] call skd_fnc_expectOn;
    ["p1", { acc_m02_refused = []; true }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 1.5 }, "1.5 s pass", 5, [_t]] call skd_fnc_waitUntil;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], count acc_m02_refused] }, "==", ["HOLDING", 0], "the climb over key does nothing with no top in reach", 2] call skd_fnc_expectOn;
}, [_top]] call skd_fnc_step;

["walking to the ledge under the overhang, climb over is refused for no room", {
    ["p1", { acc_m02_refused = []; call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered as p1's feet reach the ledge", 20] call skd_fnc_waitUntil;
    private _feet = ["p1", { getPosASL player }] call skd_fnc_on;
    ["feet when climb over is first offered", _feet] call skd_fnc_evidence;
    [102 - (_feet select 0), "<=", 1.0, "the feet are within the reach to step off of the ledge's lip"] call skd_fnc_expect;
    private _before = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered")] }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    private _seen = ["p1", { (acc_m02_refused findIf { ((_x select 1) select 1) isEqualTo "noRoom" }) >= 0 }, "climb over under the overhang is refused with noRoom", 5] call skd_fnc_tryWaitUntil;
    private _after = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered"), acc_m02_refused, !isNull (player getVariable ["agh_onRope", objNull]), stance player] }] call skd_fnc_on;
    ["the press: before [feet, state, climb over offered]; 5 s after or at the refusal [feet, state, offered, refusals, on the rope, stance]", [_before, _after]] call skd_fnc_evidence;
    [_seen, "==", true, "climb over under the overhang is refused with noRoom within 5 s of the press"] call skd_fnc_expect;
    ["p1", { [!isNull (player getVariable ["agh_onRope", objNull]), (player getVariable ["agh_climbState", "OFF"]) in ["MOVING_SIDEWAYS", "HOLDING"]] }, "==", [true, true], "p1 stays on the rope where it is", 2] call skd_fnc_expectOn;
}] call skd_fnc_step;

["with room, climb over steps p1 off onto the ledge", {
    params ["_over", "_anchor", "_weapon"];
    ["server", { deleteVehicle ((_this select 0) call BIS_fnc_objectFromNetId); true }, [_over call BIS_fnc_netId]] call skd_fnc_on;
    ["p1", { isNull ((_this select 0) call BIS_fnc_objectFromNetId) }, "the overhang is gone on p1's machine", 10, [_over call BIS_fnc_netId]] call skd_fnc_waitUntil;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered at the ledge", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is over", 10] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 10] call skd_fnc_waitUntil;
    private _r = ["p1", { [getPosASL player, stance player, currentWeapon player, isNull (player getVariable ["agh_onRope", objNull])] }] call skd_fnc_on;
    ["on the ledge: feet, stance, weapon, off the rope", _r] call skd_fnc_evidence;
    _r params ["_p", "_stance", "_w", "_off"];
    [abs ((_p select 2) - 15), "<", 0.3, "p1 stands on the ledge's top"] call skd_fnc_expect;
    [(_p select 0) >= 101.9 && { (_p select 0) <= 104.1 } && { (_p select 1) >= 123.65 }, "==", true, "p1 is over the ledge"] call skd_fnc_expect;
    [_stance, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
    [_w, "==", _weapon, "p1 holds the weapon it held on the rope"] call skd_fnc_expect;
    [_off, "==", true, "p1 is off the rope"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server reads the rope free", 3, [_anchor]] call skd_fnc_waitUntil;
    ["p1", { private _d = (_this select 0) getVariable ["agh_ropeDrawn", []]; count _d > 1 && { (((_d select (count _d - 1)) select 2)) < ((_d select 0) select 2) - 10 } }, "the rope hangs from its anchor as before", 5, [_anchor]] call skd_fnc_waitUntil;
}, [_over, _anchor, _weapon]] call skd_fnc_step;

["climbing down to the ledge below, climb over steps p1 off onto it", {
    params ["_top"];
    [[100, 125.6, _top], 180] call ((call skd_lib_acceptance_m02) get "getOnAt");
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 hangs at the top again", 5] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered as p1's feet reach the ledge below", 40] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    private _feet = ["p1", { getPosASL player }] call skd_fnc_on;
    ["feet when climb over is first offered", _feet] call skd_fnc_evidence;
    [(_feet select 2) >= 10.5 && { (_feet select 2) <= 12 }, "==", true, "the feet are within the reach to step off of the ledge's top"] call skd_fnc_expect;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is over", 10] call skd_fnc_expectOn;
    private _r = ["p1", { [getPosASL player, stance player] }] call skd_fnc_on;
    ["on the ledge below: feet, stance", _r] call skd_fnc_evidence;
    [abs (((_r select 0) select 2) - 11), "<", 0.3, "p1 stands on the ledge below"] call skd_fnc_expect;
    [_r select 1, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
}, [_top]] call skd_fnc_step;
