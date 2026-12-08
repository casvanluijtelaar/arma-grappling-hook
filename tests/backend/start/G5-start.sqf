// @check G5 The mod starts on every machine of a dedicated session.
// @tags backend backend-m00 backend-start G5
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// G5 (spec/07-tech-stack.md, section 5). The session having started means the server loaded its mission
// and every client joined it. This check holds that every machine loaded the mod and ran its start; the
// gate then reads every machine's whole log with `shakedown logs` for a warning box or a warning or
// error that names the mod, with the two greps of G5's log rule, which accept the engine's start-up line
// on `server` alone (spec/07-tech-stack.md, section 5, "The engine's start-up line").

["every machine loaded agh_main", {
    ["all", { isClass (configFile >> "CfgPatches" >> "agh_main") }, "==", true,
        "every machine loads agh_main"] call skd_fnc_expectEach;
}] call skd_fnc_step;

["every machine reads one version of the mod", {
    ["all", { getText (configFile >> "CfgPatches" >> "agh_main" >> "versionStr") },
        "every machine reads the same versionStr of agh_main"] call skd_fnc_expectAgree;
}] call skd_fnc_step;

["the mod's functions are compiled on every machine", {
    ["all", { !isNil "agh_fnc_placeHook" && !isNil "agh_fnc_getOn" && !isNil "agh_fnc_letGo" }, "==", true,
        "every machine has the mod's functions"] call skd_fnc_expectEach;
}] call skd_fnc_step;
