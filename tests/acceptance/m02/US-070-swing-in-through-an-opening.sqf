// @check US-070 A push off and a slide swing p1 into an opening in the wall below it; let go swinging in, it lands inside, let go swinging out, it falls outside
// @tags acceptance acceptance-m02 US-070 CLB-12 CLB-14 CLB-02 MP-06 M02-006 M02-011 M02-012
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-070 criteria 1, 2, 3 and 5; criterion 4, the window, is US-070-4. The opening: at [160, 140] a VR
// block (Land_VR_Block_04_F) on the ground and another 2.5 m above it, their south faces one
// plane, y = 134.75, so a gap 2.5 m high and 10.5 m wide runs into the wall between them, its
// floor the lower block's top, 9 m above the ground. p1 places the long hook on the upper
// block's lip and hangs with its feet 0.3 m above the gap, on the upper face. It pushes off and,
// 0.3 s later, slides until its feet are 0.7 m above the gap's floor: coming back, the swing
// carries its body past the face plane into the gap. "Me" in the swing is the body the game
// draws, which the player and every other player see and a let go puts the climber at
// (docs/climbing.md, "The swing"), read as the middle of the drawn feet, not the unit's origin,
// which hangs 0.55 m behind it (tests/acceptance/docs/m02-suite.md, "Readings the spec leaves
// open"). Once the drawn feet are 0.3 m inside the plane, moving in, it lets go (agh_fnc_letGo,
// the let go key's function, so the moment is a frame's): it lands on the floor inside, past the
// plane, at the floor's height within 0.3 m, under the game's own fall (read, not dealt). On a
// dedicated server the server and hc1 draw the swing in with no change of a frame's step over
// 0.1 m (criterion 5), from when p1 hangs above the gap, read at the drawn feet as the swing
// is: the let go puts the unit's origin where the pose drew the body. Then the same, letting go once the drawn feet swing back out past 0.5 m outside the
// plane, moving out: it lands on the ground outside, out from the plane.

private _acc = call skd_lib_acceptance_m02;
private _m0 = call skd_lib_acceptance_m00;
private _g = getTerrainHeightASL [160, 130];
private _FY = 134.75;
["Land_VR_Block_04_F", [160, 140, _g]] call (_acc get "make");
["Land_VR_Block_04_F", [160, 140, _g + 11.5]] call (_acc get "make");
call (_m0 get "cleanup");
[[160, 133.9, _g]] call (_acc get "cleanupAt");
private _top = _g + 20.5;
private _anchor = [[160, 135.6, _top], 180, "agh_placed_long", "Place hook (30 m)"] call (_acc get "putUpAt");
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;
private _unit = ["p1"] call skd_fnc_player;

// p1 swings into the gap and lets go once _cond holds; returns [where it let go, where it landed].
// The _watchers start watching p1 once it hangs above the gap, so what they see is the swing in
// and the landing of criterion 5, not the get on at the top.
private _swingIn = {
    params ["_letGoWhen", "_g", "_top", "_FY", ["_watchers", []], ["_unit", objNull]];
    [[160, 135.6, _top], 180] call ((call skd_lib_acceptance_m02) get "getOnAt");
    [_g + 11.5 + 0.3] call ((call skd_lib_acceptance_m02) get "holdAt");
    { [_x, { [_this select 0, true] call ((call skd_lib_acceptance_m02) get "watch") }, [_unit]] call skd_fnc_on } forEach _watchers;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 0.3 }, "0.3 s pass", 5, [_t0]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_z", "_letGoWhen", "_FY"];
        [_z, "slide"] call ((call skd_lib_acceptance_m02) get "feetTo");
        // Where the game draws p1's feet, the middle of the two: the body the player and every
        // other player see swing, which a let go puts the climber at (docs/climbing.md).
        acc_m02_drawnFeet = { ((player modelToWorldVisualWorld (player selectionPosition "leftfoot")) vectorAdd (player modelToWorldVisualWorld (player selectionPosition "rightfoot"))) vectorMultiply 0.5 };
        acc_m02_lg = [_letGoWhen, _FY, call acc_m02_drawnFeet, []];
        acc_m02_lgEh = addMissionEventHandler ["EachFrame", {
            acc_m02_lg params ["_when", "_FY", "_last"];
            private _p = call acc_m02_drawnFeet;
            private _in = (_p select 1) - _FY;
            private _dy = (_p select 1) - (_last select 1);
            acc_m02_lg set [2, _p];
            if (isNil "acc_m02_goEh" && { (_when isEqualTo "in" && { _in >= 0.3 && { _dy > 0 } }) || { _when isEqualTo "out" && { _in <= -0.5 && { _dy < 0 } } } }) then {
                acc_m02_lg set [3, [_p, _dy / (diag_deltaTime max 0.001), getPosASL player]];
                [player] call agh_fnc_letGo;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
            };
        }];
        true
    }, [_g + 9 + 0.7, _letGoWhen, _FY]] call skd_fnc_on;
    ["p1", { (acc_m02_lg select 3) isNotEqualTo [] }, format ["p1 swings %1 and lets go", _letGoWhen], 12] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop"); [acc_m02_lg select 3, getPosASL player, call ((call skd_lib_acceptance_m00) get "hits")] }] call skd_fnc_on
};

["swinging in, let go lands inside", {
    params ["_swingIn", "_g", "_top", "_FY", "_dedicated", "_unit"];
    private _watchers = if (_dedicated) then { ["server", "hc1"] } else { [] };
    private _r = ["in", _g, _top, _FY, _watchers, _unit] call _swingIn;
    ["let go swinging in: [[drawn feet, their speed in, the unit's origin], at the let go], landed feet, the fall's hits (read, not dealt)", _r] call skd_fnc_evidence;
    private _p = _r select 1;
    [(_p select 1) - _FY, ">", 0, "p1 lands inside the opening"] call skd_fnc_expect;
    [abs ((_p select 2) - (_g + 9)), "<", 0.3, "p1 lands on the opening's floor"] call skd_fnc_expect;
    if (_dedicated) then {
        private _w = _watchers apply { [_x, { call ((call skd_lib_acceptance_m02) get "watchStop") }] call skd_fnc_on };
        ["the watchers server, hc1: [largest change of a frame's step, largest step, moving frames, fps]", _w] call skd_fnc_evidence;
        { [(_x select 0), "<=", 0.1, format ["%1 draws the swing in and the landing without jumps", _watchers select _forEachIndex]] call skd_fnc_expect } forEach _w;
    };
}, [_swingIn, _g, _top, _FY, _dedicated, _unit]] call skd_fnc_step;

["swinging out, let go falls outside", {
    params ["_swingIn", "_g", "_top", "_FY"];
    private _r = ["out", _g, _top, _FY] call _swingIn;
    ["let go swinging out: [[drawn feet, their speed in, the unit's origin], at the let go], landed feet, the fall's hits (read, not dealt)", _r] call skd_fnc_evidence;
    private _p = _r select 1;
    [(_p select 1) - _FY, "<=", -0.5, "p1 falls outside"] call skd_fnc_expect;
    [abs ((_p select 2) - _g), "<", 0.3, "p1 lands on the ground outside"] call skd_fnc_expect;
}, [_swingIn, _g, _top, _FY]] call skd_fnc_step;
