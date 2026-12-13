# Pre-talk QA checklist

The talk depends on the scenes working live. Walk this in a browser at 1280 x 720 or wider.

- **Navigation**: `->` / `Space` advance, `<-` / `PageUp` back, `Home` / `End`, `?` help,
  `O` overview (a tile click jumps), `S` notes, `F` browser fullscreen, `D` demo, `Esc`
  closes overlays. The slide counter ticks.
- **Build steps** fire before the slide advances: one highlighted code line or one
  `[data-build]` reveal per `->`.
- **Color**: each divider's aurora matches its section; the accent shows on the kicker,
  progress fill, and code highlight border; no two adjacent sections share a color.
- **Every scene slide**: renders behind the content, controls respond, stats update live,
  toasts appear at thresholds and clear, Reset restores the initial state, a repeated
  "Run" press doesn't double-trigger.
- **Fullscreen** on every scene: the bar stays inside the viewport with all controls and at
  least 3 stats unclipped, controls stay clickable, and it exits on Esc, the toggle, and
  slide change.
- **Performance**: above 30 fps on a laptop; switching between two scene slides and back
  leaves both working; pools are reused, not reallocated per spawn.
- **Demo** (if present): tabs load different walkthroughs; step, play (~900 ms gap), pause,
  and reset work.
- **Content**: `SPEAKER-GUIDE.md` regenerated after the last HTML change; live-data slides
  re-discovered if older than a week; resource links open; no leaked hostnames, customer,
  or employee names; the console has no errors.

Topics with their own pre-flight add it here, for example: logo permissions and redacted NDA
names for a sales pitch; runnable code samples for a lecture; backing services up and demo
credentials ready for a product demo; cited sources and error bars for a scientific talk.
