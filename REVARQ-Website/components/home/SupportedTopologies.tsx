import { SectionShell } from "@/components/ui/SectionShell";
import { TopologyExplorer } from "./TopologyExplorer";

/**
 * Section 09 — Supported topologies.
 *
 * Built before sections 06–08 on purpose: the topology engine underneath it is
 * the foundation the reconfiguration animation and the dashboard's array view
 * both reuse, so it is worth proving correct before anything is animated.
 */
export function SupportedTopologies() {
  return (
    <SectionShell
      id="topologies"
      index="09"
      surface="graphite"
      label="Supported topologies"
      title={
        <>
          <span className="block">One array.</span>
          <span className="block">Multiple electrical configurations.</span>
        </>
      }
      lede={
        <>
          <p>
            ARC-6 is designed to investigate controlled reconfiguration between a
            defined set of permitted photovoltaic array topologies.
          </p>
          <p className="mt-4 text-text-inv">
            The six physical modules remain the same. Their electrical
            interconnection changes.
          </p>
        </>
      }
    >
      <TopologyExplorer />
    </SectionShell>
  );
}
