import { cn } from "@/lib/utils/cn";

export interface KeyValueItem {
  term: string;
  value: string;
}

/**
 * Mono definition list for designation and specification blocks. A hairline
 * above, terms in tracked mono, values in sans. Used by the Hero product
 * designation and later by the ARC-6 specification sections.
 */
export function KeyValue({
  items,
  onDark = false,
  className,
}: {
  items: KeyValueItem[];
  onDark?: boolean;
  className?: string;
}) {
  return (
    <dl
      className={cn(
        "border-t",
        onDark ? "border-hairline-inv" : "border-hairline",
        className,
      )}
    >
      {items.map((item) => (
        <div
          key={item.term}
          className={cn(
            "flex flex-col gap-1 border-b py-3 sm:flex-row sm:items-baseline sm:gap-6",
            onDark ? "border-hairline-inv" : "border-hairline",
          )}
        >
          <dt
            className={cn(
              "shrink-0 font-mono text-label uppercase sm:w-40",
              // text-2, not text-3: text-3 measures 4.3:1 on the warm hero
              // surface and would miss AA. On canvas both pass; one value keeps
              // the primitive surface-agnostic.
              onDark ? "text-text-inv-2" : "text-text-2",
            )}
          >
            {item.term}
          </dt>
          <dd className={cn("text-caption", onDark ? "text-text-inv" : "text-text")}>
            {item.value}
          </dd>
        </div>
      ))}
    </dl>
  );
}
