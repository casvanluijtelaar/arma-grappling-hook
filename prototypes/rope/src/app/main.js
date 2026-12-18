// SPDX-License-Identifier: GPL-2.0-or-later
// Runs the physics at its own fixed step, draws between its steps, and passes the keys on to it.
import { defaults, readSettings } from "../physics/settings.js";
import { GRAVITY } from "../physics/rope.js";
import { makeClimb, climbStep, climbTune, climbSwitch, NO_INPUT } from "../physics/climbscene.js";
import { modRopePoints } from "../physics/modclimb.js";
import { makeThrow, throwStep, throwTune } from "../physics/throwscene.js";
import { vectorAdd, vectorDiff, vectorMagnitude, vectorMultiply } from "../physics/vec.js";
import { makeStage } from "./stage.js";
import { makeFigure } from "./figure.js";
import { sqfPerFrame, BUDGET } from "./cost.js";
import { makeSliders, showGroups, showKeys, showReadout, say, drawChart } from "./panel.js";

const $ = (id) => document.getElementById(id);
const all = (what) => document.querySelectorAll(what);

// A change of these needs the scene built again.
const NEW_CLIMB = ["wallHeight", "ropeLength", "pointsPerMetre"];
const NEW_THROW = ["throwSpeed", "throwAngle", "throwFrom", "roofHeight", "hookMass", "ropeLength", "ropeWeight", "pointsPerMetre"];

const stage = makeStage($("stage"));
const figure = makeFigure(stage.scene);

let set = defaults();
let scene = "climb"; // climb, ground or roof
let sc;
let viewed = "free";
let paused = false;
let speed = 1;
let arrows = false;
let owed = 0; // scene time not stepped yet, s
let stepMs = 0;
let pulls = [];
let pullClock = 0;
let pressed = {};
const held = new Set();

const climbing = () => scene === "climb";

// Builds the scene from the settings; a climber keeps their height on the rope and the physics they run on.
function build(keep) {
  if (climbing()) {
    const mod = keep && sc.kind === "mod";
    sc = makeClimb(set, keep ? { above: sc.above } : {});
    if (mod) climbSwitch(sc);
  } else {
    sc = makeThrow(set, scene);
  }
  showGroups(climbing() ? ["Climber", "Wall", "Rope", "Cost"] : ["Throw", "Rope", "Cost"]);
  figure.group.visible = climbing();
  figure.reset();
  stage.setBlocks(sc.blocks);
  owed = 0;
  pulls = [];
}

function reset() {
  const mod = sc.kind === "mod";
  build(false);
  if (mod) climbSwitch(sc);
  look(viewed);
}

function look(name) {
  viewed = name;
  // Far enough to see the rope from the lip to the ground.
  if (climbing()) stage.view(name, sc.climber.pos, Math.max(set.wallHeight * (name === "free" ? 1.1 : 1.3), 9), 0.6);
  else if (scene === "roof") stage.view(name, [0, set.throwFrom * 0.3, set.roofHeight * 0.6], 12 + set.roofHeight, 5);
  else stage.view(name, [0, 7, 2.5], 19, 2);
  mark();
}

function mark() {
  for (const b of all("[data-scene]")) b.classList.toggle("on", b.dataset.scene === scene);
  for (const b of all("[data-view]")) b.classList.toggle("on", b.dataset.view === viewed);
  for (const b of all("[data-speed]")) b.classList.toggle("on", Number(b.dataset.speed) === speed);
  for (const b of all("[data-physics]")) {
    b.classList.toggle("on", b.dataset.physics === sc.kind);
    b.disabled = !climbing();
  }
  $("pause").classList.toggle("on", paused);
  $("pause").textContent = paused ? "Go on" : "Pause";
}

function setScene(name) {
  scene = name;
  build(false);
  showKeys(climbing());
  look(climbing() ? "free" : "side");
}

function setPhysics(name) {
  if (!climbing() || sc.kind === name) return;
  climbSwitch(sc);
  figure.reset();
  mark();
}

function readKeys() {
  const shift = held.has("ShiftLeft") || held.has("ShiftRight");
  return {
    ...NO_INPUT,
    up: held.has("KeyW"),
    down: held.has("KeyS") && !shift,
    slide: held.has("KeyS") && shift,
    // Facing the wall, the climber's left is +x.
    side: (held.has("KeyA") ? 1 : 0) - (held.has("KeyD") ? 1 : 0),
    run: shift,
    ...pressed,
  };
}

function oneStep() {
  const dt = 1 / set.stepRate;
  const from = performance.now();
  if (climbing()) climbStep(sc, readKeys(), dt);
  else throwStep(sc, dt);
  stepMs += (performance.now() - from - stepMs) * 0.03;
  pressed = {};
  pullClock += dt;
  if (pullClock >= 1 / 30) {
    pullClock -= 1 / 30;
    pulls.push(climbing() ? pullAtHip() : sc.rope.pull[0]);
    if (pulls.length > 300) pulls.shift();
  }
}

// The pull of the rope above the hip. The mod's rope has none of its own: it is what would hold a body on the
// path the mod moves it on.
function pullAtHip() {
  const c = sc.climber;
  if (sc.kind === "new") return c.onRope ? sc.rope.pull[sc.hip - 1] : 0;
  const r = vectorDiff(c.pos, sc.mod.top);
  const l = vectorMagnitude(r);
  if (l < sc.mod.len - 0.01) return 0;
  return set.mass * ((GRAVITY * -r[2]) / l + vectorMagnitude(c.vel) ** 2 / l);
}

const mix = (a, b, t) => vectorAdd(a, vectorMultiply(vectorDiff(b, a), t));

function draw(dt) {
  const t = paused ? 1 : Math.min(owed * set.stepRate, 1);
  if (climbing()) {
    const c = sc.climber;
    const hip = mix(c.prev, c.pos, t);
    const top = sc.kind === "mod" ? sc.mod.top : sc.top;
    if (sc.kind === "mod") {
      const pts = modRopePoints(sc);
      stage.drawRope([[pts[0], hip], [hip, ...pts.slice(2)]]);
    } else {
      const pts = sc.rope.pos.map((p, i) => (i === 0 || sc.rope.asleep ? p : mix(sc.rope.prev[i], p, t)));
      stage.drawRope(c.onRope ? [pts.slice(0, sc.hip + 1), pts.slice(sc.hip)] : [pts]);
    }
    stage.drawHook([0, 0, set.wallHeight + 0.03], [0, -1, 0.15], 1);
    figure.draw(c, hip, top, dt);
    stage.drawArrow(0, hip, vectorDiff(top, hip), arrows ? pullAtHip() : 0);
    const push = [c.side, c.legs, c.ground];
    stage.drawArrow(1, hip, push, arrows ? vectorMagnitude(push) : 0);
    stage.follow(hip);
  } else {
    const pts = sc.rope.pos.map((p, i) => (sc.rope.asleep ? p : mix(sc.rope.prev[i], p, t)));
    stage.drawRope([pts]);
    // The rope trails from the hook's foot, so the claws point away from it.
    stage.drawHook(pts[0], vectorDiff(pts[0], pts[1]), dt > 0 ? 0.25 : 0);
    stage.drawArrow(0, pts[0], [0, 0, 0], 0);
    stage.drawArrow(1, pts[0], [0, 0, 0], 0);
  }
  stage.render();
}

const degrees = (r) => `${((r * 180) / Math.PI).toFixed(1)}°`;
const newtons = (v) => `${Math.round(v)} N`;

function readout() {
  const guess = sqfPerFrame(sc.rope.work, set.stepRate);
  const cost = [
    ["One step, in this browser", `${stepMs.toFixed(2)} ms`],
    ["Points × passes × steps a second", `${sc.rope.pos.length} × ${set.passes} × ${set.stepRate}`],
    [`In SQF, a guess; ${BUDGET.toFixed(2)} ms allowed`, `${guess.toFixed(2)} ms a frame`, guess > BUDGET],
  ];
  if (!climbing()) {
    const hook = sc.rope.pos[0];
    showReadout([
      ["State", sc.rope.asleep ? "at rest" : sc.caught ? "caught at the lip" : sc.landed ? "landed" : "in flight"],
      ["Time", `${sc.time.toFixed(1)} s`],
      ["Hook from the thrower", `${Math.abs(hook[1] - sc.foot).toFixed(1)} m`],
      ["Hook over the ground", `${hook[2].toFixed(1)} m`],
      ["Hook's speed", `${vectorMagnitude(sc.rope.vel[0]).toFixed(1)} m/s`],
      ["Pull on the hook", newtons(sc.rope.pull[0])],
      ...cost,
    ]);
    drawChart(pulls, set.hookMass * GRAVITY, "the hook's weight");
    return;
  }
  const c = sc.climber;
  const top = sc.kind === "mod" ? sc.mod.top : sc.top;
  const down = top[2] - c.pos[2];
  const rows = [
    ["State", c.state.toLowerCase().replaceAll("_", " ")],
    ["Hip over the ground", `${c.pos[2].toFixed(2)} m`],
    ["Hip from the wall", `${c.pos[1].toFixed(2)} m`],
    ["Rope above the hip", c.onRope ? `${sc.above.toFixed(2)} m` : "off the rope"],
    ["Speed", `${vectorMagnitude(c.vel).toFixed(2)} m/s`],
    ["Rope's angle, out from the wall", c.onRope ? degrees(Math.atan2(c.pos[1] - top[1], down)) : "–"],
    ["Rope's angle, to the side", c.onRope ? degrees(Math.atan2(Math.abs(c.pos[0]), down)) : "–"],
    ["Pull on the rope at the hip", newtons(pullAtHip())],
  ];
  if (sc.kind === "new") {
    const weightAbove = c.onRope ? (sc.above * set.ropeWeight * GRAVITY) / 1000 : 0;
    rows.push(["Pull at the lip", newtons(sc.rope.pull[0] + weightAbove)]);
    rows.push(["Legs into the wall", newtons(c.legs)], ["Feet along the wall", newtons(Math.abs(c.side))]);
    if (c.hit > 0) rows.push(["Hit the ground at", `${c.hit.toFixed(1)} m/s`, true]);
    rows.push(...cost);
  } else {
    rows.push(["In SQF, measured (SPK-08)", "0.23 ms a frame"]);
  }
  showReadout(rows);
  drawChart(pulls, set.mass * GRAVITY, "body weight");
}

let last = performance.now();
let sinceText = 1;
function frame(now) {
  const gone = Math.min((now - last) / 1000, 0.1);
  last = now;
  if (!paused) {
    const dt = 1 / set.stepRate;
    owed += gone * speed;
    while (owed >= dt) {
      oneStep();
      owed -= dt;
    }
  }
  draw(paused ? 0 : gone * speed);
  sinceText += gone;
  if (sinceText > 0.1) {
    sinceText = 0;
    readout();
  }
  requestAnimationFrame(frame);
}

function togglePause() {
  paused = !paused;
  mark();
}

function singleStep() {
  paused = true;
  oneStep();
  draw(1 / set.stepRate);
  readout();
  mark();
}

function setSpeed(to) {
  speed = to;
  mark();
}

const showSliders = makeSliders((key, value) => {
  set = { ...set, [key]: value };
  if ((climbing() ? NEW_CLIMB : NEW_THROW).includes(key)) build(true);
  else if (climbing()) climbTune(sc, set);
  else throwTune(sc, set);
  if (["wallHeight", "roofHeight", "throwFrom"].includes(key)) look(viewed);
});

function useSettings(next) {
  set = next;
  showSliders(set);
  reset();
}

const onPress = {
  KeyX: () => (pressed.letGo = true),
  KeyG: () => (pressed.grab = true),
  KeyM: () => setPhysics(sc.kind === "mod" ? "new" : "mod"),
  KeyF: () => (arrows = !arrows),
  KeyR: reset,
  KeyP: togglePause,
  Period: singleStep,
  KeyT: () => setSpeed(speed === 1 ? 0.25 : 1),
  Digit1: () => look("side"),
  Digit2: () => look("behind"),
  Digit3: () => look("free"),
  Space: () => (climbing() ? (pressed.push = true) : build(false)),
};
addEventListener("keydown", (e) => {
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  if (e.code === "Space") e.preventDefault();
  held.add(e.code);
  if (!e.repeat) onPress[e.code]?.();
});
addEventListener("keyup", (e) => held.delete(e.code));
addEventListener("blur", () => held.clear());

for (const b of all("button")) b.addEventListener("click", () => b.blur());
for (const b of all("[data-scene]")) b.addEventListener("click", () => setScene(b.dataset.scene));
for (const b of all("[data-physics]")) b.addEventListener("click", () => setPhysics(b.dataset.physics));
for (const b of all("[data-view]")) b.addEventListener("click", () => look(b.dataset.view));
for (const b of all("[data-speed]")) b.addEventListener("click", () => setSpeed(Number(b.dataset.speed)));
$("pause").addEventListener("click", togglePause);
$("step").addEventListener("click", singleStep);
$("reset").addEventListener("click", reset);
$("defaults").addEventListener("click", () => {
  useSettings(defaults());
  say("Every setting is at its default.");
});
$("save").addEventListener("click", () => {
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([JSON.stringify(set, null, 2)], { type: "application/json" }));
  a.download = "rope-settings.json";
  a.click();
  URL.revokeObjectURL(a.href);
  say("Saved as rope-settings.json in your downloads.");
});
$("load").addEventListener("click", () => $("file").click());
$("file").addEventListener("change", async () => {
  const file = $("file").files[0];
  if (!file) return;
  try {
    useSettings(readSettings(JSON.parse(await file.text())));
    say(`Loaded ${file.name}.`);
  } catch {
    say(`${file.name} holds no settings: it is not JSON.`);
  }
  $("file").value = "";
});

showSliders(set);
setScene("climb");
requestAnimationFrame(frame);
