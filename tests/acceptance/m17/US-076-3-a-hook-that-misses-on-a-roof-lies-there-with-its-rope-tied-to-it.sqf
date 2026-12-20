// @check US-076-3 A thrown hook that misses on a roof lies on the roof with the game's rope tied to it, as long as its rope
// @tags acceptance acceptance-m17 US-076 ROPE-11 THR-03 M17-012
// @setups sp-cba
// @timeout 180
//
// US-076 criterion 3 on a roof, ROPE-11's "On a miss" with its bars (spec/04, section 1, "The
// loose rope as a check reads it"). On the "wall" scene p1 stands 6 m out from the lip and 1 m
// below it (M01's "stand") and throws the short hook, aimed the M01 way, onto the top 5 m behind
// the lip, where it misses: the hook lies on the top, laid, and its rope is tied to it, hanging
// from agh_loose_end, its end at the hook's eye, as long as the short rope within 5 % (lib
// "tiedTo"). The part of the rope off the hook lies where the game's physics lays it, and may
// hang through the roof, as the game's rope meets the ground and not buildings (US-076
// criterion 3), so no bar holds where it lies; the user sees it in G7.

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
    if (!isNull _block) then { deleteVehicle _block };
    private _h = [15, "agh_hook_short"] call (_m17 get "laid");
    ["the missed hook [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    [abs (((_h select 1) select 2) - _top) <= 0.3 && { ((_h select 1) select 1) > _fy }, "==", true, "the hook lies on the top"] call skd_fnc_expect;
    private _r = ["p1", { [_this select 0, agh_ropeLengthShort] call ((call skd_lib_acceptance_m17) get "tiedTo") }, [_h select 0]] call skd_fnc_on;
    ["the loose rope lying: [what is wrong, [rope, ends ASL, length, end object, holder ASL]]", _r] call skd_fnc_evidence;
    [_r select 0, "==", [], "the game's rope lies tied to the missed hook at its eye on the roof, as long as the short rope"] call skd_fnc_expect;
}] call skd_fnc_step;
