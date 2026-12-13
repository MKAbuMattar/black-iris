// Terminal playback for the D key. Each run is a list of lines:
//   { say: "..." }                        narration between commands
//   { cmd: "...", out: [...], ok: false } a command and its output; ok defaults to true
// Replace these placeholder runs with the deck's own.

const runs = {
  first: {
    label: "First run",
    lines: [
      { say: "Start from a clean directory." },
      { cmd: "tool init demo", out: ["created demo/", "created demo/config.yaml"] },
      { say: "One command to see what it did." },
      { cmd: "tool status demo", out: ["demo: ready", "checks: 3 of 3 passed"] },
    ],
  },
  failure: {
    label: "When it fails",
    lines: [
      { say: "Break the config on purpose." },
      { cmd: "tool status demo", out: ["error: config.yaml line 4: unknown key"], ok: false },
      { say: "The error names the file and the line. Fix it and rerun." },
      { cmd: "tool status demo", out: ["demo: ready"] },
    ],
  },
};

const dlg = document.getElementById("demo");
const term = dlg.querySelector(".term");
const tabs = dlg.querySelector(".runs");
const playBtn = dlg.querySelector('[data-do="play"]');
let current;
let pos;
let timer = null;

for (const [key, run] of Object.entries(runs)) {
  const b = document.createElement("button");
  b.type = "button";
  b.dataset.run = key;
  b.textContent = run.label;
  tabs.append(b);
}

function load(key) {
  stop();
  current = key;
  pos = 0;
  term.replaceChildren();
  tabs.querySelectorAll("button").forEach((b) => b.setAttribute("aria-pressed", b.dataset.run === key));
}

function advance() {
  const line = runs[current].lines[pos];
  if (!line) return false;
  pos++;
  const row = document.createElement("div");
  if (line.say) {
    row.className = "say";
    row.textContent = line.say;
  } else {
    row.className = line.ok === false ? "is-bad" : "";
    const ps = document.createElement("span");
    ps.className = "ps";
    ps.textContent = "$ ";
    const out = document.createElement("samp");
    out.textContent = (line.out || []).join("\n");
    row.append(ps, line.cmd, out);
  }
  term.append(row);
  term.scrollTop = term.scrollHeight;
  return true;
}

function stop() {
  clearInterval(timer);
  timer = null;
  playBtn.setAttribute("aria-pressed", "false");
}

function play() {
  if (timer) return stop();
  playBtn.setAttribute("aria-pressed", "true");
  timer = setInterval(() => advance() || stop(), 900);
}

dlg.addEventListener("click", (e) => {
  const b = e.target.closest("button");
  if (!b) return;
  if (b.dataset.run) load(b.dataset.run);
  if (b.dataset.do === "step") advance();
  if (b.dataset.do === "play") play();
  if (b.dataset.do === "restart") load(current);
});

dlg.addEventListener("keydown", (e) => {
  if (e.key === "ArrowRight" || e.key === "PageDown") {
    e.preventDefault();
    advance();
  }
});

dlg.addEventListener("close", stop);
load(Object.keys(runs)[0]);
