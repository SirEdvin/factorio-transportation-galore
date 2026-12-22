# Design

## Context

`transportation-galore/info.json` targets 2.1 with only `base`. This checkout has no Lua implementation or test harness yet. The other proposals are not runtime dependencies. See `proposal.md` for the use case and `specs/magnetic-freight-rails/spec.md` for the contract.

The Factorio Mod Portal descriptions of Pneumatic Tube Transport (pressure-driven capsules and diverters) and Renai Transportation (throwers, bounce pads and magnetic ramps) suggest making routing and motion visible. Here it is the retained speed between powered devices that matters. Reuse no code or artwork. API references below are from Wube's 2.1.25 `runtime-api.json` and `prototype-api.json`; their presence is not proof of gameplay behavior.

## Goals / Non-Goals

**Goals:** Make a short shuttle repeat indefinitely with ordinary inserters, a return lane and one reusable shell. Keep normal trips cheap, failure deterministic and cargo recoverable. Give the preview and simulation the same calculations.

**Non-Goals:** Passengers, fluids, cross-surface transfers, train integration, a custom rail planner, timetables, manual signals, automatic detours, deadlock solving, continuous force simulation, dedicated weapon modes, wear and tiers. No general logistics framework or other proposal's implementation.

## Decisions

### 1. Build directed pieces, not miniature trains

Use `tg-` prototypes and a method-local directory under `transportation-galore/` with thin settings, data and control entry points. Compose existing registrations if another method lands first. The native rail planner takes rails and their geometry is constrained; a reskinned locomotive would also bring unwanted train rules. Use placeable grid pieces with fixed, rotatable port pairs, physical footprints and positive path lengths. Straights run cardinally or diagonally; gentle arcs turn 45 degrees and tight elbows 90 degrees with a lower limit. Crossings keep two paths separate but share one conflict. A branching switch selects an exit; a converging switch merges approaches.

Match ports by surface, force, location and opposing headings. Reject overlapping paths except at explicit crossings. Cache straight runs between decisions, retaining the distance to each constituent for breaks. Update only affected runs on build, rotate, removal, death, revival and replacement; handle script-raised events separately. Invalidate affected routes and locks, never carry an old reservation onto a replacement. Copy validated settings in blueprint tags, transforming relative exits with orientation; robots create fresh identities. No hidden helper in a blueprint or independent helper mining result.

### 2. One physical shell, two legs

```text
 A loader   > boost > boost > boost > coast > brake > brake > brake > B receiver
 A return   < brake <                  coast                < boost < B departure
```

A station has parallel inbound and outbound ports; turning around happens at rest inside the berth. Set loader or receiver, local address and, at loaders, target address. A supplied craftable shell occupies the berth separately from the inserter-facing chest. Start with four cargo slots, no second mass limit or capacity bonus: slots bound work while weight changes the trip. The loader releases a nonempty batch when full or after a short fixed dwell from first stock, once the exit, launch power and first boost are available. Keep the public chest wired for ordinary content readout. Use inserter circuits for metering rather than a second control language.

Trace the selected path only, not a pathfinder. Each switch maps an address to a relative exit. Stop a trace at a repeated directed port, missing match, gap or wrong endpoint. Validate the outbound address before release, not the speed profile. Record the original loader identity as well as its address for the return. The first matching receiver on the selected path serves the loaded leg; the return must reach the original loader. Give duplicated blueprint stations fresh identities; never silently redirect an orphaned return. Recheck the return when empty. Wait and show the fault at the berth if impossible. A full buffer can still take a shell into a free berth. A held shell blocks the next arrival; a blocked empty return does too.

Prefer `game.create_inventory` retained in `storage` for actual shell and freight stacks, with `LuaInventory.transfer_from_stack` or `transfer_from_inventory` between live owners. Advance by actual transfers; a short unload leaves the suffix aboard. Never rebuild a stack from a count, infer isolation from `operable`, or destroy a nonempty inventory. Validate source, force, exit and charge immediately before dispatch. If loading stops early, keep moved stacks docked, not also in the chest. Only a successful release incurs the launch fee. Snapshot `LuaInventory.weight` plus tare for each leg; spoilage still progresses, but never reprice motion or credit a mass change until rest. Test spoil position, transformations and stack metadata against a normal chest. If script storage fails, try a protected native cargo container with proven inserter exclusion and the same tests.

### 3. Pay for speed changes at boundaries

Store distance along a segment, direction, mass, motion energy, destination, lock ownership and remaining movement fraction. Quantize lengths (including diagonals), time and energy in bounded integer units. Use a single rounded-down speed conversion from energy for display and travel; compare limits by squared speed without rounding a displayed number back into energy. Bound speed by a finite equipment target and require nonzero piece lengths. Iterate crossed boundaries in time order, spending only the elapsed fraction, recomputing after each event. No polling which tile a sprite occupies. Save fractional progress; never skip a boundary to meet a work budget.

Use a reversible coil with boost or brake mode and a target speed. For mass `m` and speed `v`, motion energy is `K = s * m * v² / 2`, with a gameplay conversion factor `s` chosen below. Add at most the missing target energy, coil pulse capacity and funded input times efficiency. Deduct the corresponding input rounded up. Passive segments have no drag: speed is conserved, not free to create. A braking footprint removes at most one pulse toward its target at its downstream edge. Place successive brakes to increase stopping distance available. The final brake can stop a shell at a station throat, where a limited passive catch dissipates small residual energy. Stopping too early parks on that coil, never on a fictitious conveyor to the station. Show the fault and allow powered relaunch after retuning or manual recovery.

Use native electric buffers (`ElectricEnergyInterfacePrototype`, `LuaEntity.energy`) with finite input/output flow and no automatic production. Prefer separate fixed input and output roles on a configurable coil if one buffer cannot isolate directions. Dedicate the output to energy actually removed: round recovery down, credit once to available headroom and dissipate overflow even when disconnected. Never export input charge as regeneration or refill the output from the grid. A direction edit cannot copy stored joules. If export is unreliable, retain only the same measured recovered joules locally for the next powered restart or boost and repeat the net-cost comparison with real reuse. Stored charge remains usable after disconnection. Without charge a booster is passive, a station holds departures and a brake still works.

### 4. Reserve a clear exit, not the entire journey

Divide the line into exclusive sections at service points and junction approaches. Include a brake zone and its stop line in the approaching section. For an open conflict, reserve the crossing or merge and clear downstream section together before entering the approach brakes. A brake normally honors its configured target; under denial, the approach brakes instead aim for zero, still limited by installed capacity. Stop on the last suitable brake by using only the necessary share of earlier pulses. A stopped shell can restart from that reversible coil with paid charge on clearance. A clear path with no stop hardware works until a denial actually requires braking. A denied shell that cannot stop hits the boundary or occupant and runs out; no phantom clearance or free stop.

Order eligible requests by waiting tick, then stable shell ID; skip blocked exits. Lock the selected exit through passage, release behind the tail and wake affected waiters. Never hold a conflict while waiting for its exit. Stage same-tick requests before granting them. A path edit before commitment changes the next choice; removal after commitment invalidates the path at the physical break. Check the actual support before crossing it. Traffic queues are allowed, including circular queues; show the blocked section and allow manual recovery. This trades density for simple following safety without player signals.

### 5. Treat a crash as a short, finite second trajectory

On overspeed continue along the incoming tangent. On a gap or missed catch use the current heading and residual energy. Release vacated locks. Resolve only the swept corridor each update: `LuaSurface.find_entities_filtered` by area for candidates, intersect the swept shell against collision boxes (including rotated and secondary boxes), and include actual moving shells from nearby occupied sections and active runouts. Use relative movement for two fast shells. Do not rely on sprite location or hit only the end tile.

Resolve earliest contact first, with stable identity tie-breaks and no dependence on query order. Apply native impact damage via `LuaEntity.damage` to damageable targets including friendly characters, vehicles, infrastructure and enemies. Respect resistances and invulnerability. Spend positive energy per distance and per hit even on a resistant target; a solid surviving obstacle stops the shell. A struck shell can leave its guideway with its own energy plus at most the energy transferred from the first. Queue secondary contacts in time order, exclude repeated contact with the same target during a runout, and revalidate after destructive callbacks. No recursive damage fan-out. Ordinary guided movement does not scan for bystanders.

A low-energy wreck retains its shell; a destructive impact retires that shell only. Retain the payload in its original inventory with an owning-force recovery marker. Prefer a local, protected wreck access point; when obstructed, expose the same inventory at a marked reachable point on the owning side of the break. Keep a force-visible recovery action for an unplaceable marker or missing station, even while disabled. Check ownership and available destination space for every claim. Never scatter unique stacks into belts or voids. Normal mining returns public contents through native paths where verified; intercept stock at risk before destruction, never pay both a mining result and a recovery claim. Keep the recovery record until every stack has moved.

### 6. Keep simulation independent of its presentation

Persist current progress, occupied sections, queue order, commitments, charge already paid, runout contacts and cargo references. `on_load` only restores local references and conditional event handlers from saved state. Do not change simulation based on connected viewers. Use filtered lifecycle events where supported. Register movement work only for travelling shells and runouts. Park denied traffic until release, edit or intervention. Stagger low-frequency checks only for service points awaiting public inventory or power changes without reliable events. Remove checks when no longer needed. No per-piece polling, background route searches or permanent overlay refresh.

Use original Blender geometry outside the package: worn steel channels, insulated copper windings, clamped metallic shells and directional forward pulses versus reverse pulses into the recovery bank. Show a cargo pictogram on loaded shells. Position and orient retained sprites from progress. On inspection draw a player-only speed profile with entry limits, stopping distance in tiles, first unsafe point and textual status. Reuse the motion rules without mutating state; label full charge and clear traffic assumptions, with a denied-entry stop preview. Remove on close. Test actual readability, fast motion and recovery controls in a client.

### 7. Progression and worked balance target

Unlock together after robotics and electric energy accumulators at chemical science: electric engines, batteries and control circuits are in production as fixed inter-block shipments become useful. Steel and gears buy guideway cheaply in batches; motors, controllers and storage concentrate cost at powered devices. Switches add control circuits to guideway, crossings consume both paths and bends cost their occupied guideway. No expansion-only inputs. These are tuning examples, not measured performance or fixed recipes.

Compare 60 tiles each way, 50 iron ore per 12.5 seconds (4 useful items/s), identical metered input/output and powered endpoint coverage. Use two parallel straight lanes terminating in paired ports, with turnaround inside each station. Exclude only identical inserters and existing power distribution on both sides. Charge any extra poles, return bends, equipment or fleet size needed in the actual build.

Robot reference: normal quality, researched payload four, base speed 0.05 tiles/tick. This is a later logistic-chest comparison, not an unlock claim. At one full flight per second, 120 tiles cost `120 * 5 + 2400 * 0.05 = 720 kJ` including empty return. Two dedicated ports add 100 kW: 820 kW or 205 kJ/item. Ideal flight takes 40 s plus 1.44 s equivalent charging at 500 kW. Start with 44 bots for modest slack; real detours, partial flights and charging queues may require more. Inputs: 2.1.25 base `entity/flying-robots.lua`, `entity/entities.lua`, `recipe.lua`, `item.lua` and `technology.lua` under `data/base/prototypes/`.

Magnetic example: 50 kg tare plus 100 kg ore. Choose `s = 80/3` in game energy units (kg, tiles/s, joules). At 60 tiles/s the loaded leg needs 7.2 MJ of motion and the return 2.4 MJ. Three outbound pulses and one return pulse each draw 3 MJ at 80% efficiency. Four matching brakes return at most 25% of removed motion (0.6 MJ each). Two departure fees of 0.325 MJ give `12 + 0.65 - 2.4 = 10.25 MJ` per complete cycle with demand for the recovered power, or 820 kW. With 500 kW per input coil a full pulse refills in 6 s concurrently; allow 4 s of travel at an effective 30 tiles/s and 8.5 s for service within the interval. Use one shell only if that sustained cycle actually works.

Construction bill in shared intermediates, before productivity. Each magnetic row shows the total for the stated count; price 4 passive lengths per craft. The eight powered pieces replace eight of 120 lane positions. Robot totals include two ports, one provider and one requester chest, and 44 robots expanded through their frames and steel chests.

| Installation | Steel | Gears | Advanced circuits | Electronic circuits | Electric engines | Batteries |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 28 guideway crafts | 56 | 56 | 0 | 0 | 0 | 0 |
| 8 coils | 32 | 16 | 96 | 64 | 32 | 64 |
| 2 stations | 48 | 16 | 80 | 72 | 12 | 24 |
| 1 shell | 10 | 4 | 4 | 2 | 0 | 0 |
| Magnetic total | 146 | 92 | 180 | 138 | 44 | 88 |
| Robot total | 150 | 90 | 180 | 138 | 44 | 88 |

Measure many steady cycles, reconciling buffer deltas and actual exports, not a precharged launch. Validate both editions' effective weights and recipes. Compare a shared-port control, different robot research and equal-mass batches (25 ore versus 200 copper cables): robots pay per compatible flight, not kilogram. Magnetic capital grows with distance while coasting energy does not; a light full shell can win disproportionately. Tune to the representative route and report departures rather than claiming universal parity.

## Risks / Trade-offs

- Native inventory behavior and electrical accounting are not proven by API names → require the early engine checks in `tasks.md`, including any fallback, before relying on them.
- Short sections or extreme speeds can skip contact or change arbitration order → use finite targets, positive lengths, swept tests, replay comparisons and a real late join.
- A preview cannot guarantee future traffic or grid state → label assumptions and show the denied-entry case rather than preventing risky launches.
- Long routes and idle endpoints may dominate time despite few moving shells → separate topology edits, station observations and active updates in matched benchmarks; investigate repeatable idle regressions.

## Migration Plan

On first enable initialize empty method state and make research available to existing forces without resetting unrelated technologies. Keep saved equipment and recovery prototypes resolvable across startup-setting changes. When off, suppress normal crafting, placement and simulation; retire trips to non-powered recovery exactly once during configuration change, drop locks and stop electrical activity. Allow removal and retrieval, not new service. Re-enable from remaining equipment without resurrecting trips. Test on copies and retain a pre-change backup: restoring it is the rollback if the mod itself must be removed; uninstalling the whole mod is not the safe-disable path.
