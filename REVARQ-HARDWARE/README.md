# REVARQ — Hardware

KiCad source for the REVARQ switching controller board.

| Project | Contents |
|---|---|
| `revarq-controller/` | Schematic (`.kicad_sch`) and PCB layout (`.kicad_pcb`) for the topology switching stage |
| `Untitled/` | Working scratch project — retained for continuity, not part of the deliverable |

## Round 2 scope

The Round 2 architecture replaces the mechanical relay stage with a **DC-rated solid-state switching
module** on a Modbus RTU field-I/O board. Because the PV source is DC, the switching device must be
specifically rated for DC voltage and current — **an AC-only SSR must not be used.** Device selection
follows from the actual open-circuit voltage, operating current, prospective fault current, switching
frequency and required derating.

The solid-state stage carries gate/control isolation, transient protection, thermal management and a
defined safe state. The controller never drives PV power silicon directly: it issues *validated*
commands over Modbus RTU to this board, which contains the gate-drive and protection circuitry.

On communication loss the field module falls back to a hardware safe state — all switches
open/de-energised — independently of software.

This is currently at PCB level; it is the hardware constraint on the Round 2 migration.

## Opening

Requires [KiCad](https://www.kicad.org/) 7 or later. Open `revarq-controller/revarq-controller.kicad_pro`.

> Editor lock files, autosaves and `*-backups/` archives are gitignored.

## ⚠ Safety

Live DC photovoltaic sources do not zero-cross. Arcs sustain. Do not energise this hardware without
correctly rated fusing, appropriate PPE and a tested disconnect path.
