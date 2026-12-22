# Proposal

## Why

Hydraulic flumes let players feed several smelter banks from one ore loader by keeping water and a finite fleet of wooden crates circulating. At comparable construction cost to yellow belts, the reward is a shared return route that can carry another load; a short one-way feed still favors belts because it needs no pump, water, fleet or space for a return.

## What Changes

- Add directed open channels, short covered crossings and an electric pump. Fill the loop from ordinary water pipes once, then supply only the water needed for extensions.
- Load reusable crates from a station inventory, steer them at mechanical sluices, merge traffic fairly and unload at collectors. Empty crates travel the same channels home.
- Make water direction, cargo, queues and faults visible. Allow circuits to select an exit without switching off the water.
- Support construction robots, blueprints, safe removal and a per-method startup switch. Preserve in-flight items across interruptions, reload and disablement.

## Capabilities

### New Capabilities

- `hydraulic-flumes`: Same-surface batch item transport by closed water circulation, including stations, crate return, junctions, recovery and idle behavior.

### Modified Capabilities

## Impact

Introduce the flume prototypes, original art, localization and runtime state under `transportation-galore/`. Keep the Factorio 2.1 base dependency; require neither an expansion nor another transport method. Leave ordinary pipes, belts and items unchanged. Add a playable README example and isolated base and Space Age verification outside the player package.
