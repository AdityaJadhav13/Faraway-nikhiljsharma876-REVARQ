import { ButtonLink } from "@/components/ui/Button";
import { SectionShell } from "@/components/ui/SectionShell";

/**
 * Provisional route body used during phased build-out.
 *
 * These routes exist so that header, footer and hero navigation resolve rather
 * than 404 during review. Each states plainly what it will contain and which
 * phase delivers it — no placeholder marketing copy, no invented content.
 */
export function PagePending({
  index,
  label,
  title,
  summary,
  phase,
}: {
  index: string;
  label: string;
  title: string;
  summary: string;
  phase: string;
}) {
  return (
    <SectionShell id="pending" index={index} label={label} title={title} lede={summary}>
      <div className="border-t border-hairline pt-8">
        <p className="font-mono text-label uppercase text-accent-ink">
          In development — {phase}
        </p>
        <ButtonLink href="/" variant="outline" className="mt-8">
          Return to overview
        </ButtonLink>
      </div>
    </SectionShell>
  );
}
