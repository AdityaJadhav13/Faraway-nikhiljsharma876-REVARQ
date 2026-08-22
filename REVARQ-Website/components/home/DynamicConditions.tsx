import { Grid } from "@/components/ui/Container";
import { Prose } from "@/components/ui/Prose";
import { Reveal } from "@/components/ui/Reveal";
import { SectionShell } from "@/components/ui/SectionShell";

/**
 * Section 04 — Dynamic conditions.
 *
 * Carries the step from "modules can differ" to "something should be watching".
 *
 * The condition table shows *states*, never numbers. No voltage, current, power
 * or temperature figure appears anywhere in this section, and the table is
 * labelled as illustrative in visible copy — not only in a comment — so it can
 * never be mistaken for prototype telemetry.
 */

const CONDITIONS = [
  { id: 1, state: "Nominal", diverged: false },
  { id: 2, state: "Nominal", diverged: false },
  { id: 3, state: "Irradiance variation", diverged: true },
  { id: 4, state: "Nominal", diverged: false },
  { id: 5, state: "Partial shading", diverged: true },
  { id: 6, state: "Temperature variation", diverged: true },
] as const;

const SEQUENCE = [
  { index: "01", verb: "Observes", note: "Module-level conditions are measured independently." },
  { index: "02", verb: "Evaluates", note: "Divergence between modules is assessed against the control strategy." },
  { index: "03", verb: "Adapts", note: "A permitted array topology is selected and applied." },
];

export function DynamicConditions() {
  return (
    <SectionShell
      id="dynamic-conditions"
      index="04"
      surface="tint"
      label="Dynamic conditions"
      title="Every module experiences its own reality."
      lede="Irradiance, shading, temperature and mismatch can cause individual photovoltaic modules to operate differently."
    >
      <Grid className="gap-y-16">
        {/* Conceptual condition states */}
        <Reveal className="col-span-4 md:col-span-8 lg:col-span-6">
          <div className="flex items-baseline justify-between gap-4 border-b border-line pb-3">
            <p className="font-mono text-label uppercase text-text-2">Module</p>
            <p className="font-mono text-label uppercase text-text-2">Condition state</p>
          </div>
          <ul>
            {CONDITIONS.map((row) => (
              <li
                key={row.id}
                className="flex items-baseline justify-between gap-4 border-b border-hairline py-3.5"
              >
                <span className="font-mono text-caption text-text">PV{row.id}</span>
                <span className="flex items-baseline gap-2.5">
                  <span
                    aria-hidden="true"
                    className={
                      row.diverged
                        ? "size-1.5 translate-y-[-1px] rotate-45 bg-accent-ink"
                        : "size-1.5 translate-y-[-1px] rounded-full bg-line-strong"
                    }
                  />
                  <span
                    className={
                      row.diverged
                        ? "text-caption text-text"
                        : "text-caption text-text-3"
                    }
                  >
                    {row.state}
                  </span>
                </span>
              </li>
            ))}
          </ul>
          <p className="mt-4 font-mono text-label uppercase text-text-3">
            Illustrative condition states — not measured values
          </p>
        </Reveal>

        <Reveal delay={100} className="col-span-4 md:col-span-8 lg:col-span-5 lg:col-start-8">
          <Prose>
            <p>
              Operating conditions are not a property an array is commissioned with.
              They change through the day, across seasons, and with the environment a
              system happens to sit in.
            </p>
            <p className="mt-6">
              A system that treats those conditions as fixed can only respond to them
              indirectly. One that measures them can respond to them deliberately.
            </p>
          </Prose>
        </Reveal>

        {/* Observes / Evaluates / Adapts — a progression, not three cards */}
        <div className="col-span-4 md:col-span-8 lg:col-span-12">
          <p className="font-mono text-label uppercase text-text-2">REVARQ</p>
          <ol className="mt-6 border-t border-line">
            {SEQUENCE.map((step, i) => (
              <li key={step.verb} className="border-b border-hairline">
                <Reveal delay={i * 110}>
                  <div className="grid grid-cols-4 items-baseline gap-x-5 py-6 md:grid-cols-8 lg:grid-cols-12 lg:gap-x-6">
                    <span className="col-span-4 font-mono text-label text-text-3 md:col-span-8 lg:col-span-1">
                      {step.index}
                    </span>
                    <h3 className="col-span-4 mt-2 text-display-2 font-medium text-text md:col-span-8 lg:col-span-5 lg:mt-0">
                      {step.verb}
                      <span className="text-accent-ink">.</span>
                    </h3>
                    <p className="col-span-4 mt-3 max-w-[46ch] text-caption text-text-2 md:col-span-8 lg:col-span-5 lg:col-start-8 lg:mt-0">
                      {step.note}
                    </p>
                  </div>
                </Reveal>
              </li>
            ))}
          </ol>
        </div>

        {/* Hand-off into Section 05 */}
        <Reveal className="col-span-4 md:col-span-8 lg:col-span-7 lg:col-start-6">
          <p className="text-h3 font-normal text-balance text-text">
            If the operating condition can change, the system should be able to
            observe that change.
          </p>
        </Reveal>
      </Grid>
    </SectionShell>
  );
}
