# REVARQ — Website & Engineering Interface
## Proposed Architecture (Phase 0)

Status: **Phases 1–4 implemented.** Sections 01–09 are built; 10–21 are scaffolding.

### Break-before-make is enforced, not drawn (Phase 4)
Phase 3's data model made SAFE_OFF structurally isolated but did not stop a
caller rendering one operating topology straight after another.
`lib/topology/transition.ts` closes that: `planTransition(from, to)` is the only
way to obtain a reconfiguration path, and it inserts SAFE_OFF for every change
between two different operating topologies. No branch omits it, and no component
assembles a path by hand. Proven by `npm run verify:transition` — every ordered
pair is checked exhaustively. Phase 8's dashboard will reuse the same planner, so
hardware and marketing share one invariant.

Phase and topology stay separate: `displayTopology` says what is drawn,
`phase` says where the switching sequence has reached. BREAKING still displays
the OLD topology, because naming the new one while any old conductor remains
drawn would be a false claim.

### Topology engine (Phase 3)
`data/topologies.ts` → `deriveTopologyGraph` → `routeConductor` → `TopologyDiagram`.
Data defines topology, logic derives connectivity, geometry routes it, SVG renders
it — four concerns, four files, no component interpreting nested arrays while it
draws. Verified by `npm run verify:topology` (60 logic-level checks, no test
framework installed). `TopologyDiagram` is pure: it may never import `lib/esp32`,
the dashboard, or anything hardware-aware.

### Motion mechanism (added Phase 2)
Below-the-fold entrances use `<Reveal>` — a client wrapper whose children stay
server-rendered — over `lib/hooks/useReveal` (IntersectionObserver, once, then
disconnected). Content is never trapped behind motion: the hidden state exists
only inside `prefers-reduced-motion: no-preference`, a `<noscript>` rule in the
root layout forces the final state, and a missing IntersectionObserver reveals
immediately. The same principle governs the shading sweep — its resting state is
the final position, so the animation only plays *toward* what is already correct.

### The public site is ONE page
Technology, ARC-6, Validation, About, Team, Mentors and Contact are **sections of
the homepage**, not routes. Primary navigation scrolls; it does not navigate.
Hrefs are written `/#id` so they also resolve from `/dashboard`.

`/dashboard` is the sole exception and stays a separate route — it is an
operational interface, not part of the narrative. `components/technical/` may be
shared into it; nothing marketing-side may import `lib/esp32/`.

The provisional `/technology`, `/arc-6`, `/validation`, `/about`, `/team` and
`/contact` routes remain in place but are no longer linked from the header. They
cost nothing and can become genuine deep-dive pages later, once the homepage is
complete.

**Verified toolchain — this is the implementation, not a plan:**
Node 25.8.2 · npm 11.11.1 · **Next.js 16.3.1** · **React 19.2.8** ·
Tailwind CSS 4.3.3 · TypeScript 5.9 · `geist` 1.7.2.

Next 16 is kept deliberately. No compatibility problem was found: App Router,
`next/font/local` via the `geist` package, `next/image` with AVIF/WebP output,
`turbopack.root`, and typed metadata all behave as the architecture assumes. The
one Next 16 behaviour that required configuration is `images.qualities` — a
`quality` prop is rejected unless the value is declared in `next.config.ts`.

### Phase 0 review — corrections applied to this document
1. **Telemetry model split three ways** (§10). Summing six module readings is not
   the array output; what combines and how depends on the active topology.
2. **Operating mode is not a topology** (§11). AUTO/MANUAL and SAFE_OFF/6P/2S3P/3S2P
   are orthogonal axes and are never collapsed into one value.
3. **uPlot rationale restated** without a comparative performance claim.
4. **Homepage reduced from 18 sections to a 14-section executive narrative** (§6);
   depth moves to the subpages.
5. **ESP32 connection: Option A** (local HTTP on the demo LAN) is the decision for
   the current prototype; the transport abstraction stays so a bridge or cloud
   transport can replace it without touching the UI.
6. **Existing GET-style firmware routes are preserved**; the protocol is not
   redesigned for the website's convenience.
7. **Contact is `mailto:` at launch**; Resend is not added.

---

## 1. Technical stack

| Layer | Choice | Why |
|---|---|---|
| Framework | **Next.js 16.3.1 (App Router)** | RSC by default keeps the marketing site nearly JS-free; the dashboard opts into `"use client"` in one isolated subtree. Route-level metadata, `next/font`, `next/image`. |
| Language | **TypeScript 5.9, `strict: true` + `noUncheckedIndexedAccess`** | Telemetry and topology correctness is the whole point of this product. |
| Styling | **Tailwind CSS v4** with a token layer in `@theme` | v4's CSS-first config means design tokens are real CSS custom properties, usable inside SVG and raw CSS as well as utilities. One source of truth. |
| Motion | **No animation library initially.** Custom `useReveal` / `useSequence` hooks + CSS transitions | Every animation in the brief is opacity, transform, `stroke-dashoffset`, or a stepped state machine. All are native. Reserve `motion` (Framer) for the topology morph only if hand-rolling proves fragile — a decision made at Phase 4, not now. |
| Live charts (dashboard) | **uPlot** (~45 kB) | Lightweight, efficient real-time time-series rendering with low update overhead. |
| Static charts (validation) | **Custom SVG components** | Validation plots must match the diagram design language exactly, render server-side, and print cleanly. No library. |
| Icons | Hand-authored SVG set (~15 glyphs) | Icon packs drag in a visual language that isn't ours. |
| Contact form | **`mailto:`** at launch | Decided at Phase 0 review. No API key, no verified domain, no extra dependency. Upgradeable to a Route Handler later. |
| Lint/format | ESLint (next config) + Prettier + `prettier-plugin-tailwindcss` | |
| Deploy | **Vercel** for the public site. Dashboard has a deployment caveat — see §21.1. | |

**Explicitly rejected:** Three.js / WebGL / R3F, GSAP, Lenis smooth-scroll, shadcn/ui, any icon package, any UI kit. None is justified by the brief, and each would push the site toward the generic look we are trying to avoid.

Total runtime dependencies: `next`, `react`, `react-dom`, `geist` (self-hosted variable fonts), and — from Phase 8 — `uplot` + `uplot-react`. That is the entire list.

**Class-collision rule.** `cn()` joins class names; it does not resolve Tailwind
conflicts. Two utilities in the same property group (`hidden` vs `inline-flex`,
`grid-cols-12` vs `grid-cols-3`) have equal specificity and are resolved by
stylesheet order, not argument order — so a `className` override silently loses.
Therefore: **a component owns its property groups, and callers never override
them.** Wrap for visibility (`<div className="hidden lg:flex">`), and use a plain
grid rather than overriding `<Grid>`'s columns. Both failure modes were hit and
fixed during Phase 1.

---

## 2. Folder architecture

```
revarq/
├── app/
│   ├── layout.tsx                 root: fonts, tokens, <Nav>, <Footer>, base metadata
│   ├── page.tsx                   homepage (§6)
│   ├── globals.css                @theme tokens, base layer, keyframes
│   ├── opengraph-image.tsx        generated OG card
│   ├── icon.svg / apple-icon.png
│   ├── sitemap.ts  robots.ts
│   ├── technology/page.tsx
│   ├── arc-6/page.tsx
│   ├── validation/page.tsx
│   ├── about/page.tsx
│   ├── team/page.tsx
│   ├── contact/page.tsx
│   ├── dashboard/
│   │   ├── layout.tsx             noindex, no marketing chrome, Esp32Provider
│   │   └── page.tsx               "use client" boundary starts here
│   └── api/
│       └── contact/route.ts
│
├── components/
│   ├── layout/                    Nav, MobileNav, Footer, SkipLink, SectionShell
│   ├── home/                      one component per homepage section (§6)
│   ├── technology/                deep-dive sections reused by /technology and /arc-6
│   ├── technical/                 the diagram system (§7) — pure, prop-driven, no data fetching
│   ├── dashboard/                 telemetry UI (§8) — client only
│   ├── charts/                    ValidationPlot (SVG), LiveChart (uPlot wrapper)
│   └── ui/                        primitives (§5)
│
├── data/
│   ├── navigation.ts  team.ts  mentors.ts  roadmap.ts
│   ├── topologies.ts              declarative electrical definitions (§7)
│   ├── applications.ts  principles.ts  architecture-layers.ts
│   └── validation/                real measurement JSON/CSV, once supplied
│
├── lib/
│   ├── esp32/                     client.ts · transport.ts · endpoints.ts · mock.ts
│   ├── telemetry/                 derive.ts (array totals) · format.ts · status.ts
│   ├── topology/                  graph.ts (strings → conductors) · geometry.ts (paths)
│   └── hooks/                     useReveal · useSequence · useReducedMotion · usePolling
│
├── types/
│   ├── telemetry.ts  topology.ts  esp32.ts  content.ts
│
├── public/
│   ├── brand/  product/  prototype/  team/  mentors/  og/
│
└── docs/
    ├── ARCHITECTURE.md            this file
    └── ESP32-API.md               the firmware contract (§9)
```

**Rule:** `components/technical/` never imports from `lib/esp32/`. Diagrams take props. That is what lets the same `<TopologyDiagram>` render a static marketing explainer *and* the live dashboard state.

---

## 3. Design-system architecture

Tokens live once, in `app/globals.css` under `@theme`, and are consumed by Tailwind utilities, raw CSS, and `fill=`/`stroke=` inside SVG.

### Product imagery — blending, not framing
The ARC-6 render must read as an object in the page, not a picture beside the
text. Three measurements drive that:

1. **The studio sweep is a vignette, not a flat field.** Edge means: `#F0E7DC`
   left, `#E2D7CC` top, `#DAD0C6` bottom, `#CCC2B7` right. No single page colour
   can match all four.
2. **The hardware runs flush to the right edge** (darkest pixel in the final 12px
   column measures 112/255), so that edge can never be feathered — it must bleed
   off-viewport instead. It does, at every breakpoint.
3. **The other three edges have 10.3% / 8.4% / 10.4% clear margin**, so a
   9% / 7% / 6% feather provably cannot touch product geometry.

`--color-hero-surface: #F3ECE3` matches the left edge to within rgb(3, 5, 7) —
the boundary nearest the text, and the most scrutinised. A truer overall match
(`#E4DACF`) was rejected because it drops `text-3` and `accent-ink` below WCAG AA.

The hero also carries `-mt-16 lg:-mt-20` with matching top padding, so the
surface runs behind the sticky header rather than leaving a pale band of body
canvas across the top of the page.

### Product imagery — negative-space handling
The ARC-6 hero render is 1672×941 with the product occupying only x 558→1672
(33.4%→100%) and y 96→881. Blindly using `object-cover` in a narrow column would
have either shrunk the product or cropped the array.

Instead the dead left third is removed **once, at the master**, by cropping to
`1242x941+430+0`. That keeps the full product bounding box (1114×785) with a
128px breathing margin, ships no pixels the layout throws away, and lets the
component render at the image's natural aspect (1.32) with no `object-fit`
cropping at any breakpoint. The same measure-then-crop step applies to every
Category A visual.

### Surfaces
| Token | Value | Used by |
|---|---|---|
| `--color-canvas` | `#F7F5F1` | default page background |
| `--color-paper` | `#FCFBF9` | Validation section (near-white, scientific) |
| `--color-tint` | `#F1EDE6` | Mentors, alternating bands |
| `--color-graphite` | `#111827` | dark sections: Reconfiguration, Dashboard, Contact |
| `--color-ink` | `#0B0F17` | footer, deepest layer |

### Text
`--color-text` `#111827` · `--color-text-2` `#4B5563` · `--color-text-3` `#6B7280`
On dark: `--color-text-inv` `#F7F5F1` · `--color-text-inv-2` `#9CA3AF`

### Accent — with a contrast correction
`--color-accent` `#FF8A00` is the brand orange, but **`#FF8A00` on `#F7F5F1` measures ≈2.1:1 and fails WCAG AA for text.** So the system splits it:

- `--color-accent` `#FF8A00` — fills, rules, indicators, and text **on dark only** (7.4:1 on `#111827`) ✓
- `--color-accent-ink` `#A85400` — the orange used for text on light surfaces (4.9:1) ✓
- `--color-accent-wash` `rgba(255,138,0,0.08)` — the only permitted orange background

### Status (module + system states)
`--color-normal` `#3F7D5C` · `--color-shaded` `#B7791F` · `--color-fault` `#B3453A` · `--color-idle` `#9CA3AF` · `--color-safe` = graphite outline, no fill (SAFE/OFF must read as *absence of energisation*, never as a colour).

### Lines
`--line-hairline` `rgba(17,24,39,0.10)` · `--line` `rgba(17,24,39,0.16)` · `--line-strong` `rgba(17,24,39,0.28)`
Dark equivalents at `rgba(247,245,241, …)`.

### Conductors (diagram-specific)
`--wire-idle` `rgba(17,24,39,0.22)` · `--wire-live` `--color-graphite` · `--wire-positive` `--color-accent` · `--wire-negative` `--color-text-2`. Stroke widths: 1.5 signal / 2.5 conductor / 4 bus.

**Colour budget check:** canvas + paper + tint ≈ 74% of vertical page area, graphite/ink ≈ 18%, accent ≈ 8% — inside the 70/20/10 target from the brief.

---

## 4. Typography

**One pairing, self-hosted via `next/font/local` — zero external requests, zero CLS.**

- **Geist Sans (variable)** — headings and body. Neutral, tight, industrial; drawn for technical interfaces.
- **Geist Mono (variable)** — section numbers, telemetry readouts, units, topology labels, axis ticks. The mono is *functional*, not decorative: telemetry needs tabular figures so digits don't jitter at 1 Hz.

*(Substitute Inter Variable + IBM Plex Mono if you'd rather not use Geist. Same roles, same metrics strategy.)*

### Scale
| Role | Size | Tracking / leading |
|---|---|---|
| `display-1` hero | `clamp(3.25rem, 7.2vw, 6.875rem)` → 52–110px | `-0.032em` / `0.94` |
| `display-2` core statement | `clamp(2.5rem, 5.2vw, 4.5rem)` → 40–72px | `-0.028em` / `1.02` |
| `h2` section | `clamp(2rem, 3.6vw, 3.25rem)` → 32–52px | `-0.022em` / `1.08` |
| `h3` | `clamp(1.375rem, 2vw, 1.75rem)` | `-0.015em` / `1.2` |
| `body-lg` lede | `1.1875rem` (19px) | `1.6` |
| `body` | `1.0625rem` (17px) | `1.65` |
| `caption` | `0.875rem` (14px) | `1.5` |
| `label` mono | `0.75rem` (12px) | `0.14em`, uppercase |
| `readout` mono | `1.5rem`–`2.5rem`, `font-variant-numeric: tabular-nums` | `1` |

**Measure:** every prose block `max-width: 62ch` (≈640px). Enforced by the `<Prose>` primitive, not by ad-hoc classes.

---

## 5. Spacing, grid, and reusable primitives

**Spacing:** 4px base. Scale `4 8 12 16 24 32 48 64 96 128 160 192 240`.
**Section rhythm:** `padding-block` = 96px mobile → 128px tablet → 176px desktop. Dark sections get +32px (dark ground reads tighter).

**Grid:** 12 columns, gutter 24px (20px mobile). Page container `max-width: 1440px`, content column `max-width: 1240px`. A recurring **technical margin** motif: a narrow left rail carrying the mono section number (`01` … `18`) and a hairline, aligned to column 1 on ≥1024px, collapsing above the heading on mobile. This single device gives the whole site its engineering-document rhythm without dividers everywhere.

### UI primitives (`components/ui/`)
| Primitive | Notes |
|---|---|
| `Button` | `variant: solid \| outline \| ghost \| link`, `tone: dark \| accent \| inverse`. Hover = 120ms background/border shift only. No lift, no scale, no glow. |
| `SectionShell` | `id`, `index`, `surface: canvas\|paper\|tint\|graphite\|ink`, `label`, `title`, `lede`. Owns the section number rail, vertical rhythm, and `scroll-margin-top`. Every section uses it — this is what keeps 18 sections coherent. |
| `SectionLabel` | mono, uppercase, tracked, with a 24px accent rule |
| `Prose` | measure-constrained rich text |
| `StatusDot` / `StatusPill` | drives from `PanelStatus`; shape + text, never colour alone |
| `Readout` | value · unit · label, tabular numerals, `null` → `—` (never `NaN`) |
| `KeyValue` | mono definition list for spec blocks |
| `Disclosure` | progressive technical detail on the architecture diagram |
| `Figure` | image/diagram + numbered caption (`Fig. 04 — …`) |
| `Callout` | one restrained variant, used for "Validation in progress." |
| `Tabs` / `SegmentedControl` | topology selector; roving-tabindex, ARIA tabs pattern |

---

## 6. Homepage component architecture

Fourteen sections, not eighteen. The homepage is the **executive narrative**; depth
lives on `/technology`, `/arc-6`, `/validation`, `/about` and `/team`. Components
take a `depth: "summary" | "full"` prop and are shared between the two, so nothing
is written twice and a section can move to a subpage without a rewrite.

`app/page.tsx` is a server component. Client boundaries are marked ⚡ — everything
else ships zero JavaScript.

| # | Section | Surface | Client? | Phase |
|---|---|---|---|---|
| 01 | Hero | canvas | — (CSS-only reveal) | **1 ✓** |
| 02 | Core idea — *Solar generation is dynamic.* | canvas | — | 2 |
| 03 | The problem — mismatch and shading | canvas | ⚡ | 2 |
| 04 | Introducing ARC-6 | canvas | — | 2 |
| 05 | How it works — Sense·Analyze·Decide·Reconfigure·Verify | canvas | ⚡ | 4 |
| 06 | Module-level sensing — PV1–PV6 → edge controller | canvas | ⚡ | 4 |
| 07 | Adaptive reconfiguration + supported topologies | **graphite** | ⚡ | 3–4 |
| 08 | System architecture | canvas | ⚡ | 5 |
| 09 | Built in hardware — real prototype | tint | — | 5 |
| 10 | Software — dashboard preview | **graphite** | — | 5 |
| 11 | Validation | **paper** | — | 6 |
| 12 | Roadmap | canvas | — | 6 |
| 13 | About REVARQ + team / mentors preview | canvas | — | 7 |
| 14 | Contact | **ink** | — | 7 |

Supported topologies merge into section 07 rather than standing alone: the
reconfiguration animation and the four static diagrams are the same component in
two modes, so presenting them together is both shorter and more honest.

---

## 7. Technical-diagram architecture — *correctness by construction*

The four topology diagrams, the reconfiguration animation, and the live dashboard state are **one system, not six drawings.**

### 7.1 Declarative electrical model
A topology is defined by its strings. Conductors are *derived*, never hand-drawn:

```ts
// data/topologies.ts
export const TOPOLOGIES: Record<TopologyId, Topology> = {
  P6:      { id: "P6",      label: "6P",       strings: [[1],[2],[3],[4],[5],[6]] },
  S2P3:    { id: "S2P3",    label: "2S3P",     strings: [[1,2],[3,4],[5,6]] },
  S3P2:    { id: "S3P2",    label: "3S2P",     strings: [[1,2,3],[4,5,6]] },
  SAFE_OFF:{ id: "SAFE_OFF",label: "SAFE/OFF", strings: [] },
};
```

`lib/topology/graph.ts` expands `strings` into conductors by one rule set:
1. within a string, `PVn(−) → PVn+1(+)` in sequence;
2. string head `(+)` → `BUS+`; string tail `(−)` → `BUS−`;
3. `strings: []` → no conductors, and the output contactor renders open.

This makes 2S3P and 3S2P **electrically impossible to draw wrong**, and it means a new topology is four lines of data, not a new SVG.

### 7.2 Fixed geometry
`lib/topology/geometry.ts` places PV1–PV6 at six *permanent* coordinates in one viewBox. Every diagram — 6P, 2S3P, 3S2P, SAFE/OFF, the animation, the dashboard — uses those same coordinates. Modules never move; only conductors change. That is precisely the point the brief wants the animation to make, and here it is enforced by the architecture rather than by discipline.

### 7.3 Components (`components/technical/`)
- `PvModule` — **built in Phase 2.** One module in a 120x76 viewBox: `id`,
  `status`, `variant` (`detail` | `schematic`), `showLabel`, `showTerminals`,
  `shadeExtent`, `animateShade`, optional `title` (omit it and the SVG renders
  decorative, which is what a composed figure wants). Status drives cell opacity;
  FAULT is an outline condition so it survives greyscale. Strokes use
  `vector-effect: non-scaling-stroke` and stay legible down to 150px wide.
  Consumes `ModuleStatus`/`PanelId` from `types/telemetry.ts`, the same vocabulary
  the Phase 8 telemetry contract will build on.
- `Conductor` — a routed path; `state: idle | live | energising | breaking`; animates via `stroke-dashoffset`.
- `BusBar`, `Contactor` (open/closed glyph), `Terminal`
- `TopologyDiagram` — `{ topology, telemetry?, showLabels, variant }`. **The one component behind all four static diagrams and the live dashboard view.**
- `ReconfigurationSequence` — drives `TopologyDiagram` through a state machine whose only legal path between two topologies passes through `SAFE_OFF`. Break-before-make is therefore structurally guaranteed; two topologies can never be shown energised at once because the machine has no transition that permits it.
- `SignalPath` — sensing lines, module → controller
- `ArchitectureStack` — the 8-layer diagram with `Disclosure` detail
- `SwitchingTimeline` — disconnect → SAFE/OFF → configure → verify → new topology

Everything is inline SVG in a token-coloured, `currentColor`-aware, `viewBox`-scaled coordinate system. **No raster diagrams, ever.**

---

## 8. Dashboard architecture

Four layers, strictly one-directional:

```
components/dashboard/*        presentational, props only
        ↑
useArc6()  (React context)    connection state · telemetry · command dispatch
        ↑
lib/esp32/client.ts           typed API: getTelemetry, setTopology, setMode, …
        ↑
lib/esp32/transport.ts        HTTP + timeout + AbortController + backoff
        ↑
ARC-6 ESP32 controller
```

**Composition**
`ConnectionBar` (state, IP, reconnect) · `ArraySummary` (total V/I/P, average V/I, active modules) · `PanelGrid` → 6 × `PanelCard` (V, I, P, status) · `TopologyControl` (AUTO · OFF · 6P · 2S3P · 3S2P) · `LiveTopologyView` (reuses `TopologyDiagram`) · `RelayState` · `LiveChart` × N · `Diagnostics` (Wi-Fi RSSI, uptime, last command, raw payload) · `Settings` (ESP32 host, poll interval — persisted to `localStorage`).

**Command safety mirrors the hardware story.** Changing topology from the UI: `confirm → optimistic SAFE/OFF → POST command → poll until reported topology matches → VERIFIED`, with a timeout that surfaces `UNVERIFIED` rather than silently claiming success. A queue of depth 1 prevents overlapping commands.

**States, all explicit** (§51 of the brief): `IDLE · RESOLVING · CONNECTED · DEGRADED · DISCONNECTED · TIMEOUT · SENSOR_FAULT · NO_DATA · RETRYING(n)`. Every telemetry field is `number | null`; `Readout` renders `null` as `—`. Charts render an empty axis with "No data" — never a broken path, never `NaN`.

**Mock transport** (`lib/esp32/mock.ts`) generates plausible-shaped telemetry so the dashboard is fully developable and demonstrable with no hardware attached. It is selected by env flag and **labelled "SIMULATED — not measured data"** on screen at all times, so it can never be mistaken for real measurement.

---

## 9. ESP32 API abstraction

```ts
// types/esp32.ts
export interface Esp32Config { host: string; port?: number; timeoutMs: number; pollMs: number; }

export interface Esp32Transport {           // swappable: direct HTTP | bridge | cloud
  request<T>(path: string, init?: RequestInit): Promise<Result<T>>;
}

export interface Arc6Client {
  getTelemetry(): Promise<Result<SystemTelemetry>>;
  getStatus():    Promise<Result<ControllerStatus>>;
  setTopology(t: TopologyId): Promise<Result<CommandAck>>;
  setMode(m: OperatingMode): Promise<Result<CommandAck>>;
  reconnectWifi(): Promise<Result<CommandAck>>;
  getDiagnostics(): Promise<Result<Diagnostics>>;
}

export type Result<T> =
  | { ok: true;  data: T; latencyMs: number }
  | { ok: false; error: Esp32Error };        // never throws into the UI

export type Esp32Error =
  | { kind: "TIMEOUT" } | { kind: "NETWORK" } | { kind: "HTTP"; status: number }
  | { kind: "PARSE"; raw: string } | { kind: "MIXED_CONTENT" } | { kind: "NOT_CONFIGURED" };
```

- Host is **configuration, never a literal in a component.** Default from `NEXT_PUBLIC_ESP32_HOST`, overridable at runtime in the dashboard UI, persisted to `localStorage`.
- One `usePolling` hook: single in-flight request, `AbortController` per cycle, exponential backoff 1s→2s→4s→8s (cap 15s) on failure, immediate reset on success, pauses on `visibilitychange`.
- A Zod-style hand-rolled parser validates every payload at the boundary. A malformed field becomes `null` + a `SENSOR_FAULT` flag; it never propagates as `undefined` into a chart.
- `docs/ESP32-API.md` will hold the endpoint contract — **I need you to confirm the firmware's actual routes and JSON shape (§21.4); I will not invent them.**

---

## 10–11. Core type definitions

**The correction that matters.** Module readings and array output are different
physical quantities. Six modules in parallel do not produce `V1 + … + V6`, and what
may legitimately be derived changes with the active topology. The types therefore
separate three concepts, and nothing in the UI may present one as another.

```ts
// types/telemetry.ts
export type PanelId = 1 | 2 | 3 | 4 | 5 | 6;
export type PanelStatus = "ACTIVE" | "SHADED" | "OFF" | "FAULT" | "NO_DATA";

/** A. What each INA219 actually measures, at its own module. */
export interface ModuleTelemetry {
  id: PanelId;
  voltage: number | null;   // V
  current: number | null;   // A
  power:   number | null;   // W
  status:  PanelStatus;
  sensorOk: boolean;        // sensor responded on its mux channel
}

/** B. What is measured at the array output, OUT+ → OUT−.
 *  If the prototype has no dedicated output sensor, every field stays null and
 *  the UI says so. These values are never synthesised from module readings. */
export interface ArrayOutputTelemetry {
  voltage: number | null;
  current: number | null;
  power:   number | null;
  /** False when no output measurement path exists in hardware. */
  measured: boolean;
}

/** C. What may legitimately be computed from module readings alone. */
export interface DerivedModuleMetrics {
  averageModuleVoltage: number | null;
  averageModuleCurrent: number | null;
  sumModulePower: number | null;      // sum of measured module powers — not array output
  activePanels: number;
  minModuleVoltage: number | null;
  maxModuleVoltage: number | null;
  /** max−min spread across reporting modules; a mismatch indicator, not a yield claim. */
  voltageSpread: number | null;
}

export interface SystemTelemetry {
  modules: ModuleTelemetry[];         // always length 6, padded with NO_DATA
  output: ArrayOutputTelemetry;
  derived: DerivedModuleMetrics;      // computed in lib/telemetry/derive.ts
  topology: TopologyId;
  mode: OperatingMode;
  switchState: SwitchState;
  timestamp: number;                  // client receipt time
}
```

```ts
// types/topology.ts

/** Electrical configuration. AUTO is deliberately absent — it is not a topology. */
export type TopologyId = "SAFE_OFF" | "P6" | "S2P3" | "S3P2";

/** How the topology is being chosen. Orthogonal to TopologyId. */
export type OperatingMode = "AUTO" | "MANUAL";

/** Where the system is in a transition. */
export type SwitchState =
  | "SETTLED" | "BREAKING" | "CONFIGURING" | "VERIFYING" | "UNVERIFIED";

export interface Topology {
  id: TopologyId;
  label: string;                      // "6P" | "2S3P" | "3S2P" | "SAFE/OFF"
  strings: PanelId[][];               // [] = isolated
  seriesCount: number;
  parallelCount: number;
  description: string;
}
```

**Mode and topology are orthogonal everywhere** — types, API, dashboard, charts,
diagnostics, history. The dashboard displays them as three separate readouts:

```
MODE              CURRENT TOPOLOGY        SWITCH STATE
AUTO              3S2P                    SETTLED
```

The legal transition path is the only one the state machine can express:

```
CURRENT TOPOLOGY → BREAKING → SAFE/OFF → CONFIGURING → NEW TOPOLOGY → VERIFYING → SETTLED
```

Break-before-make is a property of the type system and the machine, not of
discipline. Two incompatible topologies can never be shown energised together
because no transition permits it.

---

## 12. Team / mentor data architecture

```ts
// types/content.ts
export interface Person {
  id: string;
  name: string;
  role: string;
  discipline: string;
  bio?: string;
  image?: string;              // undefined → initials monogram, never a stock photo
  links?: { linkedin?: string; email?: string; portfolio?: string };
  lead?: boolean;
}

export interface Mentor extends Omit<Person, "role" | "lead"> {
  designation: string;
  organization: string;
  mentorshipArea: string;
}
```

`data/team.ts` and `data/mentors.ts` are the only sources. Unknown fields ship as the literal strings `"[MENTOR NAME]"`, `"[DESIGNATION]"`, `"[ORGANIZATION]"`, `"[MENTORSHIP AREA]"` — and a dev-only build check greps for `[` in these files and prints a warning, so no placeholder can reach production unnoticed. **No mentor, credential, affiliation, or link will be invented.**

Mentor layout adapts to count: 1–2 → editorial two-column profiles; 3–6 → restrained grid; 7+ → compact rows. Mentors are typographically quieter than the team, per the brief.

---

## 13. Asset organisation

```
public/
├── brand/        logo-wordmark.svg, logo-mark.svg, favicon set, og-default.png
├── product/      arc6-hero.avif|webp, dynamic-conditions.avif, arcx-concept.avif   (Category A)
├── prototype/    bench-01…n.avif  detail-*.avif  dashboard-screen.avif            (Category C)
├── team/         <id>.avif (1:1, ≥800px)
└── mentors/      <id>.avif (1:1, ≥800px)
```

All raster assets: AVIF + WebP, served through `next/image` with explicit `width`/`height` (zero CLS), `priority` on the hero only, `loading="lazy"` + `sizes` everywhere else. Diagrams are inline SVG components, never files.

---

## 14. Responsive strategy

Breakpoints `sm 480 · md 768 · lg 1024 · xl 1280 · 2xl 1440`. Verified at 360 / 390 / 430 / 768 / 1024 / 1280 / 1440.

Not a shrink — specific behavioural changes:
- **Hero** — two-column becomes stacked; headline `clamp` floors at 52px; product image drops below the CTAs.
- **Module grid** — 3×2 desktop → 2×3 at 768 → 2×3 compact at 390 with telemetry beneath rather than beside each module.
- **Topology diagrams** — retain the 3×2 module geometry at every size (recognisability matters more than fit); the SVG scales by `viewBox`, stroke widths use `vector-effect: non-scaling-stroke` so conductors stay legible at 360px. Labels shorten via a `variant="compact"` prop, they do not shrink to unreadable.
- **Architecture stack** — vertical at all sizes; the disclosure detail moves from a side column to inline accordions below `lg`.
- **Dashboard** — 6-up panel grid → 2-up; charts get `overflow-x: auto` in their own container; controls become a sticky bottom bar with ≥44px targets.
- **Section rail** — the mono section number moves from the left rail to above the heading below `lg`.
- Global guard: `overflow-x: clip` on `body` plus a CI check that no element exceeds viewport width at 360px.

---

## 15. Animation strategy

Every animation must answer *"what does this help the visitor understand?"* The full inventory:

| Where | Motion | Understanding it delivers |
|---|---|---|
| Section entry | opacity 0→1, `translateY(12px)→0`, 400ms, 60ms stagger | grouping |
| Problem | one module dims + a shading mask sweeps once | this module differs |
| Module sensing | 8-step sequence: modules → PV1 telemetry → signal path draws → …PV6 → convergence → statement | the controller sees each module independently |
| Control principle | scroll-linked progress through 5 stages | it is an ordered loop |
| Reconfiguration | conductors retract to SAFE/OFF, hold, new conductors draw | **break-before-make** |
| Topology selector | conductor morph between selected states | same modules, different wiring |
| Architecture | layers assemble top-down on scroll | signal flow direction |
| Switching timeline | stepped progress | switching is sequenced, not instant |
| Dashboard | 150ms value cross-fade, status colour transition | a reading changed |

Implementation: `useReveal` (IntersectionObserver, `once: true`) and `useSequence` (index-stepped state machine). Durations 150 / 250 / 400 / 600ms; easing `cubic-bezier(0.22, 1, 0.36, 1)`; nothing loops; nothing floats; no parallax; no particles; no cursor effects; no scroll-jacking.

**`prefers-reduced-motion: reduce`** → all reveals resolve instantly to final state; sequences render fully complete; the reconfiguration animation becomes a stepper with Previous/Next and a text description of each state. **No information exists only inside motion** — every animated diagram has a static equivalent and a text description present in the DOM at all times.

---

## 16. Accessibility strategy

- Semantic landmarks; exactly one `<h1>` per route; no skipped heading levels; `<section aria-labelledby>` throughout.
- Skip link; visible focus ring (`2px --color-accent-ink` + 2px offset) never removed; logical tab order; mobile nav is a focus-trapped dialog with Escape.
- **Contrast:** the `--color-accent-ink` split in §3 exists specifically so orange text passes AA on off-white. Body text 13.6:1. Status is never communicated by colour alone — always colour + shape + text label.
- **Diagrams:** every SVG carries `role="img"` with `<title>` and `<desc>`; each topology additionally renders a visually-hidden description ("2S3P: three parallel strings, each of two series-connected modules — PV1–PV2, PV3–PV4, PV5–PV6"). Telemetry has a visually-hidden `<table>` equivalent.
- **Dashboard:** controls are real `<button>`s; topology selector uses the ARIA tabs pattern with roving tabindex; connection-state changes announce via `aria-live="polite"`; a topology command result announces via `aria-live="assertive"`. Live telemetry values are **not** in a live region (it would flood a screen reader) — an on-demand "read current values" control is provided instead.
- Target: axe-clean, keyboard-complete, AA throughout.

---

## 17. SEO architecture

- Root `metadata` with `metadataBase`, `title.template` `"%s | REVARQ"`, default `"REVARQ | Adaptive Photovoltaic Array Reconfiguration"`, the approved description, canonical per route.
- Open Graph + Twitter `summary_large_image`, generated via `opengraph-image.tsx` (ImageResponse) so every route gets an on-brand card without a designer round-trip.
- **JSON-LD:** `Organization` (name, tagline, `foundingLocation: India`, contact) + `WebSite`. Deliberately **not** `Product` with `offers` — ARC-6 is not for sale, and marking it as a commercial product would be a false signal to both crawlers and evaluators. `/arc-6` uses `CreativeWork`/`TechArticle` framing instead.
- `sitemap.ts`, `robots.ts`. **`/dashboard` is `noindex, nofollow`** — it is an instrument, not content, and it must never appear in search results.
- Full favicon set from `brand/`. No keyword stuffing; copy stays in the measured register of §46 of the brief.

---

## 18. Assets I need from you (I cannot create these)

**Blocking for the sections named:**
1. **REVARQ logo** — wordmark + mark, SVG, light and dark. *(Blocks nav, footer, favicon, OG.)*
2. **ARC-6 hero visual** — the approved product render, exactly six PV modules. *(Blocks §01.)*
3. **Prototype photography** — bench overview + 4–6 details (sensing board, mux, ESP32, relay matrix, array output, wiring). Category C evidence; I will not substitute a render. *(Blocks §11.)*
4. **Dashboard screenshot** — real, from the working interface. *(Blocks §12.)*
5. **Team data** — name, role, discipline, 2–3 line bio, photo, real links only. *(Blocks §18, `/team`.)*
6. **Mentor data** — name, designation, organisation, mentorship area, photo, optional bio/LinkedIn. Placeholders ship until supplied. *(Blocks Mentors.)*
7. **Contact email** and which enquiry categories are real. *(Blocks Contact.)*
8. **Validation measurements** — CSV/JSON from actual bench runs, with units and conditions. Until supplied, `/validation` renders the plot frames with "Validation in progress." and no fabricated series. *(Blocks §14.)*
9. **ESP32 firmware endpoints** — see §21.4.

**Optional:** dynamic-conditions environmental visual (§04), ARC-X concept render (Roadmap), acknowledgements list.

---

## 19. Built entirely in SVG/code — no assets needed

6P · 2S3P · 3S2P · SAFE/OFF diagrams · the reconfiguration animation · module-level sensing grid and signal paths · the 8-layer system architecture · the switching timeline · Sense/Analyze/Decide/Reconfigure/Verify · the roadmap · all validation plot frames and axes · all icons · all status indicators · the shading illustration in §03 · the section-number rail · OG cards.

That is roughly **80% of the site's visual surface generated from code** — editable, correct, and weightless.

---

## 20. Implementation phases

| Phase | Contents | Gate |
|---|---|---|
| **1** | Project init, tokens, typography, grid, `SectionShell`, UI primitives, Nav + Footer, **Hero** | **You approve the visual language here before it propagates.** |
| **2** | §02–05: Core statement, Problem, Dynamic conditions, ARC-6 intro | narrative + editorial layout locked |
| **3** | `components/technical/` foundation: model, geometry, `PvModule`, `Conductor`, `TopologyDiagram`; §09 four diagrams | **electrical correctness reviewed by you** |
| **4** | §06 Module sensing, §07 Control principle, §08 Reconfiguration (signature), §13 Switching | motion language locked |
| **5** | §10 Architecture, §11 Hardware, §12 Dashboard preview | needs prototype photography |
| **6** | §14 Validation, §15 Applications, §16 Roadmap | real data or explicit "in progress" |
| **7** | §17 About, Principles, Mission/Vision, §18 Team, Mentors, Contact, Footer | needs team/mentor data |
| **8** | ESP32 client + transport + mock, `/dashboard` full build | needs firmware contract |
| **9** | `/technology`, `/arc-6`, `/validation`, `/about`, `/team`, `/contact` subpages | |
| **10** | SEO, OG, a11y audit, Lighthouse, responsive sweep 360→1440, reduced-motion pass | ship |

Phases 3 and 8 are independent of asset delivery — if photography or firmware details are slow, those proceed in parallel and nothing blocks.

---

## 21. Technical conflicts and decisions needing your input

### 21.1 The one that matters — HTTPS site cannot talk to an HTTP ESP32
If the site is deployed to Vercel (`https://…`) and the ESP32 serves plain HTTP on a LAN address, **browsers will hard-block every request as mixed content.** No amount of CORS configuration fixes this. It is the single biggest architectural constraint on `/dashboard`, and it is why the transport layer is abstracted.

Options, all supported by the same `Esp32Transport` interface:

| | Approach | Works when | Effort |
|---|---|---|---|
| **A** | Run the site locally (`next start`) over `http://` on the same Wi-Fi as ARC-6 | on-site demo, judge standing at the bench | none — works day one |
| **B** | Serve the dashboard from the ESP32 itself | always on LAN | firmware work |
| **C** | Local bridge process + Cloudflare Tunnel → HTTPS | remote demo, live public dashboard | ~half a day |
| **D** | ESP32 pushes to MQTT/Supabase; site subscribes | anywhere, always; right answer for ARC-X | largest |

**Decision (Phase 0 review): Option A** for the current prototype — the site runs
locally on the demonstration laptop over `http://`, on the same LAN as ARC-6. No
cloud architecture is built during Phase 1. The `Esp32Transport` abstraction stays
so a secure bridge (**C**) or a telemetry service (**D**) can replace direct HTTP
later without the dashboard UI changing. Opened over HTTPS without a bridge, the
route renders an explicit `MIXED_CONTENT` state explaining how to connect — never
a spinner that hangs. Remote/cloud communication is future platform architecture,
not a website problem.

### 21.2 CORS — resolved
Keep the existing GET-style routes (`/api`, topology commands via query
parameters). Simple `GET` requests avoid `OPTIONS` preflight entirely, so the
firmware protocol is not redesigned to suit the website. `Access-Control-Allow-Origin`
is still required on the ESP32. A structured, authenticated command API is a
future-platform concern, not a prototype one.

### 21.3 Where does `/dashboard` live? — resolved
**Same Next.js app**, isolated behind its own layout and client boundary. Marketing
components never import from `lib/esp32/`; technical diagrams are shared in the
other direction. `app/dashboard/layout.tsx` already carries `noindex`.

### 21.4 Firmware contract — unknown to me
I have no access to the ARC-6 firmware and **will not guess** its routes. I need: base URL/port, endpoint paths, exact JSON field names and units, how AUTO/MANUAL is set, how relay state is reported, whether Wi-Fi reconnect is an endpoint, and typical response latency. If it's easier, paste one raw response from each endpoint and I'll write the contract from that. Until then Phase 8 uses the mock transport and a provisional contract in `docs/ESP32-API.md`.

### 21.5 Smaller decisions
- ~~Contact form~~ — resolved: `mailto:`.
- ~~Fonts~~ — resolved: Geist Sans + Geist Mono, self-hosted via the `geist` package.
- ~~Analytics~~ — resolved: none.
- **Domain** — still needed for `metadataBase`, canonicals and OG. `site.url` currently
  holds a provisional value in `data/site.ts`.
- **Repo** — REVARQ is still untracked; `git init` on request.
- **Roadmap dates** — stages ship unlabelled unless target periods are supplied.
- **`tailwind-merge`** — would make `className` overrides resolve correctly instead of
  losing to stylesheet order (see §1). Declined for now to hold the dependency line;
  the convention in §1 covers it. Raise if the convention starts to chafe.

---

## Standing constraints, encoded rather than remembered

1. No performance figure, efficiency percentage, certification, patent, customer, deployment, partner, award, or publication appears anywhere unless you supply verified evidence.
2. Missing measurements render as **"Validation in progress."**
3. Mock telemetry is always visibly labelled **SIMULATED**.
4. Placeholder people render as bracketed tokens and trip a build warning.
5. ARC-6 is described only as an experimental / proof-of-concept / prototype platform.
6. Real evidence (prototype photos, dashboard screenshots, measured data) is never replaced by generated imagery.

---

**REVARQ · Adaptive Energy. Reconfigured.**
REVARQ ARC-6 — Adaptive Photovoltaic Array Reconfiguration System · Engineered in India
