// @check US-057-1-2 Another machine draws a climber moving up and down the rope smoothly, never jumping back and forth, and stopping where the climber stops
// @tags acceptance acceptance-m03 US-057 MP-06 PERF-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-057 criteria 1 and 2 and MP-06 for the climb, read as spec/04-functional-requirements.md,
// section 1, "A smooth climb as another machine draws it", says. The watchers are every machine
// but p1: the server and hc1 in dedicated-hc-*, which draw p1's unit through the engine's own
// sync as any other machine does, and p2 in dedicated-two-* (DEF-07). p1 holds the rope at its
// foot and climbs up with the climb up key held 10 s, then down with the climb down key held 4 s, so each way covers over 1 m.
// For each way, each watcher logs where it draws p1 (getPosASLVisual) each frame from before the
// key is pressed until p1 has been at rest 1 s; then:
// - no jump: over the frames p1 is drawn moving faster than 0.3 m/s, a frame's step changes by no
//   more than 0.1 m (SPK-08's bar, as M02's MP-06 check reads it);
// - no back and forth: p1 is never drawn more than 0.1 m back against the way it climbs from the
//   farthest it was drawn;
// - the same stop: at rest, the watcher draws p1 within 0.1 m of where p1's own machine has it.
// The late joiner of criterion 3 is US-057-3, waiting on DEF-07. The backend saw hc1 draw a move
// back of 0.06 m once in dedicated-hc-cba-ace; the coverage runs this check with --repeat 3.

private _m0 = call skd_lib_acceptance_m00;
private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
private _watchers = ((call (_m3 get "watchers")) + (call (_m3 get "players"))) - ["p1"];
[] call (_m3 get "getOnFoot");

{
    _x params ["_way", "_key", "_secs", "_dir"];
    [format ["the watchers draw p1 climbing %1 and stopping", _way], {
        params ["_way", "_key", "_secs", "_dir", "_unit", "_watchers", "_m3"];
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 is at rest before", 20] call skd_fnc_waitUntil;
        { [_x, { [_this select 0] call ((call skd_lib_acceptance_m03) get "watch") }, [_unit]] call skd_fnc_on } forEach _watchers;
        private _r = [_key, _secs] call (_m3 get "hold");
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
        private _own = ["p1", { getPosASLVisual player }] call skd_fnc_on;
        private _seen = _watchers apply { [_x, { [_this select 0] call ((call skd_lib_acceptance_m03) get "watchStop") }, [_dir]] call skd_fnc_on };
        private _now = _watchers apply { [_x, { getPosASLVisual (_this select 0) }, [_unit]] call skd_fnc_on };
        [format ["climbing %1: p1's own [states, feet before, feet after, out]; at rest p1 has itself at; per watcher [largest change of a frame's step, farthest back, height drawn moving, frames, fps, last drawn]; per watcher drawn at rest", _way], [_r, _own, _watchers, _seen, _now]] call skd_fnc_evidence;
        [abs (((_r select 2) select 2) - ((_r select 1) select 2)), ">", 1, format ["p1 climbs %1 over 1 m", _way]] call skd_fnc_expect;
        {
            private _w = _watchers select _forEachIndex;
            [_x select 0, "<=", 0.1, format ["%1 draws p1 climbing %2 without a jump", _w, _way]] call skd_fnc_expect;
            [_x select 1, "<=", 0.1, format ["%1 never draws p1 going back against the climb %2", _w, _way]] call skd_fnc_expect;
            [((_now select _forEachIndex) distance _own), "<=", 0.1, format ["%1 draws p1 stopped where p1 stops", _w]] call skd_fnc_expect;
        } forEach _seen;
    }, [_way, _key, _secs, _dir, _unit, _watchers, _m3]] call skd_fnc_step;
} forEach [["up", "agh_climbUp", 10, 1], ["down", "agh_climbDown", 4, -1]];

["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
