// The rope kit's helpers for the check body (acceptance/docs/shakedown-suite.md, "The rope kit"). Shakedown compiles
// this file on every machine as skd_lib_rope; only the body calls it, as `private _ropeKit = call skd_lib_rope;`, and
// it returns a HashMap of code, which a check takes into locals of the same names:
//   rope      [] call _rope: records agh_refused on p1, builds the castle tower, runs skd_lib_kit on p1, finds the
//             tower's east lip, has p1 place agh_placed_long there, and returns [anchor, the point p1 stands on at the lip].
//   standTop  [topPos] call _standTop: puts p1 on the top at the lip, facing out, at rest; up to three tries.
//   getOnTop  [] call _getOnTop: p1 stands on the top and gets on from there (AT_TOP). Reads _topPos from the check.
//   descendTo [height] call _descendTo: p1 climbs down to that height and holds.
//   fast      [] call _fast: the climb speeds at their highest, 2 m/s (spec/04-functional-requirements.md, section 1),
//             put back after the check.
//   refusals  [from] call _refusals: the reasons of the agh_refused events p1 raised from event number `from` on.
// The helpers call one another and read the check's _topPos by name, as SQF code called from the body sees the body's
// locals, so a check takes every one of them under the names above. Written from spec/07-tech-stack.md, section 6
// (agh_refused is [unit, reason]), and docs/placed-rope.md.
createHashMapFromArray [
    ["refusals", {
        params ["_from"];
        ((["p1", "agh_refused"] call skd_fnc_events) select [_from]) apply { (_x get "args") param [1, "?"] }
    }],
    ["rope", {
        ["p1", "agh_refused"] call skd_fnc_record;
        private _tower = ["Land_Castle_01_tower_F", AGLToASL [1300, 500, 0], 0] call skd_fnc_create;
        ["p1", { call skd_lib_kit }, [], 5] call skd_fnc_on;
        // On a dedicated session p1 sees a just-created object a moment later, first as no object or where the engine made it.
        ["p1", { private _t = _this select 0; !isNull _t && { ((getPosASL _t) distance2D [1300, 500]) < 0.1 } }, "p1 sees the tower in place", 15, [_tower]] call skd_fnc_waitUntil;
        // p1 finds the lip walking east from the middle of the top, and packs the placed hook.
        private _lip = ["p1", {
            params ["_tower"];
            if (isNull _tower || { ((getPosASL _tower) distance2D [1300, 500]) >= 0.1 }) exitWith { [] };
            private _c = getPosASL _tower;
            private _gz = getTerrainHeightASL _c;
            private _top = 0; private _lipX = 0;
            for "_d" from 0 to 15 step 0.05 do {
                private _p = _c vectorAdd [_d, 0, 0];
                private _h = lineIntersectsSurfaces [_p vectorAdd [0, 0, 80], _p vectorAdd [0, 0, -5], objNull, objNull, true, 1, "GEOM", "NONE"];
                private _z = if (_h isEqualTo []) then { _gz } else { ((_h select 0) select 0) select 2 };
                if (_d == 0) then { _top = _z };
                if (abs (_z - _top) < 0.3) then { _lipX = _d } else { if (_z < _top - 3) exitWith {} };
            };
            private _u = player;
            _u call acc_fnc_heal;
            _u addBackpack "B_Carryall_khk";
            clearAllItemsFromBackpack _u;
            _u addItemToBackpack "agh_placed_long";
            [_c vectorAdd [_lipX - 0.3, 0, _top - (_c select 2) + 0.02], _top - _gz, _c vectorAdd [_lipX, 0, _top - (_c select 2)]]
        }, [_tower], 15] call skd_fnc_on;
        [count _lip, "==", 3, "p1 finds the tower's lip, the tower in place there"] call skd_fnc_expect;
        _lip params ["_topPos", "_topAGL", "_lipPos"];
        ["lip", [_topPos, _topAGL]] call skd_fnc_evidence;
        [_topAGL, ">", 10, "the tower's top lies more than 10 m above the ground"] call skd_fnc_expect;
        [_topPos] call _standTop;
        // p1 places the hook; the rope is up once p1 has an anchor with its state and draws it.
        private _r0 = count (["p1", "agh_refused"] call skd_fnc_events);
        private _a = ["p1", {
            params ["_lipPos"];
            [player, "agh_placed_long"] call agh_fnc_placeHook;
            private _found = { (nearestObjects [ASLToAGL _lipPos, ["agh_anchor"], 6]) select { !isNil { _x getVariable "agh_length" } } };
            [{ count (call _found) > 0 && { count (((call _found) select 0) getVariable ["agh_ropeDrawn", []]) > 1 } }, 15] call acc_fnc_poll;
            acc_a = (call _found) param [0, objNull];
            acc_topPos = _lipPos;
            acc_a
        }, [_lipPos], 20] call skd_fnc_on;
        if (isNull _a) then { [format ["no rope: placing agh_placed_long at the tower's lip made no anchor p1 draws; refusals=%1", [_r0] call _refusals]] call skd_fnc_fail };
        [_a, _topPos]
    }],
    ["standTop", {
        params ["_topPos"];
        private _on = false;
        for "_try" from 1 to 3 do {
            ["p1", _topPos, 90, 10] call skd_fnc_place;
            _on = ["p1", {
                private _u = player;
                _u setVelocity [0, 0, 0];
                (_u call acc_fnc_settle) && { abs (((getPosASL _u) select 2) - ((_this select 0) select 2)) < 0.3 } && { isTouchingGround _u }
            }, [_topPos], 15] call skd_fnc_on;
            if (_on) exitWith {};
        };
        [_on, "==", true, "p1 stands at rest on the top at the lip"] call skd_fnc_expect;
    }],
    ["getOnTop", {
        [_topPos] call _standTop;
        private _r0 = count (["p1", "agh_refused"] call skd_fnc_events);
        private _r = ["p1", { [] call acc_fnc_getOnTop }, [], 12] call skd_fnc_on;
        [_r select 0, "==", true, format ["get on from the top reaches AT_TOP: %1 refusals=%2", _r select 1, [_r0] call _refusals]] call skd_fnc_expect;
    }],
    ["descendTo", {
        params ["_h"];
        private _r0 = count (["p1", "agh_refused"] call skd_fnc_events);
        private _r = ["p1", { _this call acc_fnc_descend }, [_h], 70] call skd_fnc_on;
        [_r select 0, "==", true, format ["p1 holds %1 m up: %2 refusals=%3", _h, _r select 1, [_r0] call _refusals]] call skd_fnc_expect;
    }],
    ["fast", {
        [{ { [_x, nil, 0, "server"] call CBA_settings_fnc_set } forEach ["agh_speedDown", "agh_speedUp"] }] call skd_fnc_cleanup;
        { [_x, 2, 1, "server"] call CBA_settings_fnc_set } forEach ["agh_speedDown", "agh_speedUp"];
        ["clients", { [missionNamespace getVariable ["agh_speedDown", 0], missionNamespace getVariable ["agh_speedUp", 0]] }, "==", [2, 2], "the climb speeds read 2 m/s", 10] call skd_fnc_expectEach;
    }]
]
