// SPDX-License-Identifier: GPL-2.0-or-later
// Every value the physics reads, with its range and where it comes from. SI units.
// "mod" marks a value the mod uses today: spec/04-functional-requirements.md, section 1, and addons/climb.

// key, label, unit, min, max, step, default, group, basis
export const SETTINGS = [
  ["mass", "Weight of the climber, kit included", "kg", 60, 130, 1, 85, "Climber", "The user's 80 to 90 kg."],
  ["climbUp", "Climb up", "m/s", 0.05, 2, 0.05, 0.6, "Climber", "mod: agh_speedUp"],
  ["climbDown", "Climb down", "m/s", 0.05, 2, 0.05, 0.5, "Climber", "mod: agh_speedDown"],
  ["slide", "Slide", "m/s", 0.5, 6, 0.1, 3, "Climber", "mod: agh_speedSlide"],
  ["walkSide", "Walk the wall", "m/s", 0.05, 2, 0.05, 0.5, "Climber", "mod: agh_speedSide"],
  ["runSide", "Run along the wall (Shift)", "m/s", 0.5, 5, 0.1, 2.5, "Climber", "No source; a run on a rope."],
  ["pushOff", "Push off", "m/s", 0.5, 5, 0.1, 3, "Climber", "mod: AGH_PUSH_OFF"],
  ["legForce", "Strongest push of the legs", "N", 800, 3000, 50, 1700, "Climber", "About twice body weight, as in a standing jump."],
  ["wallPush", "Most a walk pushes along the wall", "m/s²", 0.5, 9, 0.1, 4.9, "Climber", "mod: AGH_WALL_PUSH"],
  ["feetGrip", "Grip of the feet on the wall", "×", 0.2, 8, 0.1, 2.8, "Climber", "The user's setting (SPK-09). Rubber on concrete is 0.9; the mod has no such limit, and 8 is close to it."],
  ["standOff", "Hip from the wall", "m", 0.5, 0.95, 0.01, 0.71, "Climber", "mod: AGH_HANG_OUT"],
  ["damping", "Damping of the swing", "1/s", 0, 2, 0.05, 0.6, "Climber", "mod: AGH_DAMPING"],
  ["rhythm", "Surge of each step up", "×", 0, 0.8, 0.05, 0.35, "Climber", "No source; 0 is an even pull."],

  ["wallHeight", "Wall height", "m", 5, 28, 0.5, 12, "Wall", "A four-storey roof."],
  ["ropeLength", "Rope length", "m", 5, 40, 0.5, 15, "Rope", "mod: 15 m short, 30 m long"],
  ["ropeWeight", "Rope weight", "g/m", 40, 120, 1, 74, "Rope", "Marlow Static LSK 11 mm, 73.8 g/m (research/11-real-equipment.md)"],
  ["ropeStretch", "Rope stretch under 85 kg", "%", 0, 2, 0.1, 0.5, "Rope", "Static rope stretches 1 to 2 % (FM 3-97.61, research/11)."],
  ["ropeDamping", "Damping of the rope", "1/s", 0, 5, 0.1, 1.5, "Rope", "Tuned to ROPE-09: still within 5 s."],

  ["pointsPerMetre", "Points per metre", "1/m", 0.5, 4, 0.5, 1.5, "Cost", "The user's setting (SPK-09). DEF-03 measured 3.3; its option 4 is 1."],
  ["stepRate", "Steps a second", "Hz", 20, 120, 5, 30, "Cost", "The user's setting (SPK-09). DEF-03 measured 50; its option 4 is 20."],
  ["passes", "Passes a step", "", 2, 6, 1, 2, "Cost", "Each pass solves the whole rope at once; with one, a rope of many points shakes itself apart at few steps a second."],

  ["throwSpeed", "Throw speed", "m/s", 5, 25, 0.5, 20, "Throw", "What takes a 0.75 kg hook and its rope up to a 5 m roof."],
  ["throwAngle", "Throw angle", "°", 10, 80, 1, 60, "Throw", ""],
  ["throwFrom", "Thrower from the wall", "m", 2, 20, 0.5, 8, "Throw", ""],
  ["roofHeight", "Roof height", "m", 2, 12, 0.5, 5, "Throw", ""],
  ["hookMass", "Hook weight", "kg", 0.3, 2.5, 0.05, 0.75, "Throw", "REBS 5 in titanium grapnel, 0.75 kg (research/11)."],
];

export function defaults() {
  const s = {};
  for (let i = 0; i < SETTINGS.length; i++) s[SETTINGS[i][0]] = SETTINGS[i][6];
  return s;
}

// A settings set from a file or a test: unknown keys and values that are no number are left out, and every
// value is brought into its range.
export function readSettings(given) {
  const s = defaults();
  if (given === null || typeof given !== "object") return s;
  for (let i = 0; i < SETTINGS.length; i++) {
    const [key, , , min, max] = SETTINGS[i];
    if (Number.isFinite(given[key])) s[key] = Math.min(Math.max(given[key], min), max);
  }
  return s;
}
