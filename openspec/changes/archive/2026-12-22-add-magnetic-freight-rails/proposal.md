# Proposal

## Why

Let players build the speed profile of a freight route: a long sweeping bend saves braking energy, but a tight corner may fit between two production blocks. At comparable construction and net energy cost to logistic robots, a fixed mine-to-smelter shuttle rewards careful coil placement with fast batch delivery; robots still win for scattered requests and changing destinations.

## What Changes

- Move reusable metallic containers on narrow, directional guideways, without locomotives, railway signals or timetables. Load at a station, route by address, unload at rest and send the same empty shell back on built track.
- Use item weight, powered boosts, coasting and regenerative braking to make the loaded and empty legs behave differently. Show predicted speeds, stopping points and hazards before dispatch without enforcing a safe design.
- Coordinate shared sections and junctions automatically. Leave braking distance to the player: overspeed, overruns and broken track can throw freight into machinery, characters, vehicles, enemies and other containers, including secondary accidents. Keep freight recoverable even when the shell is destroyed.
- Support blueprint construction, ordinary inserter service, blocked destinations, loss of power, multiplayer, reload and independent shutdown. Compare both lanes and all service equipment against a robot installation at equal useful throughput.

## Capabilities

### New Capabilities

- `magnetic-freight-rails`: Same-surface magnetic item freight, including guideways, speed control, shared traffic, delivery, physical returns, accidents, recovery and lifecycle costs.

### Modified Capabilities

## Impact

Adds an independently switchable method under `transportation-galore/`, including research, recipes, original art, localization, station controls and saved trip state. Uses Factorio 2.1 base interfaces in both base and Space Age; no external dependency, vanilla rail changes or dependency on another proposed transport method. Adds a working README example and reusable isolated verification and packaging support where absent. Implementation and gameplay evidence follow separately.
