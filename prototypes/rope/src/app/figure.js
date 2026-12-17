// SPDX-License-Identifier: GPL-2.0-or-later
// The body round the hip: torso, head, arms and two legs that step, reach and dangle. Drawing only: it reads
// the climber and changes nothing of the physics.
import * as THREE from "three";
import { toScene } from "./stage.js";

const THIGH = 0.46;
const SHIN = 0.46;
const STEP_TIME = 0.2; // s
const STEP_AT = 0.2; // a foot this far from where it belongs takes a step, m

const V = (x, y, z) => new THREE.Vector3(x, y, z);
const UP = V(0, 1, 0);

function limb(radius, color) {
  const m = new THREE.Mesh(
    new THREE.CylinderGeometry(radius * 0.92, radius, 1, 14),
    new THREE.MeshStandardMaterial({ color, roughness: 0.85 }),
  );
  m.castShadow = true;
  return m;
}

function ball(radius, color) {
  const m = new THREE.Mesh(new THREE.SphereGeometry(radius, 18, 12), new THREE.MeshStandardMaterial({ color, roughness: 0.8 }));
  m.castShadow = true;
  return m;
}

function between(mesh, a, b) {
  const d = b.clone().sub(a);
  const l = Math.max(d.length(), 0.001);
  mesh.position.copy(a).addScaledVector(d, 0.5);
  mesh.quaternion.setFromUnitVectors(UP, d.multiplyScalar(1 / l));
  mesh.scale.set(1, l, 1);
}

// The joint between two bones from a to b, bent toward `pole`.
function joint(a, b, one, two, pole) {
  const d = b.clone().sub(a);
  const l = Math.min(Math.max(d.length(), 0.05), one + two - 0.002);
  d.normalize();
  const along = (one * one - two * two + l * l) / (2 * l);
  const off = Math.sqrt(Math.max(one * one - along * along, 0));
  const side = pole.clone().addScaledVector(d, -pole.dot(d)).normalize();
  return a.clone().addScaledVector(d, along).addScaledVector(side, off);
}

export function makeFigure(scene) {
  const group = new THREE.Group();
  const cloth = 0x56654f;
  const trousers = 0x6d6850;
  const skin = 0xb48a68;
  const torso = limb(0.17, cloth);
  const collar = ball(0.165, cloth);
  const pack = limb(0.12, 0x4d4a3c);
  const head = ball(0.12, 0x3f463c);
  const harness = ball(0.165, 0xb4480f);
  const legs = [0, 1].map(() => ({ thigh: limb(0.08, trousers), knee: ball(0.078, trousers), shin: limb(0.062, trousers), boot: limb(0.055, 0x2c2a27) }));
  const arms = [0, 1].map(() => ({ upper: limb(0.052, cloth), elbow: ball(0.05, cloth), fore: limb(0.043, skin), hand: ball(0.05, skin) }));
  group.add(torso, collar, pack, head, harness);
  for (const l of legs) group.add(l.thigh, l.knee, l.shin, l.boot);
  for (const a of arms) group.add(a.upper, a.elbow, a.fore, a.hand);
  scene.add(group);

  const feet = [0, 1].map(() => ({ at: null, from: null, t: 1, on: "" }));
  let hands = [null, null];
  let lastHip = null;
  const back = V(0, 1, 0);

  function reset() {
    for (const f of feet) f.at = null;
    hands = [null, null];
    lastHip = null;
  }

  // c: the climber; hipAt: where the hip is drawn, [x, y, z]; top: the rope's top; dt: s of scene time gone.
  function draw(c, hipAt, top, dt) {
    const hip = toScene(hipAt);
    const vel = toScene(c.vel);
    const onWall = c.onRope && c.wall >= 0 && c.wall < 1.05 && c.ground === 0;
    const onGround = !onWall && hipAt[2] < 1.03;
    const mode = onWall ? "wall" : onGround ? "ground" : "air";
    const ease = (t) => 1 - Math.exp(-dt / t);

    // The torso leans back from the wall, which is toward -z here, and along the rope in the air.
    const rope = c.onRope ? toScene(top).sub(hip).normalize() : UP.clone();
    const want = mode === "ground" ? UP.clone() : rope.clone().lerp(UP, 0.45);
    if (mode === "wall") want.add(V(0, 0, -0.42));
    if (mode === "air" && c.onRope) want.add(V(0, 0, -0.16));
    back.lerp(want.normalize(), ease(0.15)).normalize();
    const chest = hip.clone().addScaledVector(back, 0.5);
    const inward = V(0, 0, 1).addScaledVector(back, -back.z).normalize();
    between(torso, hip, chest);
    collar.position.copy(chest);
    between(pack, hip.clone().addScaledVector(back, 0.16).addScaledVector(inward, -0.2), hip.clone().addScaledVector(back, 0.52).addScaledVector(inward, -0.2));
    head.position.copy(hip).addScaledVector(back, 0.8).addScaledVector(inward, 0.04);
    harness.position.copy(hip);

    feet.forEach((f, i) => {
      const side = i === 0 ? -1 : 1;
      let at;
      if (mode === "wall") {
        const lead = V(vel.x, vel.y, 0).clampLength(0, 1.6).multiplyScalar(0.14);
        const low = Math.sqrt(Math.max(0.86 * 0.86 - c.wall * c.wall, 0.0025));
        at = V(hip.x + side * 0.15, hip.y - Math.min(low, 0.42), hip.z + c.wall - 0.06).add(lead);
      } else if (mode === "ground") {
        at = V(hip.x + side * 0.12, 0.06, hip.z).add(V(vel.x, 0, vel.z).clampLength(0, 1.6).multiplyScalar(0.14));
      } else {
        // In the air they hang and trail, and reach for the wall on the way back to it.
        const reach = c.onRope && vel.z > 0.3 && hipAt[1] < 2.4 ? Math.min(vel.z, 1.5) / 1.5 : 0;
        at = hip.clone().add(V(side * 0.11, -0.84 + 0.45 * reach, 0.16 + 0.6 * reach)).addScaledVector(vel, -0.05 * (1 - reach));
      }
      if (f.at === null) {
        f.at = at.clone();
        f.on = mode;
        f.t = 1;
      }
      if (mode === "air") {
        // A hanging foot goes with the body and eases to its place.
        if (lastHip) f.at.add(hip.clone().sub(lastHip).multiplyScalar(0.85));
        f.at.lerp(at, ease(0.1));
        f.t = 1;
      } else {
        const other = feet[1 - i];
        if (f.on !== mode) {
          f.from = f.at.clone();
          f.t = 0.4;
        } else if (f.t >= 1 && other.t >= 0.6 && f.at.distanceTo(at) > STEP_AT) {
          f.from = f.at.clone();
          f.t = 0;
        }
        if (f.t < 1) {
          f.t = Math.min(f.t + dt / STEP_TIME, 1);
          f.at.lerpVectors(f.from, at, f.t);
          const lift = 0.09 * Math.sin(Math.PI * f.t);
          f.at.add(mode === "wall" ? V(0, 0, -lift) : V(0, lift, 0));
        }
      }
      f.on = mode;
      // A leg is only so long: a foot left behind is dragged along.
      const hipJoint = hip.clone().add(V(side * 0.1, -0.03, 0));
      const leg = f.at.clone().sub(hipJoint);
      if (leg.length() > THIGH + SHIN - 0.01) f.at.copy(hipJoint).add(leg.setLength(THIGH + SHIN - 0.01));
      const pole = mode === "wall" ? V(side * 0.25, 1, -0.2) : V(side * 0.1, 0.2, 1);
      const knee = joint(hipJoint, f.at, THIGH, SHIN, pole);
      const toe = mode === "wall" ? V(0, 0.17, 0.01) : mode === "ground" ? V(0, 0, 0.17) : V(0, -0.07, 0.14);
      between(legs[i].thigh, hipJoint, knee);
      legs[i].knee.position.copy(knee);
      between(legs[i].shin, knee, f.at);
      between(legs[i].boot, f.at.clone().addScaledVector(toe, -0.35), f.at.clone().add(toe));
    });

    // One hand reaches up the rope and pulls it down to the hip, the other keeps the rope below the hip.
    arms.forEach((arm, i) => {
      const side = i === 0 ? -1 : 1;
      const shoulder = chest.clone().add(V(side * 0.19, 0, 0));
      let at;
      if (!c.onRope) at = shoulder.clone().add(V(side * 0.12, -0.5, 0.08));
      else if (i === 0) at = hip.clone().addScaledVector(rope, 0.66 - 0.3 * c.phase);
      else at = hip.clone().add(V(side * 0.14, -0.1, 0.12));
      if (hands[i] === null) hands[i] = at.clone();
      if (lastHip) hands[i].add(hip.clone().sub(lastHip));
      hands[i].lerp(at, ease(0.06));
      const elbow = joint(shoulder, hands[i], 0.3, 0.29, V(side, -0.6, -0.2));
      between(arm.upper, shoulder, elbow);
      arm.elbow.position.copy(elbow);
      between(arm.fore, elbow, hands[i]);
      arm.hand.position.copy(hands[i]);
    });
    lastHip = hip;
  }

  return { group, draw, reset };
}
