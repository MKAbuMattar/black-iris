# UI De-Slop

## When

Audit and correct an existing UI (screenshot, live artifact, or code, including one you just
generated) that looks templated: "this looks AI-generated", "de-slop this design".
AI-sounding prose is Deslop mode, except UI copy inside the layout (pattern 11). A fresh
design from nothing is a generative design skill's job; run this catalog on its result.

Diagnostic: if one sentence describing the color, type, and layout could fit any SaaS landing
page, it is slop. The fix is "specific to this product", never "fancier".

## Classify before you delete

- A one-sided border is slop only on a box (background plus radius). The same CSS draws
  dividers, table rules, timeline spines, blockquote bars, CSS triangles, carets, and
  hover/active selection affordances.
- A label carrying data ("12 Posts, 4 Categories") is content: restyle, keep.
- Check an image's intrinsic ratio before moving it.
- Scoped styles (Astro, Vue SFC, CSS Modules) make "duplicate" blocks legitimate.
- Finish a sweep or revert it; one of 60 instances restyled reads as a bug.

## Patterns

Tell, then fix. 14-22 are the ones most often mistaken for load-bearing.

1. Big Three looks (cream ~#F4F1EA + serif + terracotta ~#D97757; near-black + one acid
   accent; zero-radius hairlines), shadcn-gray + Tailwind-blue, permanent dark mode: derive
   palette and type from the subject unless the brief asks.
2. Indigo-purple-pink gradient (`#6366f1, #8b5cf6, #ec4899`), blurred `rounded-full` glow
   divs, hover halos: 4-6 named hex values; a gradient goes asymmetric or two colors.
3. Glass on everything: keep it for modals, overlays, sticky bars, popovers.
4. Sparkle and emoji icons: cut; a load-bearing icon comes from a real set.
5. Bento grid as a feature list in costume: list, table, or single column.
6. Feature card x 3 with a 1-2-3 row and stat banner: match count to content, vary emphasis.
7. Shadow, flat border, or colored glow on every card: shadow only for real z-axis.
8. Centered hero everywhere: put a real screenshot or chart beside the copy.
9. Default fonts (Inter, Geist, Poppins, Roboto, DM Sans; Fraunces, Space Grotesk; one italic
   serif word): faces for the brief; scale x1.25 apps, x1.333 editorial; body >=16px; 60-80
   character measure.
10. Pill everything or random radii: two or three radii mapped to meaning.
11. Copy loop ("The future of X", "Get Started"): the product's real verb ("Import your CSV").
12. Stock 5-star testimonial carousel: no real, sourced proof means cut it.
13. Uniform section rhythm: most air for the key section; 8pt grid.
14. Hover lift and scale: one restrained cue; respect `prefers-reduced-motion`.
15. Colored left stripe on cards: full border or weight, size, background.
16. Fade-up entrance on everything: one hero element or nothing.
17. Eyebrow chip restating the heading: delete unless it carries status, count, or version.
18. Token soup (`border-accent/10`, `/15`, `/20`): one definition per component, tokens not
    literals; a half-migrated token is worse than the original.
19. Untouched library defaults (`rounded-2xl shadow-lg p-6`, `blue-500`): reskin at the
    theme layer.
20. Placeholder content (lorem, `enable: false`): delete component, data, schema, types.
21. Accessibility: APCA `Lc` >=75 body, >=45 large, >=30 non-text (WCAG AA floor); visible
    focus; named icon buttons; a scrim behind text on images.
22. Palette sprawl: about 3 hues at 60/30/10, tinted neutrals, accent off the success and
    error hues.

```bash
grep -rnE "blur-(2xl|3xl)|linear-gradient\(.*#(6366f1|8b5cf6|ec4899)" src/      # 2
grep -rnP "[\x{2728}\x{1F680}\x{1F4A1}\x{2705}]" src/                            # 4
grep -rhoE "shadow-(sm|md|lg|xl|2xl)|rounded-[a-z0-9]+" src/ | sort | uniq -c    # 7, 10
grep -rn "hover:scale-\|hover:-translate\|group-hover:scale-" src/               # 14
grep -rnE "border-(left|[tblr])-?(2|3|4|\[[0-9]+px\])" src/                      # 15
grep -rhoE "border-accent/[0-9]+" src/ | sort | uniq -c                          # 18
grep -rniE "lorem ipsum|placeholder|enable: *false" src/                         # 20
```

## Work

Name the tell for every instance before changing it. Objective fixes go ahead; ask before
taste calls that change a live design's scope. Commit to at least one specific risk rather
than only subtracting. Remove the dead CSS and wrappers a removal leaves.

**Done when** the build passes, the patterns are gone from source, the design would look wrong
on an unrelated product, copy names real things, and no information was lost. The final check is
a grep of the changed files for each pattern you fixed, after a fresh build. A running dev server, old
`dist/`, or a killed partial build greps as a false clean.

Output: patterns found by number with file:line and counts; the revised design; what the
remaining-tells pass changed; what you left alone and why.
