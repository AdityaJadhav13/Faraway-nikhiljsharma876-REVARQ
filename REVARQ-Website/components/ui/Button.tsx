import Link from "next/link";
import type { ComponentPropsWithoutRef, ReactNode } from "react";
import { cn } from "@/lib/utils/cn";

type Variant = "solid" | "outline" | "ghost";
type Tone = "dark" | "accent" | "inverse";
type Size = "md" | "lg";

const base =
  "inline-flex items-center justify-center gap-2 whitespace-nowrap font-medium " +
  "transition-colors duration-[120ms] ease-[cubic-bezier(0.22,1,0.36,1)] " +
  "disabled:pointer-events-none disabled:opacity-45";

const sizes: Record<Size, string> = {
  md: "h-10 px-4 text-caption",
  lg: "h-12 px-6 text-[0.9375rem]",
};

/**
 * Hover is a background/border shift only. No lift, no scale, no glow, no
 * shadow — those read as SaaS, and this is an instrument panel.
 */
const styles: Record<Variant, Record<Tone, string>> = {
  solid: {
    dark: "bg-graphite text-text-inv hover:bg-ink",
    accent: "bg-accent text-graphite hover:bg-accent-ink hover:text-text-inv",
    inverse: "bg-canvas text-graphite hover:bg-tint",
  },
  outline: {
    dark: "border border-line text-text hover:border-line-strong hover:bg-accent-wash",
    accent: "border border-accent-ink text-accent-ink hover:bg-accent-wash",
    inverse: "border border-line-inv text-text-inv hover:border-canvas hover:bg-white/5",
  },
  ghost: {
    dark: "text-text-2 hover:text-text hover:bg-accent-wash",
    accent: "text-accent-ink hover:bg-accent-wash",
    inverse: "text-text-inv-2 hover:text-text-inv hover:bg-white/5",
  },
};

interface ButtonBaseProps {
  variant?: Variant;
  tone?: Tone;
  size?: Size;
  className?: string;
  children: ReactNode;
}

export function Button({
  variant = "solid",
  tone = "dark",
  size = "md",
  className,
  children,
  ...rest
}: ButtonBaseProps & ComponentPropsWithoutRef<"button">) {
  return (
    <button
      className={cn(base, sizes[size], styles[variant][tone], className)}
      {...rest}
    >
      {children}
    </button>
  );
}

export function ButtonLink({
  href,
  variant = "solid",
  tone = "dark",
  size = "md",
  className,
  children,
  ...rest
}: ButtonBaseProps & { href: string } & Omit<
    ComponentPropsWithoutRef<typeof Link>,
    "href" | "className" | "children"
  >) {
  return (
    <Link
      href={href}
      className={cn(base, sizes[size], styles[variant][tone], className)}
      {...rest}
    >
      {children}
    </Link>
  );
}
