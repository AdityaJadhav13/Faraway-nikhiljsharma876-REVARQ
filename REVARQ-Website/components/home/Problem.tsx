import { Grid } from "@/components/ui/Container";
import { Prose } from "@/components/ui/Prose";
import { Reveal } from "@/components/ui/Reveal";
import { SectionShell } from "@/components/ui/SectionShell";
import { ArrayConditionFigure } from "./ArrayConditionFigure";
import { cn } from "@/lib/utils/cn";

/**
 * Section 03 — The problem.
 *
 * Establishes that modules inside one array need not share one operating
 * condition, without overstating the consequence. The closing copy deliberately
 * credits bypass diodes and MPPT: an evaluator who works in photovoltaics will
 * know they exist, and a page that ignores them reads as naive rather than
 * novel. REVARQ's claim is narrower and stronger — topology is a further
 * control dimension, not the first answer to mismatch.
 */

/** Six causes carried in the annotation rail. Degradation and general
 *  environmental variation stay in prose: forcing eight into the rail would
 *  turn a reference list into a wall. */
const CAUSES = [
  { label: "Partial shading", illustrated: true },
  { label: "Irradiance variation", illustrated: false },
  { label: "Temperature difference", illustrated: false },
  { label: "Soiling", illustrated: false },
  { label: "Orientation", illustrated: false },
  { label: "Module mismatch", illustrated: false },
];

export function Problem() {
  return (
    <SectionShell
      id="problem"
      index="03"
      label="The problem"
      title={
        <>
          <span className="block">One array.</span>
          <span className="block">Different module conditions.</span>
        </>
      }
      lede="Photovoltaic modules within the same array do not always experience identical operating conditions."
    >
      <Grid className="gap-y-14">
        {/* Figure */}
        <Reveal className="col-span-4 md:col-span-8 lg:col-span-8">
          <ArrayConditionFigure />
        </Reveal>

        {/* Annotation rail — causes, not a feature list */}
        <Reveal
          delay={120}
          className="col-span-4 md:col-span-8 lg:col-span-3 lg:col-start-10"
        >
          <p className="font-mono text-label uppercase text-text-3">
            Causes of non-uniform operation
          </p>
          <ul className="mt-5 border-t border-hairline">
            {CAUSES.map((cause) => (
              <li
                key={cause.label}
                className="flex items-baseline gap-3 border-b border-hairline py-3"
              >
                <span
                  aria-hidden="true"
                  className={cn(
                    "mt-1 h-px w-3 shrink-0",
                    cause.illustrated ? "bg-accent-ink" : "bg-line-strong",
                  )}
                />
                <span
                  className={cn(
                    "text-caption",
                    cause.illustrated ? "text-text" : "text-text-2",
                  )}
                >
                  {cause.label}
                  {cause.illustrated && (
                    <span className="ml-2 font-mono text-label uppercase text-accent-ink">
                      shown
                    </span>
                  )}
                </span>
              </li>
            ))}
          </ul>
          <p className="mt-5 text-caption text-text-3">
            Degradation and broader environmental variation contribute over longer
            timescales.
          </p>
        </Reveal>

        {/* The measured explanation */}
        <Reveal className="col-span-4 md:col-span-8 lg:col-span-7">
          <Prose>
            <p className="text-lede text-text">
              When module operating conditions diverge, their electrical
              characteristics can diverge as well.
            </p>
            <p className="mt-6">
              In a fixed array architecture, those differences must still be
              accommodated within the existing interconnection.
            </p>
          </Prose>
        </Reveal>

        <Reveal delay={80} className="col-span-4 md:col-span-8 lg:col-span-4 lg:col-start-9">
          <Prose>
            <p>
              Photovoltaic systems already manage these effects — bypass diodes limit
              the influence of a shaded cell string, and maximum power point tracking
              follows the operating point of an array or sub-array.
            </p>
            <p className="mt-6 text-text">
              REVARQ is investigating a further control dimension: the electrical
              topology of the array itself. That is the problem space ARC-6 is built
              to examine.
            </p>
          </Prose>
        </Reveal>
      </Grid>
    </SectionShell>
  );
}
