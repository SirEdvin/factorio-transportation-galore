# Proposal

## Why

A crowded mall often has enough materials and machines but no convenient route for one more ingredient. The Factory Organism lets players grow a distribution network through existing buildings instead of specifying every handoff; the challenge is deciding where to plant it, when to stop its spread and which production to keep on dedicated lines.

## What Changes

- Add one craftable Factory organism core made with raw fish, wood and industrial parts. It needs no electricity. One visible tendril at a time grows to nearby storage first, then machines. Each new member extends the reach of this organism and excludes rivals.
- Supply current recipe inputs directly from machine outputs, chests and tanks. Share throughput across the whole organism. All connected production sustains it, even a line fed entirely by belts or pipes.
- Offer **Enable core** and **Allow growth**, optional circuit restrictions and five readings. No per-building exceptions: pausing growth contains the territory but does not protect already claimed stock. Mining sacrifices the core and its reserves for partial inorganic salvage.
- Add separate metabolism and growth research, a global delivery interval for simulation cost, independent startup availability, original industrial-parasite artwork and English controls and research.

**First installation.** Place a core near an iron chest and powered gear assembler. Select gears and extract them with an ordinary inserter. No wires, requests or route selection. Add a copper chest and an automation science assembler: the organism can now take gears directly from the first assembler and copper from storage. Move the output inserter to the science machine if all gears should go to science. The player still chooses recipes and where to take final products.

**Why not belts?** At automation and logistic science, a short belt plus inserters and direct insertion between neighbors starts immediately and isolates the plate supply. It wins on an orderly dedicated line. The core earns its space when machines share ingredients across crowded aisles or change recipes frequently. Adding another consumer then needs no new lane, but it competes for the same capacity. A warehouse can exhaust the initial growth reserve before the first machine joins. This is a placement risk, not a condition the game corrects for the player.

## Capabilities

### New Capabilities

- `factory-organism`: Exclusive living territories, production-funded growth and direct item and fluid distribution, controls, presentation and recovery.

### Modified Capabilities

## Impact

- New method under `transportation-galore/factory-organism/` with registration in the settings, data, runtime and blueprint entry points. Reuse compatible port, demand and control behavior without changing brigade or flume contracts. Existing `transport-research-presentation` applies unchanged.
- Add fixtures, benchmark cases, a playable example and delivery evidence in both base and Space Age. Update method inventories and packaging checks. No new required mod, changes to vanilla recipes, historical migration or redesign of existing method windows.
- A placed core may automatically remove accessible stock from nearby storage. Explain the reach and irreversible mining cost before placement. Existing factories without cores do not participate.
