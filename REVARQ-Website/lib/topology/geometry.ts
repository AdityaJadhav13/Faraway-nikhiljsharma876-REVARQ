import type { PanelId } from "@/types/telemetry";
import type { Conductor } from "@/types/topology";

/**
 * Fixed module geometry and orthogonal conductor routing.
 *
 * THE CENTRAL RULE: PV1–PV6 occupy permanent positions in a 3 x 2 arrangement.
 * Those positions do not depend on the topology. Changing topology changes only
 * which conductors exist and how they are routed around the modules — which is
 * exactly the idea the section has to communicate, and what makes the Phase 4
 * reconfiguration animation possible at all.
 *
 *      PV1   PV2   PV3
 *      PV4   PV5   PV6
 *
 * ROUTING MODEL
 * Each module carries its positive terminal on the left edge and its negative on
 * the right edge, so a series chain reads left-to-right along a row. Four
 * vertical corridors (the gaps beside and between the columns) and five
 * horizontal lanes carry everything that cannot run direct:
 *
 *      lane TOP        row-0 positives heading left to BUS+
 *      ── row 0 ──
 *      lane MID_NEG    row-0 negatives heading right to BUS−
 *      lane MID_SERIES series conductors wrapping between rows
 *      lane MID_POS    row-1 positives heading left to BUS+
 *      ── row 1 ──
 *      lane BOTTOM     row-1 negatives heading right to BUS−
 *
 * Separating outbound-left from outbound-right traffic into different lanes is
 * what keeps 6P free of crossings: a positive leaving one module and a negative
 * leaving its neighbour enter the same gap, but at two different corridor
 * offsets, so they never touch and cannot be misread as a connection.
 */

export interface Point {
  x: number;
  y: number;
}

export interface LayoutSpec {
  moduleW: number;
  moduleH: number;
  colGap: number;
  rowGap: number;
  /** Distance from the bus rail to the nearest module column. */
  busGap: number;
  /** Distance from the diagram edge to the bus rail. */
  edge: number;
  topChannel: number;
  bottomChannel: number;
  outputBand: number;
  corridorOffset: number;
  labelSize: number;
  annoSize: number;
}

export const FULL: LayoutSpec = {
  moduleW: 150,
  moduleH: 95,
  colGap: 82,
  rowGap: 104,
  busGap: 74,
  edge: 44,
  topChannel: 88,
  bottomChannel: 88,
  outputBand: 100,
  corridorOffset: 14,
  labelSize: 19,
  annoSize: 16,
};

/** Tighter margins so the modules occupy more of a narrow viewport, and larger
 *  type relative to the viewBox so labels survive the smaller render scale. */
export const COMPACT: LayoutSpec = {
  moduleW: 150,
  moduleH: 95,
  colGap: 62,
  rowGap: 92,
  busGap: 40,
  edge: 30,
  topChannel: 74,
  bottomChannel: 74,
  outputBand: 92,
  corridorOffset: 12,
  labelSize: 26,
  annoSize: 24,
};

export interface ModuleBox {
  panel: PanelId;
  col: 0 | 1 | 2;
  row: 0 | 1;
  x: number;
  y: number;
}

export interface Layout {
  spec: LayoutSpec;
  width: number;
  height: number;
  modules: Record<PanelId, ModuleBox>;
  busPosX: number;
  busNegX: number;
  busTop: number;
  busBottom: number;
  /** Centres of the four vertical gaps: left margin, col0|col1, col1|col2, right margin. */
  gaps: [number, number, number, number];
  laneTop: number;
  laneMidNeg: number;
  laneMidSeries: number;
  laneMidPos: number;
  laneBottom: number;
  /** Vertical extent of the open contact gap in each bus leg. */
  contactGap: [number, number];
  outputY: number;
  outputLabelY: number;
}

export function buildLayout(spec: LayoutSpec): Layout {
  const { moduleW, moduleH, colGap, rowGap, busGap, edge, topChannel, bottomChannel, outputBand } = spec;

  const colX = [0, 1, 2].map((c) => edge + busGap + c * (moduleW + colGap));
  const width = (colX[2] ?? 0) + moduleW + busGap + edge;
  const busPosX = edge;
  const busNegX = width - edge;

  const rowY = [0, 1].map((r) => topChannel + r * (moduleH + rowGap));
  const rowsBottom = (rowY[1] ?? 0) + moduleH;
  const height = rowsBottom + bottomChannel + outputBand;

  const modules = {} as Record<PanelId, ModuleBox>;
  for (let i = 0; i < 6; i++) {
    const panel = (i + 1) as PanelId;
    const col = (i % 3) as 0 | 1 | 2;
    const row = (i < 3 ? 0 : 1) as 0 | 1;
    modules[panel] = { panel, col, row, x: colX[col] ?? 0, y: rowY[row] ?? 0 };
  }

  const gaps: [number, number, number, number] = [
    (busPosX + (colX[0] ?? 0)) / 2,
    ((colX[0] ?? 0) + moduleW + (colX[1] ?? 0)) / 2,
    ((colX[1] ?? 0) + moduleW + (colX[2] ?? 0)) / 2,
    ((colX[2] ?? 0) + moduleW + busNegX) / 2,
  ];

  const midTop = (rowY[0] ?? 0) + moduleH;
  const midBottom = rowY[1] ?? 0;
  const midSpan = midBottom - midTop;

  return {
    spec,
    width,
    height,
    modules,
    busPosX,
    busNegX,
    busTop: topChannel * 0.34,
    busBottom: rowsBottom + bottomChannel * 0.92,
    gaps,
    laneTop: topChannel * 0.56,
    laneMidNeg: midTop + midSpan * 0.25,
    laneMidSeries: midTop + midSpan * 0.5,
    laneMidPos: midTop + midSpan * 0.75,
    laneBottom: rowsBottom + bottomChannel * 0.56,
    contactGap: [
      rowsBottom + bottomChannel * 0.92,
      rowsBottom + bottomChannel * 0.92 + outputBand * 0.3,
    ],
    outputY: height - outputBand * 0.36,
    outputLabelY: height - outputBand * 0.08,
  };
}

/* --------------------------------------------------------------- terminals -- */

export const plusPoint = (panel: PanelId, L: Layout): Point => {
  const m = L.modules[panel];
  return { x: m.x, y: m.y + L.spec.moduleH / 2 };
};

export const minusPoint = (panel: PanelId, L: Layout): Point => {
  const m = L.modules[panel];
  return { x: m.x + L.spec.moduleW, y: m.y + L.spec.moduleH / 2 };
};

/** Corridor a module's POSITIVE lead uses when it must travel left.
 *  Offset to the far side of the gap so it cannot meet the neighbouring
 *  module's negative lead entering the same gap from the other direction. */
const corridorForPlus = (col: 0 | 1 | 2, L: Layout): number =>
  L.gaps[col] + L.spec.corridorOffset;

/** Corridor a module's NEGATIVE lead uses when it must travel right. */
const corridorForMinus = (col: 0 | 1 | 2, L: Layout): number =>
  L.gaps[(col + 1) as 1 | 2 | 3] - L.spec.corridorOffset;

/* ----------------------------------------------------------------- routing -- */

/**
 * Orthogonal route for one conductor. Right-angle segments only — this is an
 * electrical drawing, not a flow diagram.
 */
export function routeConductor(c: Conductor, L: Layout): Point[] {
  if (c.kind === "SERIES") {
    const a = (c.from as { panel: PanelId }).panel;
    const b = (c.to as { panel: PanelId }).panel;
    const A = L.modules[a];
    const B = L.modules[b];
    const from = minusPoint(a, L);
    const to = plusPoint(b, L);

    // Neighbours in the same row: a single straight run between terminals.
    if (A.row === B.row && B.col === A.col + 1) return [from, to];

    // Anything else wraps through the dedicated series lane.
    const outX = corridorForMinus(A.col, L);
    const inX = corridorForPlus(B.col, L);
    const lane = L.laneMidSeries;
    return [
      from,
      { x: outX, y: from.y },
      { x: outX, y: lane },
      { x: inX, y: lane },
      { x: inX, y: to.y },
      to,
    ];
  }

  if (c.kind === "BUS_POSITIVE") {
    const panel = (c.from as { panel: PanelId }).panel;
    const M = L.modules[panel];
    const from = plusPoint(panel, L);
    // Column 0 sits against the positive rail: straight across.
    if (M.col === 0) return [from, { x: L.busPosX, y: from.y }];
    const corr = corridorForPlus(M.col, L);
    const lane = M.row === 0 ? L.laneTop : L.laneMidPos;
    return [from, { x: corr, y: from.y }, { x: corr, y: lane }, { x: L.busPosX, y: lane }];
  }

  // BUS_NEGATIVE
  const panel = (c.from as { panel: PanelId }).panel;
  const M = L.modules[panel];
  const from = minusPoint(panel, L);
  // Column 2 sits against the negative rail: straight across.
  if (M.col === 2) return [from, { x: L.busNegX, y: from.y }];
  const corr = corridorForMinus(M.col, L);
  const lane = M.row === 0 ? L.laneMidNeg : L.laneBottom;
  return [from, { x: corr, y: from.y }, { x: corr, y: lane }, { x: L.busNegX, y: lane }];
}

export const toPolyline = (pts: Point[]): string =>
  pts.map((p) => `${round(p.x)},${round(p.y)}`).join(" ");

const round = (n: number) => Math.round(n * 100) / 100;

/* ---------------------------------------------------------------- crossings -- */

export interface RoutedConductor {
  id: string;
  kind: import("@/types/topology").ConductorKind;
  points: Point[];
}

export interface Crossing {
  /** Id of the conductor whose HORIZONTAL segment carries the hop. */
  ownerId: string;
  x: number;
  y: number;
}

const EPS = 0.5;
const between = (v: number, a: number, b: number) =>
  v > Math.min(a, b) + EPS && v < Math.max(a, b) - EPS;

/**
 * Genuine crossings: a horizontal segment of one conductor passing a vertical
 * segment of another, where the two are NOT the same electrical node.
 *
 * Conductors that both terminate on the same bus share that node, so where they
 * meet it is a connection, not a crossing — those are excluded, as are meetings
 * at a segment endpoint (a T, which is unambiguous on its own).
 *
 * The result feeds `conductorPath`, which draws a hop so that "crosses over" can
 * never be misread as "connects to". Junction dots mark real connections; hops
 * mark real separations. Neither relies on colour.
 */
export function findCrossings(routes: RoutedConductor[]): Crossing[] {
  const out: Crossing[] = [];

  for (let i = 0; i < routes.length; i++) {
    for (let j = 0; j < routes.length; j++) {
      if (i === j) continue;
      const h = routes[i]!;
      const v = routes[j]!;
      // Same net — any meeting is a connection.
      if (h.kind === v.kind && h.kind !== "SERIES") continue;

      for (let a = 1; a < h.points.length; a++) {
        const p = h.points[a - 1]!;
        const q = h.points[a]!;
        if (Math.abs(p.y - q.y) > EPS) continue; // need a horizontal segment

        for (let b = 1; b < v.points.length; b++) {
          const r = v.points[b - 1]!;
          const s = v.points[b]!;
          if (Math.abs(r.x - s.x) > EPS) continue; // need a vertical segment

          if (between(r.x, p.x, q.x) && between(p.y, r.y, s.y)) {
            out.push({ ownerId: h.id, x: r.x, y: p.y });
          }
        }
      }
    }
  }
  return out;
}

/**
 * Path for one conductor, with a semicircular hop wherever another conductor's
 * vertical run passes underneath. Hops always bulge upward, whichever way the
 * segment is travelling.
 */
export function conductorPath(points: Point[], crossings: Crossing[], r = 7): string {
  if (points.length === 0) return "";
  const first = points[0]!;
  let d = `M ${round(first.x)},${round(first.y)}`;

  for (let i = 1; i < points.length; i++) {
    const p = points[i - 1]!;
    const q = points[i]!;
    const horizontal = Math.abs(p.y - q.y) <= EPS;

    if (!horizontal) {
      d += ` L ${round(q.x)},${round(q.y)}`;
      continue;
    }

    const forward = q.x > p.x;
    const hops = crossings
      .filter((c) => Math.abs(c.y - p.y) <= EPS && between(c.x, p.x, q.x))
      .sort((a, b) => (forward ? a.x - b.x : b.x - a.x));

    for (const hop of hops) {
      const enter = forward ? hop.x - r : hop.x + r;
      const exit = forward ? hop.x + r : hop.x - r;
      d += ` L ${round(enter)},${round(p.y)}`;
      d += ` A ${r},${r} 0 0,${forward ? 1 : 0} ${round(exit)},${round(p.y)}`;
    }
    d += ` L ${round(q.x)},${round(q.y)}`;
  }
  return d;
}
