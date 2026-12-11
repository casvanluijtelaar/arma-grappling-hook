// @check US-004-2-2 Riding down to the ground, the rider ends standing where they fired and the line reels in, leaving nothing behind
// @tags acceptance acceptance-m04 US-004 GUN-02 GUN-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-004 criterion 2, reach the ground, and GUN-02's climb down. p1 rides the line up 3 s, then
// holds climb down: its machine has it MOTOR_DOWN, and it rides down the line to the ground, where
// it is off the line (OFF, agh_onRope null), on the ground, within 0.5 m across of where it stood
// when it fired (docs/milestones/m04.md: "Climb down ends the ride standing where they fired").
// The server has the gun REELING and then LOADED after the whole line, from the line anchor to
// the line's bottom, over the reel-in speed, within 0.5 s, and nothing of the line stays.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line", "", "", "_feet"];
private _unit = ["p1"] call skd_fnc_player;

["p1 rides down to the ground and off the line, and the line reels in", {
    params ["_line", "_unit", "_feet"];
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_climbUp", 3] call (_m4 get "ride");
    private _out = ["server", { (getPosASL (_this select 0)) distance ((_this select 0) getVariable ["agh_bottomASL", [0, 0, 0]]) }, [_line]] call skd_fnc_on;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    private _off = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { isNull (player getVariable ["agh_onRope", objNull]) } }, "p1 rides down to the ground and off the line", 20] call skd_fnc_tryWaitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    private _r = ["p1", {
        params ["_t0"];
        private _rows = acc_m02_log select { (_x select 0) >= _t0 };
        private _states = [];
        { _states pushBackUnique (_x select 1) } forEach _rows;
        [_states, getPosASL player, ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player]
    }, [_t0]] call skd_fnc_on;
    ["riding down: [climb states, feet ASL, feet above the ground]; feet at the shot", [_r, _feet]] call skd_fnc_evidence;
    [_off, "==", true, "reaching the ground takes p1 off the line"] call skd_fnc_expect;
    ["MOTOR_DOWN" in (_r select 0), "==", true, "climb down has p1 MOTOR_DOWN"] call skd_fnc_expect;
    [_r select 2, "<", 0.2, "p1 is on the ground"] call skd_fnc_expect;
    [((_r select 1) select [0, 2]) distance2D (_feet select [0, 2]), "<", 0.5, "p1 ends where it fired"] call skd_fnc_expect;
    [_unit, _out, "the reel after reaching the ground"] call (_m4 get "reelHolds");
    [0, 0, "after reaching the ground:"] call (_m4 get "nothingLeft");
}, [_line, _unit, _feet]] call skd_fnc_step;
