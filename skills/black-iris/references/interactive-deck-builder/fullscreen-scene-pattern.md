# Fullscreen-scene pattern

A scene slide defaults to a split (text and controls left, stats right). The corner toggle
collapses both into one bottom bar so the scene fills the screen.

`presentation.js` ships the toggle: a slide opts in with
`<button class="fs-toggle" data-fs-toggle>> Play full-screen</button>`, which adds
`.fullscreen-scene` to the slide; Esc or a slide change exits.

The CSS gotcha, already handled in `styles.css`: the bar needs `position: fixed` and
`grid-template-columns: minmax(0, auto) minmax(0, 1fr)`, with `min-width: 0; overflow:
hidden` on `.left` and `.right`. `position: absolute` plus flex overflows the viewport on
the right, because flex items don't shrink below their content width.

A scene with odd panels (a vertical stopwatch, a multi-row legend, a slider with track marks)
gets overrides under `.slide.fullscreen-scene[data-scene="<name>"]`: a horizontal grid, a
wrapping flex row, or hidden marks and a shorter track.
