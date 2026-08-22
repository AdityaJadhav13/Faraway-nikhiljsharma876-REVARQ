# REVARQ — Documentation

| Document | What it covers |
|---|---|
| **[FAR AWAY 2026 — ROUND 2 PS Completed.pdf](FAR%20AWAY%202026%20—%20ROUND%202%20PS%20Completed.pdf)** | The Round 2 submission against Challenge #198. Before/after architecture, Modbus RTU migration, relay → solid-state upgrade, multi-iteration optimizer, benchmark plan, measured critical-path targets. |
| **[Reconfiguration Algorithm.pdf](Reconfiguration%20Algorithm.pdf)** | `ISARA/TR/2026/01` Rev 2.0 — the controlled algorithm specification. Eight functional modules, 14 governing equations, 9 pseudocode listings, loop invariants, scaling analysis, full parameter reference. **The technical core.** |
| **[Engineering Build Specification.pdf](Engineering%20Build%20Specification.pdf)** | Build-level engineering specification. |
| **[TECHNICAL & COMMERCIAL PROPOSAL.pdf](TECHNICAL%20&%20COMMERCIAL%20PROPOSAL.pdf)** | Technical and commercial positioning. |
| **[Project Journey.pdf](Project%20Journey.pdf)** | How the project developed across rounds. |

## Where to start

**Evaluating the submission?** Read the Round 2 PS, then §13 (critical path) and §21 (final position).

**Assessing the engineering?** Read the Reconfiguration Algorithm spec — §1.2 states the problem
formally, §4 specifies each module with its mathematics and pseudocode, §5.3 gives the loop invariants
and the safety argument, and Appendix A consolidates every tunable parameter.

**Checking the claims?** The algorithm's invariants are enforced in
[`Firmware-Code.ino`](../Embedded%20Firmware%20Application/Firmware-Code.ino) and independently verified
in [`REVARQ-Website/lib/topology/`](../REVARQ-Website/lib/topology/) — run `npm run verify`.

---

> The Reconfiguration Algorithm report carries its own confidentiality notice. That notice governs its
> use; see [LICENSE](../LICENSE).
