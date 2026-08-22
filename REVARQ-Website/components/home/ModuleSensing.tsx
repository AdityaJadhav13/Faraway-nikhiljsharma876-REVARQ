import { Grid } from "@/components/ui/Container";
import { Prose } from "@/components/ui/Prose";
import { Reveal } from "@/components/ui/Reveal";
import { SectionShell } from "@/components/ui/SectionShell";
import { SensingSequence } from "./SensingSequence";

/**
 * Section 06 — Module-level sensing.
 *
 * Answers the question section 05 leaves the visitor with: how does ARC-6
 * actually observe six modules? Deliberately shows no array interconnection —
 * that is section 08's subject.
 */

/** Stated only because each is already established in the project architecture. */
const CHAIN = [
  { n: "01", term: "Modules", value: "PV1 – PV6" },
  { n: "02", term: "Sensing", value: "INA219, per module" },
  { n: "03", term: "Bus", value: "TCA9548A I²C multiplexer" },
  { n: "04", term: "Controller", value: "ESP32 edge controller" },
];

export function ModuleSensing() {
  return (
    <SectionShell
      id="module-sensing"
      index="06"
      label="Module-level sensing"
      title={
        <>
          <span className="block">ARC-6 observes every module,</span>
          <span className="block">every moment.</span>
        </>
      }
      lede="The ARC-6 prototype uses module-level electrical sensing to observe the operating behaviour of each photovoltaic module independently."
    >
      <Grid className="gap-y-14">
        <Reveal className="col-span-4 md:col-span-8 lg:col-span-7">
          <SensingSequence />
        </Reveal>

        <Reveal delay={120} className="col-span-4 md:col-span-8 lg:col-span-4 lg:col-start-9">
          <Prose>
            <p className="text-lede text-text">
              The purpose is not simply to measure total array output.
            </p>
            <p className="mt-6">
              The control system needs visibility into how individual modules are
              behaving before array-level decisions can be investigated. A single
              output reading describes the array; it does not describe the modules
              inside it.
            </p>
            <p className="mt-6">
              The measurements taken at each module are electrical — voltage,
              current and the power derived from them. Irradiance, temperature and
              shading are inferred conditions, not quantities this sensing chain
              measures directly.
            </p>
          </Prose>

          <dl className="mt-10 border-t border-hairline">
            {CHAIN.map((row) => (
              <div key={row.n} className="flex items-baseline gap-4 border-b border-hairline py-3.5">
                <span aria-hidden="true" className="w-6 shrink-0 font-mono text-label text-text-3">
                  {row.n}
                </span>
                <dt className="flex-1 font-mono text-label uppercase text-text-2">{row.term}</dt>
                <dd className="text-right text-caption text-text">{row.value}</dd>
              </div>
            ))}
          </dl>
        </Reveal>

        <Reveal className="col-span-4 md:col-span-8 lg:col-span-8 lg:col-start-3">
          <p className="text-h3 font-normal text-balance text-text">
            Six modules. Six independent perspectives.{" "}
            <span className="text-text-2">One adaptive array.</span>
          </p>
        </Reveal>
      </Grid>
    </SectionShell>
  );
}
