import type { ConductorKind } from "@/types/topology";
import type { Point } from "@/lib/topology/geometry";

/** Stroke role per conductor kind. Colour is never the only signal — the
 *  routing itself carries the topology, and every diagram has a text equivalent. */
const stroke: Record<ConductorKind, string> = {
  SERIES: "var(--wire)",
  BUS_POSITIVE: "var(--wire-pos)",
  BUS_NEGATIVE: "var(--wire-neg)",
};

const widthFor: Record<ConductorKind, number> = {
  SERIES: 2,
  BUS_POSITIVE: 1.75,
  BUS_NEGATIVE: 1.75,
};

/**
 * One routed conductor. Right-angle segments only; the point list comes from
 * the router, never from the component.
 */
export function Conductor({
  d,
  kind,
  dimmed = false,
  motion = "live",
  durationMs,
}: {
  /** Path from the router, including any crossing hops. */
  d: string;
  kind: ConductorKind;
  dimmed?: boolean;
  /**
   * Whether this conductor is established, being removed, or being established.
   * Driven by the reconfiguration planner — never set ad hoc.
   * `pathLength={1}` normalises the dash so no path measurement is needed.
   */
  motion?: "live" | "breaking" | "establishing";
  durationMs?: number;
}) {
  return (
    <path
      d={d}
      pathLength={1}
      data-wire={motion === "live" ? undefined : motion}
      fill="none"
      stroke={stroke[kind]}
      strokeWidth={widthFor[kind]}
      strokeLinecap="square"
      strokeLinejoin="miter"
      vectorEffect="non-scaling-stroke"
      opacity={dimmed ? 0.28 : 1}
      style={{
        transition: "opacity 200ms var(--ease-revarq)",
        ...(durationMs ? { "--wire-dur": `${durationMs}ms` } : {}),
      } as React.CSSProperties}
    />
  );
}

/** Junction dot where a conductor meets a bus rail — same node, real connection.
 *  Crossings elsewhere are drawn without a dot, per schematic convention. */
export function Junction({ at, kind }: { at: Point; kind: ConductorKind }) {
  return <circle cx={at.x} cy={at.y} r={4} fill={stroke[kind]} />;
}
