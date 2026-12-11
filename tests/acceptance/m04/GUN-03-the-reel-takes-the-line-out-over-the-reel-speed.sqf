// @check GUN-03 The reel-in takes the line out over the reel-in speed, at the default speed and at a speed the admin sets
// @tags acceptance acceptance-m04 GUN-03 US-004
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 210
//
// GUN-03's "the reel-in takes the line's length out divided by the reel-in speed". p1 gets on
// the line, rides up 1.5 s and lets go: the server has the gun REELING and then LOADED after the
// line out, from the line anchor to the hands the server had just before, over agh_reelSpeed,
// 5 m/s by default, within 0.5 s. Then with agh_reelSpeed set to 2 m/s on the server, p1 gets on
// again, rides up 1.5 s and lets go: the reel takes the line out over 2 m/s, within 0.5 s, some
// 2.5 times as long. p1 takes no damage in this check, whose promise is the reel's time.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
["p1", { player allowDamage false; true }] call skd_fnc_on;
private _unit = ["p1"] call skd_fnc_player;

{
    _x params ["_speed"];
    [format ["with the reel-in speed at %1 m/s", _speed], {
        params ["_speed", "_top", "_fy", "_unit"];
        private _m4 = call skd_lib_acceptance_m04;
        if (_speed != 5) then { ["agh_reelSpeed", _speed] call ((call skd_lib_acceptance_m02) get "setting") };
        ([_top, _fy] call (_m4 get "onLine")) params ["_line"];
        ["agh_climbUp", 1.5] call (_m4 get "ride");
        private _out = ["server", { (getPosASL (_this select 0)) distance ([_this select 0] call agh_fnc_ropeHands) }, [_line]] call skd_fnc_on;
        ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
        ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
        ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 lets go", 3] call skd_fnc_waitUntil;
        [_unit, _out, format ["the reel at %1 m/s", _speed]] call (_m4 get "reelHolds");
        [0, 0, format ["after the reel at %1 m/s:", _speed]] call (_m4 get "nothingLeft");
        ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    }, [_speed, _top, _fy, _unit]] call skd_fnc_step;
} forEach [[5], [2]];
