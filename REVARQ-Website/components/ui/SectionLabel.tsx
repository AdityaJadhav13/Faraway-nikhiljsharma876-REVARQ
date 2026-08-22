import { cn } from "@/lib/utils/cn";

/**
 * Mono, uppercase, tracked, preceded by a short accent rule. The recurring
 * "this is an engineering document" marker.
 */
export function SectionLabel({
  children,
  onDark = false,
  className,
}: {
  children: React.ReactNode;
  onDark?: boolean;
  className?: string;
}) {
  return (
    <p
      className={cn(
        "flex items-center gap-3 font-mono text-label uppercase",
        onDark ? "text-text-inv-2" : "text-text-2",
        className,
      )}
    >
      <span
        aria-hidden="true"
        className={cn("h-px w-6 shrink-0", onDark ? "bg-accent" : "bg-accent-ink")}
      />
      {children}
    </p>
  );
}
