# Proposal

## Why

Flume bends currently join two straight rims over a current that points only toward the exit. Crates pivot at the tile center, making the turn harder to follow than the straight run even though the measured delivery rates already match the intended balance.

## What Changes

- Give ordinary channels with one perpendicular inlet a rounded steel elbow and a current that follows the turn, for both water and lubricant. Use the existing channel item and its orientation.
- Move loaded and returning empty crates along that same bend. Keep the two-tick movement cadence, travel deadlines, queue capacity and delivery rates unchanged.
- Keep straight runs, merges, sluices, stations and crossings visually distinct. Do not add a placement mode, a faster tier or new routing controls.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `hydraulic-flumes`: Define how a plain bend looks and how crates round it, including stalled traffic, layout changes and saved trips.

## Impact

The change affects the flume art sources and packing in `art/flumes/`, packaged sprites and their registration, channel drawing and crate positioning in `transportation-galore/hydraulic-flumes/`, plus focused engine fixtures. No new dependency, public interface, recipe or research is needed.

A loop serving several smelter banks still lets players watch a finite fleet deliver ore and return for reuse. The standard loop already matches a red belt's 30 ore/s with less iron in exchange for power, a primed return path and crates. Corners cost no extra channel or travel time. A belt remains simpler for a short one-way feed.
