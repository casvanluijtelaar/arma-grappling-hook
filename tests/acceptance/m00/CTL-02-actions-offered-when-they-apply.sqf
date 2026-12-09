// @check CTL-02 Place hook, get on, retrieve and let go are scroll-menu actions, offered only when they apply, that do what they say
// @tags acceptance acceptance-m00 CTL-02 US-009
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// The actions M00 builds (spec/07-tech-stack.md, section 6.3; docs/placed-rope.md): "Place hook
// (15 m)" and "Place hook (30 m)" with that hook carried, "Get on rope" and "Retrieve rope" near
// a free rope, "Let go of the rope" on a rope, and none of them otherwise. Each, chosen from the
// scroll menu, does what it says: the hook goes up and leaves the inventory, p1 gets on, p1 lets
// go, the rope comes down and the hook comes back. Slide, climb up, climb down and climb over
// in the menu come with M02, and ACE's interaction actions with M10.

private _acc = call skd_lib_acceptance_m00;
private _unit = ["p1"] call skd_fnc_player;
private _titles = ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"];
private _offeredAll = {
    ["p1", { (_this select 0) apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, [_this select 0]] call skd_fnc_on
};

call (_acc get "cleanup");
["p1", { call ((call skd_lib_acceptance_m00) get "kit"); player removeItems "agh_placed_short"; player removeItems "agh_placed_long"; true }] call skd_fnc_on;
["p1", [100, 110, getTerrainHeightASL [100, 110]], 0] call skd_fnc_place;

["every action is on p1's unit", {
    params ["_titles"];
    ["p1", { private _have = (actionIDs player) apply { (player actionParams _x) select 0 }; (_this select 0) select { !(_x in _have) } }, "==", [], "p1's unit carries the five actions", 5, [_titles]] call skd_fnc_expectOn;
}, [_titles]] call skd_fnc_step;

["with no hook and no rope near, none is offered", {
    params ["_titles", "_offeredAll"];
    [[_titles] call _offeredAll, "==", [false, false, false, false, false], "none of the five is offered"] call skd_fnc_expect;
}, [_titles, _offeredAll]] call skd_fnc_step;

["a placed hook carried offers its place action", {
    params ["_titles", "_offeredAll"];
    ["p1", { player addItem "agh_placed_long"; true }] call skd_fnc_on;
    ["p1", { (_this select 0) apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, "==", [false, true, false, false, false], "only Place hook (30 m) is offered with the long hook", 5, [_titles]] call skd_fnc_expectOn;
    ["p1", { player addItem "agh_placed_short"; true }] call skd_fnc_on;
    ["p1", { (_this select 0) apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, "==", [true, true, false, false, false], "both place actions are offered with both hooks", 5, [_titles]] call skd_fnc_expectOn;
    ["p1", { player removeItems "agh_placed_short"; true }] call skd_fnc_on;
}, [_titles, _offeredAll]] call skd_fnc_step;

private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");

["placing took the hook from the inventory", {
    ["p1", { "agh_placed_long" in items player }, "==", false, "the long hook left p1's inventory", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;

["near the free rope, get on and retrieve are offered; far from it, they are not", {
    params ["_titles", "_offeredAll"];
    ["p1", [100, 123.5, getTerrainHeightASL [100, 123.5]], 0] call skd_fnc_place;
    ["p1", { (_this select 0) apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, "==", [false, false, true, true, false], "at the rope's foot, get on and retrieve are offered", 5, [_titles]] call skd_fnc_expectOn;
    ["p1", [100, 112, getTerrainHeightASL [100, 112]], 0] call skd_fnc_place;
    ["p1", { (_this select 0) apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, "==", [false, false, false, false, false], "12 m from the rope, none is offered", 5, [_titles]] call skd_fnc_expectOn;
}, [_titles, _offeredAll]] call skd_fnc_step;

["on the rope, only let go is offered; chosen, it lets go", {
    params ["_titles", "_acc", "_anchor", "_unit"];
    call (_acc get "getOnBelow");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, "the server has p1 on the rope", 5, [_anchor]] call skd_fnc_expectOn;
    ["p1", { (_this select 0) apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, "==", [false, false, false, false, true], "on the rope only let go is offered", 5, [_titles]] call skd_fnc_expectOn;
    ["p1", _unit, "Let go of the rope", 5] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is off the rope", 2] call skd_fnc_expectOn;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the server has the rope free", 5, [_anchor]] call skd_fnc_expectOn;
}, [_titles, _acc, _anchor, _unit]] call skd_fnc_step;

["retrieve from the menu takes the rope down and gives the hook back", {
    call ((call skd_lib_acceptance_m00) get "takeDown");
    ["p1", { "agh_placed_long" in items player }, "==", true, "the long hook is back in p1's inventory", 5] call skd_fnc_expectOn;
    ["p1", { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", false, "with the rope down, get on is not offered", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;
