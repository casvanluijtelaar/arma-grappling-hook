// @check DIAG A diagnostic: the first throw of ROPE-11 onto open ground, then the check ends as a failure would
// @tags diag-m06-perf
// @setups sp-cba
// @timeout 120

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
["throw onto open ground and stop", {
    private _open = _scene get "open";
    [_open, 0] call (bk_throw get "stand");
    (["agh_hook_short", _open vectorAdd [0, 9, 0], 45] call (bk_throw get "decideP1")) params ["_t", "_dec", "", "_holders"];
    ["decision", _dec] call skd_fnc_evidence;
    [false, "==", true, "the check ends here as ROPE-11 did"] call skd_fnc_expect;
}] call skd_fnc_step;
