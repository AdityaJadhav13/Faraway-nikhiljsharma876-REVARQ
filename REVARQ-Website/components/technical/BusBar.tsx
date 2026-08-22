/**
 * A vertical array bus. BUS+ carries restrained REVARQ orange; BUS− stays
 * neutral. Neither is drawn heavier than the modules it serves.
 */
export function BusBar({
  x,
  top,
  bottom,
  polarity,
  label,
  labelY,
  fontSize,
  anchor,
  energised = true,
}: {
  x: number;
  top: number;
  bottom: number;
  polarity: "pos" | "neg";
  label: string;
  labelY: number;
  fontSize: number;
  anchor: "start" | "end";
  /** False in the isolated state: the rail is present but carries nothing. */
  energised?: boolean;
}) {
  const colour = polarity === "pos" ? "var(--wire-pos)" : "var(--wire-neg)";
  return (
    <g opacity={energised ? 1 : 0.35} style={{ transition: "opacity 200ms var(--ease-revarq)" }}>
      <line
        x1={x}
        y1={top}
        x2={x}
        y2={bottom}
        stroke={colour}
        strokeWidth={2.75}
        strokeLinecap="square"
        vectorEffect="non-scaling-stroke"
      />
      <text
        x={anchor === "start" ? x - 8 : x + 8}
        y={labelY}
        textAnchor={anchor}
        fontSize={fontSize}
        className="font-mono"
        fill={colour}
        letterSpacing={1}
      >
        {label}
      </text>
    </g>
  );
}
