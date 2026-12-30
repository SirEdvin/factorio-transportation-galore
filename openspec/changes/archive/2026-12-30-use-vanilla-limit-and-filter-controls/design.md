# Design

## Context

`hydraulic-flumes/gui.lua` and `mechanical-bucket-brigade/window.lua` build a condition from a source switch and two mutually exclusive controls. In flumes a separate Any checkbox can make a selected quality ineffective. `clockwork-couriers/gui.lua` puts the quality comparator next to each item. Other windows mix native inventories, floating panels, numeric fields and single selectors. An edit that closes the owner can discard other work. Colony controls also duplicate the same logistics decision across linked buildings and a nest schedule.

## Goals / Non-Goals

**Goals:** Make the selected value the control. Match the arithmetic combinator's operand interaction and the inserter's filter interaction, including keyboard completion, clearing optional slots and returning to the same window. Keep controls legible at normal scale in both content modes.

**Non-goals:** No general GUI framework or arithmetic evaluation. Flume channels change transfers; courier loaders gain an optional minimum signal; courier junctions change routing; colonies replace manual routing and change how workers and saddles enter service. A chamber frequency and a postal address identify destinations; they are not limits. A forecast is not an order. Keep real inventory slots. Leave unrelated routing, power, pricing, timing and unlocks alone.

## Decisions

### Exchange on opposite banks

Every ordinary channel takes on the left and puts on the right by default, facing downstream. Show one shared filter row below the preview, fittings at inventory contacts and both compass directions in inspection. Store only the relative Take side; Put is opposite. Either native flip swaps the banks once without changing the current. Reflect once on blueprint placement. No manual service switches, GUI flip button or custom keys.

Only the wired panel offers **Disable Take if** and **Disable Put if**. Both start unchecked. Checking one reveals its comparison. A true comparison stops that operation alone. Clearing the checkbox or removing the last wire suspends the restriction without losing the comparison. A second channel bordering the same building makes its own decision.

Mark the arrival serviced once. Offer a matching load to Put first. Only an empty crate may Take, subject to the existing drain and four-step pickup rules. Animate successful fittings and publish the final cargo once. Do not resample or retry a queued visit. This can save a lap on an existing loop, not increase the pickup rate. For mixed stock requiring different filters, separate channels or two independently filtered inserters are preferable.

### Pick the value where it is displayed

A wired channel might show `[Iron ore] [<] [48]`. Click the last slot and choose a new constant or signal; selecting B yields `[Iron ore] [<] [B]`. Keep the comparator and left signal. A pump instead shows `Manual target [12]` and opens only the constant portion. Do not duplicate its existing wired override in the picker.

Use a slider for quick settings and a focused whole-number field for precision. The slider follows valid typing but never quantizes the typed value. Use fine steps near zero and coarser travel for large ranges rather than stretching one linear drag across billions of values. Show exact values and units on inspection and reopen. Enter or the picker's confirmation accepts one complete number, not each intermediate digit. Choosing a signal completes that choice. Escape cancels the draft; no machine-wide Apply. Use the existing validator and localized feedback rather than clamping a bad edit. Keep Full as an explicit clearable courier minimum, not a hard-coded basket size.

### Match the inserter without inventing filter rules

Inspect the pinned vanilla inserter with and without wires and quality. Mirror its Use filters, allow/deny control, compact adjacent slots and clear gesture for channels and arms. Put supported quality choices in the slot picker and indicate the result on the slot or tooltip. Hide quality controls without quality support. For existing single selectors reuse the same slot interaction, not the list controls. A courier's comparison belongs inside its picker; a brigade fluid never gets a quality selector. Use native choosers wherever they express the whole choice. Do not expose a generic virtual signal as cargo.

Set filters stays separate from circuit conditions. Keep live flume slots read-only; the flume list mode still governs them. A wired brigade instead uses all positive eligible signals, not a five-entry truncation or its manual denylist. Distinguish that override from manual slots and preserve manual values in both methods.

### Keep edits with their owner

Share only repeated picker construction and gestures across method windows. Feed accepted results to the existing per-method validation and update paths. Keep drafts per player and owning view, never on a machine, blueprint or shared route. Use existing event registration chains, adding slider updates only where needed. Do not replace other handlers or add polling. A picker event must belong to the exact active element, row and view. Recheck permissions, reach, entity, revision and applicable wiring before publication. Discard invalidated drafts; never let a late event write a replacement row. For colony requests let the native requester chest own the whole edit, sections, groups and blueprint format. Dispatch reads only committed effective filters.

### Courier stations

Use R/Shift+R and H/V, never a second direction control. **Set minimum load** opens one operand on a loader. Unchecked means Full; constant zero takes available stock once and may leave empty. Preserve old pass-through as zero. Only offer signals when wired. Missing, nonpositive or disconnected signals mean Full; retain the choice on disconnect. Sample at service, not on idle ticks. Keep the unloader and winder options specific to remaining cargo and charge.

### Courier junctions

Always route in panel order, clockwise from the facing. Prefer the first matching row over the first blank. An occupied exit queues; an absent route waits with a renewable native alert, not a breakdown. Preserve incoming fairness and tickets. E/S/W/N select exact signed item counts by physical side; live rows with zero matches are restrictive, never fallbacks. Read only on approach or in an open window.

### Cargo biters: set stock, not itineraries

Reuse the original loading and receiving mechanisms. Seat a red passive provider chest on the ground to the left of the loading ramp and a blue requester chest to the right of the receiving ramp. Keep both inside their 2×2 footprints, never on top of the machinery. Keep eight usable slots per bay. Use a native chest for the provider and a native requester with its robot point disabled, including after paste, rebuild and reload. A passive provider can rejoin robot service when its wired condition becomes true in Factorio 2.1.25, so the provider has no robot point. Keep inventory readouts on both bays. No trash inventory. The native buffer checkbox cannot recruit robots. Report colony coverage, not a missing roboport. Keep the early-oil unlock.

Read compiled requester filters, including named groups shared with other requesters on the force, local sections, multipliers and the additive circuit section. Honor enabled sections, exact quality, positive item counts and the requester's wired Enable if condition. Use the existing staggered observations to wake on effective changes even without an inventory edit. Providers offer eligible stock less promised pickups; requesters need the target less stock and incoming. Never offer requester contents. Recheck both ends at pickup and demand at delivery without deducting a booking twice. Return unwanted cargo to its original provider or retain it for recovery. No itinerary or manual supply filters.

Use the existing colony registry, fair automatic rounds, capacity checks and recovery paths. Drop the ordered planner, waypoint graph, linking shortcut and manual transfer settings. Recompute affected same-force, same-surface groups on nest overlap changes; attach stations by position, never as bridges. Show coverage like a roboport during placement and selection. Use the same footprint for membership and the preview. Keep any research-driven reach change consistent with both. Restrict new assignments immediately after a split; preserve responsibility for loaded goods. Rebuild membership from actual placements, not blueprint IDs.

Coverage answers who can trade, not how to walk. Issue a native ground movement order per leg. Verify identity, current leg, proximity and live access on arrival; a completion event alone is not a handoff. Share blocked-approach retries and danger suppression by endpoints, not individual worker. Keep the existing finite backoff, native fault alert and manual retry at the affected building. No permanent route labels. Represent cargo with the moving saddle and visible stacks.

### Founding and feeding a nest

Use the existing early-oil research. Add two Slightly damaged biter eggs to the nest recipe, not to recurring hatches. Start with an 80% drop chance (tuning proposal) for one egg on a player-force kill of a wild biter spawner, independent of research. Do not change spitter or captive spawners, grant eggs on scripted removal or enable drops while the method is off. Gate expensive synthetic production on disabled enemy bases in the starting map settings, never the number of nearby spawners. Reconcile recipe access on research, force creation and configuration changes. Do not infer the map setting from peaceful mode.

Use native spoilage capability, not a check for the Space Age gameplay mod. Expire into nothing after 432000 ticks, without a quality extension or hatch trigger. Otherwise offer disposal with no output. No inventory sweeps, scripted ageing, normal egg substitution or expansion dependency. Keep synthetic, fish and optional nutrient pellets, existing pannier upgrades and travel costs. Feed at nests instead of troughs. A nearby station and inserter can replenish a nest; the first meal must be possible by hand. Budget the approach, load, remaining stops and return, not just the distance to the first recipient. No meal from the payload.

### Home reserve and worker equipment

Persist one breeding phase per nest. Start breeding on placement. At 50 or more residents go dormant; below 20 restart. Between those boundaries preserve the current phase, including on reload. Count actual resident workers, not animals away, incubations or equipment. A configured wired condition permits or pauses breeding, never dispatch or docking. Check again at completion. Preserve paused progress and prepaid food; if returns fill the reserve first, release the inputs once rather than publishing an extra birth. With the existing two pellets per hatch a fresh uninterrupted reserve costs 100 pellets, separately from travel.

Give each nest one 64-slot inventory for tagged workers, saddles (50 per stack) and pellets (200 per stack). Show home and working counts below the preview, above those slots. Put Breed if under Input in a separate, top-aligned roboport-style Circuit connection frame. Use separate wire selectors for Input and Output; hide the frame when unwired. Inserters, players and circuit reads see the same stock.

Prefer the original home. At contact, verify unbarred space for the worker and its actual saddle together, including compatible partial stacks. If full, walk to the nearest reachable nest with room in the same colony. Recheck on arrival. If none can take both, wait beside the nest with the saddle and a native alert. Retry automatically, including after a bar-only change or cold reload. Never create overflow storage. Preserve tags, health and remaining travel credit. Hold a paid hatch or refund until it fits. Settle cargo at its intended receivers or origins before docking; a different nest is not a cargo sink.

Reserve work only with an available worker and saddle. Move both out of public stock on successful departure; undo a refused spawn and its promises together. The same saddle stays with that worker across stops or successive jobs. Release it exactly once at the accepting nest or during live recovery. Death leaves the existing damaged saddle and salvage, not a second saddle at home. Keep checked-out equipment distinct from deliverable cargo and from food committed to a hatch.

Keep the existing due queue, dirty groups, open-window refresh, movement callbacks and alert renewal. Observe only relevant buildings for inserter and wire changes; wake work on changed stock, settings, topology or deadlines. Retire completed tickets, orphaned views and inactive callbacks. No world scans, per-sleeper polling or repeated path orders on unchanged legs.

### Compare a working defense line

Refill three ammunition stations to 4, 6 and 8 from one supplier. Start with one 3×3 nest, one 2×2 provider, three 2×2 requesters and one saddle. At the existing endpoint and saddle prices that is 25 building tiles, 67 steel, 44 gears, 15 electronic circuits, 57 advanced circuits, two batteries and two eggs before feed, handling and any coverage extensions. Count all additional nests and their food, arms and supply infrastructure in the actual layout. Compare a yellow belt and inserters to the same guns at identical distances and demand. Moving a station within coverage avoids relaying a branch, but walls, feeding and casualties matter. Belts favor sustained fire; later logistic robots can fly over the obstruction at the cost of powered coverage.

Measure first useful receipt and sustained consumption separately. The worker ceiling is useful items per round times simultaneous equipped workers divided by round seconds, including approach, handling, feeding and empty return. Compare intermittent and sustained service, before and after pannier research. Historical linked-route timings are not evidence for the replacement.

## Risks / Trade-offs

- **Native picker differences:** Verify gestures in Factorio 2.1.25 before rollout. If a built-in chooser cannot combine constant and signal or expose a supported quality rule, compose the missing interaction from native controls inside one transient picker. Both approaches must pass the same player checks. Stop for review rather than restoring separate switches or losing a choice.
- **Lost focus or accidental commit:** Probe both an inventory-relative host and a standalone panel. Keep native inventory transfers, shortcuts and world targeting intact. Reconnect, cancel, close, reload, deconstruct or disable without committing unfinished input or replaying work.
- **One extra click for direct typing:** Focus and select the number immediately. The benefit is one visible value instead of a mode switch plus competing inputs.

## Migration Plan

Keep single-bank contacts on their original side and invert the old Enable if comparison once to preserve when that operation runs. Unsupported front/rear contacts receive an empty allowlist. Drain before upgrading, inspect previously passive tiles for new contacts, relocate incompatible ones and recapture plans. Drain and reconfigure junctions, including blank crossings, before resuming; recapture their plans. Review the flume example in the graphical client before rolling out the same interaction elsewhere.

**Colony rebuild:** Back up before upgrading. In the previous build stop replenishment, drain trips, recover workers, gear, cargo and wrecks, empty and remove retired buildings and save. Rebuild nests and stations, reconnect inserters and breeding circuits, set stock requests and recapture blueprints. Do not infer targets from ordered transfer amounts or promise old-save conversion. Roll back with the previous build and backup together. Cold reload and startup-setting changes on the new build must remain lossless.
