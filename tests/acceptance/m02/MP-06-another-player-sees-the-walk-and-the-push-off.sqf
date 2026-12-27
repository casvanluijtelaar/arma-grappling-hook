// @check MP-06 Another player, from the start or joining in progress, sees p1 walk the wall, push off and swing back smoothly on the path p1 takes, and draws the rope from the lip to p1's hip as p1 does, also when p1's client moves it beyond the rope
// @tags acceptance acceptance-m02 MP-06 MP-01 US-066 US-067 US-070 US-073 US-074 AUTH-06 M06-003
// @setups dedicated-two-cba dedicated-two-cba-ace dedicated-late-cba dedicated-late-cba-ace
// @timeout 300
//
// US-066 criterion 8, US-067 criterion 9, US-070 criterion 5's watcher, US-073 criterion 1 and
// US-074 criterion 3 for a second player; waits on DEF-07 for a machine that runs two players.
// In the dedicated-late setups p2 joins once p1 hangs on the rope. p1 hangs with 6 m of rope
// above its hip. While p1 walks the wall 6 s, releases and swings back, and then pushes off and
// swings back: p2 draws p1 (getPosASLVisual) with no change of a frame's step over 0.1 m, within
// 0.5 m of where p1's own machine has it at ten readings, and draws the rope within 1 m of the
// server's rope (agh_fnc_ropePose through the server's hip) at ten readings. Then p1's
// machine, as a modified client, moves its unit 2 m out and 4 m down in every frame for 3 s, 4.5 m
// from where it hangs, so within the 5 m a move in one frame may be before it takes a climber off
// the rope (CLB-10), and beyond its range: p2 draws the rope's hip no
// further from the rope's top, 0.71 m out from the anchor, than agh_rope_above, the range tolerance
// of 1.5 m and the share's step of 0.25 m.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
if !("p2" in (call skd_fnc_machines)) then { ["p2"] call skd_fnc_join };
["p2", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, "p2 has the rope's state, held by p1", 30, [_anchor]] call skd_fnc_expectOn;
[_top - 6 - 1.0] call (_acc get "holdAt");

private _readings = {
    params ["_anchor", "_unit"];
    private _apart = []; private _off = []; private _apartP1 = []; private _hips = [];
    for "_i" from 1 to 10 do {
        private _pose = ["server", { [_this select 0] call agh_fnc_ropePose }, [_anchor]] call skd_fnc_on;
        _apart pushBack (["p2", { _this call ((call skd_lib_acceptance_m02) get "apart") }, [_anchor, _pose]] call skd_fnc_on);
        // Evidence: p1's own drawn rope against the server's, and the hip the server's rope runs
        // through against where p1 has itself, so a rope apart names which machine drew it off.
        _apartP1 pushBack (["p1", { _this call ((call skd_lib_acceptance_m02) get "apart") }, [_anchor, _pose]] call skd_fnc_on);
        private _hip = ["server", { [_this select 0] call agh_fnc_ropeHands }, [_anchor]] call skd_fnc_on;
        private _p1at = ["p1", { (getPosASLVisual player) vectorAdd [0, 0, 1] }] call skd_fnc_on;
        _hips pushBack (if (_hip isEqualTo []) then { -1 } else { (round ((_hip distance _p1at) * 100)) / 100 });
        private _own = ["p1", { getPosASLVisual player }] call skd_fnc_on;
        _off pushBack (["p2", { (getPosASLVisual (_this select 0)) distance (_this select 1) }, [_unit, _own]] call skd_fnc_on);
    };
    [_apart, _off, _apartP1, _hips]
};

{
    _x params ["_what", "_code"];
    [format ["p2 watches p1 %1", _what], {
        params ["_what", "_code", "_anchor", "_unit", "_readings"];
        ["p2", { [_this select 0] call ((call skd_lib_acceptance_m02) get "watch") }, [_unit]] call skd_fnc_on;
        private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
        call _code;
        private _r = [_anchor, _unit] call _readings;
        ["p1", { diag_tickTime > (_this select 0) + 8 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 comes to rest", 30, [_t0]] call skd_fnc_waitUntil;
        private _w = ["p2", { call ((call skd_lib_acceptance_m02) get "watchStop") }] call skd_fnc_on;
        [format ["%1: p2 [largest change of a frame's step, largest step, moving frames, fps]; rope apart from the server's, m; p1 apart from where p1 has itself, m; p1's own rope apart from the server's, m; the server's rope's hip point from p1's own hip, m", _what], [_w, _r]] call skd_fnc_evidence;
        [_w select 0, "<=", 0.1, "p2 draws p1 without jumps"] call skd_fnc_expect;
        [selectMax (_r select 0), "<", 1, "p2 draws the rope within 1 m of the server's"] call skd_fnc_expect;
        [selectMax (_r select 1), "<", 0.5, "p2 draws p1 on the path p1 takes"] call skd_fnc_expect;
    }, [_what, _code, _anchor, _unit, _readings]] call skd_fnc_step;
} forEach [
    ["walk the wall and swing back", {
        ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 6 }, "6 s of walking", 10, [_t]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    }],
    ["push off and swing back", {
        ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    }]
];

["p1's client moves it beyond the rope; p2 draws the rope within the range", {
    params ["_anchor", "_top"];
    ["p1", {
        acc_m02_forgeEnd = diag_tickTime + 3;
        acc_m02_forgeAt = (getPosASL player) vectorAdd [0, -2, -4];
        acc_m02_forgeEh = addMissionEventHandler ["EachFrame", {
            if (diag_tickTime > acc_m02_forgeEnd) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m02_forgeEh = nil };
            player setPosASL acc_m02_forgeAt;
            player setVelocity [0, 0, 0];
        }];
        true
    }, [_top]] call skd_fnc_on;
    private _worst = -1e9;
    for "_i" from 1 to 6 do {
        _worst = _worst max (["p2", {
            private _a = (getPosASL (_this select 0)) vectorAdd [0, -0.71, 0];
            private _h = [_this select 0] call agh_fnc_ropeHands;
            if (_h isEqualTo []) exitWith { -1e9 };
            ((_h distance _a) - (((_this select 0) getVariable ["agh_rope_above", 0]) + 1.5 + 0.25)) max ((_h select 2) - (_a select 2))
        }, [_anchor]] call skd_fnc_on);
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 0.5 }, "0.5 s pass", 3, [_t]] call skd_fnc_waitUntil;
    };
    ["p2: most the drawn hip lay beyond the range or above the top, m", _worst] call skd_fnc_evidence;
    [_worst, "<=", 0, "p2 draws the rope through a hip within the range"] call skd_fnc_expect;
    ["p1", { isNil "acc_m02_forgeEh" }, "the modified client's 3 s are over", 5] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 20] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}, [_anchor, _top]] call skd_fnc_step;
