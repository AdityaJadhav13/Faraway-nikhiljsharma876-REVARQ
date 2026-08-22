import { Grid } from "@/components/ui/Container";
import { Prose } from "@/components/ui/Prose";
import { Reveal } from "@/components/ui/Reveal";
import { SectionShell } from "@/components/ui/SectionShell";

/**
 * Section 02 — Core idea.
 *
 * The thesis statement of the whole site, and the only section carried entirely
 * by typography: no figure, no cards, no icons, no statistics, no call to
 * action. It continues the hero surface so the opening reads as one movement
 * before the page steps down to canvas at the problem.
 *
 * The emphasis is structural rather than decorative — the first line sits in
 * secondary ink at regular weight, the second in full ink at medium. The
 * contrast between them *is* the argument.
 */
export function CoreStatement() {
  return (
    <SectionShell
      id="core-idea"
      index="02"
      surface="hero"
      title={
        <span className="block max-w-[27ch]">
          <span className="block text-display-2 font-normal text-text-2">
            Solar generation is dynamic.
          </span>
          <span className="mt-3 block text-display-2 font-medium text-text">
            Its electrical architecture doesn&rsquo;t have to be static.
          </span>
        </span>
      }
    >
      <Grid>
        <Reveal className="col-span-4 md:col-span-8 lg:col-span-6 lg:col-start-6">
          <Prose size="lede">
            <p>
              Conventional photovoltaic arrays are typically interconnected in a fixed
              electrical configuration. Under non-uniform operating conditions,
              individual modules can experience different electrical behaviour.
            </p>
            <p className="mt-6">
              ARC-6 investigates whether array topology itself can become an adaptive
              control variable.
            </p>
          </Prose>
        </Reveal>
      </Grid>
    </SectionShell>
  );
}
