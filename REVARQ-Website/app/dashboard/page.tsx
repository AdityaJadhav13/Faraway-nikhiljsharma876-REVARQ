import { PagePending } from "@/components/layout/PagePending";

export default function DashboardPage() {
  return (
    <PagePending
      index="07"
      label="Engineering interface"
      title="ARC-6 dashboard"
      summary="Live module-level telemetry, array output measurement, topology control and diagnostics for the ARC-6 prototype. Built against an abstracted ESP32 transport so the hardware endpoint can change without touching the interface."
      phase="Phase 8 — awaiting the ARC-6 firmware API contract"
    />
  );
}
