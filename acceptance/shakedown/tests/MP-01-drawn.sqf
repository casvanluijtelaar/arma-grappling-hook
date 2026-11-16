// @check MP-01 Every machine with a player draws the rope as the server's rope, free, held, moving and freed
// @tags MP-01 MP-01-drawn PR-05 PR-07 m00
// @setups dedicated-cba
// @timeout 340

// Ported from the M00 suite's MP-01-drawn (acceptance/README.md; PR-05 step 4, PR-07 step 5). The server's rope is
// [anchor, [anchor] call agh_fnc_ropeHands] call agh_fnc_ropePose on the server (spec/07-tech-stack.md, section 6.5).
// Each game client's agh_ropeDrawn has every point within 1 m of the server's rope and the server's rope every point
// within 1 m of it; it hangs the same way: its top within 1 m of the anchor, every point more than 0.5 m above the
// ground within 1 m across of the line straight down from its top, and its lowest point on the ground; and no point
// lies within 100 m of the map origin. Sampled with the rope free, held at AT_TOP and 12 m up, while climbing down and
// up at 2 m/s, and freed after each let go. A still rope may take 3 s to agree; a moving one is compared once, as the
// server's rope arrives. The late client p3 joins once the rope is up and before anything happens on it, as the late
// client of the PowerShell suite did (missions/common/initServer.sqf, acc_rope.inc.sqf), and every sample holds it to
// the same bar as p1 and p2 (missions/m00-let-go/mission/acc_climber.sqf, "free, after the late joiner joined").

// ---------------------------------------------------------------- the rope kit
// tests/_lib/kit.sqf defines the acc_fnc_ helpers on p1 once _rope runs it there; tests/_lib/rope.sqf holds the body's
// helpers, taken here under the names they call one another by (acceptance/docs/shakedown-suite.md, "The rope kit").
private _ropeKit = call skd_lib_rope;
private _rope = _ropeKit get "rope";
private _standTop = _ropeKit get "standTop";
private _getOnTop = _ropeKit get "getOnTop";
private _descendTo = _ropeKit get "descendTo";
private _fast = _ropeKit get "fast";
private _refusals = _ropeKit get "refusals";
// ---------------------------------------------------------------- end of the rope kit

([] call _rope) params ["_a", "_topPos"];
// The late joiner: p3 (late = 1 in shakedown.toml) joins with the rope up, so it gets the rope as a player joining in
// progress does. It joins before MP-01's bar is installed, so "clients" below includes it.
["p3"] call skd_fnc_join;
["clients", call skd_fnc_machines] call skd_fnc_evidence;
[] call _fast;
// Every game client gets MP-01's bar: [anchor, server's points] call acc_fnc_drawBar returns [holds, what it read].
["clients", {
    acc_fnc_segDist = {
        params ["_p", "_a", "_b"];
        private _ab = _b vectorDiff _a;
        private _l2 = _ab vectorDotProduct _ab;
        if (_l2 < 1e-9) exitWith { _p distance _a };
        private _t = (((_p vectorDiff _a) vectorDotProduct _ab) / _l2) max 0 min 1;
        _p distance (_a vectorAdd (_ab vectorMultiply _t))
    };
    // [points, line] call acc_fnc_ropeOff: how far the furthest of the points lies from the polyline through line.
    acc_fnc_ropeOff = {
        params ["_pts", "_line"];
        private _worst = 0;
        {
            private _p = _x;
            private _d = 1e9;
            if (count _line == 1) then { _d = _p distance (_line select 0) } else {
                for "_i" from 0 to (count _line - 2) do { _d = _d min ([_p, _line select _i, _line select (_i + 1)] call acc_fnc_segDist) };
            };
            _worst = _worst max _d;
        } forEach _pts;
        _worst
    };
    acc_fnc_drawBar = {
        params ["_anchor", "_srv"];
        private _pts = _anchor getVariable ["agh_ropeDrawn", []];
        private _n = count _pts;
        private _atOrigin = { ((_x select 0) ^ 2 + (_x select 1) ^ 2) < 10000 } count (_pts + _srv);
        private _offA = if (_n > 0 && { count _srv > 0 }) then { [_pts, _srv] call acc_fnc_ropeOff } else { 1e9 };
        private _offB = if (_n > 1 && { count _srv > 0 }) then { [_srv, _pts] call acc_fnc_ropeOff } else { 1e9 };
        private _top = _pts param [0, [0, 0, 0]];
        private _topOff = _top distance (getPosASL _anchor);
        private _across = 0;
        private _low = 1e9;
        {
            private _gz = getTerrainHeightASL _x;
            if ((_x select 2) > _gz + 0.5) then { _across = _across max (_x distance2D _top) };
            _low = _low min ((_x select 2) - _gz);
        } forEach _pts;
        private _ok = _n > 1 && { _atOrigin == 0 } && { _offA <= 1 } && { _offB <= 1 } && { _topOff <= 1 } && { _across <= 1 } && { abs _low <= 0.3 };
        [_ok, format ["points=%1 serverPoints=%2 worstOffServer=%3 worstServerOff=%4 topToAnchor=%5 worstAcross=%6 lowestAboveGround=%7 atOrigin=%8",
            _n, count _srv, _offA toFixed 3, _offB toFixed 3, _topOff toFixed 2, _across toFixed 2, _low toFixed 2, _atOrigin]]
    };
    true
}] call skd_fnc_onEach;
// No case here is about damage. A cleanup runs on the server, so the body puts p1's damage back at its end.
["p1", { player allowDamage false }] call skd_fnc_on;

private _moving = [];
// [label, kind] call _drawn: the server's rope now, against every client's drawn rope.
private _drawn = {
    params ["_label", "_kind"];
    private _srv = [_a, [_a] call agh_fnc_ropeHands] call agh_fnc_ropePose;
    if (_kind == "still") then {
        private _seen = ["clients", { private _b = _this call acc_fnc_drawBar; if (_b select 0) then { "holds" } else { _b select 1 } },
            "==", "holds", "MP-01, the rope " + _label + ": every client draws it as the server's rope", 3, [_a, _srv]] call skd_fnc_expectEach;
        [_label, _seen] call skd_fnc_evidence;
    } else {
        private _seen = ["clients", { _this call acc_fnc_drawBar }, [_a, _srv], 5] call skd_fnc_onEach;
        [_label, _seen] call skd_fnc_evidence;
        { if !(_y select 0) then { _moving pushBack format ["%1 on %2: %3", _label, _x, _y select 1] } } forEach _seen;
    };
};
private _letGo = {
    ["p1", { ["fn"] call acc_fnc_letGo }, [], 15] call skd_fnc_on;
    ["p1", { player call acc_fnc_settle }, [], 15] call skd_fnc_on;
};

["free, after the late joiner joined", { ["free, after the late joiner joined", "still"] call _drawn }] call skd_fnc_step;

["held at the top and freed", {
    [] call _getOnTop;
    ["held at AT_TOP", "still"] call _drawn;
    [] call _letGo;
    ["freed after the let go at AT_TOP", "still"] call _drawn;
}] call skd_fnc_step;

{
    _x params ["_input", "_state"];
    [format ["held 12 m up, %1 and freed", _state], {
        params ["_input", "_state"];
        [] call _getOnTop;
        [12] call _descendTo;
        [format ["held 12 m up, before %1", _state], "still"] call _drawn;
        ["p1", { [player, _this select 0] call agh_fnc_setClimbInput }, [_input]] call skd_fnc_on;
        ["p1", { (player getVariable ["agh_climbState", ""]) == (_this select 0) && { abs ((velocity player) select 2) > 0.2 } },
            format ["p1 is %1 and moving", _state], 4, [_state]] call skd_fnc_waitUntil;
        [format ["moving, %1", _state], "moving"] call _drawn;
        [] call _letGo;
        [format ["freed after the let go while %1", _state], "still"] call _drawn;
    }, _x] call skd_fnc_step;
} forEach [["down", "CLIMBING_DOWN"], ["up", "CLIMBING_UP"]];

["p1", { player allowDamage true }] call skd_fnc_on;

["the moving rope agreed", {
    [_moving, "==", [], "MP-01, the moving rope: the clients that did not draw it as the server's rope"] call skd_fnc_expect;
}] call skd_fnc_step;
