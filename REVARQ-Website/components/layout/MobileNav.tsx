"use client";

import Link from "next/link";
import { useEffect, useRef } from "react";
import { primaryNav } from "@/data/navigation";
import { site } from "@/data/site";
import { useLockBodyScroll } from "@/lib/hooks/useLockBodyScroll";
import { ButtonLink } from "@/components/ui/Button";
import { Container } from "@/components/ui/Container";
import { Wordmark } from "./Wordmark";

/**
 * Full-surface mobile navigation. Not a shrunken desktop bar — the links are set
 * at display scale, one per line, with the product designation and origin line
 * carried through so the panel still reads as REVARQ rather than as a menu.
 *
 * Focus is trapped while open; Escape closes; body scroll is locked.
 */
export function MobileNav({ open, onClose }: { open: boolean; onClose: () => void }) {
  const panelRef = useRef<HTMLDivElement>(null);
  const closeRef = useRef<HTMLButtonElement>(null);

  useLockBodyScroll(open);

  useEffect(() => {
    if (!open) return;
    closeRef.current?.focus();

    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        onClose();
        return;
      }
      if (event.key !== "Tab") return;

      const focusable = panelRef.current?.querySelectorAll<HTMLElement>(
        'a[href], button:not([disabled])',
      );
      if (!focusable || focusable.length === 0) return;

      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      if (!first || !last) return;

      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    };

    document.addEventListener("keydown", onKeyDown);
    return () => document.removeEventListener("keydown", onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  return (
    <div
      ref={panelRef}
      role="dialog"
      aria-modal="true"
      aria-label="Site navigation"
      className="fixed inset-0 z-90 flex flex-col bg-canvas lg:hidden"
    >
      <Container className="flex h-16 shrink-0 items-center justify-between border-b border-hairline">
        <Wordmark />
        <button
          ref={closeRef}
          type="button"
          onClick={onClose}
          aria-label="Close navigation"
          className="-mr-2 inline-flex size-10 items-center justify-center text-text-2 transition-colors duration-[120ms] hover:text-text"
        >
          <svg viewBox="0 0 20 20" className="size-5" aria-hidden="true" fill="none">
            <path d="M5 5l10 10M15 5L5 15" stroke="currentColor" strokeWidth="1.5" />
          </svg>
        </button>
      </Container>

      <Container className="flex flex-1 flex-col overflow-y-auto py-10">
        <nav aria-label="Primary">
          <ul>
            {primaryNav.map((link) => (
              <li key={link.href} className="border-b border-hairline">
                <Link
                  href={link.href}
                  onClick={onClose}
                  className="block py-4 text-h3 font-medium text-text transition-colors duration-[120ms] hover:text-accent-ink"
                >
                  {link.label}
                </Link>
              </li>
            ))}
            <li className="border-b border-hairline">
              <Link
                href="/#contact"
                onClick={onClose}
                className="block py-4 text-h3 font-medium text-text transition-colors duration-[120ms] hover:text-accent-ink"
              >
                Contact
              </Link>
            </li>
          </ul>
        </nav>

        <ButtonLink
          href="/dashboard"
          size="lg"
          onClick={onClose}
          className="mt-10 w-full"
        >
          Explore Dashboard
        </ButtonLink>

        <div className="mt-auto pt-12">
          <p className="font-mono text-label uppercase text-text-3">{site.product}</p>
          <p className="mt-2 text-caption text-text-2">{site.productDescription}</p>
          <p className="mt-4 font-mono text-label uppercase text-text-3">{site.origin}</p>
        </div>
      </Container>
    </div>
  );
}
