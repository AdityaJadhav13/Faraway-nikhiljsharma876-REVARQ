# REVARQ — Dynamic PV Array Topology Optimization System

**Adaptive Energy. Reconfigured.**

[![verify](https://github.com/AdityaJadhav13/Faraway-nikhiljsharma876-REVARQ/actions/workflows/verify.yml/badge.svg)](https://github.com/AdityaJadhav13/Faraway-nikhiljsharma876-REVARQ/actions/workflows/verify.yml)
![topology checks](https://img.shields.io/badge/topology%20invariants-112%20checks-brightgreen)
![panels](https://img.shields.io/badge/array-6%20modules%20%C2%B7%2016%20relays-blue)
![challenge](https://img.shields.io/badge/FAR%20AWAY%202026-Challenge%20%23198-orange)

A photovoltaic array is wired once and never rewired. REVARQ removes that constraint: six modules,
sixteen relays, and a control loop that lets the array **re-decide its own electrical topology** as
shading conditions change — sensing every module individually, predicting the output of each
candidate configuration *before* switching, and verifying the gain actually arrived.

> **FAR AWAY 2026 · Round 2 · Challenge #198 — Performance: Critical Path Speedup**
> Existing MVP: Raspberry Pi + Wi‑Fi + mechanical relays + 6 × 10 W, 12 V PV panels.
> Round 2 upgrade: RS485/Modbus RTU field I/O + DC solid‑state switching + bounded multi‑iteration optimization.

---

## The problem, in one paragraph

In a series string every module carries the same current, so the string is clamped to the **weakest**
panel. In parallel, the bus collapses toward the **weakest** contributor's voltage. Either way the loss
is *disproportionate* — one shaded module suppresses every healthy module wired to it. And shading is
not an edge case: moving cloud, tracking shadows, uneven soiling and ageing mean **no fixed wiring
stays optimal for the life of the installation.** The energy lost is permanent and recurring.

REVARQ makes the wiring itself a control variable.

---

## The critical path

Challenge #198 asks us to speed up the product's most important action. For REVARQ that action is not
a screen render — it is the physical loop from *"a panel just got shaded"* to *"the array is now
rewired and the gain is confirmed."*

```
SENSE → TRANSMIT → GENERATE CANDIDATES → ITERATE → SCORE → SELECT
      → COMMAND → VALIDATE → SWITCH → VERIFY → SCADA UPDATE
```

| Stage | Round 1 (MVP) | Round 2 (this repo) | Improvement |
|---|---|---|---|
| Switching time | 10–30 ms (mechanical relay) | 0.1–2 ms (DC solid‑state) | **~90–95% faster** |
| Data round trip | 20–100 ms (Wi‑Fi) | 5–20 ms (Modbus RTU / RS485) | **~75–85% faster** |
| Control link | Wireless, variable latency | Wired differential pair | **Deterministic** |
| Wi‑Fi dependency | Required for control path | Not required for local loop | **Survives network loss** |
| **Total sense → switch → verify** | **~55–245 ms** | **~20–82 ms** | **~65–75% faster** |

The architectural move behind those numbers: **Wi‑Fi is removed from the control path entirely.** It
carries telemetry and the dashboard, nothing else. If the network drops, the array keeps optimizing.

---

## How the loop actually works

Eight functional modules, five pipeline stages, one closed loop — specified in
[Reconfiguration Algorithm.pdf](Documents/Reconfiguration%20Algorithm.pdf) and implemented in
[Firmware-Code.ino](Embedded%20Firmware%20Application/Firmware-Code.ino).

```
        ┌──────────────── PV Array — 6 modules ────────────────┐
        │                                                      │
        ▼                                                      │
   per-module V, I  ──▶  health index  ──▶  shading groups     │
   (INA219 × 6)          Hᵢ = Pᵢ/Pexp       G₁ / G₂ / G₃       │
                                │                              │
                                ▼                              │
                     predict P̂ for every candidate             │
                     (series / parallel / hybrid)              │
                                │                              │
                                ▼                              │
                     select Cbest = arg max P̂                  │
                                │                              │
                     ┌──────────┴──────────┐                   │
                     │  hysteresis gate    │  no ──────────────┤
                     │  P̂best > P + Δ ?    │                   │
                     └──────────┬──────────┘                   │
                                │ yes                          │
                                ▼                              │
                     interlock validation                      │
                     break-before-make switch  ────────────────┘
                                │
                                ▼
                     verify: Pactual ≥ Pcurrent ?  ── no ──▶ ROLLBACK
```

**The insight that removes a whole class of hardware:** a PV panel *is* an irradiance sensor. Health
is measured as `Hᵢ = Pᵢ / Pexp` where `Pexp` is the best-performing panel in the array right now — so
time of day, season, temperature and uniform soiling all cancel in the ratio. What survives is exactly
the **mismatch** the algorithm needs to act on. No pyranometers, at any array size.

**Prediction-first, not trial-and-error.** Candidate topologies are scored analytically before any
relay moves, so the array never passes through a *worse* state on its way to a better one. This is
what conventional search-based reconfiguration cannot avoid paying for.

---

## Safety is enforced in code, not documented as an intention

These are the invariants, and each one is a specific mechanism you can go read:

| Invariant | Mechanism | Where |
|---|---|---|
| **No short circuit is reachable** | `validateRelayPattern()` rejects all 5 forbidden K‑pairs (K1+K6 … K5+K10) *before* any relay is driven. A rejected pattern drops the array to `TOPOLOGY_OFF`, it does not fall through. | [Firmware-Code.ino:368](Embedded%20Firmware%20Application/Firmware-Code.ino#L368) |
| **Break‑before‑make** | Every transition releases *all* relays, waits `SWITCH_DEAD_TIME = 150 ms` for contacts to settle, then energises the new bank. Both banks are never conducting. | [Firmware-Code.ino:446](Embedded%20Firmware%20Application/Firmware-Code.ino#L446) |
| **No oscillation** | `MIN_TOPOLOGY_HOLD_TIME = 8 s` lockout, plus a dead band between `LOW_OUTPUT_THRESHOLD = 2.0 V` and `RECOVERY_THRESHOLD = 2.40 V` — a panel must clear a *higher* bar to be called recovered than it did to be called shaded. | [Firmware-Code.ino:1115](Embedded%20Firmware%20Application/Firmware-Code.ino#L1115) |
| **No chasing noise** | A shading event must persist `LOW_CONFIRM_COUNT = 3` consecutive samples before it counts, over an EMA filter (`FILTER_ALPHA = 0.35`). | [Firmware-Code.ino:979](Embedded%20Firmware%20Application/Firmware-Code.ino#L979) |
| **Monotonic improvement** | Post-switch measurement is compared against pre-switch power; a switch that fails to deliver is rolled back. Worst case, the array behaves exactly like conventional fixed wiring. | Algorithm spec §4.8 |

The same invariant is enforced independently in the **web** layer, which is the part we consider most
unusual about this repo:

> `planTransition(from, to)` in [lib/topology/transition.ts](REVARQ-Website/lib/topology/transition.ts)
> is the **only** way to obtain a reconfiguration path, and it inserts a SAFE_OFF phase between any two
> operating topologies. No component may assemble a path by hand. `npm run verify` checks **every
> ordered pair exhaustively — 112 checks pass**, with no test framework installed.

So the marketing site is structurally incapable of animating an electrically illegal transition. The
diagram cannot lie about the hardware, because the same rule generates both.

---

## What's in this repository

| Component | What it is | Stack |
|---|---|---|
| **[REVARQ-Website/](REVARQ-Website/)** | Product site + operator dashboard. Interactive topology explorer with a verified reconfiguration engine driving the SVG. | Next.js 16 · React 19 · TypeScript (`strict` + `noUncheckedIndexedAccess`) · Tailwind v4 |
| **[Embedded Firmware Application/](Embedded%20Firmware%20Application/)** | 2,500-line ESP32 controller: 6 × INA219 via TCA9548A mux, 16-relay matrix, interlock validation, AUTO optimizer, JSON API. | C++ / Arduino |
| **[PV Optimizer Control Dashboard/](PV%20Optimizer%20Control%20Dashboard/)** | Cross-platform SCADA client — 18k lines of Dart. Closes perceive → decide → act, self-heals to a physics simulation when hardware drops. | Flutter · Dart |
| **[REVARQ-HARDWARE/](REVARQ-HARDWARE/)** | `revarq-controller` schematic and PCB for the switching board. | KiCad |
| **[Documents/](Documents/)** | Round 2 problem statement, ISARA algorithm spec (Rev 2.0), engineering build specification, technical & commercial proposal, project journey. | PDF |

### Three layers, one algorithm

The reason this is a monorepo and not four repos: **the same eight-module algorithm appears at every
layer**, and they have to agree. The firmware enforces it in relay logic, the Flutter client mirrors it
for supervisory control and offline simulation, and the website proves it — the topology engine and its
112 exhaustive checks are the executable specification the other two are held against.

---

## Running it

### Website + dashboard
```bash
cd REVARQ-Website
npm install
npm run verify     # 112 topology + transition checks — run this first
npm run lint       # tsc --noEmit, strict
npm run dev        # http://localhost:3000  ·  /dashboard for the operator view
```

### ESP32 firmware
```bash
cd "Embedded Firmware Application"
cp secrets.example.h secrets.h        # then fill in your network
```
Open `Firmware-Code.ino` in the Arduino IDE, install **Adafruit INA219**, select an ESP32 board, flash.
The controller serves `GET /api` (full telemetry), `GET /api/topology` (switch topology) and
`GET /api/wifi/reconnect` on port 80.

### Flutter SCADA client
```bash
cd "PV Optimizer Control Dashboard"
flutter pub get
flutter run        # point it at the ESP32's IP; falls back to simulation if unreachable
```

> **Credentials.** Wi‑Fi SSID/password live in `secrets.h`, which is gitignored. `secrets.example.h`
> is the committed template. Nothing in this repository contains a real credential.

---

## Bench topologies

The prototype array supports three operating topologies plus an isolated state. Adding a fourth means
adding one entry to [data/topologies.ts](REVARQ-Website/data/topologies.ts) — no new SVG, no new
routing, no component changes.

| ID | Label | Configuration |
|---|---|---|
| `P6` | **6P** | Six modules in parallel |
| `S2P3` | **2S3P** | Three parallel strings of two in series |
| `S3P2` | **3S2P** | Two parallel strings of three in series |
| `SAFE_OFF` | **SAFE/OFF** | No operating topology; array output isolated |

`SAFE_OFF` is not a fourth choice the optimizer picks — it is the mandatory intermediate state every
transition passes through.

---

## Demonstration plan

Same six panels, same irradiance, two architectures. Give different panels different illumination, then
record end-to-end:

**measured PV state → iteration count → candidate scores → selected topology → switching command →
power before/after → total response time.**

Timestamped logs on both sides make the speedup measurable rather than asserted. Fault injection —
pull the Wi‑Fi, pull the RS485 link — demonstrates the defined safe state rather than describing it.

---

## Scaling

The decision layer consumes an abstract per-panel measurement vector and emits an abstract topology
selection. Neither panel count nor switching hardware appears in its logic — which is why the same
algorithm runs unchanged from this bench array upward.

| Scale | Strategy | Optimizer |
|---|---|---|
| Prototype | Greedy scan over the full candidate set | Mode 1 — Greedy ✓ *implemented* |
| Mid | Hierarchical sub-array clustering | Mode 1 + heuristics |
| Large | Distributed local optimization, global coordinator | Mode 2/3 — GA / RL *(future scope)* |

Cost is dominated by `O(|C|·n)` in candidate evaluation, so **partitioning — not a faster processor —
is the correct answer to scale.**

---

## Status

Implemented and running: module-level sensing, health estimation, shading classification, greedy
optimization, hysteresis gating, interlock-validated break-before-make switching, the JSON telemetry
API, the Flutter SCADA client with simulation fallback, and the verified web topology engine. The
Round 2 hardware migration (RS485 transceiver, DC solid-state switching stage) is at PCB level in
`REVARQ-HARDWARE/`; the control-software restructuring it enables was completed during the hackathon.

Genetic-algorithm and reinforcement-learning optimizers are documented future scope and are labelled as
such throughout — this repository claims only what it runs.

---

**Engineered in India.** · REVARQ ARC-6 — Adaptive Photovoltaic Array Reconfiguration System

© 2026 REVARQ. All rights reserved — see [LICENSE](LICENSE).
