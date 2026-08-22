import type { Metadata } from "next";
import { PagePending } from "@/components/layout/PagePending";

export const metadata: Metadata = {
  title: "Team",
  description:
    "The engineers building REVARQ, and the mentors and advisors guiding the work.",
};

export default function TeamPage() {
  return (
    <PagePending
      index="05"
      label="Team & Mentors"
      title="The people behind REVARQ"
      summary="Team profiles and the mentors and advisors who have guided the project. This page will be built from supplied information only — no credentials, affiliations or links will be generated."
      phase="Phase 7 — awaiting team and mentor details"
    />
  );
}
