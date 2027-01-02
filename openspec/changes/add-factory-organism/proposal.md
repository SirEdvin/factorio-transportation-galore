# Proposal

## Why

A crowded mall often has enough materials and machines but no convenient route for one more ingredient. The Factory Organism lets players grow a distribution network through existing buildings instead of specifying every handoff; the challenge is deciding where to plant it, when to stop its spread and which production to keep on dedicated lines.

## What Changes

- Add one craftable Factory organism core made with raw fish, wood and industrial parts. It needs no electricity. One visible tendril at a time grows to nearby storage first, then machines. Each new member extends the reach of this organism and excludes rivals.
- Supply current recipe inputs from public storage and finished machine outputs. All deliveries share one rate and cost points. Only products the organism moves directly between machines earn transfer and growth points, in proportion to what the receiver accepts and both recipes count in production statistics. Storage service and barrel loops spend reserves without replenishing them.
- Run and grow automatically. Only wired **Enable if** and **Grow if** conditions may restrict operation. Show five readings even without wires. No per-building exceptions: pausing growth contains the territory but does not protect already claimed stock. Mining sacrifices the core and its reserves for partial inorganic salvage.
- Add separate metabolism and growth research, a global delivery interval for simulation cost, independent startup availability, original industrial-parasite artwork and English controls and research.

**First installation.** Place a core near iron and copper chests and two powered assemblers. Select gears and automation science. Let the organism move the gears directly between machines and use an ordinary inserter to extract science. No wires, requests or route selection. Taking all the gears by inserter instead cuts off the income even if the machines keep working.

**Why not belts?** At automation and logistic science, a short belt plus inserters and direct insertion between neighbors starts immediately and isolates the plate supply. It wins on an orderly dedicated line. The core earns its space when machines share ingredients across crowded aisles or change recipes frequently. Adding another consumer then needs no new lane, but it competes for the same capacity. A warehouse can exhaust the initial growth reserve before the first machine joins. This is a placement risk, not a condition the game corrects for the player.

## Capabilities

### New Capabilities

- `factory-organism`: Exclusive living territories, growth funded by direct machine handoffs, item and fluid distribution, controls, presentation and recovery.

### Modified Capabilities

## Impact

- New method under `transportation-galore/factory-organism/` with registration in the settings, data, runtime and blueprint entry points. Reuse compatible port, demand and control behavior without changing brigade or flume contracts. Existing `transport-research-presentation` applies unchanged.
- Add fixtures, benchmark cases, a playable example and delivery evidence in both base and Space Age. Update method inventories and packaging checks. No new required mod, changes to vanilla recipes, historical migration or redesign of existing method windows.
- A placed core may automatically remove accessible stock from nearby storage. Explain the reach and irreversible mining cost before placement. Existing factories without cores do not participate.
