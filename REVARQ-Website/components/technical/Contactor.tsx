/**
 * Conceptual output isolation element in one bus leg.
 *
 * Closed: the leg is continuous. Open: the blade is lifted and a real gap is
 * visible, so an isolated array reads as physically disconnected rather than as
 * a differently coloured wire.
 *
 * This is a representation of ARC-6's controlled isolation state. It is not a
 * certified safety disconnect and is never labelled as one.
 */
export function Contactor({
  x,
  top,
  bottom,
  open,
  polarity,
}: {
  x: number;
  top: number;
  bottom: number;
  open: boolean;
  polarity: "pos" | "neg";
}) {
  const colour = polarity === "pos" ? "var(--wire-pos)" : "var(--wire-neg)";
  const span = bottom - top;
  const bladeTip = open
    ? { x: x + span * 0.62, y: top + span * 0.34 }
    : { x, y: bottom };

  return (
    <g>
      {/* Fixed contacts */}
      <circle cx={x} cy={top} r={3.4} fill="var(--diagram-bg)" stroke={colour} strokeWidth={1.75} vectorEffect="non-scaling-stroke" />
      <circle cx={x} cy={bottom} r={3.4} fill="var(--diagram-bg)" stroke={colour} strokeWidth={1.75} vectorEffect="non-scaling-stroke" />
      {/* Blade, hinged at the upper contact */}
      <line
        x1={x}
        y1={top}
        x2={bladeTip.x}
        y2={bladeTip.y}
        stroke={colour}
        strokeWidth={2.25}
        strokeLinecap="round"
        vectorEffect="non-scaling-stroke"
        style={{ transition: "all 220ms var(--ease-revarq)" }}
      />
    </g>
  );
}
