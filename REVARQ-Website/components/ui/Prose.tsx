import type { ReactNode } from "react";
import { cn } from "@/lib/utils/cn";

/**
 * Measure constraint, enforced in one place. 62ch ≈ 640px at body size — the
 * upper bound from the brief. Nothing in the site sets its own prose width.
 */
export function Prose({
  children,
  size = "body",
  onDark = false,
  className,
}: {
  children: ReactNode;
  size?: "body" | "lede";
  onDark?: boolean;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "max-w-[62ch]",
        size === "lede" ? "text-lede" : "text-body",
        onDark ? "text-text-inv-2" : "text-text-2",
        className,
      )}
    >
      {children}
    </div>
  );
}
