// Deck runtime: navigation, reveal steps, overview, notes, presenter window.
// scenes.js loads on demand, so the deck still runs if three.js cannot load.

const $ = (sel) => document.querySelector(sel);
const root = document.documentElement;
const stage = $(".stage");
const slides = [...document.querySelectorAll(".slide")];
const presenterView = new URLSearchParams(location.search).get("view") === "presenter";
const channel = "BroadcastChannel" in window ? new BroadcastChannel("deck:" + location.pathname) : null;

let at = -1;
let step = 0;
let engine = null;

import("./scenes.js")
  .then((mod) => {
    engine = mod;
    engine.show(slides[at]);
  })
  .catch((err) => console.warn("scenes off:", err.message));

const title = (s) => (s.querySelector("h1, h2, .statement")?.textContent || "Slide").replace(/\s+/g, " ").trim();
const notesOf = (s) => s.querySelector(".notes")?.innerHTML || "<p>No notes for this slide.</p>";

// Code blocks with data-lines="1|2-3|5": wrap each line, parse the groups once.
for (const pre of document.querySelectorAll("pre[data-lines]")) {
  const code = pre.querySelector("code") || pre;
  code.innerHTML = code.innerHTML
    .replace(/\n$/, "")
    .split("\n")
    .map((line) => `<span class="ln">${line || " "}</span>`)
    .join("\n");
  pre.groups = pre.dataset.lines.split("|").map((g) => {
    const [a, b = a] = g.split("-").map(Number);
    return [a, b];
  });
}

function stepsIn(s) {
  return s.querySelectorAll("[data-step]").length + (s.querySelector("pre[data-lines]")?.groups.length || 0);
}

function paint(s, k) {
  const items = s.querySelectorAll("[data-step]");
  items.forEach((el, i) => el.classList.toggle("is-shown", i < k));
  const pre = s.querySelector("pre[data-lines]");
  if (!pre) return;
  const g = k - items.length;
  const [a, b] = pre.groups[g - 1] || [0, -1];
  pre.classList.toggle("is-stepping", g > 0);
  pre.querySelectorAll(".ln").forEach((ln, i) => ln.classList.toggle("is-hot", i + 1 >= a && i + 1 <= b));
  s.querySelectorAll(".code-notes li").forEach((li, i) => {
    li.classList.toggle("is-shown", i < g);
    li.classList.toggle("is-hot", i === g - 1);
  });
}

function go(i, k = 0, tell = true) {
  i = Math.max(0, Math.min(slides.length - 1, i));
  if (i !== at) {
    const old = slides[at];
    if (old) {
      old.classList.remove("is-current");
      old.inert = true;
      collapse(old);
    }
    at = i;
    const s = slides[at];
    s.classList.add("is-current");
    s.inert = false;
    root.dataset.color = s.dataset.color || "teal";
    $(".chrome-section").textContent = s.dataset.section || "";
    $(".chrome-count").textContent = `${at + 1} / ${slides.length}`;
    stage.style.setProperty("--progress", (at + 1) / slides.length);
    $("#live").textContent = `Slide ${at + 1} of ${slides.length}: ${title(s)}`;
    $("#drawer").innerHTML = notesOf(s);
    history.replaceState(null, "", "#" + (at + 1));
    engine?.show(s);
    if (presenterView) {
      $("#presenter-notes").innerHTML = notesOf(s);
      $("#next").replaceChildren(slides[at + 1] ? thumb(slides[at + 1]) : "End of deck");
    }
  }
  step = Math.max(0, Math.min(stepsIn(slides[at]), k));
  paint(slides[at], step);
  if (tell) channel?.postMessage({ i: at, k: step });
}

const next = () => (step < stepsIn(slides[at]) ? go(at, step + 1) : go(at + 1));
const prev = () => (step > 0 ? go(at, step - 1) : at > 0 && go(at - 1, stepsIn(slides[at - 1])));

// A slide clone in a size container. The stage's cqw units make it scale itself.
function thumb(s) {
  const box = document.createElement("div");
  box.className = "thumb";
  const copy = s.cloneNode(true);
  copy.classList.remove("is-current", "is-expanded");
  copy.querySelectorAll("[id]").forEach((n) => n.removeAttribute("id"));
  copy.querySelector(".notes")?.remove();
  copy.inert = true;
  box.append(copy);
  return box;
}

function overview() {
  const dlg = $("#overview");
  const grid = dlg.querySelector(".grid");
  if (!grid.children.length) {
    slides.forEach((s, i) => {
      const tile = document.createElement("button");
      tile.type = "button";
      tile.className = "tile";
      tile.append(thumb(s), `${i + 1}. ${title(s)}`);
      tile.onclick = () => {
        dlg.close();
        go(i);
      };
      grid.append(tile);
    });
  }
  [...grid.children].forEach((t, i) => (i === at ? t.setAttribute("aria-current", "true") : t.removeAttribute("aria-current")));
  dlg.showModal();
  grid.children[at].focus();
}

function toggleDialog(id) {
  const dlg = $(id);
  dlg.open ? dlg.close() : dlg.showModal();
}

function expand() {
  const s = slides[at];
  if (!s.querySelector("[data-scene-host]")) return;
  const on = s.classList.toggle("is-expanded");
  s.querySelectorAll("[data-expand]").forEach((b) => b.setAttribute("aria-pressed", on));
}

function collapse(s) {
  s.classList.remove("is-expanded");
  s.querySelectorAll("[data-expand]").forEach((b) => b.setAttribute("aria-pressed", "false"));
}

const keys = {
  ArrowRight: next,
  ArrowDown: next,
  PageDown: next,
  " ": next,
  ArrowLeft: prev,
  ArrowUp: prev,
  PageUp: prev,
  Home: () => go(0),
  End: () => go(slides.length - 1),
  Escape: () => collapse(slides[at]),
  o: overview,
  s: () => ($("#drawer").hidden = !$("#drawer").hidden),
  p: () => window.open(`${location.pathname}?view=presenter#${at + 1}`, "deck-presenter", "popup,width=1280,height=800"),
  e: expand,
  r: () => engine?.reset(),
  d: () => toggleDialog("#demo"),
  b: () => stage.classList.toggle("is-blank"),
  f: () => (document.fullscreenElement ? document.exitFullscreen() : root.requestFullscreen()),
  "?": () => toggleDialog("#help"),
};

addEventListener("keydown", (e) => {
  if (e.metaKey || e.ctrlKey || e.altKey) return;
  if (e.target.closest("input, select, textarea, [contenteditable], dialog")) return;
  if (e.key === " " && e.target.closest("button, a")) return;
  const run = keys[e.key.length === 1 ? e.key.toLowerCase() : e.key];
  if (!run) return;
  e.preventDefault();
  run();
});

document.addEventListener("click", (e) => {
  if (e.target.closest("[data-expand]")) expand();
  if (!e.target.matches("dialog")) return;
  const r = e.target.getBoundingClientRect();
  const outside = e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom;
  if (outside) e.target.close();
});

if (channel) channel.onmessage = ({ data }) => go(data.i, data.k, false);

if (presenterView) {
  document.body.dataset.view = "presenter";
  $(".presenter").hidden = false;
  let start = Date.now();
  const clock = $("#clock");
  clock.onclick = () => (start = Date.now());
  setInterval(() => {
    const sec = Math.floor((Date.now() - start) / 1000);
    clock.textContent = `${String(Math.floor(sec / 60)).padStart(2, "0")}:${String(sec % 60).padStart(2, "0")}`;
  }, 1000);
}

slides.forEach((s, i) => {
  s.inert = true;
  s.setAttribute("aria-roledescription", "slide");
  s.setAttribute("aria-label", `${i + 1} of ${slides.length}`);
});
const fromHash = () => go((parseInt(location.hash.slice(1), 10) || 1) - 1);
addEventListener("hashchange", fromHash);
fromHash();
