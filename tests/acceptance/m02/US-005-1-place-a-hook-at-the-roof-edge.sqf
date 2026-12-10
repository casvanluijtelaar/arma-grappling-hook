// @check US-005-1 Place hook at a roof edge hangs a rope from the lip down the face below, and the hook leaves the inventory
// @tags acceptance acceptance-m02 US-005 PLC-01 PLC-02 ROPE-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// US-005 criterion 1, PLC-01, PLC-02. p1 stands on the 18 m face's top 0.85 m back from its south
// lip, facing out, with the long placed hook, and chooses "Place hook (30 m)" in the scroll menu.
// The server puts one rope up: its anchor on the lip (within 0.3 m), facing out over the drop
// (within 10 degrees of south), source "placed", item and length the long hook's; p1 draws it
// from the lip straight down the face to the ground with its spare length coiled out from the face
// (M01's "hangs", ROPE-01); and the hook is gone from p1's inventory.

private _m0 = call skd_lib_acceptance_m00;
call (_m0 get "cleanup");
private _top = call (_m0 get "scene");

["place the hook from the scroll menu", {
    params ["_top"];
    private _anchor = [_top] call ((call skd_lib_acceptance_m00) get "putUp");
    private _s = ["server", { [getPosASL (_this select 0), _this select 0] call { params ["_p", "_a"]; [_p, _a getVariable "agh_facing", _a getVariable "agh_source", _a getVariable "agh_item", _a getVariable "agh_length", agh_ropeLengthLong] } }, [_anchor]] call skd_fnc_on;
    ["the anchor: position ASL, facing, source, item, length, the long rope's length", _s] call skd_fnc_evidence;
    _s params ["_p", "_f", "_src", "_item", "_len", "_long"];
    [(_p distance [100, 124.75, _top]), "<", 0.3, "the anchor is on the lip"] call skd_fnc_expect;
    [abs (((_f - 180) + 540) mod 360 - 180), "<", 10, "the rope faces out over the drop"] call skd_fnc_expect;
    [[_src, _item, _len], "==", ["placed", "agh_placed_long", _long], "a placed rope of the long hook, its length the long rope's"] call skd_fnc_expect;
    ["p1", { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "hangs") }, "==", [], "p1 draws the rope from the lip down the face below to the ground, its spare length coiled out from the face", 10, [_anchor, [100, 124.75, _top]]] call skd_fnc_expectOn;
    ["p1", { "agh_placed_long" in items player }, "==", false, "the hook left p1's inventory", 5] call skd_fnc_expectOn;
    ["server", { count (allMissionObjects "agh_anchor") }, "==", 1, "one rope is up", 2] call skd_fnc_expectOn;
}, [_top]] call skd_fnc_step;
