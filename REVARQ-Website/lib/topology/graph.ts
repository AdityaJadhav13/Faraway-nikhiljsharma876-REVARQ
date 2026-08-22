import type {
  Conductor,
  ElectricalGraph,
  TopologyDefinition,
} from "@/types/topology";

/**
 * Turns a topology definition into the conductors that realise it.
 *
 * This is the only place connectivity is decided. Three rules produce every
 * diagram on the site:
 *
 *   1. within a string, the negative terminal of each module connects to the
 *      positive terminal of the next;
 *   2. the positive end of each string connects to the positive bus;
 *   3. the negative end of each string connects to the negative bus.
 *
 * A topology with no strings yields no conductors, which is what makes SAFE/OFF
 * structurally different from an operating topology rather than a styling
 * choice. Nothing downstream hand-draws a path.
 */
export function deriveTopologyGraph(t: TopologyDefinition): ElectricalGraph {
  const conductors: Conductor[] = [];

  t.strings.forEach((str, stringIndex) => {
    // 1. Series chain.
    for (let i = 0; i < str.length - 1; i++) {
      const a = str[i]!;
      const b = str[i + 1]!;
      conductors.push({
        id: `${t.id}-s${stringIndex}-series-${a}-${b}`,
        kind: "SERIES",
        from: { kind: "MODULE_MINUS", panel: a },
        to: { kind: "MODULE_PLUS", panel: b },
        stringIndex,
      });
    }

    const head = str[0];
    const tail = str[str.length - 1];
    if (head === undefined || tail === undefined) return;

    // 2. Positive end to BUS+.
    conductors.push({
      id: `${t.id}-s${stringIndex}-pos-${head}`,
      kind: "BUS_POSITIVE",
      from: { kind: "MODULE_PLUS", panel: head },
      to: { kind: "BUS_POS" },
      stringIndex,
    });

    // 3. Negative end to BUS−.
    conductors.push({
      id: `${t.id}-s${stringIndex}-neg-${tail}`,
      kind: "BUS_NEGATIVE",
      from: { kind: "MODULE_MINUS", panel: tail },
      to: { kind: "BUS_NEG" },
      stringIndex,
    });
  });

  return {
    topology: t.id,
    conductors,
    isolated: t.strings.length === 0,
  };
}
