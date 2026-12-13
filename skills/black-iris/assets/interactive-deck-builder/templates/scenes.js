// Scene engine: one WebGL canvas behind the slides. The current slide's scene is
// drawn inside its [data-scene-host] box, or across the whole stage without one.
//
// A scene is a factory in `library`. It gets { report, reduced } and returns:
//   scene, camera      three.js objects
//   tick(dt, t)        every frame, in seconds
//   tint(color)        the slide's accent as a THREE.Color
//   pick(ndc)          optional: pointer down on the host, as normalized coords
//   actions, inputs    optional: called by [data-action] buttons and [data-input] fields
//   sync()             optional: push current state through report()
//   ambient            true if it should hold still under reduced motion
// report({ key: value }) writes to [data-stat=key] and [data-input=key] on the slide.

import * as THREE from "three";

const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches;
const canvas = document.querySelector(".scene-canvas");
const gl = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
gl.setPixelRatio(Math.min(devicePixelRatio, 2));
new ResizeObserver(() => gl.setSize(canvas.clientWidth, canvas.clientHeight, false)).observe(canvas);

const built = {};
let live = null;

function report(state) {
  if (!live) return;
  for (const [key, value] of Object.entries(state)) {
    live.slide.querySelectorAll(`[data-stat="${key}"]`).forEach((el) => (el.textContent = value));
    live.slide.querySelectorAll(`[data-input="${key}"]`).forEach((el) => (el.value = value));
  }
}

export function show(slide) {
  const make = library[slide?.dataset.scene];
  if (!make) return (live = null);
  const api = (built[slide.dataset.scene] ??= make({ report, reduced }));
  const host = slide.querySelector("[data-scene-host]");
  const css = getComputedStyle(slide);
  live = { api, slide, host };
  api.scene.background = host ? new THREE.Color(css.getPropertyValue("--surface").trim()) : null;
  api.tint(new THREE.Color(css.getPropertyValue("--accent").trim()));
  api.sync?.();
}

export const reset = () => live?.api.actions?.reset?.();

document.addEventListener("click", (e) => {
  const el = e.target.closest("[data-action]");
  if (el && live?.slide.contains(el)) live.api.actions?.[el.dataset.action]?.();
});

document.addEventListener("input", (e) => {
  const el = e.target.closest("[data-input]");
  if (el && live?.slide.contains(el)) live.api.inputs?.[el.dataset.input]?.(Number(el.value));
});

document.addEventListener("pointerdown", (e) => {
  if (!live?.api.pick || e.target !== live.host) return;
  const r = live.host.getBoundingClientRect();
  live.api.pick(new THREE.Vector2(((e.clientX - r.left) / r.width) * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1));
});

const clock = new THREE.Clock();
gl.setAnimationLoop(() => {
  const dt = Math.min(clock.getDelta(), 0.05);
  gl.setScissorTest(false);
  gl.setClearColor(0x000000, 0); // scene.background changes the clear color; restore it
  gl.clear();
  if (!live) return;
  const { api, host } = live;
  if (!(reduced && api.ambient)) api.tick(dt, clock.elapsedTime);
  const c = canvas.getBoundingClientRect();
  const r = host ? host.getBoundingClientRect() : c;
  if (!r.width || !r.height) return;
  const x = r.left - c.left;
  const y = c.bottom - r.bottom;
  gl.setViewport(x, y, r.width, r.height);
  gl.setScissor(x, y, r.width, r.height);
  gl.setScissorTest(true);
  if (api.camera.aspect !== r.width / r.height) {
    api.camera.aspect = r.width / r.height;
    api.camera.updateProjectionMatrix();
  }
  gl.render(api.scene, api.camera);
});

// Scenes. terrain and rings are backdrops; knockout shows pick, actions, and stats.
// Replace or extend these per deck; the slide only needs data-scene="<key>".

const library = {
  terrain() {
    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(40, 16 / 9, 0.1, 100);
    camera.position.set(0, 3, 9);
    camera.lookAt(0, -0.6, 0);
    const geo = new THREE.PlaneGeometry(26, 14, 130, 70).rotateX(-Math.PI / 2);
    const pos = geo.attributes.position;
    const mat = new THREE.PointsMaterial({ size: 0.04, transparent: true, opacity: 0.75 });
    const field = new THREE.Points(geo, mat);
    field.position.set(5, -1.4, -1);
    scene.add(field);
    const shape = (t) => {
      for (let i = 0; i < pos.count; i++) {
        const x = pos.getX(i);
        const z = pos.getZ(i);
        pos.setY(i, Math.sin(x * 0.45 + t * 0.4) * 0.35 + Math.cos(z * 0.6 - t * 0.3) * 0.3);
      }
      pos.needsUpdate = true;
    };
    shape(0);
    return { scene, camera, ambient: true, tick: (dt, t) => shape(t), tint: (c) => mat.color.copy(c) };
  },

  rings({ report, reduced }) {
    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(40, 16 / 9, 0.1, 100);
    camera.position.z = 12;
    const group = new THREE.Group();
    group.position.set(3.4, 0.9, 0);
    scene.add(group);
    const COUNT = 9;
    const mats = [];
    for (let i = 0; i < COUNT; i++) {
      const radius = 0.7 + i * 0.32;
      const points = new THREE.EllipseCurve(0, 0, radius, radius).getPoints(160);
      const mat = new THREE.LineBasicMaterial({ transparent: true, opacity: 0.2 + 0.55 * (1 - i / COUNT) });
      const ring = new THREE.LineLoop(new THREE.BufferGeometry().setFromPoints(points), mat);
      mats.push(mat);
      group.add(ring);
    }
    let speed = reduced ? 0 : 30;
    const pose = () => group.children.forEach((ring, i) => ring.rotation.set(0.35 + i * 0.05, i * 0.09, 0));
    const sync = () => report({ speed, rings: COUNT });
    pose();
    return {
      scene,
      camera,
      sync,
      tick(dt) {
        const k = (speed / 100) * dt;
        group.children.forEach((ring, i) => {
          ring.rotation.z += k * (i % 2 ? 1 : -1) * (1 + i * 0.1);
          ring.rotation.x += k * 0.25;
        });
      },
      tint: (c) => mats.forEach((m) => m.color.copy(c)),
      inputs: { speed: (v) => ((speed = v), sync()) },
      actions: { reset: () => ((speed = reduced ? 0 : 30), pose(), sync()) },
    };
  },

  knockout({ report }) {
    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(35, 1, 0.1, 100);
    camera.position.set(0, 8.5, 12.5);
    camera.lookAt(0, 0, 0);
    scene.add(new THREE.HemisphereLight(0xffffff, 0x223344, 2.2));
    const up = new THREE.MeshStandardMaterial({ roughness: 0.55 });
    const down = new THREE.MeshBasicMaterial({ color: 0x5a636e, wireframe: true });
    const box = new THREE.BoxGeometry(0.8, 0.8, 0.8);
    const blocks = [];
    for (let row = 0; row < 5; row++) {
      for (let col = 0; col < 6; col++) {
        const b = new THREE.Mesh(box, up);
        b.position.set((col - 2.5) * 1.15, 0, (row - 2) * 1.15);
        b.userData.wait = 0;
        blocks.push(b);
        scene.add(b);
      }
    }
    const ray = new THREE.Raycaster();
    let removed = 0;
    const sync = () => report({ up: blocks.filter((b) => b.material === up).length, removed });
    const knock = (b) => {
      if (b.material !== up) return;
      b.material = down;
      b.scale.setScalar(0.7);
      b.userData.wait = 2.5;
      removed++;
    };
    const raise = (b) => {
      b.material = up;
      b.scale.setScalar(1);
    };
    return {
      scene,
      camera,
      sync,
      tick(dt) {
        let changed = false;
        for (const b of blocks) {
          if (b.material === up || (b.userData.wait -= dt) > 0) continue;
          raise(b);
          changed = true;
        }
        if (changed) sync();
      },
      tint: (c) => up.color.copy(c),
      pick(ndc) {
        ray.setFromCamera(ndc, camera);
        const hit = ray.intersectObjects(blocks)[0];
        if (hit) knock(hit.object), sync();
      },
      actions: {
        burst() {
          blocks.filter((b) => b.material === up).sort(() => Math.random() - 0.5).slice(0, 5).forEach(knock);
          sync();
        },
        reset() {
          blocks.forEach(raise);
          removed = 0;
          sync();
        },
      },
    };
  },
};
