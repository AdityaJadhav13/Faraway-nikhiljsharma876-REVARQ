/**
 * Logic-level verification of the topology engine.
 *
 * Runs on plain node (type stripping) — no test framework is installed for this.
 *   node scripts/verify-topology.ts
 *
 * Relative imports rather than the @/ alias so it needs no bundler.
 */
import { TOPOLOGIES } from "../data/topologies.ts";
import { deriveTopologyGraph } from "../lib/topology/graph.ts";
import { validatePolarity, validateTopology } from "../lib/topology/validate.ts";
import {
  buildLayout,
  FULL,
  COMPACT,
  routeConductor,
  minusPoint,
  plusPoint,
  findCrossings,
} from "../lib/topology/geometry.ts";
import {
  getParallelCount,
  getSeriesCount,
  isOperating,
} from "../types/topology.ts";

let failures = 0;
const check = (name: string, cond: boolean, detail = "") => {
  if (cond) {
    console.log(`  PASS  ${name}`);
  } else {
    failures++;
    console.log(`  FAIL  ${name}${detail ? "  — " + detail : ""}`);
  }
};

const expected = {
  P6: { parallel: 6, series: 1, conductors: 12, seriesEdges: 0 },
  S2P3: { parallel: 3, series: 2, conductors: 9, seriesEdges: 3 },
  S3P2: { parallel: 2, series: 3, conductors: 8, seriesEdges: 4 },
  SAFE_OFF: { parallel: 0, series: 0, conductors: 0, seriesEdges: 0 },
} as const;

console.log("\nTOPOLOGY DEFINITIONS");
for (const t of Object.values(TOPOLOGIES)) {
  const v = validateTopology(t);
  check(`${t.label} definition is structurally valid`, v.ok, v.errors.join("; "));
}

console.log("\nDERIVED COUNTS");
for (const t of Object.values(TOPOLOGIES)) {
  const e = expected[t.id];
  const g = deriveTopologyGraph(t);
  const seriesEdges = g.conductors.filter((c) => c.kind === "SERIES").length;
  const used = t.strings.flat();

  check(`${t.label}: parallel strings = ${e.parallel}`, getParallelCount(t) === e.parallel, `got ${getParallelCount(t)}`);
  check(`${t.label}: series count = ${e.series}`, getSeriesCount(t) === e.series, `got ${getSeriesCount(t)}`);
  check(`${t.label}: conductors = ${e.conductors}`, g.conductors.length === e.conductors, `got ${g.conductors.length}`);
  check(`${t.label}: series conductors = ${e.seriesEdges}`, seriesEdges === e.seriesEdges, `got ${seriesEdges}`);

  if (isOperating(t)) {
    check(`${t.label}: uses each of PV1–PV6 exactly once`,
      used.length === 6 && new Set(used).size === 6, `got [${used.join(",")}]`);
    check(`${t.label}: series x parallel = 6`,
      getSeriesCount(t) * getParallelCount(t) === 6);
    check(`${t.label}: one BUS+ and one BUS− conductor per string`,
      g.conductors.filter((c) => c.kind === "BUS_POSITIVE").length === e.parallel &&
      g.conductors.filter((c) => c.kind === "BUS_NEGATIVE").length === e.parallel);
  }
}

console.log("\nSAFE/OFF IS STRUCTURALLY DIFFERENT");
{
  const g = deriveTopologyGraph(TOPOLOGIES.SAFE_OFF);
  check("SAFE/OFF: strings = 0", TOPOLOGIES.SAFE_OFF.strings.length === 0);
  check("SAFE/OFF: no operating conductors", g.conductors.length === 0);
  check("SAFE/OFF: output isolation is open", g.isolated === true);
  for (const id of ["P6", "S2P3", "S3P2"] as const) {
    check(`${TOPOLOGIES[id].label}: output isolation is closed`,
      deriveTopologyGraph(TOPOLOGIES[id]).isolated === false);
  }
}

console.log("\nPOLARITY");
for (const t of Object.values(TOPOLOGIES)) {
  const g = deriveTopologyGraph(t);
  const v = validatePolarity(g.conductors);
  check(`${t.label}: every conductor respects polarity`, v.ok, v.errors.join("; "));

  // Explicit series direction check against the definition itself.
  for (const [si, str] of t.strings.entries()) {
    for (let i = 0; i < str.length - 1; i++) {
      const edge = g.conductors.find(
        (c) => c.kind === "SERIES" && c.stringIndex === si &&
          (c.from as { panel: number }).panel === str[i] &&
          (c.to as { panel: number }).panel === str[i + 1],
      );
      check(`${t.label}: PV${str[i]}(−) → PV${str[i + 1]}(+)`, !!edge);
    }
  }
}

console.log("\nGEOMETRY IS TOPOLOGY-INDEPENDENT");
for (const [name, spec] of [["full", FULL], ["compact", COMPACT]] as const) {
  const L = buildLayout(spec);
  const fingerprint = JSON.stringify(L.modules);
  // Module positions come from the layout alone; deriving any topology must not
  // touch them. Route everything, then confirm the positions are unchanged.
  for (const t of Object.values(TOPOLOGIES)) {
    deriveTopologyGraph(t).conductors.forEach((c) => routeConductor(c, L));
  }
  check(`${name}: module positions unchanged after routing all topologies`,
    JSON.stringify(L.modules) === fingerprint);
  check(`${name}: modules form a 3 x 2 grid`,
    new Set(Object.values(L.modules).map((m) => m.x)).size === 3 &&
    new Set(Object.values(L.modules).map((m) => m.y)).size === 2);
}

console.log("\nROUTE ENDPOINTS LAND ON TERMINALS");
{
  const L = buildLayout(FULL);
  const near = (a: number, b: number) => Math.abs(a - b) < 0.01;
  for (const t of Object.values(TOPOLOGIES)) {
    const g = deriveTopologyGraph(t);
    let ok = true;
    for (const c of g.conductors) {
      const pts = routeConductor(c, L);
      const first = pts[0]!;
      const last = pts[pts.length - 1]!;
      const start =
        c.from.kind === "MODULE_PLUS"
          ? plusPoint(c.from.panel, L)
          : minusPoint((c.from as { panel: 1 }).panel, L);
      if (!near(first.x, start.x) || !near(first.y, start.y)) ok = false;
      if (c.kind === "BUS_POSITIVE" && !near(last.x, L.busPosX)) ok = false;
      if (c.kind === "BUS_NEGATIVE" && !near(last.x, L.busNegX)) ok = false;
      if (c.kind === "SERIES") {
        const end = plusPoint((c.to as { panel: 1 }).panel, L);
        if (!near(last.x, end.x) || !near(last.y, end.y)) ok = false;
      }
      // Orthogonal only: every segment is horizontal or vertical.
      for (let i = 1; i < pts.length; i++) {
        const p = pts[i - 1]!;
        const q = pts[i]!;
        if (!near(p.x, q.x) && !near(p.y, q.y)) ok = false;
      }
    }
    check(`${t.label}: all routes start on a terminal, end on the right rail, and are orthogonal`, ok);
  }
}

console.log("\nCONDUCTORS DO NOT CROSS MODULE BODIES");
{
  const L = buildLayout(FULL);
  const boxes = Object.values(L.modules);
  let ok = true;
  const offenders: string[] = [];
  for (const t of Object.values(TOPOLOGIES)) {
    for (const c of deriveTopologyGraph(t).conductors) {
      const pts = routeConductor(c, L);
      for (let i = 1; i < pts.length; i++) {
        const p = pts[i - 1]!;
        const q = pts[i]!;
        for (const b of boxes) {
          // Terminals sit exactly on the left/right edges, so inset the test box.
          const x0 = b.x + 1, x1 = b.x + FULL.moduleW - 1;
          const y0 = b.y + 1, y1 = b.y + FULL.moduleH - 1;
          const segMinX = Math.min(p.x, q.x), segMaxX = Math.max(p.x, q.x);
          const segMinY = Math.min(p.y, q.y), segMaxY = Math.max(p.y, q.y);
          if (segMaxX > x0 && segMinX < x1 && segMaxY > y0 && segMinY < y1) {
            ok = false;
            offenders.push(`${c.id} through PV${b.panel}`);
          }
        }
      }
    }
  }
  check("no conductor segment passes through a module body", ok, offenders.slice(0, 3).join("; "));
}

console.log("\nCROSSINGS AND HOPS");
{
  const L = buildLayout(FULL);
  for (const t of Object.values(TOPOLOGIES)) {
    const routes = deriveTopologyGraph(t).conductors.map((c) => ({
      id: c.id,
      kind: c.kind,
      points: routeConductor(c, L),
    }));
    const crossings = findCrossings(routes);
    const byId = new Map(routes.map((r) => [r.id, r]));

    // A hop must never be placed where two conductors share the same bus node.
    let sameNet = false;
    for (const c of crossings) {
      const owner = byId.get(c.ownerId)!;
      for (const other of routes) {
        if (other.id === owner.id) continue;
        if (other.kind === owner.kind && owner.kind !== "SERIES") {
          for (let i = 1; i < other.points.length; i++) {
            const a = other.points[i - 1]!, b = other.points[i]!;
            if (Math.abs(a.x - b.x) < 0.5 && Math.abs(a.x - c.x) < 0.5) sameNet = true;
          }
        }
      }
    }
    check(`${t.label}: ${crossings.length} crossing(s), none between same-net conductors`, !sameNet);
  }
  const p6 = findCrossings(
    deriveTopologyGraph(TOPOLOGIES.P6).conductors.map((c) => ({
      id: c.id, kind: c.kind, points: routeConductor(c, L),
    })),
  );
  check("6P: routes with zero crossings", p6.length === 0, `got ${p6.length}`);
}

console.log(
  failures === 0
    ? "\nAll topology checks passed.\n"
    : `\n${failures} check(s) FAILED.\n`,
);
process.exit(failures === 0 ? 0 : 1);
