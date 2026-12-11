// @check US-004-2-1 Letting go of the line drops the rider at once and reels the line into the gun, leaving nothing behind
// @tags acceptance acceptance-m04 US-004 GUN-03 CLB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-004 criterion 2, let go. p1 rides the line up 2.5 s and presses let go: within 0.5 s its
// machine has it off the line (OFF, agh_onRope null) and falling, 0.1 m below where it held (the
// let go's "at once", spec/04-functional-requirements.md, section 1). The server frees the line
// and has the gun REELING and then LOADED after the line out, from the line anchor to the hands
// the server had just before the let go, over the reel-in speed, within 0.5 s. Nothing of the
// line stays on the edge or the ground, on the server or p1. p1 lands; it takes no damage in this
// check, whose promise is the reel and not the fall (the fall is US-009's and US-064's).

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
["p1", { player allowDamage false; true }] call skd_fnc_on;
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;

["p1 lets go and the line reels in", {
    params ["_line", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_climbUp", 2.5] call (_m4 get "ride");
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "p1 holds on the line", 3] call skd_fnc_expectOn;
    private _out = ["server", { (getPosASL (_this select 0)) distance ([_this select 0] call agh_fnc_ropeHands) }, [_line]] call skd_fnc_on;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    private _z0 = ["p1", {
        acc_m04_offAt = -1;
        acc_m04_z0 = (getPosASL player) select 2;
        acc_m04_pressAt = diag_tickTime;
        acc_m04_offEh = addMissionEventHandler ["EachFrame", {
            if (acc_m04_offAt < 0 && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" } && { isNull (player getVariable ["agh_onRope", objNull]) } && { ((getPosASL player) select 2) < acc_m04_z0 - 0.1 }) then {
                acc_m04_offAt = diag_tickTime;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
            };
        }];
        acc_m04_z0
    }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    private _off = ["p1", { acc_m04_offAt >= 0 }, "p1 is off the line and falling", 3] call skd_fnc_tryWaitUntil;
    private _took = ["p1", { acc_m04_offAt - acc_m04_pressAt }] call skd_fnc_on;
    ["let go: held at ASL, off and falling, s from the press on p1's clock", [_z0, _off, _took]] call skd_fnc_evidence;
    [_off && { _took < 0.5 }, "==", true, "p1 is off the line and falling within 0.5 s of the let go"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) || { isNull (_this select 0) } }, "the server frees the line", 2, [_line]] call skd_fnc_waitUntil;
    [_unit, _out, "the reel after the let go"] call (_m4 get "reelHolds");
    [0, 0, "after the let go:"] call (_m4 get "nothingLeft");
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
}, [_line, _unit]] call skd_fnc_step;
