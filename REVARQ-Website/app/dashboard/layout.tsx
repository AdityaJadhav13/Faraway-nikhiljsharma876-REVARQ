import type { Metadata } from "next";

/**
 * The dashboard is an instrument, not content. It is excluded from search
 * indexing, and it is where the client boundary for ESP32 communication will
 * begin in Phase 8. No marketing component may import from this subtree.
 */
export const metadata: Metadata = {
  title: "ARC-6 Dashboard",
  robots: { index: false, follow: false },
};

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  return children;
}
