import Image from "next/image";
import { site } from "@/data/site";
import { ButtonLink } from "@/components/ui/Button";
import { Container } from "@/components/ui/Container";
import { KeyValue } from "@/components/ui/KeyValue";
import { Prose } from "@/components/ui/Prose";
import { SectionLabel } from "@/components/ui/SectionLabel";
import heroVisual from "@/public/product/arc6-hero.png";

/**
 * Section 01 — Hero.
 *
 * Server component, no client JavaScript. The entrance reveal is pure CSS and
 * does not apply at all under `prefers-reduced-motion: reduce`.
 *
 * COMPOSITION
 * The ARC-6 render is not treated as a picture placed beside the text. The
 * section paints `--color-hero-surface`, matched to the render's own studio
 * sweep, the image bleeds off the right edge of the viewport, and its three
 * page-facing edges are feathered by `hero-blend`. The intended reading is one
 * composition — text and hardware in the same space — rather than a column and
 * a rectangle. No card, no border, no shadow, no caption, no overlay.
 *
 * LAYOUT
 * One flat grid holds all seven items so the visual can sit *between* the CTAs
 * and the designation on mobile while occupying the right of the composition on
 * desktop. Two nested containers cannot express that interleaving.
 *
 *   DOM / mobile order          desktop placement (lg, 12 columns)
 *   1 eyebrow                   col 1–6, row 1
 *   2 headline                  col 1–6, row 2
 *   3 description               col 1–6, row 3
 *   4 CTAs                      col 1–6, row 5   ← visually after designation
 *   5 product visual            col 7–12, rows 1–6, bleeding right
 *   6 designation               col 1–6, row 4
 *   7 origin                    col 1–6, row 6
 *
 * No focusable element is reordered, so tab order is unaffected either way.
 *
 * Margin utilities are written as separate `ml-*` / `mr-*` chains rather than
 * `mx-*`: the bleed overrides only the right margin at lg, and `mx-0` would sit
 * in the same property group, where stylesheet order — not class order — wins.
 */
export function Hero() {
  // The header is sticky and therefore occupies layout flow above this section.
  // Left alone, its 64/80px would expose the body canvas as a pale band across
  // the top of the page. Pulling the hero up by exactly the header height and
  // padding the content back down by the same amount lets the hero surface run
  // behind the header while leaving content position unchanged. The inner
  // min-height already accounts for the header, so the section still resolves
  // to exactly one viewport.
  return (
    <section
      id="hero"
      aria-labelledby="hero-heading"
      className="relative -mt-16 bg-hero-surface pt-16 lg:-mt-20 lg:pt-20"
    >
      <Container>
        <div className="grid py-16 md:py-20 lg:min-h-[calc(100svh-5rem)] lg:grid-cols-12 lg:content-center lg:gap-x-6 lg:py-20">
          {/* 1 ------------------------------------------------------ eyebrow */}
          <div
            className="reveal @container lg:col-span-6 lg:row-start-1"
            style={{ "--reveal-delay": "0ms" } as React.CSSProperties}
          >
            <SectionLabel>{site.product}</SectionLabel>
          </div>

          {/* 2 ----------------------------------------------------- headline */}
          <div
            className="reveal @container mt-7 lg:col-span-6 lg:row-start-2"
            style={{ "--reveal-delay": "80ms" } as React.CSSProperties}
          >
            <h1 id="hero-heading" className="text-hero font-medium text-text">
              <span className="block">Adaptive Energy.</span>
              <span className="block">
                Reconfigured<span className="text-accent-ink">.</span>
              </span>
            </h1>
          </div>

          {/* 3 -------------------------------------------------- description */}
          <div
            className="reveal mt-8 lg:col-span-6 lg:row-start-3"
            style={{ "--reveal-delay": "160ms" } as React.CSSProperties}
          >
            <Prose size="lede">
              <p>
                An adaptive photovoltaic array reconfiguration platform designed to
                sense module-level operating conditions and dynamically modify array
                topology.
              </p>
            </Prose>
          </div>

          {/* 4 --------------------------------------------------------- CTAs */}
          <div
            className="reveal mt-10 flex flex-col gap-3 sm:flex-row sm:items-center lg:col-span-6 lg:row-start-5 lg:mt-10"
            style={{ "--reveal-delay": "320ms" } as React.CSSProperties}
          >
            <ButtonLink href="/#arc-6" size="lg">
              Explore ARC-6
            </ButtonLink>
            <ButtonLink href="/dashboard" variant="outline" size="lg">
              View Dashboard
            </ButtonLink>
          </div>

          {/* 5 ----------------------------------------------- product visual */}
          <div
            className="reveal mt-14 -ml-5 sm:-ml-6 md:-ml-8 lg:col-span-6 lg:col-start-7 lg:row-span-6 lg:row-start-1 lg:mt-0 lg:ml-0 lg:self-center -mr-5 sm:-mr-6 md:-mr-8 lg:-mr-10 xl:-mr-14"
            style={{ "--reveal-delay": "200ms" } as React.CSSProperties}
          >
            <Image
              src={heroVisual}
              alt="REVARQ ARC-6: six photovoltaic modules in a three-by-two arrangement on a steel support frame, with the ARC-6 controller and switching unit standing in front of the array."
              sizes="(min-width: 1024px) 52vw, 100vw"
              quality={90}
              priority
              className="hero-blend h-auto w-full"
            />
          </div>

          {/* 6 -------------------------------------------------- designation */}
          <div
            className="reveal mt-14 max-w-[34rem] lg:col-span-6 lg:row-start-4 lg:mt-12"
            style={{ "--reveal-delay": "240ms" } as React.CSSProperties}
          >
            <KeyValue items={[{ term: site.product, value: site.productDescription }]} />
          </div>

          {/* 7 -------------------------------------------------------- origin
              text-2 rather than text-3: on the warmer hero surface text-3
              measures 4.3:1 and would miss AA. */}
          <p
            className="reveal mt-10 font-mono text-label uppercase text-text-2 lg:col-span-6 lg:row-start-6 lg:mt-12"
            style={{ "--reveal-delay": "400ms" } as React.CSSProperties}
          >
            {site.origin}
          </p>
        </div>
      </Container>
    </section>
  );
}
