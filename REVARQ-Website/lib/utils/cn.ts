/**
 * Minimal class-name joiner. Deliberately not `clsx` — this is eight lines and
 * saves a dependency.
 */
export type ClassValue = string | number | false | null | undefined;

export function cn(...values: ClassValue[]): string {
  return values.filter(Boolean).join(" ");
}
