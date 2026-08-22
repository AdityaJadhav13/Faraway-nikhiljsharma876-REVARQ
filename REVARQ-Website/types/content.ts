/**
 * Content-shaped types. Populated from `data/`, never from hardware.
 */

export interface NavLink {
  label: string;
  href: string;
  /** External links open in a new tab and announce that they do so. */
  external?: boolean;
}

export interface NavGroup {
  title: string;
  links: NavLink[];
}

export interface Person {
  id: string;
  name: string;
  role: string;
  discipline: string;
  bio?: string;
  /** Undefined renders an initials monogram — never a stock photograph. */
  image?: string;
  links?: { linkedin?: string; email?: string; portfolio?: string };
  lead?: boolean;
}

export interface Mentor extends Omit<Person, "role" | "lead"> {
  designation: string;
  organization: string;
  mentorshipArea: string;
}
