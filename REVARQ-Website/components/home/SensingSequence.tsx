"use client";

import { useEffect, useState } from "react";
import { ModuleSensingDiagram } from "@/components/technical/ModuleSensingDiagram";
import { useReducedMotion } from "@/lib/hooks/useReducedMotion";
import { useReveal } from "@/lib/hooks/useReveal";
import type { PanelId, PanelTelemetry } from "@/types/telemetry";

/**
 * The six sensing channels the ARC-6 prototype observes per module.
 *
 * Values are null on purpose. The prototype's electrical measurements are real,
 * but no measured dataset has been supplied for the site, and inventing plausible
 * numbers is exactly the kind of claim REVARQ does not make. The diagram
 * therefore names the channels rather than fabricating readings.
 *
 * The component takes `PanelTelemetry[]`, so the moment real values exist — from
 * a dataset or from the Phase 8 dashboard — the same component renders them with
 * no change.
 */
const SENSING_CHANNELS: PanelTelemetry[] = ([1, 2, 3, 4, 5, 6] as PanelId[]).map((id) => ({
  id,
  voltage: null,
  current: null,
  power: null,
  status: "NOMINAL",
}));

export function SensingSequence() {
  const { ref, revealed } = useReveal<HTMLDivElement>();
  const reducedMotion = useReducedMotion();
  const [active, setActive] = useState(0);

  useEffect(() => {
    if (!revealed) return;
    // Reduced motion: no sequence at all — the completed state, immediately.
    if (reducedMotion) {
      setActive(6);
      return;
    }
    const timers = [1, 2, 3, 4, 5, 6].map((n) =>
      setTimeout(() => setActive(n), 260 + n * 380),
    );
    return () => timers.forEach(clearTimeout);
  }, [revealed, reducedMotion]);

  return (
    <div ref={ref}>
      <ModuleSensingDiagram
        panels={SENSING_CHANNELS}
        revealed={active}
        tone="light"
        className="h-auto w-full"
      />
      <p className="mt-6 font-mono text-label uppercase text-text-3">
        Channels observed per module — no measured dataset is shown
      </p>
    </div>
  );
}
