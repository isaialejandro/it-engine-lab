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

Colour carries meaning, never mood. A deep ground and a pale surface do the structural work, and a single mid-tone fills the mass; each
value is chosen so the mark survives on both a pale page and a near-black one, lifting the structural
tone rather than swapping the drawing. Against them a single saturated accent marks the reading — the state, the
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

## Applied — Harbor

| Role | Hex | Use |
|---|---|---|
| Ground | `#082430` | dark surfaces, type on light |
| Surface | `#EAF0F0` | light surfaces, type on dark |
| Structure | `#1F6F8B` | the gear, the nodes, the bench. On dark it lifts to `#5FBBD4` |
| Mass | `#A8D5CE` | the orbit, filled bodies, completed phases |
| Signal | `#D9483B` | one element only: the release node, the blocked command. On dark, `#E35A4D` |

**The mark — a crew around one machine.** A gear at the centre (the engine), ringed by its orbit. On
that orbit sit the specialists: the spec document at the top, where every project starts; two role
nodes at the sides; and the signal node at the bottom, the release — the only element allowed to carry
the signal colour. A bench line closes the base: the work stands on something.

Construction, clear space and the legibility ladder are specified in `it-engine-lab-brand-sheet.png`:
orbit R 20, gear R 11.6 / 8.2, nodes R 4.2, bench at y 58 on a 64-unit grid, clear space of one gear
radius on every side.

**Files**

| File | Use |
|---|---|
| `it-engine-lab-mark.svg` | avatar, favicon, anything on a light ground |
| `it-engine-lab-mark-dark.svg` | the same mark with the structural tone lifted, for dark grounds |
| `it-engine-lab-banner-light.svg` · `-dark.svg` | README header, served by `<picture>` so it follows the viewer's theme |
| `it-engine-lab-demo.gif` | what the harness does, outside and inside, in 17 seconds |
| `it-engine-lab-brand-sheet.png` | construction, palette, legibility, inversion |

**Rules.** Never recolour outside the palette. Never place the mark on a mid-tone photograph — it
needs a flat ground. Never add a sixth colour, a gradient or a shadow. Never use the signal colour for
decoration: if two things are red, neither is urgent. Below 16 px, use the gear and the orbit alone.
