// @check G3 A script error on a game client fails the check that caused it
// @tags backend backend-m00 failure-caught
// @setups dedicated-hc-cba
// @timeout 30

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The check made to fail on purpose (plan/milestones/m00.md, exit criteria): it shows that a failure on a
// machine other than the lead reaches the result, as G3 and G4 rely on ("A script error on any machine
// fails its check", spec/07-tech-stack.md, section 5). It raises a script error on p1, a game client, while
// the check's body runs on the server, and must end `fail` / `script-error` naming p1. It carries no area
// tag and no gate's tag, so no gate selects it; it runs alone, `shakedown run --setup dedicated-hc-cba
// backend/start/G3-failure-caught`, and the round reads its outcome (docs/testing.md, "The check that
// fails on purpose").

["p1 raises a script error", {
    ["p1", { private _n = 1 + "not a number"; true }] call skd_fnc_on;
}] call skd_fnc_step;
