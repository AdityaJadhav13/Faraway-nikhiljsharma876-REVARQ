"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { TopologyDiagram } from "@/components/technical/TopologyDiagram";
import { TOPOLOGIES, TOPOLOGY_ORDER } from "@/data/topologies";
import {
  buildDemoSequence,
  isLegalSequence,
  planTransition,
  type TransitionStep,
} from "@/lib/topology/transition";
import { useReducedMotion } from "@/lib/hooks/useReducedMotion";
import { useReveal } from "@/lib/hooks/useReveal";
import type { TopologyId } from "@/types/topology";
import { cn } from "@/lib/utils/cn";

/**
 * Break-before-make, demonstrated.
 *
 * The component owns no topology logic. It holds an index into a step sequence
 * that came from `planTransition`, and renders whatever that step says to
 * display. Because the planner is the only source of sequences, this component
 * *cannot* show a direct change between two operating topologies even if asked
 * to — choosing 3S2P while 6P is established produces the six-step path with
 * SAFE/OFF in the middle.
 *
 * Nothing here touches hardware. This is an explanation of the intended control
 * sequence; the ESP32 client in Phase 8 will reuse the same planner, but this
 * section never imports it.
 */
export function ReconfigurationDemo() {
  const { ref, revealed } = useReveal<HTMLDivElement>("0px 0px -25% 0px");
  const reducedMotion = useReducedMotion();

  const [sequence, setSequence] = useState<TransitionStep[]>(() => buildDemoSequence());
  const [index, setIndex] = useState(0);
  const [playing, setPlaying] = useState(false);
  const started = useRef(false);

  const step = sequence[Math.min(index, sequence.length - 1)]!;
  const settled = step.phase === "SETTLED" ? step.displayTopology : null;

  // Run the demonstration once, when the section is meaningfully visible.
  useEffect(() => {
    if (!revealed || started.current) return;
    started.current = true;
    if (!reducedMotion) setPlaying(true);
  }, [revealed, reducedMotion]);

  // Advance through the sequence, one step at a time, then stop.
  useEffect(() => {
    if (!playing) return;
    if (index >= sequence.length - 1) {
      setPlaying(false);
      return;
    }
    const t = setTimeout(() => setIndex((i) => i + 1), step.durationMs);
    return () => clearTimeout(t);
  }, [playing, index, sequence.length, step.durationMs]);

  const goTo = useCallback(
    (target: TopologyId) => {
      const from = settled ?? step.displayTopology;
      const plan = planTransition(from, target);
      if (plan.length === 0) return;
      // Belt and braces: the planner is trusted, and checked anyway.
      if (!isLegalSequence(plan)) return;
      setSequence([
        { ...step, phase: "SETTLED", displayTopology: from, motion: "live", from, target },
        ...plan,
      ]);
      setIndex(0);
      setPlaying(!reducedMotion);
    },
    [settled, step, reducedMotion],
  );

  const atStart = index === 0;
  const atEnd = index >= sequence.length - 1;

  return (
    <div ref={ref}>
      <div className="grid grid-cols-4 gap-x-5 gap-y-10 md:grid-cols-8 md:gap-x-6 lg:grid-cols-12">
        {/* ------------------------------------------------------ diagram */}
        <div className="col-span-4 md:col-span-8 lg:col-span-8">
          <TopologyDiagram
            topology={step.displayTopology}
            conductorMotion={step.motion}
            motionDurationMs={step.durationMs}
            variant="full"
            tone="dark"
            className="hidden h-auto w-full md:block"
          />
          <TopologyDiagram
            topology={step.displayTopology}
            conductorMotion={step.motion}
            motionDurationMs={step.durationMs}
            variant="compact"
            tone="dark"
            className="h-auto w-full md:hidden"
          />
        </div>

        {/* ------------------------------------------------------- status */}
        <div className="col-span-4 md:col-span-8 lg:col-span-3 lg:col-start-10">
          <dl className="border-t border-line-inv">
            <div className="border-b border-hairline-inv py-4">
              <dt className="font-mono text-label uppercase text-text-inv-2">
                Displayed topology
              </dt>
              <dd className="mt-2 text-h3 font-medium text-text-inv">
                {TOPOLOGIES[step.displayTopology].label}
              </dd>
            </div>
            <div className="border-b border-hairline-inv py-4">
              <dt className="font-mono text-label uppercase text-text-inv-2">
                Transition state
              </dt>
              <dd
                className={cn(
                  "mt-2 font-mono text-caption uppercase",
                  step.phase === "SETTLED" ? "text-text-inv" : "text-accent",
                )}
              >
                {step.phase}
              </dd>
            </div>
          </dl>

          {/* The single source of truth for what is happening, in words. */}
          <p aria-live="polite" className="mt-5 min-h-[3.5rem] text-caption text-text-inv-2">
            {step.note}
          </p>

          {/* ---------------------------------------------------- controls */}
          <p className="mt-8 font-mono text-label uppercase text-text-inv-2">
            Select a configuration
          </p>
          <div className="mt-3 flex flex-wrap gap-2">
            {TOPOLOGY_ORDER.map((id) => {
              const active = settled === id;
              return (
                <button
                  key={id}
                  type="button"
                  onClick={() => goTo(id)}
                  aria-pressed={active}
                  className={cn(
                    "inline-flex h-11 items-center px-4 font-mono text-label uppercase transition-colors duration-[150ms]",
                    active
                      ? "bg-accent text-graphite"
                      : "border border-line-inv text-text-inv-2 hover:border-canvas hover:text-text-inv",
                  )}
                >
                  {TOPOLOGIES[id].label}
                </button>
              );
            })}
          </div>

          <div className="mt-4 flex gap-2">
            <button
              type="button"
              onClick={() => {
                setPlaying(false);
                setIndex((i) => Math.max(0, i - 1));
              }}
              disabled={atStart}
              className="inline-flex h-11 flex-1 items-center justify-center border border-line-inv px-4 font-mono text-label uppercase text-text-inv-2 transition-colors duration-[150ms] hover:border-canvas hover:text-text-inv disabled:pointer-events-none disabled:opacity-40"
            >
              Previous
            </button>
            <button
              type="button"
              onClick={() => {
                setPlaying(false);
                setIndex((i) => Math.min(sequence.length - 1, i + 1));
              }}
              disabled={atEnd}
              className="inline-flex h-11 flex-1 items-center justify-center border border-line-inv px-4 font-mono text-label uppercase text-text-inv-2 transition-colors duration-[150ms] hover:border-canvas hover:text-text-inv disabled:pointer-events-none disabled:opacity-40"
            >
              Next
            </button>
          </div>

          <p className="mt-4 font-mono text-label uppercase text-text-inv-2">
            Step {index + 1} of {sequence.length}
          </p>
        </div>
      </div>

      {/* Full sequence as text — the animation is never the only way to read it. */}
      <ol className="mt-12 flex flex-wrap items-center gap-x-3 gap-y-2 border-t border-hairline-inv pt-6">
        {sequence.map((s, i) => (
          <li key={`${s.phase}-${i}`} className="flex items-center gap-3">
            <span
              className={cn(
                "font-mono text-label uppercase transition-colors duration-200",
                i === index ? "text-accent" : i < index ? "text-text-inv-2" : "text-text-inv-2/50",
              )}
            >
              {TOPOLOGIES[s.displayTopology].label}
              <span className="ml-1.5 normal-case">({s.phase.toLowerCase()})</span>
            </span>
            {i < sequence.length - 1 && (
              <span aria-hidden="true" className="text-text-inv-2/40">
                →
              </span>
            )}
          </li>
        ))}
      </ol>
    </div>
  );
}
