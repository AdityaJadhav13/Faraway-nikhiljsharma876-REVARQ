import { cn } from "@/lib/utils/cn";

/**
 * Typographic wordmark, standing in until the REVARQ logo SVG is supplied.
 *
 * It is set in Geist Sans rather than drawn, so it is honest about being
 * provisional — no invented mark, no invented lockup. When `brand/logo-wordmark.svg`
 * arrives this component is the single place that changes.
 */
export function Wordmark({
  onDark = false,
  className,
}: {
  onDark?: boolean;
  className?: string;
}) {
  return (
    <span
      className={cn(
        "font-sans text-[1.0625rem] font-semibold tracking-[0.14em] uppercase",
        onDark ? "text-text-inv" : "text-text",
        className,
      )}
    >
      REVARQ
    </span>
  );
}
