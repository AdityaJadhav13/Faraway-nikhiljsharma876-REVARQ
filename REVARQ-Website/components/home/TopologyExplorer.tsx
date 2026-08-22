"use client";

import { useRef, useState } from "react";
import { TopologyDiagram } from "@/components/technical/TopologyDiagram";
import { TOPOLOGIES, TOPOLOGY_ORDER } from "@/data/topologies";
import {
  getParallelCount,
  getSeriesCount,
  getStringLabels,
  isOperating,
  type TopologyId,
} from "@/types/topology";
import { cn } from "@/lib/utils/cn";

/**
 * Selector plus diagram for the permitted ARC-6 topologies.
 *
 * The modules never move between selections — only the conductors change. That
 * is the entire point of the section, and it is guaranteed by the geometry
 * engine rather than by careful drawing.
 *
 * Phase 3 keeps the transition to a short conductor cross-fade. The
 * break-before-make sequence belongs to Phase 4 and will drive this same
 * component through SAFE/OFF between any two operating topologies.
 *
 * ARIA tabs pattern with roving tabindex and arrow-key navigation.
 */
export function TopologyExplorer() {
  const [selected, setSelected] = useState<TopologyId>("P6");
  const tabsRef = useRef<(HTMLButtonElement | null)[]>([]);
  const def = TOPOLOGIES[selected];
  const operating = isOperating(def);

  const onKeyDown = (event: React.KeyboardEvent, index: number) => {
    const last = TOPOLOGY_ORDER.length - 1;
    let next: number | null = null;
    if (event.key === "ArrowRight" || event.key === "ArrowDown") next = index === last ? 0 : index + 1;
    if (event.key === "ArrowLeft" || event.key === "ArrowUp") next = index === 0 ? last : index - 1;
    if (event.key === "Home") next = 0;
    if (event.key === "End") next = last;
    if (next === null) return;
    event.preventDefault();
    const id = TOPOLOGY_ORDER[next];
    if (!id) return;
    setSelected(id);
    tabsRef.current[next]?.focus();
  };

  return (
    <div>
      {/* ---------------------------------------------------------- selector */}
      <div
        role="tablist"
        aria-label="Array topology"
        className="flex flex-wrap gap-2 border-b border-line-inv pb-6"
      >
        {TOPOLOGY_ORDER.map((id, i) => {
          const t = TOPOLOGIES[id];
          const active = id === selected;
          return (
            <button
              key={id}
              ref={(el) => {
                tabsRef.current[i] = el;
              }}
              role="tab"
              id={`topo-tab-${id}`}
              aria-selected={active}
              aria-controls="topo-panel"
              tabIndex={active ? 0 : -1}
              onClick={() => setSelected(id)}
              onKeyDown={(e) => onKeyDown(e, i)}
              className={cn(
                "inline-flex h-11 items-center px-5 font-mono text-label uppercase transition-colors duration-[150ms]",
                active
                  ? "bg-accent text-graphite"
                  : "border border-line-inv text-text-inv-2 hover:border-canvas hover:text-text-inv",
              )}
            >
              {t.label}
            </button>
          );
        })}
      </div>

      {/* ------------------------------------------------------------- panel */}
      <div
        role="tabpanel"
        id="topo-panel"
        aria-labelledby={`topo-tab-${selected}`}
        tabIndex={0}
        className="mt-10 grid grid-cols-4 gap-x-5 gap-y-10 md:grid-cols-8 md:gap-x-6 lg:grid-cols-12"
      >
        <div className="col-span-4 md:col-span-8 lg:col-span-8">
          <TopologyDiagram
            topology={selected}
            variant="full"
            tone="dark"
            className="hidden h-auto w-full md:block"
          />
          <TopologyDiagram
            topology={selected}
            variant="compact"
            tone="dark"
            className="h-auto w-full md:hidden"
          />
        </div>

        {/* Explanation, in words rather than notation */}
        <div className="col-span-4 md:col-span-8 lg:col-span-3 lg:col-start-10">
          <p className="font-mono text-label uppercase text-text-inv-2">Configuration</p>
          <p className="mt-4 text-h3 font-medium text-text-inv">{def.label}</p>
          <p className="mt-3 text-caption text-text-inv-2">{def.summary}</p>

          <dl className="mt-8 border-t border-line-inv">
            {operating ? (
              <>
                <Row term="Modules in series" value={String(getSeriesCount(def))} />
                <Row term="Parallel strings" value={String(getParallelCount(def))} />
                <Row term="Modules used" value="6" />
              </>
            ) : (
              <>
                <Row term="Operating topology" value="None" />
                <Row term="Array output" value="Isolated" />
                <Row term="Output contacts" value="Open" />
              </>
            )}
          </dl>

          {operating && (
            <div className="mt-8">
              <p className="font-mono text-label uppercase text-text-inv-2">
                {getParallelCount(def) === 1 ? "String" : "Strings"}
              </p>
              <ul className="mt-3 space-y-2">
                {getStringLabels(def).map((s) => (
                  <li key={s} className="font-mono text-caption text-text-inv">
                    {s}
                  </li>
                ))}
              </ul>
            </div>
          )}

          <p className="mt-8 text-caption text-text-inv-2">{def.description}</p>
        </div>
      </div>
    </div>
  );
}

function Row({ term, value }: { term: string; value: string }) {
  return (
    <div className="flex items-baseline justify-between gap-4 border-b border-hairline-inv py-3">
      <dt className="font-mono text-label uppercase text-text-inv-2">{term}</dt>
      <dd className="text-caption text-text-inv">{value}</dd>
    </div>
  );
}
