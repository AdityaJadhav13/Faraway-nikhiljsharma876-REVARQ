"use client";

import { PvModule } from "@/components/technical/PvModule";
import { useReveal } from "@/lib/hooks/useReveal";
import type { ModuleStatus, PanelId } from "@/types/telemetry";
import { cn } from "@/lib/utils/cn";

interface ModuleState {
  id: PanelId;
  status: ModuleStatus;
  /** Shown beneath the module. Never a measurement. */
  condition: string;
}

const ARRAY: ModuleState[] = [
  { id: 1, status: "NOMINAL", condition: "Nominal" },
  { id: 2, status: "NOMINAL", condition: "Nominal" },
  { id: 3, status: "NOMINAL", condition: "Nominal" },
  { id: 4, status: "NOMINAL", condition: "Nominal" },
  { id: 5, status: "SHADED", condition: "Partially shaded" },
  { id: 6, status: "NOMINAL", condition: "Nominal" },
];

/**
 * The six-module array under non-uniform conditions.
 *
 * Client-only because the shadow plays a single entrance sweep when the figure
 * first reaches the viewport. Everything else is static markup; the resting
 * state of the shadow is its final position, so the figure is correct before
 * — and without — any JavaScript.
 *
 * Status is never carried by colour alone: the shaded module also gets a
 * dashed-underline marker and the word SHADED.
 */
export function ArrayConditionFigure() {
  const { ref, revealed } = useReveal<HTMLDivElement>();

  return (
    <div ref={ref}>
      <div
        role="img"
        aria-labelledby="array-figure-title"
        aria-describedby="array-figure-desc"
        className="grid grid-cols-2 gap-x-5 gap-y-8 sm:grid-cols-3 sm:gap-x-6 lg:gap-x-8"
      >
        {ARRAY.map((module) => {
          const shaded = module.status === "SHADED";
          return (
            <div key={module.id}>
              <PvModule
                id={module.id}
                status={module.status}
                animateShade={shaded && revealed}
              />
              <div
                className={cn(
                  "mt-3 flex flex-wrap items-baseline gap-x-2 border-t pt-2",
                  shaded ? "border-line-strong" : "border-hairline",
                )}
              >
                <span
                  className={cn(
                    "font-mono text-label",
                    shaded ? "text-text" : "text-text-2",
                  )}
                >
                  PV{module.id}
                </span>
                <span
                  className={cn(
                    "font-mono text-label uppercase",
                    shaded
                      ? "text-accent-ink underline decoration-dashed underline-offset-4"
                      : "text-text-3",
                  )}
                >
                  {shaded ? "Shaded" : module.condition}
                </span>
              </div>
            </div>
          );
        })}
      </div>

      <p id="array-figure-title" className="sr-only">
        Six-module photovoltaic array under non-uniform operating conditions
      </p>
      <p id="array-figure-desc" className="sr-only">
        Six photovoltaic modules are shown in one array, arranged three across and
        two deep. Five are under nominal conditions and one, PV5, is partially
        shaded across roughly the left half of its cells, illustrating non-uniform
        module operating conditions within a single array.
      </p>
    </div>
  );
}
