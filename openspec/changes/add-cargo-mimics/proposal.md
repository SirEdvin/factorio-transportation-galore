# Proposal

## Why

A crowded factory may have room for a chest at each machine and an aisle between them, but no good place for another belt. Cargo Mimics let the player program where the whole chest walks next, trading a costly carrier and gaps between visits for mixed loads and a route that can change without rebuilding the aisle.

## What Changes

- Add a Cargo Mimic: a steel-chest-like, 48-slot walking inventory. It needs no fuel or charging. Inserters and players use the actual chest while it rests, not a second station buffer.
- Add a 1×1 Mimic resting bay. Bays are the only stops and placement sites. Give interchangeable bays the same name; the nearest available one is reserved before departure. A blocked trip can find another bay of that name without changing the order.
- Give each Mimic Manual and Automatic operation and an ordered list of conditions and destinations. First match wins. Compare counts, signals and current station; use the local cargo when unwired or the bay's network when wired. Bays can independently report cargo, report visitor ID and gate new reservations.
- Unlock both together with one red-and-green science technology. Include independent startup control, safe removal and recovery, station and parked-carrier blueprints, original artwork and English controls.

**First installation.** Name two bays Plates and Gears. Point one inserter from a plate supply into Plates and another from Gears into a gear assembler. Leave a walkable approach. Place a Mimic at Plates in Manual, set `iron plate >= 20 → Gears` and `iron plate = 0 → Plates`, then select Automatic. Between thresholds it stays wherever it is. The same two rules refill the next batch without wires, a timetable or a second chest. The player supplies the names and batch size because neither the destination nor the acceptable wait follows from adjacency.

**Why not a belt?** A yellow belt between those same arms is cheap and keeps moving while the assembler consumes stock. Use it for steady gears. The Mimic earns its cost when the aisle must stay flexible: add a cable pickup and route the mixed load to circuit production, or add another identically named consumer without branching the line. Leave somewhere to land: a fleet filling every bay can block itself.

## Capabilities

### New Capabilities

- `cargo-mimics`: Programmable walking chests, shared resting bays, circuit routing, cargo custody, recovery and construction.

### Modified Capabilities

## Impact

- Add `transportation-galore/cargo-mimics/` and register it in the existing settings, data, runtime and blueprint entry points. Use existing controls and research presentation conventions. No new required mod, vanilla changes, or changes to courier, colony or proposed Factory Organism rules.
- Add isolated Factorio base and Space Age fixtures, factory comparisons, UI and model reviews, packaging checks and a playable example. Verify that native inserters, an absent chest and staged construction coexist on one tile before committing to a representation.
- No historical migration. Document how to drain a fleet and recover an interrupted trip before rollback.
