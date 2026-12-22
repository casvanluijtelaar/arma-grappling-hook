// @check ROPE-01 A rope shorter than the drop hangs its whole length straight down from the lip, alike for every player
// @tags acceptance acceptance-m01 ROPE-01 US-001 M06-002
// @setups sp-cba sp-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 90
//
// ROPE-01 for a rope shorter than its drop. Two VR blocks stacked into a face 18 m high; p1
// stands on a block 6 m south of it, its feet 0.5 m below the top, and throws the short hook,
// 15 m of rope, onto the top 0.3 m behind the south lip. Every player draws the rope from the
// lip straight down its whole length, its end 15 m below the lip and 3 m above the ground, with
// no coil ("hangs"), and within 1 m of the server's rope (agh_fnc_ropePose); agh_bottomASL, the
// rope's bottom end, is there too. p2 watches in dedicated-two-*.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
private _players = call (_acc get "players");
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
private _x0 = _acc get "X";
private _y0 = _acc get "Y";
private _g = getTerrainHeightASL [_x0, _y0];

private _lo = ["Land_VR_Block_04_F", [_x0, _y0, _g], 0] call skd_fnc_create;
private _hi = ["Land_VR_Block_04_F", [_x0, _y0, _g + 9], 0] call skd_fnc_create;
private _lips = [_hi, 0, 0, _g + 15, _g + 19] call (_acc get "lips");
[count _lips, ">", 0, "the check finds the lip of the face 18 m high"] call skd_fnc_expect;
(_lips select 0) params ["_lip", "_top"];
(["p1", _top vectorAdd [0, 0, -0.1], 180, 6, 0.5] call (_acc get "stand")) params ["", "_block"];
private _shot = ["p1", "agh_hook_short", _top vectorAdd [0, 0, -0.1]] call (_acc get "throw");
private _dec = [0] call (_acc get "decided");
["the lip, the throw and the decision", [_lip, _shot, _dec]] call skd_fnc_evidence;
[_dec select [1, 2], "==", ["agh_hook_short", "catch"], "the hook catches on the lip 18 m up"] call skd_fnc_expect;
["server", { count (allMissionObjects "agh_anchor") == 1 }, "the server has the rope up", 5] call skd_fnc_waitUntil;
private _anchor = ["server", { allMissionObjects "agh_anchor" select 0 }] call skd_fnc_on;

["the rope's bottom end is 15 m below the lip, in the air", {
    params ["_anchor", "_lip"];
    private _b = ["server", { (_this select 0) getVariable ["agh_bottomASL", []] }, [_anchor]] call skd_fnc_on;
    ["the rope's bottom end", _b] call skd_fnc_evidence;
    [abs (((_lip select 2) - (_b select 2)) - 15), "<", 0.3, "the bottom end is the rope's length, 15 m, below the lip"] call skd_fnc_expect;
}, [_anchor, _lip]] call skd_fnc_step;

["every player draws it straight down its whole length, alike", {
    params ["_anchor", "_lip", "_players"];
    [_players, { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "hangs") }, "==", [], "the rope hangs its whole length straight down from the lip (ROPE-01)", 5, [_anchor, _lip]] call skd_fnc_expectEach;
    private _pose = ["server", { [_this select 0] call agh_fnc_ropePose }, [_anchor]] call skd_fnc_on;
    {
        private _apart = [_x, { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "apart") }, [_anchor, _pose]] call skd_fnc_on;
        [format ["%1: points drawn, points posed, farthest apart m", _x], _apart] call skd_fnc_evidence;
        [_apart select 2, "<", 1, format ["%1 draws the rope within 1 m of the server's rope", _x]] call skd_fnc_expect;
    } forEach _players;
}, [_anchor, _lip, _players]] call skd_fnc_step;

["the rope is taken down from the top", {
    params ["_anchor", "_lip"];
    // Its bottom is in the air, out of reach from the ground: p1 retrieves it standing on the top
    // within reach of the anchor (spec/04-functional-requirements.md, section 1).
    private _on = _lip vectorAdd [0, 1, 0];
    ["p1", _on, 180] call skd_fnc_place;
    ["p1", { [player, _this select 0] call agh_fnc_retrieve; true }, [_anchor]] call skd_fnc_on;
    ["server", { isNull (_this select 0) }, "the rope is taken down", 10, [_anchor]] call skd_fnc_waitUntil;
}, [_anchor, _lip]] call skd_fnc_step;
