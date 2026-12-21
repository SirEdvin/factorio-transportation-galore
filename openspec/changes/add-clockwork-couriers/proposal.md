# Proposal

## Why

Before electricity, let players supply scattered furnaces across a busy belt bus by programming the floor rather than assigning destinations to robots. For about the iron cost of a short yellow belt, the player gets visible batches, mechanical sorting and the puzzle of keeping the return lane clear and the springs wound; a belt still wins for continuous bulk ore without return traffic or fuel.

## What Changes

- Build little spring-driven beetles, cardinal arrows, protected junctions, storage docks and burner winders from starting materials. A beetle carries up to 12 items of one type and quality, walks 3 tiles per second and travels 64 tiles per winding.
- Cross moving belts without disturbing them. Queue behind traffic, risk destruction at railway crossings and rescue collapsed couriers by hand, including from remote view. No pathfinder, schedules or automatic detours.
- Use junctions as fair crossings or cargo sorters with strict alternating exits. Add independent circuit gates later, without changing ordinary arrows.
- Run dedicated loading, unloading and winding stations as guaranteed stops or pass-through visits. Set load minima, stock targets, filters and departure directions. Charge a flywheel with chemical fuel or electricity; deploy and collect beetles manually or by circuit.
- Offer optional local signals and force-wide fleet statistics on the current surface. Copy infrastructure, not traffic. Preserve cargo through interruptions, destruction, reload and independent startup disablement.

## Capabilities

### New Capabilities

- `clockwork-couriers`: Same-surface ground delivery by spring-driven couriers, including traffic, station service, fleet controls, recovery, cargo custody and idle behavior.

### Modified Capabilities

None.

## Impact

The Factorio 2.1 package currently has a base-only manifest. Add method-local prototypes, settings, runtime state, controls, locale and original industrial art under `transportation-galore/`. Use existing entry points if another method lands first; no dependency on another proposal, expansion or external dispatcher. Keep Blender sources and verification tooling outside the package. Prove movement and collision safety before committing to a carrier. Supply a working README route, isolated base and Space Age checks, matched benchmarks and a short in-game demonstration for the implementation PR.
