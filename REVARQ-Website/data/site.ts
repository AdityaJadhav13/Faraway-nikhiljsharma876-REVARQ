/**
 * Canonical identity strings. Nothing here is invented — every value is drawn
 * from the approved brand brief.
 */
export const site = {
  name: "REVARQ",
  tagline: "Adaptive Energy. Reconfigured.",
  product: "REVARQ ARC-6",
  productDescription: "Adaptive Photovoltaic Array Reconfiguration System",
  origin: "Engineered in India",
  description:
    "REVARQ develops adaptive photovoltaic system architectures. Explore ARC-6, an experimental platform for module-level sensing and controlled PV array reconfiguration.",
  /** The intended production domain, once registered. NOT used directly for
   *  metadataBase — see `resolveSiteUrl()` in app/layout.tsx, which prefers the
   *  actual deployment URL so canonicals and Open Graph never point at a host
   *  the site is not being served from. */
  intendedDomain: "https://revarq.in",
  /** TODO(asset): replace with the real address before launch.
   *  Guarded by `isPending` — never render this value without checking. */
  email: "[CONTACT EMAIL]",
} as const;

/**
 * True for any value still carrying a bracketed placeholder token, e.g.
 * "[CONTACT EMAIL]" or "[MENTOR NAME]".
 *
 * Components must branch on this and render a neutral unavailable state rather
 * than the token itself. A bracketed placeholder is a note to us; it must never
 * reach a visitor dressed as finished copy.
 */
export function isPending(value: string | undefined | null): boolean {
  return !value || /^\s*\[[^\]]+\]\s*$/.test(value);
}
