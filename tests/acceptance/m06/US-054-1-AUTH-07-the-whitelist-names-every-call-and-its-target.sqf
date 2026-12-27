// @check AUTH-07 The mod's remote-execution whitelist lists each function a client may call with the server as its only target and each the server calls with clients as its only target, and nothing else
// @tags acceptance acceptance-m06 AUTH-07 MP-05 US-054
// @setups sp-cba
// @timeout 30
//
// AUTH-07 and MP-05, with the functions of spec/07-tech-stack.md, section 6.5, less the Zeus ones,
// which M12 builds, and docs/multiplayer.md, "Remote execution, whitelists and BattlEye": nine
// server functions, allowedTargets 2 and jip 0; four client functions, allowedTargets 1, of which
// agh_fnc_clRopeAppeared and agh_fnc_clAnim have a join entry, jip 1. These are the entries the
// README gives a mission to list (US-054 criterion 1). Read from the game's own config, with every
// mod of the setup loaded:
// 1. The entries whose name begins with agh are exactly those, with those values.
// 2. Each names a function the game has.
// 3. The mod whitelists no command of its own (no agh entry among Commands), and the whitelist
//    sets no mode for functions or commands, which stays the game's or the mission's.
// The mission that lists them, and BattlEye, are the user's in G7 (plan/milestones/m06.md).

private _r = ["p1", {
    private _c = configFile >> "CfgRemoteExec";
    private _f = ("true" configClasses (_c >> "Functions")) select { (toLower configName _x) find "agh" == 0 };
    private _rows = _f apply { [toLower configName _x, getNumber (_x >> "allowedTargets"), getNumber (_x >> "jip")] };
    _rows sort true;
    [
        _rows,
        (_f select { isNil { missionNamespace getVariable (configName _x) } }) apply { configName _x },
        (("true" configClasses (_c >> "Commands")) apply { toLower configName _x }) select { "agh" in _x },
        [isNumber (_c >> "Functions" >> "mode"), isNumber (_c >> "Commands" >> "mode")]
    ]
}] call skd_fnc_on;
["[entries [function, allowedTargets, jip], entries with no function, the mod's commands, a mode set for [functions, commands]]", _r] call skd_fnc_evidence;

private _want = (["srvgeton", "srvlanding", "srvheight", "srvleave", "srvclimbover", "srvanim", "srvretrieve", "srvplace", "srvtaken"] apply { [format ["agh_fnc_%1", _x], 2, 0] })
    + (["clanswer", "clrelease"] apply { [format ["agh_fnc_%1", _x], 1, 0] })
    + (["clropeappeared", "clanim"] apply { [format ["agh_fnc_%1", _x], 1, 1] });
_want sort true;
[_r select 0, "==", _want, "the whitelist holds the contract's functions, each with its one target, and no other of the mod's"] call skd_fnc_expect;
[_r select 1, "==", [], "every function whitelisted is one the game has"] call skd_fnc_expect;
[_r select 2, "==", [], "the mod whitelists no command"] call skd_fnc_expect;
[_r select 3, "==", [false, false], "the mod sets no mode"] call skd_fnc_expect;
