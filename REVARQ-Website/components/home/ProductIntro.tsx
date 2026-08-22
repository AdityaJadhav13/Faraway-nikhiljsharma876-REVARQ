import { Grid } from "@/components/ui/Container";
import { Prose } from "@/components/ui/Prose";
import { Reveal } from "@/components/ui/Reveal";
import { SectionShell } from "@/components/ui/SectionShell";

/**
 * Section 05 — Introducing ARC-6.
 *
 * Deliberately carries no photograph. The hero already establishes the physical
 * object at full scale; repeating it here would spend a screen restating what
 * the visitor has just seen, and a detail crop of the controller measures around
 * 450px in the master — too soft to enlarge. The engineering index is the visual.
 *
 * Every line below describes the prototype as it stands. Nothing is aspirational,
 * nothing is a specification in the commercial sense, and no performance figure
 * appears.
 */

const INDEX = [
  { n: "01", term: "PV modules", value: "6" },
  { n: "02", term: "Sensing", value: "Module-level" },
  { n: "03", term: "Edge control", value: "ESP32" },
  { n: "04", term: "Sensor bus", value: "I²C multiplexed" },
  { n: "05", term: "Switching", value: "Relay matrix" },
  { n: "06", term: "Operating modes", value: "AUTO / MANUAL" },
  { n: "07", term: "Safe state", value: "SAFE/OFF" },
  { n: "08", term: "Interface", value: "Web dashboard" },
];

export function ProductIntro() {
  return (
    <SectionShell id="arc-6" index="05" label="REVARQ ARC-6" labelledBy="arc-6-heading">
      <Grid className="gap-y-14">
        {/* Left — the introduction */}
        <div className="col-span-4 md:col-span-8 lg:col-span-6">
          <Reveal>
            <h2 id="arc-6-heading" className="text-display-2 font-medium text-text">
              Meet ARC-6<span className="text-accent-ink">.</span>
            </h2>
            <p className="mt-5 text-h3 font-normal text-text-2">
              Adaptive Photovoltaic Array Reconfiguration System
            </p>
          </Reveal>

          <Reveal delay={100}>
            <Prose size="lede" className="mt-10">
              <p>
                ARC-6 is REVARQ&rsquo;s experimental platform for investigating
                module-level monitoring and controlled photovoltaic array
                reconfiguration.
              </p>
            </Prose>
            <Prose className="mt-6">
              <p>
                It is a proof-of-concept engineering platform, built to make the idea
                testable in hardware rather than to demonstrate a finished product.
                What follows describes the prototype as it currently stands.
              </p>
            </Prose>
          </Reveal>
        </div>

        {/* Right — engineering index */}
        <Reveal delay={160} className="col-span-4 md:col-span-8 lg:col-span-5 lg:col-start-8">
          <p className="font-mono text-label uppercase text-text-3">
            Current prototype
          </p>
          <dl className="mt-5 border-t border-line">
            {INDEX.map((row) => (
              <div
                key={row.n}
                className="flex items-baseline gap-4 border-b border-hairline py-3.5"
              >
                <span
                  aria-hidden="true"
                  className="w-6 shrink-0 font-mono text-label text-text-3"
                >
                  {row.n}
                </span>
                <dt className="flex-1 font-mono text-label uppercase text-text-2">
                  {row.term}
                </dt>
                <dd className="text-right text-caption text-text">{row.value}</dd>
              </div>
            ))}
          </dl>
        </Reveal>
      </Grid>
    </SectionShell>
  );
}
