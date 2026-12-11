// @check US-013-3 A grapple gun line that is out is drawn by every player, enemies included, from its hook to the rider's hands, alike on every machine as the rider climbs
// @tags acceptance acceptance-m04 US-013 MP-01 ROPE-05
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 180
//
// US-013 criterion 3, ROPE-05 and MP-01 for the gun's line (docs/grapple-gun.md: each machine with
// a player draws the line as a rope is drawn, straight from the hook to the gun in the hands it
// sees; agh_fnc_ropePose and agh_fnc_ropeHands measure it as a rope). Where p2 is in the game it is
// switched to the east side, an enemy of p1. p1 gets on its line, and at three points, at the
// bottom, after riding up 2 s and after riding up 2 s more, every player's machine draws the line
// ("drawn"): within 1 m of the server's pose of it, its first point within 0.6 m of the line
// anchor, its last within 0.6 m of p1's hands as that machine draws them, and no point at the
// map's origin. The sight of it, faint past a few tens of metres, is the user's in G7.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" };
if ("p2" in _players) then { [east] call ((call skd_lib_acceptance_m03) get "other") };
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;

{
    private _ride = _x;
    [format ["after %1 s up the line every player draws it alike", _ride], {
        params ["_ride", "_line", "_unit", "_players"];
        private _m4 = call skd_lib_acceptance_m04;
        if (_ride > 0) then { ["agh_climbUp", 2] call (_m4 get "ride") };
        private _pose = ["server", { [_this select 0, [_this select 0] call agh_fnc_ropeHands] call agh_fnc_ropePose }, [_line]] call skd_fnc_on;
        {
            private _who = _x;
            [_who, { ((_this select 0) getVariable ["agh_ropeDrawn", []]) isNotEqualTo [] }, format ["%1 draws the line", _who], 10, [_line]] call skd_fnc_waitUntil;
            private _side = [_who, { str side group player }] call skd_fnc_on;
            private _d = [_who, { _this call ((call skd_lib_acceptance_m04) get "drawn") }, [_line, _pose, _unit]] call skd_fnc_on;
            [format ["%1 (side %2): [points, apart from the server's m, first point to the anchor m, last point to p1's hands m, a point at the origin]", _who, _side], _d] call skd_fnc_evidence;
            [_d select 0, ">", 0, format ["%1 draws the line", _who]] call skd_fnc_expect;
            [_d select 1, "<=", 1, format ["%1 draws the line within 1 m of the server's", _who]] call skd_fnc_expect;
            [_d select 2, "<=", 0.6, format ["%1's line starts at the hook", _who]] call skd_fnc_expect;
            [_d select 3, "<=", 0.6, format ["%1's line ends at p1's hands", _who]] call skd_fnc_expect;
            [_d select 4, "==", false, format ["%1 draws no point of it at the map's origin", _who]] call skd_fnc_expect;
        } forEach _players;
    }, [_ride, _line, _unit, _players]] call skd_fnc_step;
} forEach [0, 2, 4];
