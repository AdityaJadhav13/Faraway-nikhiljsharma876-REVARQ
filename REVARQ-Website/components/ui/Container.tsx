import type { ReactNode } from "react";
import { cn } from "@/lib/utils/cn";

/**
 * The page container. 1440px outer bound; gutters step 20 → 24 → 32 → 40 → 56,
 * yielding a 1328px content column at xl and above.
 */
export function Container({
  children,
  className,
}: {
  children: ReactNode;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "mx-auto w-full max-w-[90rem] px-5 sm:px-6 md:px-8 lg:px-10 xl:px-14",
        className,
      )}
    >
      {children}
    </div>
  );
}

/**
 * The 12-column grid. Collapses to 8 at md and 4 at mobile so column spans stay
 * arithmetically meaningful at every size rather than being re-guessed per
 * breakpoint.
 */
export function Grid({
  children,
  className,
}: {
  children: ReactNode;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "grid grid-cols-4 gap-x-5 md:grid-cols-8 md:gap-x-6 lg:grid-cols-12",
        className,
      )}
    >
      {children}
    </div>
  );
}
