import type { Metadata } from "next";
import { PagePending } from "@/components/layout/PagePending";

export const metadata: Metadata = {
  title: "ARC-6",
  description:
    "REVARQ ARC-6 is an experimental platform for module-level photovoltaic sensing and controlled array reconfiguration.",
};

export default function Arc6Page() {
  return (
    <PagePending
      index="02"
      label="REVARQ ARC-6"
      title="The experimental platform"
      summary="ARC-6 in engineering detail: the six-module prototype, its sensing and multiplexing architecture, the edge controller, the switching matrix, and the states the system is permitted to occupy."
      phase="Phase 9"
    />
  );
}
