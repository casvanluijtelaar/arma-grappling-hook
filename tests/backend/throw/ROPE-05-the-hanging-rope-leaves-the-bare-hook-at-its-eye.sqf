// @check ROPE-05 A caught hook's hanging rope is drawn from the eye of the bare hook on the lip, not from a point out from it
// @tags backend backend-m17 backend-throw ROPE-05 ROPE-01 US-076
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-05 (docs/placed-rope.md, "How it is drawn"), the user's G7 look at US-076 of 2026-12-19: the rope hung 0.4 m
// out from the hook, at the lip. p1 throws the short hook onto the stack's top; once p1 draws the rope, the first
// segment of its hanging part starts within 0.05 m of the eye of the bare hook p1 draws on the lip, and the bare
// hook stands where agh_fnc_lipHook puts it.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _s = call (bk_throw get "stack");

["p1 throws onto the stack's top; the hanging rope leaves the bare hook at its eye", {
    [[_s get "x0", (_s get "southY") - 6, _s get "ground"], 0] call (bk_throw get "stand");
    ["p1", { params ["_u"]; _u removeMagazines "agh_hook_short"; _u addMagazine "agh_hook_short" }, [_p1]] call skd_fnc_on;
    (["agh_hook_short", [_s get "x0", (_s get "southY") + 1, _s get "topZ"], 45] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors"];
    [_dec select 2, "==", "catch", "the hook catches"] call skd_fnc_expect;
    private _a = _anchors select 0;
    ["p1", { params ["_a"]; (values agh_rope_drawn) findIf { (_x select 0) isEqualTo _a } >= 0 }, "p1 draws the rope", 10, [_a]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_a"];
        private _d = (values agh_rope_drawn) select ((values agh_rope_drawn) findIf { (_x select 0) isEqualTo _a });
        private _first = (_d select 1) select 0;
        ([_a] call agh_fnc_lipHook) params ["_crown", "_up", "_eye"];
        [getPosWorld _first, _eye, (getPosWorld _first) distance _eye, (getPosASL (_d select 7)) distance _crown, getPosASL _a]
    }, [_a]] call skd_fnc_on;
    ["the first hanging segment, the hook's eye, how far apart, the bare hook's origin from its crown, the anchor", _r] call skd_fnc_evidence;
    [_r select 2, "<", 0.05, "the hanging rope starts at the bare hook's eye"] call skd_fnc_expect;
    [_r select 3, "<", 0.5, "the bare hook stands at the lip, by its crown"] call skd_fnc_expect;
}] call skd_fnc_step;
