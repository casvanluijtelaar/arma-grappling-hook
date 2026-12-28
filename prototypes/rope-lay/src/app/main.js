// SPDX-License-Identifier: GPL-2.0-or-later
// Draws the scene, takes a drag as a throw, and plays the flight, the rays and the rope back, which is only a replay:
// the trace has run whole, at once, before the rays appear. Then the keys walk the player and climb them on the rope.
import * as THREE from "three";
import { Line2 } from "three/addons/lines/Line2.js";
import { LineGeometry } from "three/addons/lines/LineGeometry.js";
import { LineMaterial } from "three/addons/lines/LineMaterial.js";
import { world, solids, WIDTH } from "../trace/scene.js";
import { insideSolid, raycast } from "../trace/world.js";
import { flyHook } from "../trace/flight.js";
import { layRope, findClips, DEFAULTS } from "../trace/trace.js";
import { randomThrows, bench } from "../trace/bench.js";
import { CLIMB_DEFAULTS, partsOf, makePlayer, wayOn, getOn, climbOver, letGo, stepPlayer, heldRope } from "../climb/climb.js";
import { makeFigure } from "./figure.js";

const $ = (id) => document.getElementById(id);
const FILL = { ground: 0xe9e6df, wall: 0xdfe3e6, building: 0xf3f4f5, rock: 0xd9d4cb, thin: 0x8a949c };
const RAY = { down: 0xd8352a, link: 0x2f6fd0, refine: 0x9a3fc4, catch: 0x12877f };
const ROPE = 0xe0a100, CLIMB = 0x1f8a4c, INK = 0x1d2329;
const MAX_SPEED = 45;

// Settings: [key, name, min, max, step, unit]. The first group are the trace's own.
const SLIDERS = [
  ["spacing", "Between rays down", 0.05, 1, 0.05, "m"],
  ["jump", "Height that is an edge", 0.1, 1, 0.05, "m"],
  ["edge", "Edge accuracy", 0.005, 0.1, 0.005, "m"],
  ["tolerance", "Simplifying tolerance", 0.01, 0.3, 0.01, "m"],
  ["standDepth", "Depth to stand on", 0.1, 2, 0.1, "m"],
  ["bridge", "Dip pulled straight across", 0, 2, 0.1, "m"],
  ["ropeLength", "Rope length", 5, 60, 1, "m"],
  ["catchHeight", "Catches a lip this far above", 0.3, 2, 0.1, "m"],
  ["catchDepth", "Catches a lip this far back", 0.5, 10, 0.5, "m"],
  ["drop", "Drop an edge needs", 0.5, 5, 0.5, "m"],
  ["power", "Throw speed per metre dragged", 0.5, 5, 0.1, "m/s"],
  ["raysPerFrame", "Rays a frame", 1, 100, 1, ""],
  ["rayMs", "Cost of a ray in Arma (a guess)", 0.01, 0.2, 0.01, "ms"],
];
// The climber's own, which leave the rope as it lies.
const CLIMB_SLIDERS = [
  ["climbUp", "Climb up", 0.05, 3, 0.05, "m/s"],
  ["climbDown", "Climb down", 0.05, 3, 0.05, "m/s"],
  ["slide", "Slide", 0.5, 6, 0.1, "m/s"],
  ["walk", "Walk", 1, 6, 0.1, "m/s"],
];
const CHECKS = [
  ["hookEdges", "Hook catches on near edges"],
  ["link", "Rays between hits (thin walls)"],
  ["refine", "Halve the gap at edges"],
];
const START = { ...DEFAULTS, ...CLIMB_DEFAULTS, power: 2, raysPerFrame: 15, rayMs: 0.04 };
const settings = { ...START };

// ---- The stage

const renderer = new THREE.WebGLRenderer({ canvas: $("stage"), antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.setClearColor(0xffffff);
const scene = new THREE.Scene();
const camera = new THREE.OrthographicCamera(-1, 1, 1, -1, -10, 10);
const view = { x: 0, y: 0, width: 1 };
const look = (x, width) => Object.assign(view, { x, width, y: ((width * $("stage").clientHeight) / $("stage").clientWidth) * 0.32 });
const fat = [];
const fatLine = (color, width, options = {}) => {
  const material = new LineMaterial({ color, linewidth: width, ...options });
  fat.push(material);
  return material;
};
const materials = {
  outline: fatLine(INK, 1.6),
  arc: fatLine(ROPE, 1.8, { dashed: true, dashSize: 0.5, gapSize: 0.35 }),
  aim: fatLine(INK, 2),
  rope: fatLine(ROPE, 5),
  climb: fatLine(CLIMB, 6),
  hook: fatLine(INK, 3.5),
  body: fatLine(0x2b4a78, 0.15, { worldUnits: true }),
  bodyBack: fatLine(0x6f87ab, 0.13, { worldUnits: true }),
};
let dirty = true;

function place() {
  const w = $("stage").clientWidth, h = $("stage").clientHeight;
  renderer.setSize(w, h, false);
  const half = view.width / 2, tall = (half * h) / w;
  Object.assign(camera, { left: view.x - half, right: view.x + half, top: view.y + tall, bottom: view.y - tall });
  camera.updateProjectionMatrix();
  for (const m of fat) m.resolution.set(w, h);
  dirty = true;
}

const pathLine = (points, material, z) => {
  const geometry = new LineGeometry();
  geometry.setPositions(points.flatMap((p) => [p.x, p.y, z]));
  const line = new Line2(geometry, material);
  if (material.dashed) line.computeLineDistances();
  return line;
};

for (const { kind, points } of solids) {
  const mesh = new THREE.Mesh(
    new THREE.ShapeGeometry(new THREE.Shape(points.map(([x, y]) => new THREE.Vector2(x, y)))),
    new THREE.MeshBasicMaterial({ color: FILL[kind], side: THREE.DoubleSide }),
  );
  scene.add(mesh);
  scene.add(pathLine([...points, points[0]].map(([x, y]) => ({ x, y })), materials.outline, 0.1));
}

// What one throw draws, thrown away with the next.
const layers = { arc: new THREE.Group(), rays: new THREE.Group(), rope: new THREE.Group(), aim: new THREE.Group(), held: new THREE.Group(), body: new THREE.Group() };
Object.values(layers).forEach((g) => scene.add(g));
function clear(group) {
  for (const child of [...group.children]) { child.geometry.dispose(); group.remove(child); }
  dirty = true;
}
const dot = (x, y, r, color, z = 0.6) => {
  const mesh = new THREE.Mesh(new THREE.CircleGeometry(r, 20), new THREE.MeshBasicMaterial({ color }));
  mesh.position.set(x, y, z);
  return mesh;
};
const pixel = () => view.width / $("stage").clientWidth;

// ---- One throw

const HAND = 1.6; // above the feet, where a throw leaves
let player = makePlayer(20, 0), parts = [];
const figure = makeFigure();

// The player on whatever is under this point.
function stand(x, y) {
  const facing = player.facing;
  player = Object.assign(makePlayer(x, raycast(world, x, y, x, y - 500)?.y ?? 0), { facing });
  figure.reset();
}

let current = null; // { from, velocity, path, result, clips, micros }
let play = null; // { phase: "fly" | "rays", at }

function trace() {
  const t = current;
  t.result = layRope(world, t.path, settings);
  t.clips = findClips(world, t.result.rope);
  const times = [];
  for (let i = 0; i < 25; i++) {
    const before = performance.now();
    for (let k = 0; k < 4; k++) layRope(world, t.path, settings);
    times.push((performance.now() - before) / 4);
  }
  t.micros = times.sort((a, b) => a - b)[12] * 1000;
}

function throwHook(from, velocity, instant = false) {
  if (insideSolid(world, from.x, from.y)) { $("hint").textContent = "That is inside something. Drag from open air."; return; }
  current = { from, velocity, path: flyHook(world, from, velocity) };
  if (Math.hypot(player.x - from.x, player.y + HAND - from.y) > 0.01 || player.state !== "foot") stand(from.x, from.y);
  player.facing = velocity.x < 0 ? -1 : 1;
  parts = [];
  trace();
  Object.values(layers).forEach(clear);
  location.hash = [from.x, from.y, velocity.x, velocity.y].map((v) => v.toFixed(3)).join(",");
  play = instant ? null : { phase: "fly", at: 0 };
  if (instant) { drawArc(current.result.flown); drawRays(Infinity); drawRope(); }
  readout();
}

function drawArc(count) {
  clear(layers.arc);
  const points = current.path.slice(0, Math.min(current.result.flown, Math.max(2, count)));
  layers.arc.add(pathLine(points.filter((_, i) => i % 3 === 0 || i === points.length - 1), materials.arc, 0.3));
  const end = points[points.length - 1];
  layers.arc.add(dot(end.x, end.y, 5 * pixel(), INK));
}

function drawRays(count) {
  clear(layers.rays);
  const rays = current.result.rays.slice(0, count);
  const positions = [], colors = [], color = new THREE.Color();
  for (const r of rays) {
    color.set(RAY[r.kind]);
    positions.push(r.ax, r.ay, 0.2, r.bx, r.by, 0.2);
    colors.push(color.r, color.g, color.b, color.r, color.g, color.b);
  }
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute("position", new THREE.Float32BufferAttribute(positions, 3));
  geometry.setAttribute("color", new THREE.Float32BufferAttribute(colors, 3));
  layers.rays.add(new THREE.LineSegments(geometry, new THREE.LineBasicMaterial({ vertexColors: true, transparent: true, opacity: 0.6 })));
}

function drawRope() {
  clear(layers.rope);
  const { rope, climbs, spare, caught, dir } = current.result;
  if (!parts.length) parts = partsOf(world, current.result);
  // The part somebody is on is drawn through them, by drawHeld.
  const held = player.part ?? { first: Infinity, last: 0 };
  for (const piece of player.part ? [rope.slice(0, held.first + 1), rope.slice(held.last)] : [rope]) {
    if (piece.length > 1) layers.rope.add(pathLine(piece, materials.rope, 0.4));
  }
  for (const [a, b] of climbs) if (a !== held.first) layers.rope.add(pathLine(rope.slice(a, b + 1), materials.climb, 0.5));
  for (const p of rope) layers.rope.add(dot(p.x, p.y, 3.5 * pixel(), INK));
  if (caught) {
    // The hook over the lip: its shank on the rope's side, its prong over the top. Drawn at a size that shows.
    const r = Math.max(0.22, 9 * pixel()), { x, y } = rope[0];
    const prong = Array.from({ length: 13 }, (_, i) => {
      const a = Math.PI * (1 - i / 12);
      return { x: x + dir * (r * 0.6 + Math.cos(a) * r), y: y + Math.sin(a) * r };
    });
    layers.rope.add(pathLine([{ x: prong[0].x, y: y - r }, ...prong], materials.hook, 0.9));
  }
  if (spare > 0.5) {
    // The rest of the rope as a coil, its size a sign and not a measure.
    const end = rope[rope.length - 1], size = 0.25 + Math.min(spare, 30) * 0.015;
    const coil = Array.from({ length: 61 }, (_, i) => {
      const a = (i / 60) * Math.PI * 6, r = size * (1 - i / 150);
      return { x: end.x + Math.cos(a) * r, y: end.y + 0.1 + (Math.sin(a) + 1) * r * 0.3 };
    });
    layers.rope.add(pathLine(coil, materials.rope, 0.4));
  }
  for (const c of current.clips) layers.rope.add(dot(c.x, c.y, 8 * pixel(), 0xd8352a, 0.7));
}

let drawnPart = null;
function drawPlayer(dt) {
  if (player.part !== drawnPart) {
    drawnPart = player.part;
    if (current && !play) drawRope();
  }
  clear(layers.held);
  if (player.part) layers.held.add(pathLine(player.state === "rope" ? heldRope(player) : player.part.points, materials.climb, 0.5));
  clear(layers.body);
  const { back, front, head, settled } = figure.lines(world, player, dt);
  for (const line of back) layers.body.add(pathLine(line, materials.bodyBack, 0.62));
  for (const line of front) layers.body.add(pathLine(line, materials.body, 0.66));
  headMesh.position.set(head.x, head.y, 0.67);
  return settled;
}
const headMesh = dot(0, 0, 0.13, 0x2b4a78);
scene.add(headMesh);

function redraw() {
  if (!current || play) return;
  drawArc(current.result.flown); drawRays(Infinity); drawRope();
}

function readout() {
  if (!current) { $("readout").innerHTML = "<span>No throw yet</span><b></b>"; return; }
  const { result, velocity, clips, micros } = current;
  const hook = result.caught ? "caught on an edge" : "lies where it stopped";
  const count = (kind) => result.rays.filter((r) => r.kind === kind).length;
  const total = result.rays.length, ms = total * settings.rayMs, frames = Math.ceil(total / settings.raysPerFrame);
  const used = settings.ropeLength - result.spare;
  const rows = [
    ["Throw", `${Math.hypot(velocity.x, velocity.y).toFixed(1)} m/s`],
    ["Hook", hook],
    ["Rays", total, "main"],
    ["down (red)", count("down"), "sub"],
    ["between hits (blue)", count("link"), "sub"],
    ["at edges (purple)", count("refine"), "sub"],
    ["above a hit wall (green)", count("catch"), "sub"],
    null,
    ["In Arma, once per throw", `about ${ms.toFixed(1)} ms`],
    [`spread over ${frames} frame${frames === 1 ? "" : "s"}`, `${(ms / frames).toFixed(2)} ms each`, "sub"],
    ["Here in the browser", `${(micros / 1000).toFixed(2)} ms`],
    null,
    ["Rope laid", `${used.toFixed(1)} m of ${settings.ropeLength} m`, "rope"],
    ["Parts to climb", result.climbs.length, "climb"],
    ["Player", doing(), "climb"],
    ["Points sent to players", result.rope.length],
    ["Runs through something", clips.length ? `${clips.length} place${clips.length === 1 ? "" : "s"}` : "no", clips.length ? "bad" : ""],
  ];
  $("readout").innerHTML = rows.map((r) => (r ? `<span class="${r[2] ?? ""}">${r[0]}</span><b class="${r[2] ?? ""}">${r[1]}</b>` : "<hr>")).join("");
}

// ---- The player

const keys = new Set();
const KEYS = { KeyW: "up", KeyS: "down", KeyA: "left", KeyD: "right" };
const doing = () => {
  if (player.state === "move") return player.move.to === "rope" ? "getting on" : "climbing over";
  if (player.state === "foot") return "on foot";
  if (player.state === "fall") return "falling";
  if (player.atTop) return "at the edge";
  if (player.atEnd) return "at the rope's end";
  return { up: "climbing up", down: "climbing down", slide: "sliding" }[player.moving] ?? "holding on";
};
function choices() {
  if (player.state === "rope") {
    if (player.blocked) return `${player.blocked} S down, X let go`;
    if (player.atTop) return "E climb over, S down, X let go";
    if (player.atEnd) return "The rope ends here. W up, X let go";
    return "W up, S down, Shift+S slide, X let go";
  }
  const way = !play && wayOn(world, parts, player);
  return way ? (way.from === "top" ? "E get on the rope and go down" : "E get on the rope") : "";
}
function act() {
  if (player.state === "rope") climbOver(world, player);
  else if (!play) getOn(world, parts, player);
}

let shown = "", told = "", late = 0, still = "", settled = false;
function movePlayer(dt) {
  const input = { slide: keys.has("down") && keys.has("shift") };
  for (const key of ["up", "down", "left", "right"]) input[key] = keys.has(key);
  for (late += dt; late >= 1 / 120; late -= 1 / 120) stepPlayer(world, player, input, settings, 1 / 120);
  const is = [player.hip.x, player.hip.y, player.state, player.moving, player.facing].join();
  if (is !== still) { still = is; settled = false; follow(); }
  if (!settled) settled = drawPlayer(dt);
  const now = doing();
  if (now !== told) { told = now; readout(); }
  const text = choices(), px = pixel(), prompt = $("prompt");
  if (text !== shown) { shown = text; prompt.textContent = text; prompt.hidden = !text; }
  if (!text) return;
  // On the rope to the open side, clear of the rope above; over the head on foot, or without room at the side.
  const wide = prompt.offsetWidth, tall = prompt.offsetHeight, most = stage.clientWidth - wide - 4;
  const x = (player.hip.x - camera.left) / px, y = (camera.top - player.hip.y) / px;
  let out = player.part?.out ?? 0;
  let left = x + (out * 0.8) / px - (wide * (1 - out)) / 2;
  if (left < 4 || left > most) { out = 0; left = Math.min(Math.max(x - wide / 2, 4), most); }
  const top = out ? y - 0.3 / px - tall / 2 : Math.max(4, y - 1.1 / px - tall);
  prompt.style.transform = `translate(${Math.round(left)}px, ${Math.round(top)}px)`;
}
// Moves the view along when the player nears its edge.
function follow() {
  const w = (camera.right - camera.left) * 0.4, h = (camera.top - camera.bottom) * 0.36;
  const x = Math.min(Math.max(view.x, player.hip.x - w), player.hip.x + w);
  const y = Math.min(Math.max(view.y, player.hip.y - h), player.hip.y + h);
  if (x !== view.x || y !== view.y) { Object.assign(view, { x, y }); place(); }
}

// ---- The mouse

let drag = null;
const at = (e) => ({
  x: camera.left + (e.clientX / $("stage").clientWidth) * (camera.right - camera.left),
  y: camera.top - (e.clientY / $("stage").clientHeight) * (camera.top - camera.bottom),
});
const velocityOf = (from, to) => {
  let x = (to.x - from.x) * settings.power, y = (to.y - from.y) * settings.power;
  const speed = Math.hypot(x, y), k = speed > MAX_SPEED ? MAX_SPEED / speed : 1;
  return { x: x * k, y: y * k };
};
const stage = $("stage");
stage.addEventListener("contextmenu", (e) => e.preventDefault());
stage.addEventListener("pointerdown", (e) => {
  stage.setPointerCapture(e.pointerId);
  const p = at(e), near = Math.abs(p.x - player.x) < 0.8 && Math.abs(p.y - player.hip.y) < 1.3;
  const from = near ? { x: player.x, y: player.y + HAND } : p;
  drag = e.button === 0 ? { throwing: true, from } : { throwing: false, x: e.clientX, y: e.clientY };
});
stage.addEventListener("pointermove", (e) => {
  if (!drag) return;
  if (!drag.throwing) {
    view.x -= (e.clientX - drag.x) * pixel();
    view.y += (e.clientY - drag.y) * pixel();
    Object.assign(drag, { x: e.clientX, y: e.clientY });
    place();
    return;
  }
  const to = at(e), v = velocityOf(drag.from, to);
  clear(layers.aim);
  const angle = Math.atan2(to.y - drag.from.y, to.x - drag.from.x), head = 12 * pixel();
  const barb = (turn) => ({ x: to.x - Math.cos(angle + turn) * head, y: to.y - Math.sin(angle + turn) * head });
  layers.aim.add(pathLine([drag.from, to, barb(0.45), to, barb(-0.45)], materials.aim, 0.8));
  $("hint").textContent = `${Math.hypot(v.x, v.y).toFixed(1)} m/s at ${Math.round((Math.atan2(v.y, Math.abs(v.x)) * 180) / Math.PI)}°. Esc cancels.`;
});
stage.addEventListener("pointerup", (e) => {
  const was = drag;
  drag = null;
  clear(layers.aim);
  if (!was?.throwing) return;
  $("hint").textContent = "Drag from the player to throw, or from anywhere to throw from there. A, D walk.";
  const v = velocityOf(was.from, at(e));
  if (Math.hypot(v.x, v.y) > 1) throwHook(was.from, v);
});
stage.addEventListener("wheel", (e) => {
  e.preventDefault();
  const before = at(e), k = Math.exp(e.deltaY * 0.0012);
  view.width = Math.min(200, Math.max(3, view.width * k));
  place();
  const after = at(e);
  view.x += before.x - after.x;
  view.y += before.y - after.y;
  place();
  redraw();
}, { passive: false });
addEventListener("keydown", (e) => {
  if (e.key === "Escape" && drag) { drag = null; clear(layers.aim); }
  if (e.code === "Space" && e.target === document.body) { e.preventDefault(); again(); }
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  if (e.key === "Shift") keys.add("shift");
  if (KEYS[e.code]) keys.add(KEYS[e.code]);
  if (e.repeat) return;
  if (e.code === "KeyE") act();
  if (e.code === "KeyX") letGo(player);
});
addEventListener("keyup", (e) => {
  if (e.key === "Shift") keys.delete("shift");
  keys.delete(KEYS[e.code]);
});
addEventListener("blur", () => keys.clear());
addEventListener("resize", () => { place(); redraw(); });

// ---- The panels

const again = () => current && throwHook(current.from, current.velocity);
$("again").onclick = again;
for (const [id, act] of [["show-rays", (on) => { layers.rays.visible = on; dirty = true; }], ["slow", () => {}]]) {
  $(id).onclick = () => {
    const on = $(id).getAttribute("aria-pressed") !== "true";
    $(id).setAttribute("aria-pressed", on);
    act(on);
  };
}
for (const [name, x, width] of [["Walls", 14, 38], ["Balconies", 38, 54], ["Roof and tower", 82, 46], ["Rocks", 116, 50], ["Everything", WIDTH / 2, 145]]) {
  const button = document.createElement("button");
  button.textContent = name;
  button.onclick = () => { look(x, width); place(); redraw(); };
  $("places").append(button);
}

function changed() {
  // The rope is laid again, so whoever is on it comes off.
  if (current) { letGo(player); parts = []; trace(); play = null; redraw(); }
  readout();
}
function panel() {
  const slider = (change) => ([key, name, min, max, step, unit]) => {
    const label = document.createElement("label"), out = document.createElement("output");
    const input = Object.assign(document.createElement("input"), { type: "range", min, max, step, value: settings[key] });
    const show = () => { out.textContent = `${settings[key]} ${unit}`; };
    input.oninput = () => { settings[key] = Number(input.value); show(); change(); };
    show();
    label.append(name, out, input);
    return label;
  };
  $("sliders").replaceChildren(
    ...CLIMB_SLIDERS.map(slider(() => {})),
    document.createElement("hr"),
    ...CHECKS.map(([key, name]) => {
      const label = document.createElement("label");
      const input = Object.assign(document.createElement("input"), { type: "checkbox", checked: settings[key] });
      input.oninput = () => { settings[key] = input.checked; changed(); };
      label.append(name, input);
      return label;
    }),
    ...SLIDERS.map(slider(changed)),
  );
}
$("defaults").onclick = () => { Object.assign(settings, START); panel(); changed(); };

$("bench").onclick = async () => {
  const button = $("bench");
  button.disabled = true;
  const flights = randomThrows(world, 300);
  const ways = [
    ["0.25 m, down only", { spacing: 0.25, link: false, refine: false }],
    ["0.5 m", { spacing: 0.5, link: true, refine: true }],
    ["0.25 m", { spacing: 0.25, link: true, refine: true }],
    ["0.1 m", { spacing: 0.1, link: true, refine: true }],
    ["As set above", {}],
  ];
  const rows = [];
  for (const [name, options] of ways) {
    button.textContent = `Running ${rows.length + 1} of ${ways.length}`;
    await new Promise((done) => setTimeout(done, 20));
    const r = bench(world, flights, { ...settings, ...options });
    rows.push(`<tr><td>${name}</td><td>${Math.round(r.mean)}</td><td>${r.max}</td><td>${(r.mean * settings.rayMs).toFixed(1)} ms</td><td>${r.through}</td></tr>`);
    $("table").innerHTML = `<table><tr><th>Way</th><th>Mean rays</th><th>Most</th><th>Mean in Arma</th><th>Wrong ropes</th></tr>${rows.join("")}</table>`;
  }
  button.textContent = "Compare 300 throws";
  button.disabled = false;
};

// ---- The clock

let last = performance.now(), owed = 0;
function frame(now) {
  const dt = Math.min(0.1, (now - last) / 1000);
  last = now;
  if (play?.phase === "fly") {
    play.at += dt * 120 * 1.5;
    drawArc(Math.floor(play.at));
    if (play.at >= current.result.flown) { play = { phase: "rays", at: 0 }; owed = 0; }
  } else if (play?.phase === "rays") {
    const slow = $("slow").getAttribute("aria-pressed") === "true";
    owed += dt * 60;
    const frames = Math.floor(owed);
    owed -= frames;
    play.at += frames * (slow ? 0.5 : settings.raysPerFrame);
    drawRays(Math.floor(play.at));
    if (play.at >= current.result.rays.length) { play = null; drawRays(Infinity); drawRope(); }
  }
  movePlayer(dt);
  if (dirty) { renderer.render(scene, camera); dirty = false; }
  requestAnimationFrame(frame);
}

panel();
look(30, 64);
place();
const saved = location.hash.slice(1).split(",").map(Number);
if (saved.length === 4 && saved.every(Number.isFinite)) throwHook({ x: saved[0], y: saved[1] }, { x: saved[2], y: saved[3] }, true);
else stand(20, 1);
readout();
requestAnimationFrame(frame);
