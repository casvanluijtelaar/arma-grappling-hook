// SPDX-License-Identifier: GPL-2.0-or-later
// What is drawn: the wall, the ground, the rope, the hook, the arrows and the camera. The physics has z up
// and the wall's face looking along +y; the scene has y up, so [x, y, z] is drawn at (x, z, -y).
import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";

const ROPE_DRAWN = 0.017; // the rope is drawn a little thicker than its 5.5 mm, to be seen from afar, m
const NEWTONS_PER_METRE = 600; // of an arrow

export const toScene = (p) => new THREE.Vector3(p[0], p[2], -p[1]);

// One square metre of a surface, with a line round it, so heights can be read off the wall.
function squareMetre(base, line, blocks) {
  const c = document.createElement("canvas");
  c.width = 256;
  c.height = 256;
  const g = c.getContext("2d");
  g.fillStyle = base;
  g.fillRect(0, 0, 256, 256);
  if (blocks) {
    g.strokeStyle = "rgba(60, 50, 40, 0.16)";
    g.lineWidth = 2;
    for (let row = 0; row < 4; row++) {
      for (let x = row % 2 ? -64 : 0; x < 256; x += 128) g.strokeRect(x, row * 64, 128, 64);
    }
  }
  g.strokeStyle = line;
  g.lineWidth = 4;
  g.strokeRect(0, 0, 256, 256);
  const t = new THREE.CanvasTexture(c);
  t.wrapS = THREE.RepeatWrapping;
  t.wrapT = THREE.RepeatWrapping;
  t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = 8;
  return t;
}

export function makeStage(canvas) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  renderer.shadowMap.enabled = true;
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0xcfd9e0);
  scene.fog = new THREE.Fog(0xcfd9e0, 45, 110);
  scene.add(new THREE.HemisphereLight(0xe8f0f6, 0x8a7f6c, 1.7));
  const sun = new THREE.DirectionalLight(0xfff1dc, 2.3);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  sun.shadow.bias = -0.0006;
  sun.shadow.normalBias = 0.02;
  Object.assign(sun.shadow.camera, { left: -20, right: 20, top: 20, bottom: -20, far: 70 });
  scene.add(sun, sun.target);

  const groundMap = squareMetre("#a9a591", "rgba(70, 70, 55, 0.35)", false);
  groundMap.repeat.set(160, 160);
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(160, 160), new THREE.MeshStandardMaterial({ map: groundMap, roughness: 1 }));
  ground.rotation.x = -Math.PI / 2;
  ground.receiveShadow = true;
  scene.add(ground);

  const camera = new THREE.PerspectiveCamera(45, 1, 0.05, 300);
  const orbit = new OrbitControls(camera, canvas);
  orbit.enableDamping = true;
  orbit.maxPolarAngle = Math.PI * 0.52;
  orbit.maxDistance = 60;

  let walls = [];
  function setBlocks(blocks) {
    for (const w of walls) {
      scene.remove(w);
      w.geometry.dispose();
      for (const m of w.material) {
        m.map.dispose();
        m.dispose();
      }
    }
    walls = blocks.map((b) => {
      const [w, h, d] = [b[1] - b[0], b[5] - b[4], b[3] - b[2]];
      const face = (across, up, color) => {
        const map = squareMetre(color, "rgba(60, 45, 35, 0.4)", true);
        map.repeat.set(across, up);
        return new THREE.MeshStandardMaterial({ map, roughness: 0.95 });
      };
      const skins = [face(d, h, "#b7a794"), face(d, h, "#b7a794"), face(w, d, "#8f8c86"), face(w, d, "#8f8c86"), face(w, h, "#c3b29c"), face(w, h, "#c3b29c")];
      const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), skins);
      mesh.position.set((b[0] + b[1]) / 2, (b[4] + b[5]) / 2, -(b[2] + b[3]) / 2);
      mesh.castShadow = true;
      mesh.receiveShadow = true;
      scene.add(mesh);
      return mesh;
    });
  }

  const ropeSkin = new THREE.MeshStandardMaterial({ color: 0xd98a2b, roughness: 0.8 });
  const ropes = [0, 1].map(() => {
    const m = new THREE.Mesh(new THREE.BufferGeometry(), ropeSkin);
    m.castShadow = true;
    m.frustumCulled = false;
    scene.add(m);
    return m;
  });
  // Up to two lines of points in the physics' axes, each drawn as one smooth piece of rope.
  function drawRope(lines) {
    ropes.forEach((m, i) => {
      m.geometry.dispose();
      const pts = (lines[i] ?? []).map(toScene).filter((p, k, all) => k === 0 || p.distanceTo(all[k - 1]) > 0.01);
      m.visible = pts.length > 1;
      m.geometry = m.visible
        ? new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts, false, "centripetal"), Math.min(pts.length * 6, 700), ROPE_DRAWN, 6, false)
        : new THREE.BufferGeometry();
    });
  }

  // The hook: a shank and four claws, the rope tied to the shank's foot at its origin.
  const hook = new THREE.Group();
  const steel = new THREE.MeshStandardMaterial({ color: 0x3b4046, roughness: 0.45, metalness: 0.6 });
  const shank = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.014, 0.28, 8), steel);
  shank.position.y = 0.14;
  hook.add(shank);
  for (let i = 0; i < 4; i++) {
    const turn = new THREE.Group();
    const claw = new THREE.Mesh(new THREE.TorusGeometry(0.06, 0.011, 8, 14, Math.PI), steel);
    claw.position.set(0.06, 0.26, 0);
    turn.rotation.y = (i * Math.PI) / 2 + Math.PI / 4;
    turn.add(claw);
    hook.add(turn);
  }
  hook.traverse((m) => {
    m.castShadow = true;
  });
  scene.add(hook);
  const heading = new THREE.Vector3(0, 1, 0);
  // `at`: where the rope is tied to it; `away`: the way its claws point, taken up by the share `quick`.
  function drawHook(at, away, quick) {
    hook.position.copy(toScene(at));
    const d = toScene(away);
    if (d.length() > 0.001) heading.lerp(d.normalize(), quick).normalize();
    hook.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), heading);
  }

  const arrows = [0xb4480f, 0x1f5f99].map((color) => {
    const a = new THREE.ArrowHelper(new THREE.Vector3(0, 1, 0), new THREE.Vector3(), 1, color);
    for (const part of [a.line, a.cone]) {
      part.material.depthTest = false;
      part.renderOrder = 2;
    }
    scene.add(a);
    return a;
  });
  function drawArrow(i, at, dir, newtons) {
    const d = toScene(dir);
    arrows[i].visible = newtons > 5 && d.length() > 0;
    if (!arrows[i].visible) return;
    arrows[i].position.copy(toScene(at));
    arrows[i].setDirection(d.normalize());
    arrows[i].setLength(Math.max(newtons / NEWTONS_PER_METRE, 0.2), 0.14, 0.09);
  }

  const followed = new THREE.Vector3();
  // Looks at a point from the side, from behind a climber who faces the wall, or from between the two.
  function view(name, at, far, lift) {
    followed.copy(toScene(at));
    orbit.target.copy(followed);
    if (name === "side") camera.position.set(followed.x + far, followed.y + lift, followed.z);
    else if (name === "behind") camera.position.set(followed.x, followed.y + 0.8, followed.z - far);
    else camera.position.set(followed.x + far * 0.66, followed.y + far * 0.2, followed.z - far * 0.72);
    orbit.update();
  }
  function follow(at) {
    const d = toScene(at).sub(followed).multiplyScalar(0.12);
    followed.add(d);
    orbit.target.add(d);
    camera.position.add(d);
  }

  const size = new THREE.Vector2();
  function render() {
    const w = canvas.clientWidth;
    const h = canvas.clientHeight;
    renderer.getSize(size);
    if (size.x !== w || size.y !== h) {
      renderer.setSize(w, h, false);
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
    }
    sun.position.set(followed.x + 13, followed.y + 20, followed.z - 17);
    sun.target.position.copy(followed);
    orbit.update();
    renderer.render(scene, camera);
  }

  return { scene, setBlocks, drawRope, drawHook, drawArrow, view, follow, render };
}
