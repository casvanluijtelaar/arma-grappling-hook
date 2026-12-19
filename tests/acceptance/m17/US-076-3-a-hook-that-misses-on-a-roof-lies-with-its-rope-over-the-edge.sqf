// @check US-076-3 A thrown hook that misses on a roof lies there with its rope, which lies across the roof and over its edge, never through the roof or the wall
// @tags acceptance acceptance-m17 US-076 ROPE-11 THR-03 M17-009
// @setups sp-cba
// @timeout 180
//
// US-076 criterion 3 on a roof, ROPE-11 with its bars (spec/04, section 1, "The loose rope as a
// check reads it"). On the "wall" scene p1 stands 6 m out from the lip and 1 m below it (M01's
// "stand") and throws the short hook, aimed the M01 way, onto the top 5 m behind the lip, where
// it misses: the hook lies on the top, and its rope at rest lies on the top, over the lip and
// down the face as the bars say, no point under the surface below it nor more than 0.3 m above
// it away from the edge, as long as the short rope within 5 %.

private _m17 = call skd_lib_acceptance_m17;
[] call (_m17 get "begin");

["a throw onto a roof", {
    private _m17 = call skd_lib_acceptance_m17;
    (call (_m17 get "wall")) params ["_top", "_fy"];
    private _block = (["p1", [100, _fy, _top - 0.1], 180, 6, 1] call ((call skd_lib_acceptance_m01) get "stand")) select 1;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", [100, _fy + 5, _top]] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the throw [fire, contact, aim]; the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the hook thrown far onto the top misses (the check's staging)"] call skd_fnc_expect;
    // The block p1 threw from goes, so that the rope falls down the face onto open ground.
    if (!isNull _block) then { deleteVehicle _block };
    private _h = [15, "agh_hook_short"] call (_m17 get "laid");
    ["the missed hook [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    [abs (((_h select 1) select 2) - _top) <= 0.3 && { ((_h select 1) select 1) > _fy }, "==", true, "the hook lies on the top"] call skd_fnc_expect;
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "still") }, "the loose rope is at rest", 5, [_h select 0]] call skd_fnc_waitUntil;
    private _r = ["p1", { params ["_h"]; private _pts = _h getVariable ["agh_looseRope", []]; [[_pts, agh_ropeLengthShort, _h] call ((call skd_lib_acceptance_m17) get "lies"), acc_m17_lieRows] }, [_h select 0]] call skd_fnc_on;
    ["the rope lying: [what is wrong, [point, surface z]]", _r] call skd_fnc_evidence;
    private _over = (_r select 1) select { ((_x select 0) select 1) < _fy - 0.2 };
    [count _over, ">", 0, "the rope runs over the lip, off the top"] call skd_fnc_expect;
    [_r select 0, "==", [], "the loose rope lies on the top and over its edge, never through it, as long as the short rope"] call skd_fnc_expect;
}] call skd_fnc_step;
