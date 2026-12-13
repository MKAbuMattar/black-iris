# Pre-talk QA checklist

Walk it in a browser at 1920 x 1080 and at 1280 x 800.

- **Layout**: every slide fits the stage at both sizes with nothing clipped; titles hold
  two lines; the chrome hides on the title slide.
- **Keys**: every key in the `?` dialog works; the counter, progress bar, and URL hash
  follow; the overview opens on the current slide and a tile jumps there.
- **Steps**: each press reveals one `[data-step]` or lights one code group with its note
  before the slide advances; back from the next slide lands fully built.
- **Presenter**: `P` opens the window; navigating in either window moves both; notes and
  the next-slide thumbnail match; the timer restarts on click.
- **Scenes**: each renders inside its host, takes the slide accent, and responds to its
  controls; tiles update; Reset and `R` restore the start state and the slider; a fast
  double press does not double-trigger; `E` expands with every control and tile visible,
  and collapses on Esc and on slide change.
- **Motion and access**: with reduced motion on, backdrops hold still and nothing fades;
  focus rings show on every control; text passes AA over scenes.
- **Performance**: above 30 fps on a laptop; switching between two scene slides and back
  leaves both working.
- **Content**: `SPEAKER-GUIDE.md` regenerated after the last edit; data rediscovered and
  dated; links open; no leaked hostnames or names; the console is clean; the deck still
  navigates with the network off (scenes blank, nothing else breaks).

Talks with their own pre-flight add it here: logo permissions for a pitch, runnable code
for a lecture, backing services and demo credentials for a product demo, cited sources
for a scientific talk.
