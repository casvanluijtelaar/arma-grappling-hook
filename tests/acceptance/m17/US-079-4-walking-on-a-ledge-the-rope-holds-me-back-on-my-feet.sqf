// @check US-079-4 Standing tied on a ledge, the climber walks along it on their feet and the rope holds them back at the length they had above their hip
// @tags acceptance acceptance-m17 US-079 CLB-16 GUN-02 AUTH-06 M17-003
// @setups sp-cba
// @timeout 180
//
// US-079 criteria 3 (walking) and 4 ("the rope holds me back at the length I had above my
// hip"; the step off is US-079-4-2), CLB-16. The ledge of US-079 (the M17 library's "ledge", 5 m wide),
// p1 standing on it tied, walks east along it by the game's own movement for 3 s
// (tests/acceptance/docs/m17-suite.md, "Walking"): from the rope's top to its hip it gets no
// further than it was when it stood up and 0.1 m, it stays ON_FOOT, its feet on the ledge.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["p1 walks along the ledge, held back", {
    params ["_g", "_a"];
    private _m17 = call skd_lib_acceptance_m17;
    private _l0 = ["p1", { [_this select 0] call ((call skd_lib_acceptance_m17) get "reach") }, [_a]] call skd_fnc_on;
    ([90, { false }, 3] call (_m17 get "walkUntil")) params ["", "_log"];
    private _r = ["p1", {
        params ["_a", "_log"];
        private _topR = [_a] call ((call skd_lib_acceptance_m17) get "ropeTop");
        private _states = _log apply { _x select 2 };
        [selectMax (_log apply { ((_x select 1) vectorAdd [0, 0, 1]) distance _topR }), getPosASL player, _states arrayIntersect _states]
    }, [_a, _log]] call skd_fnc_on;
    ["along the ledge: [most hip-to-top m, feet at the end, climb states]; hip-to-top when it stood up", [_r, _l0]] call skd_fnc_evidence;
    ["along the ledge: the walk, every 5th frame [tick, feet, climb state, animation, velocity]", _log select { (_log find _x) mod 5 == 0 }] call skd_fnc_evidence;
    [_r select 0, "<=", _l0 + 0.1, "p1 is held back at the length it had above its hip"] call skd_fnc_expect;
    [_r select 2, "==", ["ON_FOOT"], "p1 stays on its feet, tied"] call skd_fnc_expect;
    [abs (((_r select 1) select 2) - (_g + 8)), "<=", 0.1, "p1 stays on the ledge"] call skd_fnc_expect;
}, [_g, _a]] call skd_fnc_step;
