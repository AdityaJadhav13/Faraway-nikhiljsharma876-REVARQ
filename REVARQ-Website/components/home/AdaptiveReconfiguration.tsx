import { Grid } from "@/components/ui/Container";
import { Prose } from "@/components/ui/Prose";
import { SectionShell } from "@/components/ui/SectionShell";
import { ReconfigurationDemo } from "./ReconfigurationDemo";

/**
 * Section 08 — Adaptive reconfiguration.
 *
 * Renders the same `TopologyDiagram` as Section 09; the only difference is that
 * a transition planner decides which topology and which conductor motion it
 * receives. No second renderer exists.
 */
export function AdaptiveReconfiguration() {
  return (
    <SectionShell
      id="adaptive-reconfiguration"
      index="08"
      surface="graphite"
      label="Adaptive reconfiguration"
      title={
        <>
          <span className="block">What if the wiring</span>
          <span className="block">could respond?</span>
        </>
      }
      lede={
        <>
          <p>
            ARC-6 investigates photovoltaic array topology as a controllable
            electrical variable.
          </p>
          <p className="mt-4 text-text-inv">
            The six modules remain physically unchanged. The permitted electrical
            interconnection can change.
          </p>
        </>
      }
    >
      <ReconfigurationDemo />

      <Grid className="mt-20">
        <div className="col-span-4 md:col-span-8 lg:col-span-5">
          <h3 className="text-h3 font-medium text-text-inv">Break-before-make</h3>
          <Prose onDark className="mt-5">
            <p>
              ARC-6&rsquo;s reconfiguration sequence is designed around a
              disconnected intermediate state: the existing configuration is
              removed before another permitted configuration is established.
            </p>
          </Prose>
        </div>
        <div className="col-span-4 md:col-span-8 lg:col-span-5 lg:col-start-7">
          <Prose onDark>
            <p>
              In the prototype control sequence there is no path from one
              operating topology directly to another. Every change passes through
              SAFE/OFF, where no operating conductors exist and the array output
              is isolated.
            </p>
            <p className="mt-5">
              This is a controlled disconnected state within the ARC-6
              architecture — a defined step in the switching sequence, not a fault
              condition and not a certified safety disconnect.
            </p>
          </Prose>
        </div>
      </Grid>
    </SectionShell>
  );
}
