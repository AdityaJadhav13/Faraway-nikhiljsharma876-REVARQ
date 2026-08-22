/**
 * Verifies the break-before-make invariant.
 *   node --import ./scripts/alias-hook.mjs scripts/verify-transition.mts
 */
import {
  planTransition,
  isLegalSequence,
  isOperatingTopology,
  buildDemoSequence,
} from "../lib/topology/transition.ts";
import type { TopologyId } from "../types/topology.ts";

let failures = 0;
const check = (name: string, cond: boolean, detail = "") => {
  if (cond) console.log(`  PASS  ${name}`);
  else { failures++; console.log(`  FAIL  ${name}${detail ? "  — " + detail : ""}`); }
};

const ALL: TopologyId[] = ["P6", "S2P3", "S3P2", "SAFE_OFF"];
const OPERATING: TopologyId[] = ["P6", "S2P3", "S3P2"];
const shown = (from: TopologyId, to: TopologyId) =>
  planTransition(from, to).map((s) => s.displayTopology);

console.log("\nEVERY OPERATING PAIR PASSES THROUGH SAFE_OFF");
for (const a of OPERATING) {
  for (const b of OPERATING) {
    if (a === b) continue;
    const seq = shown(a, b);
    check(`${a} → ${b} contains SAFE_OFF`, seq.includes("SAFE_OFF"), seq.join(" → "));
  }
}

console.log("\nNO DIRECT OPERATING → OPERATING STEP EXISTS, FOR ANY PAIR");
{
  let direct: string | null = null;
  for (const a of ALL) {
    for (const b of ALL) {
      const steps = planTransition(a, b);
      if (!isLegalSequence(steps)) direct = `${a} → ${b}`;
      // Exhaustive: inspect every adjacent pair of displayed topologies.
      const seq = [a, ...steps.map((s) => s.displayTopology)];
      for (let i = 1; i < seq.length; i++) {
        const x = seq[i - 1]!, y = seq[i]!;
        if (x !== y && isOperatingTopology(x) && isOperatingTopology(y)) {
          direct = `${a} → ${b}: ${x} → ${y}`;
        }
      }
    }
  }
  check("no plan produces a direct operating-to-operating change", direct === null, direct ?? "");
}

console.log("\nSAME TOPOLOGY DOES NOT RECONFIGURE");
for (const t of ALL) {
  check(`${t} → ${t} produces no steps`, planTransition(t, t).length === 0);
}

console.log("\nISOLATION TRANSITIONS ARE ALLOWED AND DIRECT");
for (const t of OPERATING) {
  const out = planTransition(t, "SAFE_OFF");
  const back = planTransition("SAFE_OFF", t);
  check(`${t} → SAFE_OFF allowed`, out.length > 0 && out[out.length - 1]!.displayTopology === "SAFE_OFF");
  check(`${t} → SAFE_OFF breaks before it settles`, out[0]!.phase === "BREAKING");
  check(`SAFE_OFF → ${t} allowed`, back.length > 0 && back[back.length - 1]!.displayTopology === t);
  check(`SAFE_OFF → ${t} configures before it verifies`,
    back[0]!.phase === "CONFIGURING" && back[1]!.phase === "VERIFYING");
}

console.log("\nPHASE / TOPOLOGY SEPARATION");
for (const a of OPERATING) {
  for (const b of OPERATING) {
    if (a === b) continue;
    const steps = planTransition(a, b);
    const brk = steps.find((s) => s.phase === "BREAKING")!;
    const cfg = steps.find((s) => s.phase === "CONFIGURING")!;
    const safe = steps.find((s) => s.phase === "SAFE")!;
    check(`${a} → ${b}: BREAKING still displays the OLD topology`, brk.displayTopology === a);
    check(`${a} → ${b}: SAFE displays SAFE_OFF with no operating conductors`, safe.displayTopology === "SAFE_OFF");
    check(`${a} → ${b}: CONFIGURING displays the NEW topology`, cfg.displayTopology === b);
    check(`${a} → ${b}: breaking precedes configuring`,
      steps.indexOf(brk) < steps.indexOf(safe) && steps.indexOf(safe) < steps.indexOf(cfg));
  }
}

console.log("\nNO STEP DRAWS TWO TOPOLOGIES AT ONCE");
{
  let ok = true;
  for (const a of ALL) for (const b of ALL) {
    for (const s of planTransition(a, b)) {
      // A step names exactly one topology to draw. Retraction belongs to the old
      // one, establishment to the new one, and they are never the same step.
      if (s.motion === "breaking" && s.displayTopology !== s.from) ok = false;
      if (s.motion === "establishing" && s.displayTopology !== s.target) ok = false;
    }
  }
  check("every step draws exactly one topology, correctly attributed", ok);
}

console.log("\nHOMEPAGE DEMONSTRATION SEQUENCE");
{
  const demo = buildDemoSequence();
  const seq = demo.map((s) => s.displayTopology);
  check("demo is a legal sequence", isLegalSequence(demo));
  check("demo visits 6P, SAFE/OFF, 2S3P, SAFE/OFF, 3S2P in order",
    JSON.stringify(seq.filter((v, i) => v !== seq[i - 1])) ===
      JSON.stringify(["P6", "SAFE_OFF", "S2P3", "SAFE_OFF", "S3P2"]),
    seq.join(" → "));
  check("demo ends settled on 3S2P",
    demo[demo.length - 1]!.phase === "SETTLED" && demo[demo.length - 1]!.displayTopology === "S3P2");
  check("demo contains two distinct SAFE phases",
    demo.filter((s) => s.phase === "SAFE").length === 2);
}

console.log(failures === 0 ? "\nAll transition checks passed.\n" : `\n${failures} check(s) FAILED.\n`);
process.exit(failures === 0 ? 0 : 1);
