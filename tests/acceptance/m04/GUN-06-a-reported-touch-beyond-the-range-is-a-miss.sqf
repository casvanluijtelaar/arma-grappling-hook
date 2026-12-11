// @check GUN-06 A modified client's report that its gun's hook touched an edge beyond the maximum range puts up no line, where the same report within the range does
// @tags acceptance acceptance-m04 GUN-06 GUN-04 AUTH-03 US-018
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// GUN-06's "a touched point beyond that range is a miss", held against the shooter's own machine.
// A modified client fires the gun into the open sky and, in the frame of the shot, before its
// hook has touched anything, sends agh_fnc_srvLanding itself (spec/07-tech-stack.md, 6.5) with the
// item agh_gun_hook, the true muzzle as origin, and as the touched point the block's face 0.3 m
// below its lip, some 14 m away, an edge the server's own edge check finds, with the face's normal,
// the block and an arrival along the way from the muzzle at 80 m/s. The report reaches the server
// before the hook's own and so answers the shot. With the default 40 m range the server takes it
// for a catch (the control: a report is evidence the server checks, and this one is true but for
// where the hook went). With agh_gunRange at 10 m the same report is a miss, outOfReach: no line
// anchor, p1 on no line, and the gun REELING and then LOADED. Singleplayer is not named: there
// the player's machine is the server, and no client is left to forge from (M01's US-061).

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
private _block = ["server", { (allMissionObjects "Land_VR_Block_04_F") select 0 }] call skd_fnc_on;
private _touch = [_top, _fy] call (_m4 get "aimFace");
["p1", { acc_m04_forgeTouch = _this select 0; acc_m04_forgeObj = objectFromNetId (_this select 1); !isNull acc_m04_forgeObj }, "==", true, "p1 has the block the report names", 10, [_touch, netId _block]] call skd_fnc_expectOn;
private _forge = "params ['_p', '_o']; private _arr = (vectorNormalized (acc_m04_forgeTouch vectorDiff _o)) vectorMultiply 80; [player, 'agh_gun_hook', _o, acc_m04_forgeTouch, [0, -1, 0], acc_m04_forgeObj, _arr] remoteExecCall ['agh_fnc_srvLanding', 2]; acc_m04_shot set ['forged', [diag_tickTime, _o]]";

{
    _x params ["_range", "_catch"];
    [format ["with the range at %1 m the forged touch 14 m away is %2", _range, ["a miss", "a catch"] select _catch], {
        params ["_range", "_catch", "_top", "_fy", "_unit", "_forge", "_touch"];
        private _m4 = call skd_lib_acceptance_m04;
        if (_range != 40) then { ["agh_gunRange", _range] call ((call skd_lib_acceptance_m02) get "setting") };
        ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
        ([_top, _fy, 0, _forge] call (_m4 get "skyShot")) params ["_shot", "_dec", "_at"];
        private _forged = ["p1", { acc_m04_shot getOrDefault ["forged", []] }] call skd_fnc_on;
        private _dist = if (_forged isEqualTo []) then { -1 } else { (_forged select 1) distance _touch };
        ["the forged report [tick, origin]; from the origin to the forged touch, m; the decision", [_forged, _dist, _dec]] call skd_fnc_evidence;
        [_forged isNotEqualTo [] && { _dist > 11 }, "==", true, "p1's machine sent the forged report of a touch 11 m or more away (the check's staging)"] call skd_fnc_expect;
        if (_catch) then {
            [_dec select [0, 3], "==", [_unit, "agh_gun_hook", "catch"], "within the default range the forged touch is a catch"] call skd_fnc_expect;
            ["p1", { (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" }, "p1 is on the line", 10] call skd_fnc_waitUntil;
            ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
            ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 lets go", 3] call skd_fnc_waitUntil;
            ["p1", _unit] call (_m4 get "loaded");
        } else {
            [_dec, "==", [_unit, "agh_gun_hook", "miss", "outOfReach"], "beyond the 10 m range the forged touch is a miss, outOfReach"] call skd_fnc_expect;
            ["server", { count (allMissionObjects "agh_line_anchor") }, "==", 0, "the server puts up no line", 3] call skd_fnc_expectOn;
            ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "p1 is on no line", 3] call skd_fnc_expectOn;
            ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, "the gun is back LOADED", 15, [_unit]] call skd_fnc_waitUntil;
            private _gs = ["server", { (call ((call skd_lib_acceptance_m04) get "gsStop")) select 0 }] call skd_fnc_on;
            ["the gun's states on the server", _gs] call skd_fnc_evidence;
            [(_gs apply { _x select 1 }) select { _x isEqualTo "ON_LINE" }, "==", [], "the gun is never ON_LINE"] call skd_fnc_expect;
            ["REELING" in (_gs apply { _x select 1 }), "==", true, "the gun reels its hook back"] call skd_fnc_expect;
            [0, 0, "after the forged miss:"] call (_m4 get "nothingLeft");
        };
    }, [_range, _catch, _top, _fy, _unit, _forge, _touch]] call skd_fnc_step;
} forEach [[40, true], [10, false]];
