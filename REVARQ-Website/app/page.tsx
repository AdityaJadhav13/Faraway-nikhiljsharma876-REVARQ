import { CoreStatement } from "@/components/home/CoreStatement";
import { DynamicConditions } from "@/components/home/DynamicConditions";
import { AdaptiveReconfiguration } from "@/components/home/AdaptiveReconfiguration";
import { ControlPrinciple } from "@/components/home/ControlPrinciple";
import { Hero } from "@/components/home/Hero";
import { ModuleSensing } from "@/components/home/ModuleSensing";
import { PendingSection } from "@/components/home/PendingSection";
import { Problem } from "@/components/home/Problem";
import { ProductIntro } from "@/components/home/ProductIntro";
import { SupportedTopologies } from "@/components/home/SupportedTopologies";

/**
 * The REVARQ homepage.
 *
 * The public site is ONE continuous scrolling story. Technology, ARC-6,
 * Validation, About, Team, Mentors and Contact are sections here, not separate
 * destinations — navigation scrolls rather than routes. `/dashboard` is the sole
 * exception: it is an operational interface and stays a separate route.
 *
 * This file only composes. Every section is its own component under
 * components/home/ — one experience, not one unmaintainable component.
 *
 * `PendingSection` entries are scaffolding: real anchor targets carrying the
 * approved surface rhythm, each replaced by its component as the phases land.
 */
export default function HomePage() {
  return (
    <>
      <Hero />
      <CoreStatement />
      <Problem />
      <DynamicConditions />
      <ProductIntro />

      <ModuleSensing />
      <ControlPrinciple />
      <AdaptiveReconfiguration />
      <SupportedTopologies />
      <PendingSection
        id="technology"
        index="10"
        label="System architecture"
        title="From module sensing to array output"
        phase="Phase 5"
      />
      <PendingSection
        id="hardware"
        index="11"
        label="Hardware"
        title="Built to test the idea in hardware"
        phase="Phase 5 — awaiting prototype photography"
        surface="tint"
      />
      <PendingSection
        id="dashboard-preview"
        index="12"
        label="Software"
        title="See what the array sees"
        phase="Phase 5"
        surface="graphite"
      />
      <PendingSection
        id="controlled-switching"
        index="13"
        label="Controlled switching"
        title="Reconfiguration must be controlled"
        phase="Phase 4"
      />
      <PendingSection
        id="validation"
        index="14"
        label="Validation"
        title="We measure before we claim"
        phase="Phase 6 — awaiting experimental data"
        surface="paper"
      />
      <PendingSection
        id="applications"
        index="15"
        label="Applications"
        title="Where adaptive PV architecture could matter"
        phase="Phase 6"
      />
      <PendingSection
        id="roadmap"
        index="16"
        label="Roadmap"
        title="ARC-6 is the beginning"
        phase="Phase 6"
      />
      <PendingSection
        id="about"
        index="17"
        label="About REVARQ"
        title="What if photovoltaic systems could adapt to the conditions they experience?"
        phase="Phase 7"
      />
      <PendingSection
        id="principles"
        index="18"
        label="How we build"
        title="Measure first. Adapt deliberately. Validate physically."
        phase="Phase 7"
      />
      <PendingSection
        id="team"
        index="19"
        label="Team"
        title="The engineers building REVARQ"
        phase="Phase 7 — awaiting team details"
        surface="tint"
      />
      <PendingSection
        id="mentors"
        index="20"
        label="Mentors & advisors"
        title="Guided by experience"
        phase="Phase 7 — awaiting mentor details"
        surface="tint"
      />
      <PendingSection
        id="contact"
        index="21"
        label="Collaboration"
        title="Let's build what's next"
        phase="Phase 7 — awaiting contact address"
        surface="ink"
      />
    </>
  );
}
