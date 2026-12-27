# Proposal

## Why

A clockwork beetle spends most of its delivery round walking, yet researching better springs never speeds it up and a passing player can stop it until rescued. At the opposite end of the game, a pair of interplanetary chambers can repeat a shipment almost as quickly as a local pair, leaving little reason to reserve that link for valuable cargo.

## What Changes

- **BREAKING**: change walking speed from a fixed 3 to 4, 6 and 8 tiles per simulation second at starter, Courier Springs I and II respectively. Keep the existing double-speed jump, range tiers, energy per tile, baskets and station service times. Timed circuits may need retuning.
- Wait upright for a player, vehicle or passing train and continue when clear. Retain real breakdowns, train damage, manual recovery and player-programmed routes. A satisfied pass-through round still circulates unless the player stops it, for example with a wired junction.
- **BREAKING**: after a successful interplanetary swap, each participating chamber needs five simulation minutes before another planetary synchronization can begin. Show the remaining wait in the chamber panel. Players can handle stock and rearm during recharge. Leave local service, synchronization time, equilibrium and energy pricing alone.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `clockwork-couriers`: scale travel with spring research, distinguish temporary traffic from faults and keep dispatch under player control.
- `quantum-exchange-chambers`: enforce and display an independent five-minute planetary recharge at each end of a successful exchange.

## Impact

A burner-driven courier can replenish three distant ammunition stops without a continuous line of belts. A yellow belt still wins on sustained volume and needs no return lane or fuel. Between established planets the first critical component can arrive after a short synchronization; repeated orders compete for the same chamber time. A scheduled platform can consolidate steady bulk shipments without waiting on that timer.

Changes are confined to the two method runtimes under `transportation-galore/`, their English text, affected fixtures and harness timing, player examples and balance measurements. No extra research branch, routing service, startup option, dependency, change to the other five methods, performance project or old-save migration. Protect cargo and players throughout current-version play, including cold reload and independent suspension.
