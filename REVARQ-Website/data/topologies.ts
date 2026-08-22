import { validateTopology } from "@/lib/topology/validate";
import type { TopologyDefinition, TopologyId } from "@/types/topology";

/**
 * The permitted ARC-6 array topologies.
 *
 * This file is the single mapping between internal identifiers and user-facing
 * names. Nothing else in the codebase may hard-code "6P" or "2S3P".
 *
 * Adding a topology means adding an entry here — no new SVG, no new routing.
 */
export const TOPOLOGIES: Record<TopologyId, TopologyDefinition> = {
  P6: {
    id: "P6",
    label: "6P",
    strings: [[1], [2], [3], [4], [5], [6]],
    summary: "Six modules in parallel.",
    description:
      "Six photovoltaic modules connected in parallel. Each module is connected between the positive and negative array buses.",
  },
  S2P3: {
    id: "S2P3",
    label: "2S3P",
    strings: [
      [1, 2],
      [3, 4],
      [5, 6],
    ],
    summary: "Three parallel strings of two modules in series.",
    description:
      "Three parallel strings. Each string contains two photovoltaic modules in series: PV1–PV2, PV3–PV4 and PV5–PV6.",
  },
  S3P2: {
    id: "S3P2",
    label: "3S2P",
    strings: [
      [1, 2, 3],
      [4, 5, 6],
    ],
    summary: "Two parallel strings of three modules in series.",
    description:
      "Two parallel strings. Each string contains three photovoltaic modules in series: PV1–PV2–PV3 and PV4–PV5–PV6.",
  },
  SAFE_OFF: {
    id: "SAFE_OFF",
    label: "SAFE/OFF",
    strings: [],
    summary: "No operating topology. Array output isolated.",
    description:
      "No operating topology is established. The array output is shown isolated.",
  },
};

/** Display order: increasing series depth, then the isolated state. */
export const TOPOLOGY_ORDER: TopologyId[] = ["P6", "S2P3", "S3P2", "SAFE_OFF"];

/**
 * Validated at module scope. These definitions are static, so a malformed one
 * fails the build rather than reaching a visitor as a plausible-looking but
 * electrically wrong diagram.
 */
const failures = Object.values(TOPOLOGIES)
  .map(validateTopology)
  .flatMap((r) => r.errors);

if (failures.length > 0) {
  throw new Error(`Invalid topology definition(s):\n  ${failures.join("\n  ")}`);
}
