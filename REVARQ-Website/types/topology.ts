import type { PanelId } from "./telemetry";

/**
 * Electrical configuration of the array. Internal identifiers; user-facing names
 * live on the definition's `label`, and `data/topologies.ts` is the single
 * mapping between the two.
 *
 * AUTO is deliberately absent. It is an operating mode, not a topology.
 */
export type TopologyId = "P6" | "S2P3" | "S3P2" | "SAFE_OFF";

export interface TopologyDefinition {
  id: TopologyId;
  /** User-facing name: "6P", "2S3P", "3S2P", "SAFE/OFF". */
  label: string;
  /**
   * The whole model. Each inner array is one string, listed from its positive
   * end to its negative end; strings are connected in parallel between the
   * buses. An empty list means no operating topology is established.
   *
   * Series and parallel counts are NOT stored — they are derived from this, so
   * they cannot fall out of step with it.
   */
  strings: PanelId[][];
  /** Plain-language equivalent. Doubles as the diagram's accessible description. */
  description: string;
  /** One line for the selector and the explanation panel. */
  summary: string;
}

/* ---------------------------------------------------------------- derived -- */

export const isOperating = (t: TopologyDefinition): boolean => t.strings.length > 0;

/** Strings in parallel. 6P → 6, 2S3P → 3, 3S2P → 2, SAFE/OFF → 0. */
export const getParallelCount = (t: TopologyDefinition): number => t.strings.length;

/** Modules in series per string. Meaningless for SAFE/OFF, hence 0. */
export const getSeriesCount = (t: TopologyDefinition): number =>
  t.strings[0]?.length ?? 0;

/** ["PV1 — PV2", …] for the explanation panel. */
export const getStringLabels = (t: TopologyDefinition): string[] =>
  t.strings.map((s) => s.map((id) => `PV${id}`).join(" — "));

/* -------------------------------------------------- electrical graph model -- */

export type TerminalRef =
  | { kind: "MODULE_PLUS"; panel: PanelId }
  | { kind: "MODULE_MINUS"; panel: PanelId }
  | { kind: "BUS_POS" }
  | { kind: "BUS_NEG" };

export type ConductorKind =
  /** Module-to-module inside one string: minus of one to plus of the next. */
  | "SERIES"
  /** String's positive end to the positive bus. */
  | "BUS_POSITIVE"
  /** String's negative end to the negative bus. */
  | "BUS_NEGATIVE";

export interface Conductor {
  id: string;
  kind: ConductorKind;
  from: TerminalRef;
  to: TerminalRef;
  /** Which string this belongs to, for grouping and future animation. */
  stringIndex: number;
}

export interface ElectricalGraph {
  topology: TopologyId;
  conductors: Conductor[];
  /** True when no operating topology is established and the output is open. */
  isolated: boolean;
}
