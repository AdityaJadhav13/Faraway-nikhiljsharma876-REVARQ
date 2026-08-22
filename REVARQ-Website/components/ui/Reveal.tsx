"use client";

import type { ReactNode } from "react";
import { useReveal } from "@/lib/hooks/useReveal";
import { cn } from "@/lib/utils/cn";

/**
 * Entrance wrapper for below-the-fold content.
 *
 * Children are passed in from server components and stay server-rendered — only
 * the observer is client-side. The markup is present and complete in the HTML
 * whether or not this ever runs.
 *
 * Three independent safeguards mean content is never trapped behind motion:
 *   · the hidden state lives inside `prefers-reduced-motion: no-preference`
 *   · a <noscript> rule in the root layout forces the final state
 *   · no IntersectionObserver support reveals immediately
 */
export function Reveal({
  children,
  delay = 0,
  className,
}: {
  children: ReactNode;
  /** Stagger in milliseconds. Keep under ~400ms total across a group. */
  delay?: number;
  className?: string;
}) {
  const { ref, revealed } = useReveal<HTMLDivElement>();

  return (
    <div
      ref={ref}
      data-reveal=""
      data-revealed={revealed ? "" : undefined}
      style={delay ? ({ "--reveal-delay": `${delay}ms` } as React.CSSProperties) : undefined}
      className={cn(className)}
    >
      {children}
    </div>
  );
}
