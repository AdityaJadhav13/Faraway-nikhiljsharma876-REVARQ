"use client";

import { useEffect, useRef, useState } from "react";
import { Grid } from "@/components/ui/Container";
import { SectionShell } from "@/components/ui/SectionShell";
import { cn } from "@/lib/utils/cn";

/**
 * Section 07 — Control principle.
 *
 * One continuous process, not five cards: a single rail runs the height of the
 * track and the stages hang off it in order. The active stage is whichever is
 * crossing the middle of the viewport, detected with an observer band — the page
 * scrolls entirely normally, nothing is pinned, and no extra scroll distance is
 * manufactured to drive the effect.
 *
 * The stages are an ordered list in the markup, so the sequence is fully
 * available with no JavaScript, no motion and to a screen reader.
 */

const STAGES = [
  {
    n: "01",
    name: "Sense",
    detail: "Observe module-level electrical behaviour.",
    more: "Each module is measured independently rather than inferred from a single array reading.",
  },
  {
    n: "02",
    name: "Analyze",
    detail: "Evaluate individual module conditions and array behaviour.",
    more: "Divergence between modules is what makes a topology decision worth considering at all.",
  },
  {
    n: "03",
    name: "Decide",
    detail: "Select an allowed array topology according to the control strategy.",
    more: "The prototype's AUTO mode applies rule-based selection over the permitted topologies. It is not an autonomous optimiser, and it is not presented as one.",
  },
  {
    n: "04",
    name: "Reconfigure",
    detail: "Execute the permitted switching sequence.",
    more: "The existing configuration is removed and the array passes through SAFE/OFF before another is established.",
  },
  {
    n: "05",
    name: "Verify",
    detail: "Measure the resulting electrical state.",
    more: "Verification closes the loop: what it observes becomes the input to the next sensing cycle.",
  },
];

export function ControlPrinciple() {
  const [active, setActive] = useState(0);
  const items = useRef<(HTMLLIElement | null)[]>([]);

  useEffect(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (!entry.isIntersecting) continue;
          const index = items.current.indexOf(entry.target as HTMLLIElement);
          if (index >= 0) setActive(index);
        }
      },
      // A narrow band across the middle of the viewport: the stage passing
      // through it becomes active. No pinning, no scroll hijacking.
      { rootMargin: "-45% 0px -45% 0px", threshold: 0 },
    );
    items.current.forEach((el) => el && observer.observe(el));
    return () => observer.disconnect();
  }, []);

  return (
    <SectionShell
      id="how-it-works"
      index="07"
      label="Control principle"
      title={
        <span className="block">
          {STAGES.map((s) => (
            <span key={s.n} className="mr-3 inline-block">
              {s.name}
              <span className="text-accent-ink">.</span>
            </span>
          ))}
        </span>
      }
      lede="One control loop, five stages. Each depends on the one before it, and the last returns to the first."
    >
      <Grid>
        <div className="col-span-4 md:col-span-8 lg:col-span-10 lg:col-start-2">
          <ol className="relative">
            {/* The continuous rail behind the stages */}
            <span
              aria-hidden="true"
              className="absolute top-0 bottom-0 left-0 w-px bg-line sm:left-[4.5rem]"
            />

            {STAGES.map((stage, i) => {
              const state = i === active ? "active" : i < active ? "done" : "ahead";
              return (
                <li
                  key={stage.n}
                  ref={(el) => {
                    items.current[i] = el;
                  }}
                  className="relative py-8 sm:py-10"
                >
                  <div className="grid grid-cols-4 gap-x-5 sm:grid-cols-8 md:gap-x-6 lg:grid-cols-10">
                    {/* Marker on the rail */}
                    <span
                      aria-hidden="true"
                      className={cn(
                        "absolute top-11 left-0 size-2.5 -translate-x-[4px] transition-colors duration-300 sm:left-[4.5rem] sm:top-12",
                        state === "active"
                          ? "bg-accent-ink"
                          : state === "done"
                            ? "bg-text-2"
                            : "bg-line-strong",
                      )}
                    />
                    <p
                      className={cn(
                        "col-span-4 pl-6 font-mono text-label transition-colors duration-300 sm:col-span-1 sm:pl-0",
                        state === "ahead" ? "text-text-3" : "text-text-2",
                      )}
                    >
                      {stage.n}
                    </p>
                    <div className="col-span-4 mt-2 pl-6 sm:col-span-7 sm:mt-0 sm:pl-10 lg:col-span-9">
                      <h3
                        className={cn(
                          "text-h3 font-medium transition-colors duration-300",
                          state === "ahead" ? "text-text-3" : "text-text",
                        )}
                      >
                        {stage.name}
                      </h3>
                      <p
                        className={cn(
                          "mt-2 max-w-[54ch] text-lede transition-colors duration-300",
                          state === "ahead" ? "text-text-3" : "text-text-2",
                        )}
                      >
                        {stage.detail}
                      </p>
                      <p
                        className={cn(
                          "mt-3 max-w-[62ch] text-caption transition-opacity duration-300",
                          state === "active" ? "text-text-2 opacity-100" : "text-text-3 opacity-70",
                        )}
                      >
                        {stage.more}
                      </p>
                    </div>
                  </div>
                </li>
              );
            })}
          </ol>

          {/* The loop closes — stated, not animated. */}
          <div className="mt-4 flex items-baseline gap-6 border-t border-hairline pt-8 sm:pl-[4.5rem]">
            <span aria-hidden="true" className="font-mono text-label text-accent-ink">
              ↻
            </span>
            <p className="max-w-[58ch] text-caption text-text-2">
              Verification is not the end of the process. The state it measures
              becomes the next observation, and the loop begins again.
            </p>
          </div>
        </div>
      </Grid>
    </SectionShell>
  );
}
