// @check US-057-3 A player who joined in progress on a dedicated server draws a climber moving smoothly, never back and forth, and stopping where the climber stops
// @tags acceptance acceptance-m03 US-057 MP-06 CTL-03
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 240
//
// US-057 criterion 3; waits on DEF-07 for a machine that runs a late joiner. p1 holds the rope at
// its foot; p2 joins in progress, and then watches p1 climb up with the key held 10 s and down
// held 3 s, held to the bars of US-057-1-2 (spec/04-functional-requirements.md, section 1, "A
// smooth climb as another machine draws it"): no change of a frame's step over 0.1 m, never
// drawn more than 0.1 m back against the climb, and at rest within 0.1 m of where p1 has itself.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
[] call (_m3 get "getOnFoot");
if !("p2" in (call skd_fnc_machines)) then { ["p2"] call skd_fnc_join };
["p2", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, "p2 has the rope's state, held by p1", 30, [_anchor]] call skd_fnc_expectOn;

{
    _x params ["_way", "_key", "_secs", "_dir"];
    [format ["p2 draws p1 climbing %1 and stopping", _way], {
        params ["_way", "_key", "_secs", "_dir", "_unit", "_m3"];
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 is at rest before", 20] call skd_fnc_waitUntil;
        ["p2", { [_this select 0] call ((call skd_lib_acceptance_m03) get "watch") }, [_unit]] call skd_fnc_on;
        private _r = [_key, _secs] call (_m3 get "hold");
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
        private _own = ["p1", { getPosASLVisual player }] call skd_fnc_on;
        private _seen = ["p2", { [_this select 0] call ((call skd_lib_acceptance_m03) get "watchStop") }, [_dir]] call skd_fnc_on;
        private _now = ["p2", { getPosASLVisual (_this select 0) }, [_unit]] call skd_fnc_on;
        [format ["climbing %1: p1's own; at rest; p2 [largest change of a frame's step, farthest back, height drawn moving, frames, fps, last]; p2 at rest", _way], [_r, _own, _seen, _now]] call skd_fnc_evidence;
        [_seen select 0, "<=", 0.1, format ["p2 draws p1 climbing %1 without a jump", _way]] call skd_fnc_expect;
        [_seen select 1, "<=", 0.1, format ["p2 never draws p1 going back against the climb %1", _way]] call skd_fnc_expect;
        [_now distance _own, "<=", 0.1, "p2 draws p1 stopped where p1 stops"] call skd_fnc_expect;
    }, [_way, _key, _secs, _dir, _unit, _m3]] call skd_fnc_step;
} forEach [["up", "agh_climbUp", 10, 1], ["down", "agh_climbDown", 3, -1]];

["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
