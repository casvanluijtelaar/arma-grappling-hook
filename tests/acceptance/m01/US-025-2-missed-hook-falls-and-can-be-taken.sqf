// @check US-025-2 A hook that misses falls from where it touched to the ground as a missed hook, and the thrower picks it up
// @tags acceptance acceptance-m01 US-025 FB-01
// @setups sp-cba sp-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 90
//
// US-025 criterion 2 and FB-01 for a miss. p1 throws the short hook at a flat wall face 2 m up
// (a VR block, its top 9 m up), which misses. Every player logs each frame where it has the
// missed hook (an agh_hook_holder, docs/thrown-hook.md): it shows first up by the face where
// the hook touched, falls, and lies on the ground, still, in the same place for every player
// (p2 watches in dedicated-two-*). It holds the short hook. p1 takes it back with the game's
// "Take" (the engine's TakeMagazine action, which the scroll menu's "Take" runs): the hook is
// in p1's inventory and the emptied holder goes.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
private _players = call (_acc get "players");
{ [_x] call (_acc get "cleanupWatch") } forEach (_players - ["p1"]);
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
[_players, { call ((call skd_lib_acceptance_m01) get "watchHolders") }, "==", true, "every player logs the missed hooks", 5] call skd_fnc_expectEach;

private _x0 = _acc get "X";
private _y0 = _acc get "Y";
private _g = getTerrainHeightASL [_x0, _y0];
private _o = ["Land_VR_Block_04_F", [_x0, _y0, _g], 0] call skd_fnc_create;
private _t = [[_x0, _y0 - 12, _g + 2], [_x0, _y0 + 12, _g + 2], _o] call (_acc get "surface");
(["p1", _t, 180, 6, 2] call (_acc get "stand")) params ["", "_block"];
private _shot = ["p1", "agh_hook_short", _t] call (_acc get "throw");
private _dec = [0] call (_acc get "decided");
["the throw and the decision", [_shot, _dec]] call skd_fnc_evidence;

["the hook touches the wall face 2 m up and misses", {
    params ["_shot", "_dec", "_o"];
    [((_shot select 1) select 4) isEqualTo _o, "==", true, "the hook touches the wall face"] call skd_fnc_expect;
    [_dec select 2, "==", "miss", "the server decides a miss"] call skd_fnc_expect;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "no rope is up", 3] call skd_fnc_expectOn;
}, [_shot, _dec, _o]] call skd_fnc_step;

["every player sees the missed hook fall from where it touched and lie on the ground", {
    params ["_players", "_shot"];
    ["server", { count (allMissionObjects "agh_hook_holder") == 1 }, "the server has one missed hook", 5] call skd_fnc_waitUntil;
    private _h = ["server", { allMissionObjects "agh_hook_holder" select 0 }] call skd_fnc_on;
    ["server", { magazineCargo (_this select 0) }, "==", ["agh_hook_short"], "the missed hook holds the short hook", 5, [_h]] call skd_fnc_expectOn;
    // At rest on the ground: within 0.2 m of it and still over the last half second.
    [_players, {
        params ["_h"];
        private _rows = acc_m01_holders select { (_x select 1) isEqualTo _h };
        private _last = _rows select { (_x select 0) > diag_tickTime - 0.5 };
        count _rows > 0 && { (((_rows select (count _rows - 1)) select 3)) < 0.2 } && { count _last > 1 } && { (((_last select 0) select 2) distance ((_last select (count _last - 1)) select 2)) < 0.01 }
    }, "==", true, "the missed hook lies still on the ground", 10, [_h]] call skd_fnc_expectEach;
    private _touchH = ((((_shot select 1) select 2) select 2) - getTerrainHeightASL ((_shot select 1) select 2));
    private _seen = _players apply {
        [_x, {
            params ["_h"];
            private _rows = acc_m01_holders select { (_x select 1) isEqualTo _h };
            [(_rows select 0) select 3, (_rows select (count _rows - 1)) select 2, count _rows]
        }, [_h]] call skd_fnc_on
    };
    ["height of the touch, and per player: first height seen, where it lies, frames logged", [_touchH, _seen]] call skd_fnc_evidence;
    {
        [(_x select 0), ">", _touchH - 0.5, format ["%1 first sees the missed hook up where the hook touched, %2 m up, not on the ground", _players select _forEachIndex, _touchH]] call skd_fnc_expect;
        [((_x select 1) distance ((_seen select 0) select 1)), "<", 0.3, format ["%1 has the missed hook where p1 has it", _players select _forEachIndex]] call skd_fnc_expect;
    } forEach _seen;
}, [_players, _shot]] call skd_fnc_step;

["p1 takes the missed hook back with the game's Take", {
    private _h = ["server", { allMissionObjects "agh_hook_holder" select 0 }] call skd_fnc_on;
    private _p = getPosASL _h;
    ["p1", [(_p select 0) + 1, _p select 1, getTerrainHeightASL _p], 270] call skd_fnc_place;
    ["p1", { player action ["TakeMagazine", _this select 0, "agh_hook_short"]; true }, [_h]] call skd_fnc_on;
    ["p1", { "agh_hook_short" in magazines player }, "==", true, "the short hook is back in p1's inventory", 5] call skd_fnc_expectOn;
    ["server", { allMissionObjects "agh_hook_holder" }, "==", [], "the emptied missed hook goes", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;
