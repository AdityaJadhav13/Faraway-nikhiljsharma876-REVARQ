import type { NavGroup, NavLink } from "@/types/content";

/**
 * The public site is one continuous scrolling story, so primary navigation
 * targets homepage sections rather than separate routes. Hrefs are written as
 * `/#id` (not bare `#id`) so they also resolve from /dashboard and the
 * provisional deep routes.
 *
 * `/dashboard` is deliberately absent from this list: it is an operational
 * interface, not part of the narrative, and stays a separate route.
 */
export const primaryNav: NavLink[] = [
  { label: "Technology", href: "/#technology" },
  { label: "ARC-6", href: "/#arc-6" },
  { label: "Validation", href: "/#validation" },
  { label: "About", href: "/#about" },
  { label: "Team", href: "/#team" },
  { label: "Mentors", href: "/#mentors" },
];

export const footerNav: NavGroup[] = [
  {
    title: "Technology",
    links: [
      { label: "ARC-6", href: "/#arc-6" },
      { label: "How it works", href: "/#how-it-works" },
      { label: "Architecture", href: "/#technology" },
      { label: "Validation", href: "/#validation" },
    ],
  },
  {
    title: "REVARQ",
    links: [
      { label: "About", href: "/#about" },
      { label: "Roadmap", href: "/#roadmap" },
      { label: "Team", href: "/#team" },
      { label: "Mentors", href: "/#mentors" },
    ],
  },
  {
    title: "Engineering",
    links: [
      { label: "Dashboard", href: "/dashboard" },
      { label: "Contact", href: "/#contact" },
    ],
  },
];
