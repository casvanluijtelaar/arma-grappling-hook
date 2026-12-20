// @check US-078 The gun's rope stays up after its shooter leaves it, can be climbed by another, gives back the hook fired when retrieved, and with more hooks the gun fires again while it is up; the rope count follows it
// @tags acceptance acceptance-m17 US-078 GUN-03 ITM-04 RET-01 ROPE-05
// @setups sp-cba
// @timeout 240
//
// US-078 criteria 1 (for one player; "one at a time" needs a second, DEF-07), 2, 3 and 4, GUN-03,
// ITM-04 and RET-01. At the "wall" scene p1 carries the long gun hook and the short one:
// 1. It loads the long gun hook with the game's reload, fires at the face 0.3 m below the lip, is
//    tied on foot, the rope's agh_item is agh_gunhook_long (spec/07, section 6.4), and the rope
//    count is 1. It lets go: the rope stays up, free.
// 2. With the short gun hook loaded, it fires again at the face 3 m east while the first rope is
//    up: a second rope goes up and the count is 2 (US-078-3). It lets go of that one too.
// 3. It stands at the first rope's foot and gets on it (agh_fnc_getOn): HOLDING, and lets go,
//    then, carrying no hook, retrieves it (agh_fnc_retrieve): within 3 s the rope is gone, the
//    count is 1, and p1 carries agh_gunhook_long, the gun hook fired, and no thrown hook. It loads
//    it into the gun with the game's reload.

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_long", "agh_gunhook_short"]] call (_m17 get "begin");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];

["the long hook's rope stays up after p1 lets go", {
    params ["_top", "_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player removeMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    private _in = call (_m17 get "load");
    [_in, "==", ["agh_gunhook_long"], "the gun holds the long hook"] call skd_fnc_expect;
    ([_top, _fy] call (_m17 get "catch")) params ["_a"];
    missionNamespace setVariable ["acc_m17_first", _a];
    [["server", { (_this select 0) getVariable ["agh_item", ""] }, [_a]] call skd_fnc_on, "==", "agh_gunhook_long", "the gun's rope gives back the long gun hook fired (agh_item)"] call skd_fnc_expect;
    [["server", { missionNamespace getVariable ["agh_ropeCount", -1] }] call skd_fnc_on, "==", 1, "the rope count is 1 with the gun's rope up"] call skd_fnc_expect;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 3, [_a]] call skd_fnc_waitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    [["server", { !isNull (_this select 0) }, [_a]] call skd_fnc_on, "==", true, "the gun's rope stays up after p1 lets go"] call skd_fnc_expect;
}, [_top, _fy]] call skd_fnc_step;

["with another hook p1 fires again while the first rope is up", {
    params ["_top", "_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    private _in = call (_m17 get "load");
    [_in, "==", ["agh_gunhook_short"], "the gun holds the short hook"] call skd_fnc_expect;
    ([_top, _fy, 3] call (_m17 get "catch")) params ["_b"];
    private _n = ["server", { [count (allMissionObjects "agh_anchor"), missionNamespace getVariable ["agh_ropeCount", -1]] }] call skd_fnc_on;
    ["two ropes: [anchors, rope count]", _n] call skd_fnc_evidence;
    [_n, "==", [2, 2], "a second rope goes up and the rope count is 2"] call skd_fnc_expect;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the second rope is free", 3, [_b]] call skd_fnc_waitUntil;
}, [_top, _fy]] call skd_fnc_step;

["the first rope is climbed and retrieved as the long hook", {
    params ["_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    private _a = missionNamespace getVariable ["acc_m17_first", objNull];
    private _foot = ["server", { (_this select 0) getVariable ["agh_bottomASL", []] }, [_a]] call skd_fnc_on;
    ["the first rope's foot", _foot] call skd_fnc_evidence;
    [[(_foot select 0), _fy - 0.6, getTerrainHeightASL [_foot select 0, _fy - 0.6]], 0] call (_m17 get "standAt");
    ["p1", { [player, _this select 0] call agh_fnc_getOn; true }, [_a]] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] && { (player getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0) } }, "p1 gets on the gun's rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { isTouchingGround player } }, "p1 is off the rope on the ground", 10] call skd_fnc_waitUntil;
    [[(_foot select 0), _fy - 0.6, getTerrainHeightASL [_foot select 0, _fy - 0.6]], 0] call (_m17 get "standAt");
    ["p1", { { if (_x in ["agh_gunhook_short", "agh_gunhook_long"]) then { player removeMagazine _x } } forEach (magazines player); [player, _this select 0] call agh_fnc_retrieve; true }, [_a]] call skd_fnc_on;
    private _gone = ["server", { isNull (_this select 0) }, "the first rope is down", 3, [_a]] call skd_fnc_tryWaitUntil;
    ["p1", { "agh_gunhook_long" in magazines player }, "p1 carries the long hook", 3] call skd_fnc_tryWaitUntil;
    private _r = ["p1", { magazines player }] call skd_fnc_on;
    private _n = ["server", { missionNamespace getVariable ["agh_ropeCount", -1] }] call skd_fnc_on;
    ["retrieved: p1's magazines; the rope count", [_r, _n]] call skd_fnc_evidence;
    [_gone, "==", true, "the first rope comes down"] call skd_fnc_expect;
    [_r select { _x in ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"] }, "==", ["agh_gunhook_long"], "the retriever gets the long gun hook that was fired, and no thrown hook"] call skd_fnc_expect;
    [_n, "==", 1, "the rope count is one lower"] call skd_fnc_expect;
    private _in = call (_m17 get "load");
    [_in, "==", ["agh_gunhook_long"], "p1 loads the retrieved long hook into the gun"] call skd_fnc_expect;
}, [_fy]] call skd_fnc_step;
