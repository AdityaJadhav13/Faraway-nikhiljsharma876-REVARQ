import Link from "next/link";
import { footerNav } from "@/data/navigation";
import { site } from "@/data/site";
import { Container, Grid } from "@/components/ui/Container";
import { Wordmark } from "./Wordmark";

/**
 * Footer foundation. Deepest surface on the site.
 *
 * No social links are rendered — none have been supplied, and inventing them is
 * out of the question. The copyright year is computed at render time rather than
 * written into the markup.
 */
export function Footer() {
  const year = new Date().getFullYear();

  return (
    <footer className="on-dark bg-ink text-text-inv">
      <Container className="py-20 lg:py-24">
        <Grid className="gap-y-14">
          <div className="col-span-4 md:col-span-8 lg:col-span-5">
            <Wordmark onDark />
            <p className="mt-4 text-lede text-text-inv">{site.tagline}</p>
            <p className="mt-8 max-w-[46ch] text-caption text-text-inv-2">
              An engineering initiative developing adaptive photovoltaic system
              architectures.
            </p>
          </div>

          <div className="col-span-4 md:col-span-8 lg:col-span-6 lg:col-start-7">
            {/* A plain grid, not the page <Grid>: that component owns its column
                count, and overriding it via className leaves two equal-specificity
                `grid-cols-*` rules to be resolved by stylesheet order. */}
            <div className="grid grid-cols-2 gap-x-6 gap-y-10 sm:grid-cols-3">
              {footerNav.map((group) => (
                <nav key={group.title} aria-label={group.title}>
                  <p className="font-mono text-label uppercase text-text-inv-2">
                    {group.title}
                  </p>
                  <ul className="mt-5 space-y-3">
                    {group.links.map((link) => (
                      <li key={`${group.title}-${link.href}`}>
                        <Link
                          href={link.href}
                          className="text-caption text-text-inv transition-colors duration-[120ms] hover:text-accent"
                        >
                          {link.label}
                        </Link>
                      </li>
                    ))}
                  </ul>
                </nav>
              ))}
            </div>
          </div>
        </Grid>

        <div className="mt-20 border-t border-hairline-inv pt-8">
          <Grid className="gap-y-6">
            <div className="col-span-4 md:col-span-5 lg:col-span-6">
              <p className="font-mono text-label uppercase text-text-inv">
                {site.product}
              </p>
              <p className="mt-2 text-caption text-text-inv-2">
                {site.productDescription}
              </p>
            </div>
            <div className="col-span-4 md:col-span-3 lg:col-span-6 lg:justify-self-end lg:text-right">
              <p className="font-mono text-label uppercase text-text-inv-2">
                {site.origin}
              </p>
              <p className="mt-2 text-caption text-text-inv-2">
                © {year} {site.name}. All rights reserved.
              </p>
            </div>
          </Grid>
        </div>
      </Container>
    </footer>
  );
}
