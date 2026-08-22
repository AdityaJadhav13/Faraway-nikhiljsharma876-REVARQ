import { cn } from "@/lib/utils/cn";

/**
 * A deliberate, honest stand-in for a photographic or rendered asset that has
 * not been supplied yet.
 *
 * It is drawn as an engineering drawing plate — registration ticks at the
 * corners, a hairline frame, a mono caption — so that a missing asset reads as
 * "awaiting the part" rather than as a broken image. It never invents product
 * hardware, and it never contains imagery of any kind.
 *
 * Replaced 1:1 by `next/image` when the real asset arrives.
 */
export function AssetPlaceholder({
  figure,
  title,
  note = "Asset pending",
  className,
}: {
  /** e.g. "FIG. 01" */
  figure?: string;
  title: string;
  note?: string;
  /** Carries the aspect ratio, so it can vary by breakpoint. */
  className?: string;
}) {
  return (
    <div
      role="img"
      aria-label={`${title} — ${note}. Placeholder for an asset that has not been supplied.`}
      className={cn(
        "relative aspect-4/3 w-full border border-hairline bg-tint",
        "flex items-center justify-center",
        className,
      )}
    >
      {/* Corner registration ticks */}
      {(
        [
          "left-0 top-0 border-l border-t",
          "right-0 top-0 border-r border-t",
          "left-0 bottom-0 border-l border-b",
          "right-0 bottom-0 border-r border-b",
        ] as const
      ).map((pos) => (
        <span
          key={pos}
          aria-hidden="true"
          className={cn("absolute size-4 border-line-strong", pos)}
        />
      ))}

      <div className="px-6 text-center">
        {figure && (
          <p className="font-mono text-label uppercase text-text-3">{figure}</p>
        )}
        <p
          className={cn(
            "font-mono text-label uppercase text-text-2",
            figure && "mt-3",
          )}
        >
          {title}
        </p>
        <p className="mt-2 font-mono text-label uppercase text-accent-ink">{note}</p>
      </div>

      {/* Measurement rule along the lower edge — reinforces the drawing-sheet
          reading without adding decoration. */}
      <svg
        aria-hidden="true"
        className="absolute inset-x-8 bottom-4 h-2 text-line"
        preserveAspectRatio="none"
        viewBox="0 0 100 8"
      >
        <line x1="0" y1="8" x2="100" y2="8" stroke="currentColor" strokeWidth="0.5" />
        {Array.from({ length: 21 }, (_, i) => (
          <line
            key={i}
            x1={i * 5}
            y1={i % 5 === 0 ? 2 : 5}
            x2={i * 5}
            y2="8"
            stroke="currentColor"
            strokeWidth="0.5"
          />
        ))}
      </svg>
    </div>
  );
}
