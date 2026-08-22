"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useCallback, useEffect, useState } from "react";
import { primaryNav } from "@/data/navigation";
import { useScrolled } from "@/lib/hooks/useScrolled";
import { ButtonLink } from "@/components/ui/Button";
import { Container } from "@/components/ui/Container";
import { cn } from "@/lib/utils/cn";
import { MobileNav } from "./MobileNav";
import { Wordmark } from "./Wordmark";

/**
 * Sticky header. Transparent over the hero, then resolves to a solid canvas
 * ground with a hairline rule once scrolled — a state change, not a blur
 * effect, which keeps the bar reading as a printed rule rather than as glass.
 */
export function Nav() {
  const scrolled = useScrolled();
  const [menuOpen, setMenuOpen] = useState(false);
  const pathname = usePathname();

  const closeMenu = useCallback(() => setMenuOpen(false), []);

  // Route changes must not leave the panel open.
  useEffect(() => setMenuOpen(false), [pathname]);

  return (
    <>
      <header
        className={cn(
          "sticky top-0 z-80 transition-colors duration-200 ease-[cubic-bezier(0.22,1,0.36,1)]",
          scrolled ? "border-b border-hairline bg-canvas" : "border-b border-transparent",
        )}
      >
        <Container className="flex h-16 items-center justify-between gap-6 lg:h-20">
          <Link
            href="/"
            aria-label="REVARQ — home"
            className="shrink-0 transition-opacity duration-[120ms] hover:opacity-70"
          >
            <Wordmark />
          </Link>

          {/* Section links, not routes. No active state: these are anchors on
              one page, and a scroll-spy would add client work the brief does not
              ask for. The underline is a per-link hover affordance, never a
              travelling indicator. */}
          <nav aria-label="Primary" className="hidden lg:block">
            <ul className="flex items-center gap-6 xl:gap-8">
              {primaryNav.map((link) => (
                <li key={link.href}>
                  <Link
                    href={link.href}
                    className="group relative py-1 text-caption text-text-2 transition-colors duration-[120ms] hover:text-text focus-visible:text-text"
                  >
                    {link.label}
                    <span
                      aria-hidden="true"
                      className="absolute -bottom-0.5 left-0 h-px w-full origin-left scale-x-0 bg-accent-ink transition-transform duration-200 ease-[cubic-bezier(0.22,1,0.36,1)] group-hover:scale-x-100 group-focus-visible:scale-x-100"
                    />
                  </Link>
                </li>
              ))}
            </ul>
          </nav>

          <div className="flex shrink-0 items-center gap-2">
            {/* Wrapped rather than given `hidden lg:inline-flex` directly:
                Button carries `inline-flex` in its base classes, and two display
                utilities of equal specificity resolve by stylesheet order, not
                by class order — the button would stay visible at every width. */}
            <div className="hidden items-center gap-2 lg:flex">
              <Link
                href="/#contact"
                className="px-2 text-caption text-text-2 transition-colors duration-[120ms] hover:text-text"
              >
                Contact
              </Link>
              <ButtonLink href="/dashboard">Explore Dashboard</ButtonLink>
            </div>

            <button
              type="button"
              onClick={() => setMenuOpen(true)}
              aria-label="Open navigation"
              aria-expanded={menuOpen}
              className="-mr-2 inline-flex size-10 items-center justify-center text-text transition-colors duration-[120ms] hover:text-accent-ink lg:hidden"
            >
              <svg viewBox="0 0 20 20" className="size-5" aria-hidden="true" fill="none">
                <path d="M2 6h16M2 14h16" stroke="currentColor" strokeWidth="1.5" />
              </svg>
            </button>
          </div>
        </Container>
      </header>

      <MobileNav open={menuOpen} onClose={closeMenu} />
    </>
  );
}
