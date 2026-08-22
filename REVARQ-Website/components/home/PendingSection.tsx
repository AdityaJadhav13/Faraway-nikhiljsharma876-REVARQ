import { Container, Grid } from "@/components/ui/Container";
import { SectionLabel } from "@/components/ui/SectionLabel";
import { cn } from "@/lib/utils/cn";
import type { Surface } from "@/components/ui/SectionShell";

const surfaces: Record<Surface, string> = {
  hero: "bg-hero-surface text-text",
  canvas: "bg-canvas text-text",
  paper: "bg-paper text-text",
  tint: "bg-tint text-text",
  graphite: "bg-graphite text-text-inv on-dark",
  ink: "bg-ink text-text-inv on-dark",
};

const isDark = (s: Surface) => s === "graphite" || s === "ink";

/**
 * Scaffolding for a homepage section that has not been built yet.
 *
 * These exist so the single-page information architecture is real: every
 * navigation anchor resolves to a genuine scroll target, and the approved
 * surface rhythm (§17) can be reviewed end to end before the content lands.
 *
 * Each is deliberately compact and quiet — a section number, a name and the
 * phase that delivers it. No placeholder marketing copy, no filler. Replacing
 * one with its real component is a single-line edit in app/page.tsx.
 */
export function PendingSection({
  id,
  index,
  label,
  title,
  phase,
  surface = "canvas",
}: {
  id: string;
  index: string;
  label: string;
  title: string;
  phase: string;
  surface?: Surface;
}) {
  const dark = isDark(surface);

  return (
    <section
      id={id}
      aria-labelledby={`${id}-heading`}
      className={cn("scroll-mt-24 py-14 lg:py-16", surfaces[surface])}
    >
      <Container>
        <Grid className="items-baseline gap-y-3">
          <p
            aria-hidden="true"
            className={cn(
              "col-span-4 font-mono text-label md:col-span-8 lg:col-span-1",
              dark ? "text-text-inv-2" : "text-text-2",
            )}
          >
            {index}
          </p>

          <div className="col-span-4 md:col-span-8 lg:col-span-6">
            <SectionLabel onDark={dark}>{label}</SectionLabel>
            <h2
              id={`${id}-heading`}
              className={cn(
                "mt-4 text-h3 font-medium",
                dark ? "text-text-inv" : "text-text",
              )}
            >
              {title}
            </h2>
          </div>

          <p
            className={cn(
              "col-span-4 font-mono text-label uppercase md:col-span-8 lg:col-span-4 lg:col-start-9 lg:justify-self-end",
              dark ? "text-accent" : "text-accent-ink",
            )}
          >
            In development — {phase}
          </p>
        </Grid>
      </Container>
    </section>
  );
}
