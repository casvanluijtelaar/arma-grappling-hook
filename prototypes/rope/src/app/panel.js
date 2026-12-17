// SPDX-License-Identifier: GPL-2.0-or-later
// The sliders, the keys, the readout and the chart of the pull on the rope.
import { SETTINGS } from "../physics/settings.js";

const $ = (id) => document.getElementById(id);

const CLIMB_KEYS = [
  ["W  S", "climb up, down"],
  ["Shift+S", "slide"],
  ["A  D", "walk the wall left, right"],
  ["Shift+A/D", "run along it"],
  ["Space", "push off; with A or D, to that side"],
  ["X", "let go"],
  ["G", "take the rope again, beside it"],
  ["M", "new physics, or as the mod is now"],
  ["F", "arrows for the forces"],
];
const THROW_KEYS = [["Space", "throw again"]];
const ALL_KEYS = [
  ["1 2 3", "side, behind, free view"],
  ["P  .", "pause, one step"],
  ["T", "slow motion"],
  ["R", "reset"],
  ["Mouse", "drag to turn, wheel to zoom"],
];

function element(tag, text) {
  const e = document.createElement(tag);
  e.textContent = text;
  return e;
}

export function showKeys(climbing) {
  const rows = [...(climbing ? CLIMB_KEYS : THROW_KEYS), ...ALL_KEYS];
  $("keys").replaceChildren(...rows.flatMap(([key, what]) => [element("kbd", key), element("span", what)]));
}

// onChange(key, value) is called with each move of a slider. Returns show(settings), which sets them all.
export function makeSliders(onChange) {
  const rows = {};
  const all = [];
  let group = "";
  for (const [key, name, unit, min, max, step, , of, basis] of SETTINGS) {
    if (of !== group) {
      group = of;
      const head = element("h2", of);
      head.dataset.group = of;
      all.push(head);
    }
    const label = document.createElement("label");
    label.dataset.group = of;
    const value = document.createElement("output");
    const input = document.createElement("input");
    Object.assign(input, { type: "range", min, max, step, name: key });
    label.append(element("span", name), value, input);
    if (basis) label.append(element("small", basis));
    const places = (String(step).split(".")[1] ?? "").length;
    const write = (v) => {
      value.textContent = `${v.toFixed(places)} ${unit}`;
    };
    input.addEventListener("input", () => {
      write(Number(input.value));
      onChange(key, Number(input.value));
    });
    // The keys move the climber again as soon as a slider is let go.
    input.addEventListener("change", () => input.blur());
    rows[key] = { input, write };
    all.push(label);
  }
  $("sliders").replaceChildren(...all);
  return (settings) => {
    for (const key of Object.keys(rows)) {
      rows[key].input.value = settings[key];
      rows[key].write(settings[key]);
    }
  };
}

export function showGroups(names) {
  for (const e of $("sliders").children) e.hidden = !names.includes(e.dataset.group);
}

// rows: [name, value, whether it is over a limit].
export function showReadout(rows) {
  const box = $("readout");
  if (box.children.length !== rows.length * 2) {
    box.replaceChildren(...rows.flatMap(() => [element("span", ""), element("span", "")]));
  }
  rows.forEach(([name, value, over], i) => {
    box.children[2 * i].textContent = name;
    box.children[2 * i + 1].textContent = value;
    box.children[2 * i + 1].className = over ? "over" : "";
  });
}

export function say(text) {
  $("message").textContent = text;
}

// The pull on the rope over the last 10 s, with a steady line to read it against.
export function drawChart(values, line, lineName) {
  const g = $("chart").getContext("2d");
  const { width, height } = g.canvas;
  g.clearRect(0, 0, width, height);
  const most = Math.max(line * 2, ...values) * 1.05;
  const y = (v) => height - 3 - (v / most) * (height - 34);
  g.strokeStyle = "#9aa3ab";
  g.lineWidth = 2;
  g.setLineDash([6, 6]);
  g.beginPath();
  g.moveTo(0, y(line));
  g.lineTo(width, y(line));
  g.stroke();
  g.setLineDash([]);
  g.strokeStyle = "#b4480f";
  g.lineWidth = 3;
  g.beginPath();
  values.forEach((v, i) => g.lineTo((i / 299) * width, y(v)));
  g.stroke();
  g.fillStyle = "#55606b";
  g.font = "22px 'Segoe UI', sans-serif";
  g.fillText(`Pull, last 10 s. Most ${Math.round(Math.max(0, ...values))} N; dashed: ${lineName}`, 0, 20);
}
