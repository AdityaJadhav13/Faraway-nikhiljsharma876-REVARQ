import type { Metadata } from "next";
import { PagePending } from "@/components/layout/PagePending";

export const metadata: Metadata = {
  title: "About",
  description:
    "REVARQ is an engineering initiative focused on adaptive energy systems and intelligent photovoltaic architecture.",
};

export default function AboutPage() {
  return (
    <PagePending
      index="04"
      label="About REVARQ"
      title="What if photovoltaic systems could adapt electrically to the conditions they experience?"
      summary="The origin of the work, the engineering principles behind it, and the distinction between what REVARQ has built and where it intends to go."
      phase="Phase 7"
    />
  );
}
