import { PvModule } from "@/components/technical/PvModule";
import { BusBar } from "@/components/technical/BusBar";
import { Conductor, Junction } from "@/components/technical/Conductor";
import { Contactor } from "@/components/technical/Contactor";
import { TOPOLOGIES } from "@/data/topologies";
import { deriveTopologyGraph } from "@/lib/topology/graph";
import {
  buildLayout,
  COMPACT,
  conductorPath,
  findCrossings,
  FULL,
  routeConductor,
} from "@/lib/topology/geometry";
import { validateTopology } from "@/lib/topology/validate";
import type { PanelId } from "@/types/telemetry";
import type { TopologyId } from "@/types/topology";

/**
 * The one renderer behind every topology on the site.
 *
 * It reads a topology definition, derives the electrical graph, routes each
 * conductor against fixed module geometry and draws the result. The four
 * "different" diagrams in Section 09 are this component with a different `id`;
 * so is the Phase 4 reconfiguration sequence, and so will the dashboard's live
 * array view be.
 *
 * It is a pure visualisation component. It must never import from lib/esp32,
 * the dashboard, or anything that knows about hardware — topology arrives as a
 * prop and nothing else.
 */
export function TopologyDiagram({
  topology,
  variant = "full",
  showLabels = true,
  tone = "dark",
  conductorMotion = "live",
  motionDurationMs,
  className,
}: {
  topology: TopologyId;
  variant?: "full" | "compact";
  showLabels?: boolean;
  tone?: "dark" | "light";
  /**
   * How this topology's conductors are currently drawn. Supplied by the
   * reconfiguration planner in Section 08; "live" everywhere else, so the
   * static diagrams in Section 09 are untouched.
   */
  conductorMotion?: "live" | "breaking" | "establishing";
  motionDurationMs?: number;
  className?: string;
}) {
  const def = TOPOLOGIES[topology];

  // Never render unvalidated topology data.
  const validation = validateTopology(def);
  if (!validation.ok) {
    return (
      <p role="alert" className="font-mono text-label uppercase text-fault">
        Invalid topology definition: {validation.errors.join("; ")}
      </p>
    );
  }

  const graph = deriveTopologyGraph(def);
  const L = buildLayout(variant === "compact" ? COMPACT : FULL);
  const routes = graph.conductors.map((c) => ({
    id: c.id,
    kind: c.kind,
    points: routeConductor(c, L),
  }));
  const crossings = findCrossings(routes);
  const { spec } = L;
  const isolated = graph.isolated;

  const titleId = `topo-${topology}-title`;
  const descId = `topo-${topology}-desc`;

  const palette =
    tone === "dark"
      ? {
          "--wire": "var(--color-text-inv)",
          "--wire-pos": "var(--color-accent)",
          "--wire-neg": "var(--color-text-inv-2)",
          "--anno": "var(--color-text-inv)",
          "--anno-dim": "var(--color-text-inv-2)",
          "--diagram-bg": "var(--color-graphite)",
        }
      : {
          "--wire": "var(--color-graphite)",
          "--wire-pos": "var(--color-accent-ink)",
          "--wire-neg": "var(--color-text-2)",
          "--anno": "var(--color-text)",
          "--anno-dim": "var(--color-text-3)",
          "--diagram-bg": "var(--color-canvas)",
        };

  const anno = spec.annoSize;
  const label = spec.labelSize;

  return (
    <svg
      viewBox={`0 0 ${L.width} ${L.height}`}
      role="img"
      aria-labelledby={titleId}
      aria-describedby={descId}
      className={className}
      style={palette as React.CSSProperties}
    >
      <title id={titleId}>{def.label} array topology</title>
      <desc id={descId}>{def.description}</desc>

      {/* ------------------------------------------------------------ buses */}
      <BusBar
        x={L.busPosX}
        top={L.busTop}
        bottom={L.busBottom}
        polarity="pos"
        label="BUS +"
        labelY={L.busTop - anno * 0.5}
        fontSize={anno}
        anchor="start"
        energised={!isolated}
      />
      <BusBar
        x={L.busNegX}
        top={L.busTop}
        bottom={L.busBottom}
        polarity="neg"
        label="BUS −"
        labelY={L.busTop - anno * 0.5}
        fontSize={anno}
        anchor="end"
        energised={!isolated}
      />

      {/* ------------------------------------------------------- conductors */}
      <g>
        {routes.map((r) => {
          const end = r.points[r.points.length - 1]!;
          const mine = crossings.filter((c) => c.ownerId === r.id);
          return (
            <g key={r.id}>
              <Conductor
                d={conductorPath(r.points, mine)}
                kind={r.kind}
                motion={conductorMotion}
                durationMs={motionDurationMs}
              />
              {r.kind !== "SERIES" && <Junction at={end} kind={r.kind} />}
            </g>
          );
        })}
      </g>

      {/* ---------------------------------------------------------- modules */}
      {(Object.values(L.modules) as { panel: PanelId; x: number; y: number }[]).map(
        (m) => {
          const cy = m.y + spec.moduleH / 2;
          return (
            <g key={m.panel}>
              <PvModule
                id={m.panel}
                variant="schematic"
                status="NOMINAL"
                placement={{ x: m.x, y: m.y, width: spec.moduleW, height: spec.moduleH }}
              />

              {/* Polarity marks, set outside the frame so they never sit on a
                  conductor or on the cell field. */}
              <g
                stroke="var(--anno-dim)"
                strokeWidth={1.5}
                vectorEffect="non-scaling-stroke"
                strokeLinecap="round"
              >
                <line x1={m.x - anno * 1.15} y1={cy - anno * 0.85} x2={m.x - anno * 0.35} y2={cy - anno * 0.85} />
                <line x1={m.x - anno * 0.75} y1={cy - anno * 1.25} x2={m.x - anno * 0.75} y2={cy - anno * 0.45} />
                <line
                  x1={m.x + spec.moduleW + anno * 0.35}
                  y1={cy - anno * 0.85}
                  x2={m.x + spec.moduleW + anno * 1.15}
                  y2={cy - anno * 0.85}
                />
              </g>

              {showLabels && (
                <text
                  x={m.x + spec.moduleW / 2}
                  y={cy + label * 0.36}
                  textAnchor="middle"
                  fontSize={label}
                  letterSpacing={1.5}
                  className="font-mono"
                  fill="var(--color-graphite)"
                >
                  PV{m.panel}
                </text>
              )}
            </g>
          );
        },
      )}

      {/* --------------------------------------------- output and isolation */}
      <g>
        <line
          x1={L.busPosX}
          y1={L.contactGap[1]}
          x2={L.busPosX}
          y2={L.outputY}
          stroke="var(--wire-pos)"
          strokeWidth={2.75}
          vectorEffect="non-scaling-stroke"
          opacity={isolated ? 0.35 : 1}
        />
        <line
          x1={L.busNegX}
          y1={L.contactGap[1]}
          x2={L.busNegX}
          y2={L.outputY}
          stroke="var(--wire-neg)"
          strokeWidth={2.75}
          vectorEffect="non-scaling-stroke"
          opacity={isolated ? 0.35 : 1}
        />

        <Contactor x={L.busPosX} top={L.contactGap[0]} bottom={L.contactGap[1]} open={isolated} polarity="pos" />
        <Contactor x={L.busNegX} top={L.contactGap[0]} bottom={L.contactGap[1]} open={isolated} polarity="neg" />

        {/* Output terminals */}
        <rect x={L.busPosX - 5} y={L.outputY} width={10} height={10} fill="var(--wire-pos)" opacity={isolated ? 0.35 : 1} />
        <rect x={L.busNegX - 5} y={L.outputY} width={10} height={10} fill="var(--wire-neg)" opacity={isolated ? 0.35 : 1} />
        <text x={L.busPosX + 14} y={L.outputY + anno} fontSize={anno} className="font-mono" fill="var(--anno-dim)">
          OUT +
        </text>
        <text x={L.busNegX - 14} y={L.outputY + anno} fontSize={anno} textAnchor="end" className="font-mono" fill="var(--anno-dim)">
          OUT −
        </text>

        <text
          x={L.width / 2}
          y={L.outputLabelY}
          textAnchor="middle"
          fontSize={anno}
          letterSpacing={1.5}
          className="font-mono"
          fill={isolated ? "var(--wire-pos)" : "var(--anno-dim)"}
        >
          {isolated ? "ARRAY OUTPUT — ISOLATED" : "ARRAY OUTPUT"}
        </text>
      </g>
    </svg>
  );
}
