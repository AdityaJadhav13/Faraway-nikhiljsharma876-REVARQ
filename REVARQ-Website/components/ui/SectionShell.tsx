import type { ReactNode } from "react";
import { cn } from "@/lib/utils/cn";
import { Container, Grid } from "./Container";
import { SectionLabel } from "./SectionLabel";
import { Prose } from "./Prose";

export type Surface = "hero" | "canvas" | "paper" | "tint" | "graphite" | "ink";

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
 * Every section on the site is wrapped in this. It owns:
 *   · the surface colour and its dark-mode text inversion
 *   · vertical rhythm (96 → 128 → 176px, +32px on dark grounds, which read tighter)
 *   · the "technical margin" — a mono section number in the left rail on ≥lg,
 *     collapsing above the heading below it
 *   · the labelled-region accessibility wiring
 *   · scroll-margin for the sticky header
 *
 * Keeping all of that here is what stops fourteen sections drifting into
 * fourteen slightly different layouts.
 */
export function SectionShell({
  id,
  index,
  surface = "canvas",
  label,
  title,
  lede,
  children,
  className,
  contentClassName,
  labelledBy,
}: {
  id: string;
  /** Two-digit narrative position, e.g. "03". Rendered in the left rail. */
  index?: string;
  surface?: Surface;
  label?: string;
  title?: ReactNode;
  lede?: ReactNode;
  children?: ReactNode;
  className?: string;
  contentClassName?: string;
  /**
   * Id of a heading the section renders itself, for compositions where the
   * heading cannot sit in the shell's own slot — a two-column introduction, for
   * instance. Without this such a section would have no accessible name.
   */
  labelledBy?: string;
}) {
  const dark = isDark(surface);
  const headingId = `${id}-heading`;

  return (
    <section
      id={id}
      aria-labelledby={labelledBy ?? (title ? headingId : undefined)}
      className={cn(
        "scroll-mt-24 py-24 md:py-32 lg:py-44",
        dark && "py-28 md:py-36 lg:py-48",
        surfaces[surface],
        className,
      )}
    >
      <Container>
        <Grid>
          {index && (
            <p
              aria-hidden="true"
              className={cn(
                "col-span-4 mb-6 font-mono text-label md:col-span-8 lg:col-span-1 lg:mb-0",
                dark ? "text-text-inv-2" : "text-text-3",
              )}
            >
              {index}
            </p>
          )}

          <div
            className={cn(
              "col-span-4 md:col-span-8",
              index ? "lg:col-span-11" : "lg:col-span-12",
              contentClassName,
            )}
          >
            {label && <SectionLabel onDark={dark}>{label}</SectionLabel>}

            {title && (
              <h2
                id={headingId}
                className={cn(
                  "text-h2 font-medium text-balance",
                  label && "mt-5",
                  dark ? "text-text-inv" : "text-text",
                )}
              >
                {title}
              </h2>
            )}

            {lede && (
              <Prose size="lede" onDark={dark} className="mt-6">
                {lede}
              </Prose>
            )}

            {children && <div className={cn(title || lede ? "mt-14" : "")}>{children}</div>}
          </div>
        </Grid>
      </Container>
    </section>
  );
}
