import { PvModule } from "@/components/technical/PvModule";
import type { PanelId, PanelTelemetry } from "@/types/telemetry";

/**
 * Module-level sensing architecture.
 *
 * A SENSING diagram, not a topology diagram: it deliberately shows no array
 * interconnection at all. Its subject is that six modules are observed
 * independently and that those observations converge on one controller.
 *
 * Sensing paths are drawn thin, dashed and neutral — visually and semantically
 * distinct from the solid power conductors in Sections 08 and 09. Information
 * flows here; current does not.
 *
 * Reuses `PvModule`; no second module renderer exists anywhere in the codebase.
 */

const W = 750;
const H = 632;
const MOD_W = 150;
const MOD_H = 95;
const COL_X = [80, 300, 520];
const ROW_Y = [72, 250];
/** Corridor each row-0 tap drops through, chosen so no path crosses a module. */
const ROW0_CORRIDOR = [40, 265, 485];
const ROW0_LANE = 200;
const COLLECTOR_Y = 420;
const CONTROLLER = { x: 165, y: 512, w: 420, h: 80 };

const box = (panel: PanelId) => {
  const i = panel - 1;
  const col = i % 3;
  const row = i < 3 ? 0 : 1;
  return { col, row, x: COL_X[col]!, y: ROW_Y[row]! };
};

/** Tap point on the underside of a module, and its route to the collector. */
function signalPath(panel: PanelId): string {
  const b = box(panel);
  const startX = b.x + MOD_W / 2;
  const startY = b.y + MOD_H;
  if (b.row === 1) return `M ${startX},${startY} L ${startX},${COLLECTOR_Y}`;
  const corr = ROW0_CORRIDOR[b.col]!;
  return `M ${startX},${startY} L ${startX},${ROW0_LANE} L ${corr},${ROW0_LANE} L ${corr},${COLLECTOR_Y}`;
}

/** "12.4 V" when a value exists, "V" alone when the channel is simply named. */
const channel = (value: number | null, unit: string) =>
  value === null ? unit : `${value.toFixed(1)} ${unit}`;

export function ModuleSensingDiagram({
  panels,
  /** How many modules have been activated by the entrance sequence. */
  revealed = 6,
  tone = "light",
  className,
}: {
  panels: PanelTelemetry[];
  revealed?: number;
  tone?: "light" | "dark";
  className?: string;
}) {
  const palette =
    tone === "dark"
      ? { "--anno": "var(--color-text-inv)", "--anno-dim": "var(--color-text-inv-2)", "--signal": "var(--color-text-inv-2)", "--node": "var(--color-accent)" }
      : { "--anno": "var(--color-text)", "--anno-dim": "var(--color-text-3)", "--signal": "var(--color-text-3)", "--node": "var(--color-accent-ink)" };

  return (
    <svg
      viewBox={`0 0 ${W} ${H}`}
      role="img"
      aria-labelledby="sensing-title"
      aria-describedby="sensing-desc"
      className={className}
      style={palette as React.CSSProperties}
    >
      <title id="sensing-title">ARC-6 module-level sensing architecture</title>
      <desc id="sensing-desc">
        Six photovoltaic modules, PV1 to PV6, arranged three across and two deep.
        Each module has its own electrical sensing point measuring voltage,
        current and power, and each sends an independent signal path down to a
        shared I²C multiplexer, which connects to the ESP32 edge controller. No
        array interconnection is shown; this diagram describes observation only.
      </desc>

      {/* -------------------------------------------------- signal paths */}
      {panels.map((p, i) => {
        const on = i < revealed;
        const d = signalPath(p.id);
        return (
          <g key={`sig-${p.id}`} data-signal={on ? "on" : "off"}>
            <path
              d={d}
              fill="none"
              stroke="var(--signal)"
              strokeWidth={1.25}
              strokeDasharray="3 4"
              vectorEffect="non-scaling-stroke"
            />
            {on && (
              <circle
                className="signal-pulse"
                r={3.4}
                fill="var(--node)"
                style={{ offsetPath: `path("${d}")`, animationDelay: `${i * 90}ms` }}
              />
            )}
          </g>
        );
      })}

      {/* ------------------------------------------------------- modules */}
      {panels.map((p, i) => {
        const b = box(p.id);
        const on = i < revealed;
        return (
          <g key={p.id}>
            <PvModule
              id={p.id}
              variant="schematic"
              status={p.status}
              placement={{ x: b.x, y: b.y, width: MOD_W, height: MOD_H }}
            />
            <text
              x={b.x + MOD_W / 2}
              y={b.y + MOD_H / 2 + 6}
              textAnchor="middle"
              fontSize={17}
              letterSpacing={1.4}
              className="font-mono"
              fill="var(--color-graphite)"
            >
              PV{p.id}
            </text>

            {/* Observed channels. Values render only when supplied. */}
            <g data-signal={on ? "on" : "off"}>
              <text
                x={b.x}
                y={b.y - 10}
                fontSize={15}
                letterSpacing={1.2}
                className="font-mono"
                fill="var(--anno-dim)"
              >
                {channel(p.voltage, "V")} · {channel(p.current, "I")} ·{" "}
                {channel(p.power, "P")}
              </text>
              <rect x={b.x + MOD_W / 2 - 3.5} y={b.y + MOD_H - 3.5} width={7} height={7} fill="var(--node)" />
            </g>
          </g>
        );
      })}

      {/* --------------------------------------------------- collector */}
      <g data-signal={revealed > 0 ? "on" : "off"}>
        <line
          x1={40}
          y1={COLLECTOR_Y}
          x2={620}
          y2={COLLECTOR_Y}
          stroke="var(--signal)"
          strokeWidth={1.75}
          vectorEffect="non-scaling-stroke"
        />
        <text x={40} y={COLLECTOR_Y + 26} fontSize={15} letterSpacing={1.2} className="font-mono" fill="var(--anno-dim)">
          TCA9548A — I²C MULTIPLEXER
        </text>
        <line
          x1={W / 2}
          y1={COLLECTOR_Y}
          x2={W / 2}
          y2={CONTROLLER.y}
          stroke="var(--signal)"
          strokeWidth={1.75}
          strokeDasharray="3 4"
          vectorEffect="non-scaling-stroke"
        />
      </g>

      {/* -------------------------------------------------- controller */}
      <g data-signal={revealed >= 6 ? "on" : "off"}>
        <rect
          x={CONTROLLER.x}
          y={CONTROLLER.y}
          width={CONTROLLER.w}
          height={CONTROLLER.h}
          fill="none"
          stroke="var(--anno)"
          strokeWidth={2}
          vectorEffect="non-scaling-stroke"
        />
        <text x={W / 2} y={CONTROLLER.y + 34} textAnchor="middle" fontSize={19} letterSpacing={1.6} className="font-mono" fill="var(--anno)">
          ARC-6 EDGE CONTROLLER
        </text>
        <text x={W / 2} y={CONTROLLER.y + 60} textAnchor="middle" fontSize={15} letterSpacing={1.2} className="font-mono" fill="var(--anno-dim)">
          ESP32
        </text>
      </g>

      <text x={40} y={ROW_Y[0]! - 40} fontSize={15} letterSpacing={1.2} className="font-mono" fill="var(--anno-dim)">
        INA219 MODULE-LEVEL SENSING
      </text>
    </svg>
  );
}
