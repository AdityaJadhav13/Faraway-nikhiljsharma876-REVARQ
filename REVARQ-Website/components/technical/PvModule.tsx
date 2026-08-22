import type { ModuleStatus, PanelId } from "@/types/telemetry";
import { cn } from "@/lib/utils/cn";

/**
 * A single photovoltaic module, drawn as technical illustration.
 *
 * This is the shared primitive behind every module that appears anywhere on the
 * site: the Problem array, module-level sensing, the four topology diagrams, the
 * reconfiguration sequence and the dashboard's live array view. Those surfaces
 * differ in what surrounds a module, never in what a module *is* — so the
 * geometry is defined once, here, and everything else composes it.
 *
 * Deliberately not photoreal. The hero carries product photography; technical
 * sections carry technical illustration, and the two should not be confused.
 *
 * Coordinate system: 120 x 76 user units, roughly the 1.58 aspect of a framed
 * module in landscape. Everything downstream scales by viewBox, and strokes use
 * `vector-effect: non-scaling-stroke` so a module stays legible at 360px.
 */

export type PvModuleVariant =
  /** Full cell matrix — for sections about modules themselves. */
  | "detail"
  /** Simplified body plus terminals — for wiring diagrams, where the
   *  conductors matter more than the cell geometry. */
  | "schematic";

export interface PvModuleProps {
  id: PanelId;
  status?: ModuleStatus;
  variant?: PvModuleVariant;
  /** Renders the PVn designator inside the module frame. */
  showLabel?: boolean;
  /** Shows the + / − terminal tabs. Implied by the schematic variant. */
  showTerminals?: boolean;
  /**
   * When supplied the SVG becomes `role="img"` with this as its accessible
   * name. Omit inside a composed figure that provides its own description —
   * the module then renders as decorative, which is what a diagram wants.
   */
  title?: string;
  /**
   * Fraction of the module covered by shadow, 0–1, measured from the left edge.
   * Only drawn when status is SHADED. Partial by definition: a fully dark module
   * would describe disconnection, not shading.
   */
  shadeExtent?: number;
  /** Marks the shadow for the one-shot entrance sweep (see globals.css). */
  animateShade?: boolean;
  /** Placement when nested inside a parent SVG, e.g. a topology diagram.
   *  Omit for standalone use, where the module sizes to its container. */
  placement?: { x: number; y: number; width: number; height: number };
  className?: string;
}

const CELL_COLS = 6;
const CELL_ROWS = 3;
const INSET = 6;
const W = 120;
const H = 76;

/** Cell fill opacity by condition. Shading is drawn as an overlay, not as a
 *  different fill, so a shaded module reads as "same module, less light". */
const cellOpacity: Record<ModuleStatus, number> = {
  NOMINAL: 0.38,
  SHADED: 0.38,
  FAULT: 0.38,
  OFF: 0.08,
  NO_DATA: 0.08,
};

/** Shadow alpha over the cell fill. 0.38 base compositing with 0.42 gives an
 *  effective 0.64 — a step large enough to read instantly at 360px, small
 *  enough that the cell matrix stays visible through the shadow. A shaded
 *  module must still look like a module receiving less light, not a dead one. */
const SHADE_ALPHA = 0.42;

export function PvModule({
  id,
  status = "NOMINAL",
  variant = "detail",
  showLabel = false,
  showTerminals = false,
  title,
  shadeExtent = 0.45,
  animateShade = false,
  placement,
  className,
}: PvModuleProps) {
  const schematic = variant === "schematic";
  const terminals = showTerminals || schematic;
  const innerW = W - INSET * 2;
  const innerH = H - INSET * 2;
  const cols = schematic ? 3 : CELL_COLS;
  const rows = schematic ? 2 : CELL_ROWS;
  const gap = schematic ? 2 : 1.6;
  const cw = (innerW - gap * (cols - 1)) / cols;
  const ch = (innerH - gap * (rows - 1)) / rows;

  const shadeId = `pv${id}-shade`;
  const clipId = `pv${id}-clip`;

  // A slanted leading edge reads as a cast shadow rather than a mask.
  const shadeX = INSET + innerW * shadeExtent;
  const slant = 14;

  return (
    <svg
      viewBox={`0 0 ${W} ${H}`}
      {...(placement ?? {})}
      className={cn(!placement && "h-auto w-full", "overflow-visible", className)}
      {...(title
        ? { role: "img" as const, "aria-label": title }
        : { "aria-hidden": true as const, focusable: false })}
    >
      {title && <title>{title}</title>}

      <defs>
        <clipPath id={clipId}>
          <rect x={INSET} y={INSET} width={innerW} height={innerH} rx={0.5} />
        </clipPath>
      </defs>

      {/* Frame */}
      <rect
        x={1.5}
        y={1.5}
        width={W - 3}
        height={H - 3}
        rx={2}
        fill="none"
        stroke="var(--color-line-strong)"
        strokeWidth={2}
        vectorEffect="non-scaling-stroke"
      />
      {/* Backing plate */}
      <rect
        x={INSET - 2}
        y={INSET - 2}
        width={innerW + 4}
        height={innerH + 4}
        fill="var(--color-canvas)"
        stroke="var(--color-hairline)"
        strokeWidth={1}
        vectorEffect="non-scaling-stroke"
      />

      {/* Cell matrix */}
      <g clipPath={`url(#${clipId})`}>
        {Array.from({ length: rows }, (_, r) =>
          Array.from({ length: cols }, (_, c) => (
            <rect
              key={`${r}-${c}`}
              x={INSET + c * (cw + gap)}
              y={INSET + r * (ch + gap)}
              width={cw}
              height={ch}
              rx={0.6}
              fill="var(--color-graphite)"
              fillOpacity={cellOpacity[status]}
              stroke="var(--color-line)"
              strokeWidth={0.6}
              vectorEffect="non-scaling-stroke"
            />
          )),
        )}

        {/* Busbars — two per cell column. Omitted in schematic, where they add
            noise a wiring diagram does not need. */}
        {!schematic && status !== "OFF" && status !== "NO_DATA" && (
          <g stroke="var(--color-canvas)" strokeWidth={0.4} opacity={0.32}>
            {Array.from({ length: cols * 2 }, (_, i) => {
              const col = Math.floor(i / 2);
              const x = INSET + col * (cw + gap) + (cw / 3) * (1 + (i % 2));
              return <line key={i} x1={x} y1={INSET} x2={x} y2={INSET + innerH} />;
            })}
          </g>
        )}

        {/* Partial shadow. Drawn last, clipped to the cell area, covering only
            part of the module — the whole point of the illustration. */}
        {status === "SHADED" && (
          <g
            clipPath={`url(#${clipId})`}
            {...(animateShade ? { "data-shade-enter": "" } : {})}
            style={{ transformBox: "view-box", transformOrigin: "0 0" }}
          >
            <polygon
              points={`${INSET - 2},${INSET - 2} ${shadeX + slant},${INSET - 2} ${shadeX - slant},${H} ${INSET - 2},${H}`}
              fill="var(--color-graphite)"
              fillOpacity={SHADE_ALPHA}
            />
            <line
              x1={shadeX + slant}
              y1={INSET - 2}
              x2={shadeX - slant}
              y2={H}
              stroke="var(--color-graphite)"
              strokeOpacity={0.55}
              strokeWidth={1}
              vectorEffect="non-scaling-stroke"
            />
          </g>
        )}
      </g>

      {/* Fault is an outline condition, never a fill — it must survive
          greyscale and colour-blind rendering. */}
      {status === "FAULT" && (
        <rect
          x={1.5}
          y={1.5}
          width={W - 3}
          height={H - 3}
          rx={2}
          fill="none"
          stroke="var(--color-fault)"
          strokeWidth={2.5}
          strokeDasharray="6 4"
          vectorEffect="non-scaling-stroke"
        />
      )}

      {/* Electrical terminals. Positive on the left edge, negative on the
          right, so a series chain reads left-to-right along a row. Both sit at
          the vertical centre of their edge, which is exactly where the topology
          router starts and ends conductors. */}
      {terminals && (
        <g fill="var(--color-line-strong)">
          <rect x={-3} y={H / 2 - 3} width={6} height={6} rx={1} />
          <rect x={W - 3} y={H / 2 - 3} width={6} height={6} rx={1} />
        </g>
      )}

      {showLabel && (
        <text
          x={W / 2}
          y={H / 2 + 4}
          textAnchor="middle"
          className="font-mono"
          fontSize={13}
          letterSpacing={1}
          fill="var(--color-text)"
        >
          PV{id}
        </text>
      )}
    </svg>
  );
}
