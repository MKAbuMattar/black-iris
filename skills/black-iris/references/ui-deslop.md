# UI De-Slop

## When

Audit and correct an existing UI (screenshot, live artifact, or code, including one you
just generated) that looks templated: "this looks AI-generated", "looks like every SaaS
site", "de-slop this design". AI-sounding prose is Deslop mode ("deslop", "humanize"),
except UI copy inside the layout (pattern 11). A fresh design from nothing is a generative
design skill's job; run this catalog on its result.

The diagnostic: if one sentence describing the color, type, and layout could fit any SaaS
landing page, it is slop. The fix is never "make it fancier"; it is "make it specific to
this product".

## Classify before you delete

Most de-slop damage comes from deleting things that only look decorative.

- **A one-sided border is slop only on a box** (background plus radius). The same CSS
  draws dividers, heading underlines, table rules, timeline spines, blockquote bars, keycap
  edges, CSS triangles (transparent sides plus a solid top), and carets
  (`border-right: 2px solid currentColor`). A transparent one that colors on hover or
  active is a selection affordance.
- **A label carrying data is content.** "Latest Resources" is decoration; "12 Posts, 4
  Categories" is information. Restyle it, keep it.
- **Check an image's intrinsic ratio before moving it:** a 3:1 banner in a 1.7:1 slot
  crops or squashes.
- **Scoped styles do not reach children.** In Astro, Vue SFCs, and CSS Modules,
  "duplicate" style blocks can be legitimate.
- **Finish a sweep or revert it.** One of 60 instances restyled reads as a bug.

## Patterns

Each line: the tell, then the fix. 1-13 are classic generative defaults; 14-22 come from
measured audits of AI-generated pages and are the ones most often mistaken for
load-bearing, so run them past the list above.

1. **Big Three looks:** cream (~#F4F1EA) plus serif plus terracotta (~#D97757); near-black
   plus one glowing acid accent; broadsheet hairlines with zero radius. Also shadcn-gray
   plus Tailwind-blue, permanent dark mode with grey body and all-caps labels. Wrong
   because unconditional. Use one only if the brief calls for it; else derive palette and
   type from the subject's materials, competitors, and users.
2. **Indigo-purple-pink gradient** (`#6366f1, #8b5cf6, #ec4899`) on hero, buttons,
   clipped text, badges. Hunt the glow too: absolute `rounded-full` divs with
   `blur-2xl/3xl`, and hover halos (`-inset-2 ... blur-xl group-hover:opacity-100`). Fix:
   4-6 named hex values tied to the subject; a justified gradient goes asymmetric or two
   colors.
3. **Glassmorphism on everything** flattens hierarchy. Keep glass for surfaces content
   slides under: modals, overlays, sticky bars, popovers. Static surfaces get solid fill
   and a real border.
4. **Sparkle and emoji icons**, checkmark bullets, emoji nav. Cut decorative ones; a
   load-bearing icon comes from a real set, sized to the type scale. Emoji in emails, logs,
   and commit messages are not UI.
5. **Bento grid by default:** uneven cells that are a feature list in costume. Keep only
   if cell size reflects real weight; else a list, table, or single column.
6. **Feature card x 3:** icon circle, three-word title, grey sentence, identical chrome,
   often with a 1-2-3 steps row and a stat banner. Match the count to real content and
   vary emphasis.
7. **Shadow on everything**, or a flat 1px border on every card, or a colored glow
   shadow. Shadow only for real z-axis (modal, dropdown); separate with whitespace and
   background shift first.
8. **Centered-everything hero** on every page. Put a real screenshot or chart beside the
   copy. A centered title over a symmetric card grid is coherent; judge the hero. If the
   only artifact is a stock banner, fix the asset or leave the layout.
9. **Default fonts:** Inter, Geist, Poppins, Roboto, Montserrat, DM Sans everywhere, or
   Fraunces, Instrument Serif, Space Grotesk over Inter, or one italic serif word in a sans
   headline. Choose faces for the brief; scale x1.25 apps, x1.333 editorial; body >=16px;
   60-80 character measure. One family with real weight contrast can be a system: the tell
   is the default family, not the count.
10. **Radius:** pill on everything, or six radius values at random with a lone
    `rounded-3xl`. Two or three radii mapped to meaning (labels square, actions pill,
    surfaces one value).
11. **Copy loop:** "The future of X", "Powering X for Y", "Get Started", "Why choose us".
    Name what the product does in its users' words; CTA is the specific verb ("Import
    your CSV").
12. **5-star testimonial carousel** with stock faces. No real, sourced proof: cut the
    section.
13. **Uniform section rhythm** and the same divider between every section. Give the most
    important section the most air; spacing inside a component < between components <
    between sections, on an 8pt grid. Alternating backgrounds make divider bars redundant.
14. **Hover lift and scale** (`translateY(-2..-8px)`, `scale(1.02..1.15)`, inflating
    shadow, nested icon scale). One restrained cue used consistently (border color, tint,
    underline); transforms only where motion means something; respect
    `prefers-reduced-motion`.
15. **Colored left stripe** (`border-left: 4px solid <accent>`) on cards and callouts.
    Full border, or signal with weight, size, background, position. A deliberate single
    device (pull-quote, diff gutter) can stay.
16. **Fade-up entrance** (`opacity: 0`, `translateY(16-24px)`, stagger) on everything.
    One hero element or nothing; content visible on load needs no fade; easing by intent;
    a reduced-motion path.
17. **Eyebrow chip** restating the heading below it. Delete; keep only one that carries a
    status, count, category, or version, as one site-wide device.
18. **Token soup:** `border-accent/10`, `/15`, `/20`, `/30` for one component; ad-hoc hex
    beside tokens. One definition per component, tokens not literals; more than three
    distinct values for a property without a reason is soup. A half-migrated token is
    worse than the original.
19. **Untouched library defaults:** `rounded-2xl shadow-lg p-6`, a Lucide icon over every
    heading, `blue-500` instead of semantic tokens. Keep the behavior and accessibility,
    reskin at the theme layer.
20. **Placeholder content:** lorem ipsum, faker names, `image.png`, `enable: false`
    sections. Delete the component, data, schema, and types, not just the flag.
21. **Accessibility:** grey-on-grey, text on busy images, hover-only affordances, no
    focus style, nameless icon buttons. APCA `Lc` >=75 body, >=45 large, >=30 non-text (or
    WCAG AA as a floor); visible focus; a scrim behind text on images.
22. **Palette sprawl:** five-plus hues, pure `#fff`/`#000`, brand accent on the same hue
    as success or error. About 3 hues at 60/30/10, tinted neutrals, resolve hue collisions.

Locate them (Tailwind-ish classes plus CSS; adjust for the stack):

```bash
grep -rnE "blur-(2xl|3xl)|linear-gradient\(.*#(6366f1|8b5cf6|ec4899)" src/      # 2
grep -rn "backdrop-blur\|backdrop-filter" src/                                   # 3
grep -rnP "[\x{2728}\x{1F680}\x{1F4A1}\x{2705}]" src/                            # 4
grep -rhoE "shadow-(sm|md|lg|xl|2xl)" src/ | sort | uniq -c | sort -rn           # 7
grep -rhoE "rounded-(none|sm|md|lg|xl|2xl|3xl|full)" src/ | sort | uniq -c       # 10
grep -rn "hover:scale-\|hover:-translate\|group-hover:scale-" src/               # 14
grep -rnE "border-(left|[tblr])-?(2|3|4|\[[0-9]+px\])" src/                      # 15
grep -rn -B2 "translateY(1[0-9]px)\|translateY(2[0-9]px)" src/ | grep -i "keyframes\|opacity"  # 16
grep -rhoE "border-accent/[0-9]+" src/ | sort | uniq -c                          # 18
grep -rniE "lorem ipsum|placeholder|enable: *false" src/                         # 20
```

## Work

Name the specific tell for every instance before changing it, so no restyle is silent.
Objective local fixes go ahead; ask before taste calls that would change a live design's
scope. Rewrite from the product's real content and commit to at least one specific,
justifiable risk rather than only subtracting. Remove the dead CSS, empty wrappers, and
unused classes a removal leaves.

**Done when** the build passes, the patterns are gone from source, the design would look
wrong swapped onto an unrelated product, copy names real things, and every piece of
information it started with is still there. Then ask once, "what still makes this look
AI-generated?", and fix what that finds.

- **A stale build lies.** A running dev server or old `dist/` still serves removed
  markup, and a killed build leaves a partial directory that greps as a false 0 hits.

## Output

1. Diagnostic: patterns present by number with file:line and counts, and which were clean.
2. The revised design.
3. The remaining-tells pass and what it changed.
4. What you left alone and why: load-bearing, out of scope, or the owner's taste call.
