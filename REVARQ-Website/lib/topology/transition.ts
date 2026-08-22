import { TOPOLOGIES } from "@/data/topologies";
import type { TopologyId } from "@/types/topology";

/**
 * Reconfiguration transitions, and the invariant that governs them.
 *
 * Phase 3 established that SAFE_OFF is structurally isolated, but that alone
 * does not make break-before-make safe: nothing stopped a caller rendering
 * `<TopologyDiagram topology="S2P3" />` immediately after "P6" and showing an
 * impossible direct change. This module closes that gap.
 *
 *   Every transition between two DIFFERENT operating topologies is expanded by
 *   the planner to pass through SAFE_OFF. There is no API that returns a direct
 *   A → B path, so no component can construct one.
 *
 * The phase and the displayed topology are kept separate on purpose. Topology
 * describes connectivity; phase describes where the switching sequence has got
 * to. The dashboard will report the same phase vocabulary in Phase 8 against
 * real hardware, and it must not have to infer one from the other.
 */

export type ReconfigurationPhase =
  /** Nothing in progress; the displayed topology is established. */
  | "SETTLED"
  /** The existing configuration is being removed. Conductors retract. */
  | "BREAKING"
  /** No operating topology. Output isolated. */
  | "SAFE"
  /** A permitted configuration is being established. Conductors draw in. */
  | "CONFIGURING"
  /** The resulting electrical state is being observed. */
  | "VERIFYING";

/** How a step's conductors should be drawn. */
export type ConductorMotion = "live" | "breaking" | "establishing";

export interface TransitionStep {
  phase: ReconfigurationPhase;
  /** The topology whose conductors are drawn during this step. */
  displayTopology: TopologyId;
  motion: ConductorMotion;
  /** Where the sequence began and where it is going — for the status readout. */
  from: TopologyId;
  target: TopologyId;
  durationMs: number;
  /** Plain-language status line; also the accessible announcement. */
  note: string;
}

export const isOperatingTopology = (id: TopologyId): boolean => id !== "SAFE_OFF";

const DURATION: Record<ReconfigurationPhase, number> = {
  SETTLED: 700,
  BREAKING: 520,
  SAFE: 520,
  CONFIGURING: 620,
  VERIFYING: 420,
};

const label = (id: TopologyId) => TOPOLOGIES[id].label;

/* ------------------------------------------------------------------ steps -- */

const settled = (id: TopologyId, from: TopologyId, target: TopologyId): TransitionStep => ({
  phase: "SETTLED",
  displayTopology: id,
  motion: "live",
  from,
  target,
  durationMs: DURATION.SETTLED,
  note:
    id === "SAFE_OFF"
      ? "Array output isolated. No operating topology established."
      : `${label(id)} established.`,
});

const breaking = (from: TopologyId, target: TopologyId): TransitionStep => ({
  phase: "BREAKING",
  // Still the OLD topology: its conductors are being removed, so it would be
  // wrong to name the new one as active while any of them remain drawn.
  displayTopology: from,
  motion: "breaking",
  from,
  target,
  durationMs: DURATION.BREAKING,
  note: `Removing ${label(from)}.`,
});

const safe = (from: TopologyId, target: TopologyId): TransitionStep => ({
  phase: "SAFE",
  displayTopology: "SAFE_OFF",
  motion: "live",
  from,
  target,
  durationMs: DURATION.SAFE,
  note: "SAFE/OFF — no operating conductors, output contacts open.",
});

const configuring = (from: TopologyId, target: TopologyId): TransitionStep => ({
  phase: "CONFIGURING",
  displayTopology: target,
  motion: "establishing",
  from,
  target,
  durationMs: DURATION.CONFIGURING,
  note: `Establishing ${label(target)}.`,
});

const verifying = (from: TopologyId, target: TopologyId): TransitionStep => ({
  phase: "VERIFYING",
  displayTopology: target,
  motion: "live",
  from,
  target,
  durationMs: DURATION.VERIFYING,
  note: `Verifying resulting electrical state.`,
});

/* ---------------------------------------------------------------- planner -- */

/**
 * The only way to obtain a reconfiguration path.
 *
 * No component builds `[P6, SAFE_OFF, S2P3]` by hand — it asks for a
 * destination and receives the legal sequence, SAFE_OFF included. Phase 8 will
 * reuse this for the dashboard so hardware and marketing share one invariant.
 */
export function planTransition(from: TopologyId, to: TopologyId): TransitionStep[] {
  // Already there: no reconfiguration is necessary.
  if (from === to) return [];

  // Operating → isolated.
  if (to === "SAFE_OFF") {
    return [breaking(from, to), safe(from, to), settled("SAFE_OFF", from, to)];
  }

  // Isolated → operating.
  if (from === "SAFE_OFF") {
    return [configuring(from, to), verifying(from, to), settled(to, from, to)];
  }

  // Operating → different operating. SAFE_OFF is inserted here, by the planner,
  // and there is no branch that omits it.
  return [
    breaking(from, to),
    safe(from, to),
    configuring(from, to),
    verifying(from, to),
    settled(to, from, to),
  ];
}

/**
 * Guard used by the demo and by the verification script: a sequence is legal
 * only if it never moves straight from one operating topology to a different
 * operating topology.
 */
export function isLegalSequence(steps: TransitionStep[]): boolean {
  for (let i = 1; i < steps.length; i++) {
    const a = steps[i - 1]!.displayTopology;
    const b = steps[i]!.displayTopology;
    if (a !== b && isOperatingTopology(a) && isOperatingTopology(b)) return false;
  }
  return true;
}

/**
 * The homepage demonstration: 6P → SAFE/OFF → 2S3P → SAFE/OFF → 3S2P.
 *
 * Assembled purely from planner output — the intermediate SAFE/OFF states are
 * not written here, they are produced by the same rule the dashboard will use.
 */
export function buildDemoSequence(): TransitionStep[] {
  return [
    settled("P6", "P6", "P6"),
    ...planTransition("P6", "S2P3"),
    ...planTransition("S2P3", "S3P2"),
  ];
}
