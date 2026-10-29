# Brand — IT Engine Lab

## The philosophy: Quiet Instrumentation

Every working instrument has two faces. One is the calm, soft field it presents to the people who
rely on it: even surfaces, unhurried proportion, nothing shouting for attention. The other is the
single hard signal it raises when something actually matters. This movement lives in the distance
between those two faces. It holds a pastel ground steady and spends its contrast once — never twice,
never decoratively — so that the one bright mark is believed when it appears. Work made this way must
read as the product of deep expertise: measured, deliberate, the result of painstaking attention
rather than enthusiasm.

Form is built from primitives a drafter could reconstruct from written radii. Circles, arcs and a
level bar, related by whole numbers, set at distances that hold an even band of air between them. The
negative space is not leftover; it is machined. Where two elements approach, the gap is the same gap
everywhere else in the system, and that consistency is what makes the composition feel engineered
instead of arranged. Master-level execution here is invisible by design — it shows up only as the
absence of anything accidental.

Colour carries meaning, never mood. Pastels do the structural work: they describe mass and
measurement, and they are chosen at mid-tone so they survive on both a white page and a near-black
one without substitution. Against them a single saturated accent marks the reading — the state, the
threshold, the moment of consequence. Three soft values and one loud one is the whole vocabulary.
Adding a fifth colour is how this aesthetic dies.

Scale is a test, not a decision. A mark belongs to this movement only if it survives reduction to
sixteen pixels with its silhouette intact; anything that dissolves at that size was ornament
pretending to be structure. Rhythm comes from repetition of the same unit — a tooth, a tick, a step —
accumulated patiently until the pattern itself becomes information. The viewer should sense that each
interval was tried, measured and tried again.

Composition is anchored, not centred. A base line gives the forms somewhere to stand, the mass sits
above it, and the measurement wraps over the top; weight resolves downward the way a real assembly
does. Hierarchy follows the same logic: structure first, mass second, measurement third, signal last
and alone. Typography stays thin, small and systematic — labels, radii, specimen numbers — never
narration. The design states the facts; the words only name them.

## Applied

| Role | Hex | Use |
|---|---|---|
| Structure | `#6366F1` | the gear, the bench, primary strokes |
| Mass | `#C7D2FE` | filled bodies, secondary fields |
| Measure | `#A7F3D0` | the dial, progress that is complete |
| Signal | `#F43F5E` | one element only: the reading, the alert, the release |
| Ground | `#0F172A` | type on light, background on dark |

**The mark** — a gear (structure and mass), a dial arc over it (measurement), a bench bar beneath it
(where the work stands), and one coral node where the dial ends (the reading). Construction and clear
space are specified in `it-engine-lab-brand-sheet.png`: concentric radii 21 / 13.4 / 9.6 on a 64-unit
grid, bench at y 52, clear space of one gear radius on every side.

**Files**

| File | Use |
|---|---|
| `it-engine-lab-mark.svg` | avatar, favicon, anywhere the name is already present |
| `it-engine-lab-banner-light.svg` · `-dark.svg` | README header, served by `<picture>` so it follows the viewer's theme |
| `it-engine-lab-demo.gif` | what the harness does, outside and inside, in 17 seconds |
| `it-engine-lab-brand-sheet.png` | construction, palette, legibility ladder, inversion |

**Rules.** Never recolour the mark outside the palette. Never place it on a mid-tone photograph — it
needs a flat ground. Never add a fifth colour, a gradient or a shadow. Never use the signal colour for
decoration; if two things are coral, neither is urgent. Below 16 px, use the gear alone.
