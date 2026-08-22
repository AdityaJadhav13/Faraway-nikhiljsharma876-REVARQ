import type { PanelId } from "@/types/telemetry";
import type { Conductor, TopologyDefinition } from "@/types/topology";

export interface ValidationResult {
  ok: boolean;
  errors: string[];
}

const PANEL_COUNT = 6;

/**
 * Structural validation of a topology definition.
 *
 * ARC-6 has six modules and every operating topology must account for all of
 * them exactly once, in strings of equal length — an array cannot have one
 * string of two modules in parallel with another of three. Catching that here
 * means a malformed definition fails loudly rather than rendering as a plausible
 * but wrong diagram.
 */
export function validateTopology(t: TopologyDefinition): ValidationResult {
  const errors: string[] = [];
  const flat = t.strings.flat();

  // 1. Panel ids are within PV1–PV6.
  for (const id of flat) {
    if (!Number.isInteger(id) || id < 1 || id > PANEL_COUNT) {
      errors.push(`${t.id}: invalid panel id ${String(id)} (expected 1–6)`);
    }
  }

  // 2. No panel appears twice.
  const seen = new Set<PanelId>();
  for (const id of flat) {
    if (seen.has(id)) errors.push(`${t.id}: PV${id} appears in more than one position`);
    seen.add(id);
  }

  if (t.strings.length === 0) {
    // 4. SAFE/OFF carries no strings — and nothing else to check.
    if (flat.length !== 0) errors.push(`${t.id}: isolated topology must contain no strings`);
    return { ok: errors.length === 0, errors };
  }

  // 5. Every string in an operating topology has the same length.
  const lengths = new Set(t.strings.map((s) => s.length));
  if (lengths.size > 1) {
    errors.push(
      `${t.id}: strings have unequal lengths (${[...lengths].join(", ")}); parallel strings must match`,
    );
  }
  if (t.strings.some((s) => s.length === 0)) {
    errors.push(`${t.id}: contains an empty string`);
  }

  // 3 + 6. All six modules used, exactly once.
  if (flat.length !== PANEL_COUNT) {
    errors.push(`${t.id}: uses ${flat.length} modules, expected ${PANEL_COUNT}`);
  }
  for (let id = 1; id <= PANEL_COUNT; id++) {
    if (!seen.has(id as PanelId)) errors.push(`${t.id}: PV${id} is unused`);
  }

  return { ok: errors.length === 0, errors };
}

/**
 * Polarity check on a derived graph: every series conductor must run from a
 * negative terminal to a positive terminal. Plus-to-plus or minus-to-minus would
 * be a short, not a string.
 */
export function validatePolarity(conductors: Conductor[]): ValidationResult {
  const errors: string[] = [];
  for (const c of conductors) {
    if (c.kind === "SERIES") {
      if (c.from.kind !== "MODULE_MINUS" || c.to.kind !== "MODULE_PLUS") {
        errors.push(`${c.id}: series conductor must run MODULE_MINUS → MODULE_PLUS`);
      }
    }
    if (c.kind === "BUS_POSITIVE") {
      if (c.from.kind !== "MODULE_PLUS" || c.to.kind !== "BUS_POS") {
        errors.push(`${c.id}: positive bus conductor must run MODULE_PLUS → BUS_POS`);
      }
    }
    if (c.kind === "BUS_NEGATIVE") {
      if (c.from.kind !== "MODULE_MINUS" || c.to.kind !== "BUS_NEG") {
        errors.push(`${c.id}: negative bus conductor must run MODULE_MINUS → BUS_NEG`);
      }
    }
  }
  return { ok: errors.length === 0, errors };
}
