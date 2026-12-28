// @check US-008-2 On a wall p1's feet stay on it while p1 turns, slowly and as fast as a player turns to look behind; in a multiplayer game they are on it again as soon as a turn ends
// @tags acceptance acceptance-m05 US-008 CLB-03 M06-016
// @setups sp-cba dedicated-hc-cba
// @timeout 180
//
// US-008 criterion 2: "On a wall my feet stay on it while I turn"; CLB-03: "With a wall to stand on
// their feet stay on it at every turn, while they hold still". p1 hangs at rest against the face,
// its rifle up, and turns 100 degrees to the right and back and 100 to the left and back, less
// than the 105 a turn is taken whole to (docs/climbing.md, "The turn on the wall"), a little in
// each frame as the mouse turns it (agh_fnc_ropeTurn), at 90, 180 and 360 degrees a second: a look
// aside, a turn, and the turn of a player shot at from behind. In every frame p1's machine draws,
// each foot's drawn joint is within 0.3 m of the face, as expectFeetOn reads a foot on the wall
// (tests/acceptance/docs/m05-suite.md).
// In a multiplayer game "my feet may swing off the wall in a fast turn, and they are on it again as soon as
// the turn ends" (US-008 criterion 2). There each turn is made alone and p1 stays as it turned for 0.5 s:
// from 0.15 s after the turn's last frame, the time between two puts, no frame has a foot off the wall.

private _multi = ["server", { isMultiplayer }] call skd_fnc_on;
private _acc = call skd_lib_acceptance_m05;
(call (_acc get "begin")) params ["_top", "_anchor"];
["rfl"] call (_acc get "takeOff");
[_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
[_top - 4, "down"] call ((call skd_lib_acceptance_m02) get "holdAt");
[{
    if (!isNil "acc_m05_turnEh") then { removeMissionEventHandler ["EachFrame", acc_m05_turnEh]; acc_m05_turnEh = nil };
    if (!isNil "acc_m05_feetEh") then { removeMissionEventHandler ["Draw3D", acc_m05_feetEh]; acc_m05_feetEh = nil };
}, [], "p1"] call skd_fnc_cleanup;

acc_m05_off = [];
[{ acc_m05_off = nil }, [], "server"] call skd_fnc_cleanup;

{
    [format ["turning at %1 degrees a second by %2", _x select 0, _x select 1], {
        params ["_rate", "_legs", "_multi"];
        ["p1", {
            params ["_rate", "_legs"];
            acc_m05_feet = [];
            acc_m05_legs = +_legs;
            acc_m05_ended = -1;
            acc_m05_rate = _rate;
            acc_m05_last = diag_tickTime;
            acc_m05_turnEh = addMissionEventHandler ["EachFrame", {
                private _dt = diag_tickTime - acc_m05_last;
                acc_m05_last = diag_tickTime;
                if (acc_m05_legs isNotEqualTo []) then {
                    private _left = acc_m05_legs select 0;
                    private _by = ((abs _left) min (acc_m05_rate * _dt)) * ([1, -1] select (_left < 0));
                    [player, _by] call agh_fnc_ropeTurn;
                    if (abs (_left - _by) < 0.01) then { acc_m05_legs deleteAt 0; if (acc_m05_legs isEqualTo []) then { acc_m05_ended = diag_tickTime } } else { acc_m05_legs set [0, _left - _by] };
                };
            }];
            acc_m05_feetEh = addMissionEventHandler ["Draw3D", {
                private _fy = (call skd_lib_acceptance_m02) get "FY";
                private _out = ["leftfoot", "rightfoot"] apply { _fy - ((player modelToWorldVisualWorld (player selectionPosition _x)) select 1) };
                acc_m05_feet pushBack [diag_tickTime, getDirVisual player, _out select 0, _out select 1, player getVariable ["agh_climbState", "OFF"]];
            }];
            true
        }, [_rate, _legs]] call skd_fnc_on;
        ["p1", { acc_m05_legs isEqualTo [] && { diag_tickTime > acc_m05_ended + ([0, 0.5] select (_this select 0)) } }, "the turns are made", 20, [_multi]] call skd_fnc_waitUntil;
        private _end = ["p1", { acc_m05_ended }] call skd_fnc_on;
        private _rows = ["p1", {
            removeMissionEventHandler ["EachFrame", acc_m05_turnEh]; acc_m05_turnEh = nil;
            removeMissionEventHandler ["Draw3D", acc_m05_feetEh]; acc_m05_feetEh = nil;
            acc_m05_feet
        }] call skd_fnc_on;
        // What must hold: every frame, and in a multiplayer game those from 0.15 s after the turn.
        if (_multi) then { ["the feet in the turn, the furthest out m", selectMax (_rows apply { (_x select 2) max (_x select 3) })] call skd_fnc_evidence; _rows = _rows select { (_x select 0) > _end + 0.15 } };
        private _out = _rows apply { (_x select 2) max (_x select 3) };
        private _in = _rows apply { (_x select 2) min (_x select 3) };
        private _t0 = (_rows select 0) select 0;
        private _bad = _rows select { ((_x select 2) max (_x select 3)) > 0.3 || { ((_x select 2) min (_x select 3)) < -0.02 } };
        // The longest time the feet were off the wall without a frame on it.
        private _long = 0;
        private _since = -1;
        {
            if (((_x select 2) max (_x select 3)) > 0.3) then { if (_since < 0) then { _since = _x select 0 }; _long = _long max ((_x select 0) - _since) } else { _since = -1 };
        } forEach _rows;
        [format ["at %1 degrees a second: [frames, frames with a foot off the wall, the furthest a foot was out, the furthest in, the longest off it s]", _rate], [count _rows, count _bad, selectMax _out, selectMin _in, _long]] call skd_fnc_evidence;
        [format ["at %1 degrees a second, frames with a foot off the wall: [s, facing, left foot out, right foot out, climb state]", _rate], (_bad select [0, 30]) apply { [(_x select 0) - _t0] + (_x select [1, 4]) }] call skd_fnc_evidence;
        [_rows select { (_x select 4) isNotEqualTo "HOLDING" }, "==", [], "p1 holds on in every frame of the turn"] call skd_fnc_expect;
        acc_m05_off pushBack [_rate, count _bad, selectMax _out];
    }, _x + [_multi]] call skd_fnc_step;
} forEach ([
    [[90, [100, -100, -100, 100]], [180, [100, -100, -100, 100]], [360, [100, -100, -100, 100]]],
    [[90, [100]], [90, [-100]], [180, [-100]], [180, [100]], [360, [100]], [360, [-100]]]
] select _multi);
["p1", { [getDir player, 0] call ((call skd_lib_acceptance_m05) get "angle") }, "<", 5, "p1 faces the face again", 3] call skd_fnc_expectOn;

[acc_m05_off select { (_x select 1) > 0 }, "==", [], "p1's feet are on the wall in every frame that is held (US-008 criterion 2, CLB-03): [degrees a second, frames off it, furthest out m]"] call skd_fnc_expect;
