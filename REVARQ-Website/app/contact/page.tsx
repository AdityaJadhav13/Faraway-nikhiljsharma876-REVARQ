import type { Metadata } from "next";
import { PagePending } from "@/components/layout/PagePending";

export const metadata: Metadata = {
  title: "Contact",
  description:
    "REVARQ is open to conversations around photovoltaic research, engineering validation, technical mentorship and collaborative development.",
};

export default function ContactPage() {
  return (
    <PagePending
      index="06"
      label="Collaboration"
      title="Let's build what's next"
      summary="REVARQ is open to conversations around photovoltaic research, engineering validation, technical mentorship, pilot opportunities and collaborative development."
      phase="Phase 7 — awaiting contact address"
    />
  );
}
