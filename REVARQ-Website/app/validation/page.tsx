import type { Metadata } from "next";
import { PagePending } from "@/components/layout/PagePending";

export const metadata: Metadata = {
  title: "Validation",
  description:
    "Controlled prototype testing of ARC-6 — measurement methodology and experimental results.",
};

export default function ValidationPage() {
  return (
    <PagePending
      index="03"
      label="Validation"
      title="We measure before we claim"
      summary="Measurement methodology and experimental results from controlled prototype testing. This page will be built from real datasets only; until measurements are supplied it will state that validation is in progress rather than present illustrative figures."
      phase="Phase 6 — awaiting experimental data"
    />
  );
}
