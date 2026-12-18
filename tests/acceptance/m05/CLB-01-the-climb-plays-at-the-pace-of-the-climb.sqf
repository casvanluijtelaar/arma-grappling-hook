// @check CLB-01 The climbing state p1 plays steps its feet at the speed p1 moves on the rope, within a fifth, at the default climb-up and climb-down speeds, tuned slower, slowed by load and walking the wall to a side
// @tags acceptance acceptance-m05 CLB-01 CLB-04
// @setups sp-cba sp-cba-ace
// @timeout 240
//
// CLB-01: the steps play at the pace of the movement, so the feet keep their place on the wall at
// any climb speed, tuned or slowed by load. docs/animations.md, "The states" and "The pace of the
// walk": one loop of a climbing state is two steps and 0.6 m, one of a walk to a side 0.4 m, and no
// pace is more than a fifth off the speed. The check reads the pace the game plays from the state's
// `speed` in the game's config: loops a second, or for a walk, whose animation holds a loop for
// every turn on the wall (`agh_turns` 2), 33.25 loops in all, its `speed` times 33.25, which the
// state's name, its pace in hundredths, must agree with. It reads the speed from the unit's origin over the
// steady part of a 1.5 m climb or of 2 s of walking to the right, and holds the wall the state's
// steps cover to within a fifth of it:
//
// 1. the rifle in hand, unloaded but for the weapons, climbing up at the default 0.6 m/s (M05's
//    exit criterion: a fast climb);
// 2. the same, climbing down at the default;
// 3. the pistol in hand, climbing up with agh_speedUp tuned to 0.25 m/s;
// 4. the pistol in hand, climbing up at the default with a load of 0.5 (CLB-04);
// 5. the same, walking the wall to the right at the default.

private _acc = call skd_lib_acceptance_m05;
private _m0 = call skd_lib_acceptance_m00;
private _m2 = call skd_lib_acceptance_m02;
(call (_acc get "begin")) params ["_top", "_anchor"];

private _pace = {
    params ["_what", "_dz", "_how"];
    private _r = ["p1", {
        params ["_dz", "_how"];
        call ((call skd_lib_acceptance_m02) get "log");
        call ((call skd_lib_acceptance_m05) get "statesLog");
        if (_how isEqualTo "right") then {
            acc_m05_walk0 = diag_tickTime;
            [player, "right"] call agh_fnc_setSideInput;
        } else {
            [((getPosASL player) select 2) + _dz, _how] call ((call skd_lib_acceptance_m02) get "feetTo");
        };
        true
    }, [_dz, _how]] call skd_fnc_on;
    if (_how isEqualTo "right") then {
        ["p1", { diag_tickTime > acc_m05_walk0 + (_this select 0) }, format ["p1 walks the wall for %1 s", _dz], _dz + 5, [_dz]] call skd_fnc_waitUntil;
        ["p1", { [player, "none"] call agh_fnc_setSideInput; true }] call skd_fnc_on;
    } else {
        ["p1", { isNil "acc_m02_goEh" }, format ["p1 climbs %1 m (%2)", _dz, _what], 30] call skd_fnc_waitUntil;
    };
    private _r = ["p1", {
        params ["_how"];
        private _side = _how isEqualTo "right";
        private _climb = if (_side) then { "MOVING_SIDEWAYS" } else { ["CLIMBING_DOWN", "CLIMBING_UP"] select (_how isEqualTo "up") };
        private _axis = [2, 0] select _side;
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _states = call ((call skd_lib_acceptance_m05) get "statesStop");
        private _rows = acc_m02_log select { (_x select 1) isEqualTo _climb };
        if (count _rows < 10) exitWith { [0, 0, [], count _rows] };
        private _t0 = ((_rows select 0) select 0) + 0.4;
        private _t1 = ((_rows select (count _rows - 1)) select 0) - 0.1;
        private _mid = _rows select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } };
        if (count _mid < 5) exitWith { [0, 0, [], count _rows] };
        private _a = _mid select 0;
        private _b = _mid select (count _mid - 1);
        private _speed = abs ((((_b select 2) select _axis) - ((_a select 2) select _axis)) / (((_b select 0) - (_a select 0)) max 0.001));
        // The states played over the steady part, with each one's loops a second from the config.
        private _played = [];
        {
            _x params ["_t", "_s"];
            private _next = if (_forEachIndex + 1 < count _states) then { (_states select (_forEachIndex + 1)) select 0 } else { 1e12 };
            if (_next > _t0 && { _t < _t1 }) then {
                private _c = configFile >> "CfgMovesMaleSdr" >> "States" >> _s;
                private _sp = getNumber (_c >> "speed");
                private _turns = getNumber (_c >> "agh_turns");
                private _plays = if (_sp < 0) then { 1 / (abs _sp) } else { _sp };
                // A walk's animation holds a loop for every turn on the wall, 33.25 loops in all.
                private _loops = [_plays, _plays * 33.25] select (_turns == 2);
                _played pushBackUnique [_s, _loops, _turns];
            };
        } forEach _states;
        [_speed, (_b select 0) - (_a select 0), _played, count _rows, load player]
    }, [_how]] call skd_fnc_on;
    [format ["%1: [speed on the rope m/s, over s, [state, loops a second, agh_turns] played, frames, load]", _what], _r] call skd_fnc_evidence;
    _r params ["_speed", "_over", "_played"];
    [_speed, ">", 0.03, format ["%1: p1 climbs", _what]] call skd_fnc_expect;
    [count _played, ">", 0, format ["%1: p1 plays a climbing state", _what]] call skd_fnc_expect;
    {
        _x params ["_s", "_loops", "_turns"];
        [(_s select [0, 9]), "==", "agh_rope_", format ["%1: %2 is a rope state of the mod's own", _what, _s]] call skd_fnc_expect;
        // The state's name ends in its pace, the loops a second in hundredths (docs/animations.md).
        private _parts = _s splitString "_";
        private _tail = _parts select (count _parts - 1);
        if ((toArray _tail) findIf { _x < 48 || { _x > 57 } } == -1) then {
            [abs (_loops - (parseNumber _tail) / 100), "<", 0.01 + 0.02 * _loops, format ["%1: %2 plays the pace of its name, %3 loops a second from its speed and agh_turns %4", _what, _s, _loops, _turns]] call skd_fnc_expect;
        };
        private _steps = ([0.6, 0.4] select (_how isEqualTo "right")) * _loops;
        [_steps >= 0.8 * _speed && { _steps <= 1.25 * _speed }, "==", true, format ["%1: %2 steps %3 m/s along the wall, within a fifth of the climber's %4 m/s", _what, _s, _steps, _speed]] call skd_fnc_expect;
    } forEach _played;
};

// The soldier's own kit loads him 0.38; cases 1 and 2 climb with the backpack and the vest off,
// as near unloaded as the weapons let, so the default climb-up is the fast climb of M05's exit
// criterion.
private _l0 = ["p1", { removeBackpack player; removeVest player; load player }] call skd_fnc_on;
["the load with the backpack and the vest off", _l0] call skd_fnc_evidence;
["rfl"] call (_acc get "takeOff");
call (_m0 get "getOnBelow");
[1] call (_m0 get "climbTo");

["the rifle, up at the default speed", { _this call (_this select 3) }, ["rifle, up at the default", 1.5, "up", _pace]] call skd_fnc_step;
["the rifle, down at the default speed", { _this call (_this select 3) }, ["rifle, down at the default", -1.5, "down", _pace]] call skd_fnc_step;
["the pistol, up tuned to 0.25 m/s", {
    params ["_what", "_dz", "_how", "_pace"];
    ["pst"] call ((call skd_lib_acceptance_m05) get "switchOn");
    ["agh_speedUp", 0.25] call ((call skd_lib_acceptance_m02) get "setting");
    _this call _pace;
    ["agh_speedUp", 0.6] call ((call skd_lib_acceptance_m02) get "setting");
}, ["pistol, up tuned to 0.25 m/s", 1.5, "up", _pace]] call skd_fnc_step;
["the pistol, up loaded", {
    params ["_what", "_dz", "_how", "_pace"];
    private _l = ["p1", { [0.5] call ((call skd_lib_acceptance_m02) get "load") }] call skd_fnc_on;
    ["the load", _l] call skd_fnc_evidence;
    [_l, ">=", 0.45, "p1 carries a load of about 0.5"] call skd_fnc_expect;
    _this call _pace;
}, ["pistol, up with a load of 0.5", 1.5, "up", _pace]] call skd_fnc_step;
["the pistol, walking the wall to the right", { _this call (_this select 3) }, ["pistol, to the right", 2, "right", _pace]] call skd_fnc_step;
