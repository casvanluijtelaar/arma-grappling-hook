// @check US-067-3 Holding slide or climb down during a push off pays out rope, so p1 comes back onto the wall lower down
// @tags acceptance acceptance-m02 US-067 CLB-12 CLB-01
// @setups sp-cba sp-cba-ace
// @timeout 180
//
// US-067 criterion 3. p1 hangs with 6 m of rope above its hands and pushes off; 0.3 s after the
// press it holds slide down for 1 s: it comes back onto the wall at least 1.5 m lower than it
// pushed off from, on the rope. Then the same holding climb down for 2 s: at least 0.4 m lower.
// It bounds down the wall.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

{
    _x params ["_key", "_for", "_lower"];
    [format ["push off and hold %1 for %2 s", _key, _for], {
        params ["_key", "_for", "_lower", "_top"];
        private _acc = call skd_lib_acceptance_m02;
        [_top - 6 - 1.6] call (_acc get "holdAt");
        ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
        ["p1", { diag_tickTime > (_this select 0) + 0.3 }, "0.3 s pass", 5, [_t0]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 held %2 s", _key, _for], _for + 5, [_t1, _for]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        ["p1", { diag_tickTime > (_this select 0) + 6 }, "the swing ends", 15, [_t0]] call skd_fnc_waitUntil;
        private _s = ["p1", { [_this select 0] call ((call skd_lib_acceptance_m02) get "swing") }, [_t0]] call skd_fnc_on;
        private _off = ["p1", { count (([_this select 0] call ((call skd_lib_acceptance_m02) get "since")) select { !(_x select 5) }) }, [_t0]] call skd_fnc_on;
        [format ["%1: the swing [out at rest, farthest out, s to it, s back, nearest, side, z0, z1, away after back, rows], frames off the rope", _key], [_s, _off]] call skd_fnc_evidence;
        [_s select 3, ">=", 0, "p1 comes back onto the wall"] call skd_fnc_expect;
        [(_s select 6) - (_s select 7), ">=", _lower, format ["p1 comes back at least %1 m lower", _lower]] call skd_fnc_expect;
        [_off, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
    }, [_key, _for, _lower, _top]] call skd_fnc_step;
} forEach [["agh_slide", 1, 1.5], ["agh_climbDown", 2, 0.4]];
