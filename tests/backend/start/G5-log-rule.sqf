// @check G5 The log rule of G5 accepts the engine's start-up line on the server and nothing else.
// @tags backend backend-m00 G5-log-rule
// @setups dedicated-cba
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// The test of G5's log rule (spec/07-tech-stack.md, section 5; docs/testing.md, "The log rule of G5").
// Shakedown 0.2.1 gives a check no way to read a machine's log, so the rule is the gate's two greps of
// `shakedown logs`, and this check writes the lines they must tell apart into the RPT of each machine:
// the engine's start-up line exactly as the engine writes it, the same text naming another addon, and
// another warning box. The round then reads the check's lines with the gate's greps, `--run <id>
// --check backend/start/G5-log-rule`, and holds them to the outcome docs/testing.md names. It writes a
// warning box into the RPT on purpose, so it never runs in a session whose whole log G5 reads, and it
// carries no G5 tag. In SQF `\n` in a string is a backslash and an n, as the engine writes them.

["the server writes the engine's line, a near miss and another warning box", {
    ["server", {
        diag_log text "Warning Message: You cannot play/edit this mission; it is dependent on downloadable content that has been deleted.\na3_characters_f";
        diag_log text "Warning Message: You cannot play/edit this mission; it is dependent on downloadable content that has been deleted.\na3_modules_f";
        diag_log text "Warning Message: No entry 'bin\config.bin/CfgG5LogRule.probe'.";
        true
    }] call skd_fnc_on;
}] call skd_fnc_step;

["every other machine writes the engine's line", {
    {
        [_x, {
            diag_log text "Warning Message: You cannot play/edit this mission; it is dependent on downloadable content that has been deleted.\na3_characters_f";
            true
        }] call skd_fnc_on;
    } forEach ["p1", "p2", "hc1"];
}] call skd_fnc_step;
