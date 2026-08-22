import type { Metadata } from "next";
import { PagePending } from "@/components/layout/PagePending";

export const metadata: Metadata = {
  title: "Technology",
  description:
    "How adaptive photovoltaic array reconfiguration works: module-level sensing, controlled switching and topology as a control variable.",
};

export default function TechnologyPage() {
  return (
    <PagePending
      index="01"
      label="Technology"
      title="Adaptive photovoltaic array reconfiguration"
      summary="The detailed technical account — module-level sensing, the sense–analyze–decide–reconfigure–verify control loop, supported topologies, and the switching model that governs transitions between them."
      phase="Phase 9"
    />
  );
}
