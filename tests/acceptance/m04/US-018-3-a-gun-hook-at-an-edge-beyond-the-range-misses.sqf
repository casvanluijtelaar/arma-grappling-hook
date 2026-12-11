// @check US-018-3 A gun's hook aimed at an edge further than the maximum range misses, out of reach, and puts up no line, where the same shot within the range catches
// @tags acceptance acceptance-m04 US-018 GUN-06 GUN-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-018 criterion 3 and GUN-06. p1 stands 10 m south of the block's face and fires at the face
// 0.3 m below its lip, some 12.5 m from the muzzle. With the default range, 40 m, it catches (the
// control): p1 rides down off the line and the hook reels in. With agh_gunRange set to 10 m on the
// server, as an admin may (5 to 100 m), the same shot is a miss: agh_decided [p1, agh_gun_hook,
// "miss", "outOfReach"], no line anchor, p1 not on a line, and the gun REELING and then LOADED
// after the range over the reel-in speed, within 0.5 s (docs/grapple-gun.md: a miss beyond the
// range reels in over the maximum range). Nothing stays.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;

["within the default range the shot catches (the control)", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ([_top, _fy, 10] call (_m4 get "onLine")) params ["_line", "_shot"];
    ["from the muzzle to the aim, m", ((_shot select 0) select 1) distance ([_top, _fy] call (_m4 get "aimFace"))] call skd_fnc_evidence;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 rides down off the line", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy, _unit]] call skd_fnc_step;

["with the range at 10 m the same shot misses, out of reach", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_gunRange", 10] call ((call skd_lib_acceptance_m02) get "setting");
    [_unit, _top, _fy, 10, 0] call (_m4 get "standAt");
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", _unit, [_top, _fy] call (_m4 get "aimFace")] call (_m4 get "fire");
    private _dec = [_seen, 10] call ((call skd_lib_acceptance_m01) get "decided");
    private _dist = ((_shot select 0) select 1) distance ([_top, _fy] call (_m4 get "aimFace"));
    ["the shot [fire, contact, aim]; from the muzzle to the aim, m; the decision", [_shot, _dist, _dec]] call skd_fnc_evidence;
    [_dist, ">", 11, "the edge lies beyond the 10 m range (the check's staging)"] call skd_fnc_expect;
    [_dec, "==", [_unit, "agh_gun_hook", "miss", "outOfReach"], "agh_decided [p1, agh_gun_hook, miss, outOfReach]"] call skd_fnc_expect;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "p1 is not on a line", 3] call skd_fnc_expectOn;
    [_unit, 10, "the reel after the miss beyond the 10 m range"] call (_m4 get "reelHolds");
    [0, 0, "after the miss:"] call (_m4 get "nothingLeft");
}, [_top, _fy, _unit]] call skd_fnc_step;
