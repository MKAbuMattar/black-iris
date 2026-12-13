# Scene wiring

A scene is three parts: a slide with `data-scene="<name>"` and controls and stat elements
with stable ids, a factory in `scenes.js` registered in the `scenes` map under that name
(contract: `references/interactive-deck-builder/threejs-scenes.md`), and a block in the
"PER-DECK WIRING" section of `presentation.js` that connects them.

## Wiring block

```js
import { getScene } from "./scenes.js";

// inside showSlide(idx), after the generic slide switch:
if (slide.dataset.scene === "slider-demo") {
  const s = getScene("slider-demo");
  s.reset();
  s.setOnChange(refreshSliderUI);
  const slider = document.getElementById("input-slider");
  slider.value = 0;
  slider.oninput = () => s.setInput(parseInt(slider.value, 10));
  refreshSliderUI({ active: 2, load: 0, decision: "stable", max: 10, min: 2 });
}

function refreshSliderUI({ active, load, decision, max }) {
  document.getElementById("slider-units").textContent = `${active} / ${max}`;
  document.getElementById("slider-load").textContent = Math.round(load) + "%";
  document.getElementById("slider-decision").textContent = decision;
}

document.addEventListener("click", (e) => {
  if (e.target.id === "slider-reset") getScene("slider-demo")?.reset();
});
```

Click handlers are delegated on `document` because only the `.active` slide is visible;
delegation needs no rebinding when the slide changes and keeps one scene's wiring in one
block.

## Build steps

The controller runs a slide's build steps before advancing: `->` reveals the next step and
moves on only once steps are exhausted. Track that in controller state, not in the scene.
`getBuildCount(slideEl)` counts `[data-build]` elements (one reveal per press) or
`.highlight-lines .hl-line` lines (one highlight per press).
