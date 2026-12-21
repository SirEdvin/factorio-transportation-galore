# Design

## Context

See `proposal.md` for the use case. At `9404205` the 2.1 mod declares only `base`; no transport code, persistent state or test harness exists. Mining Ropeway uses cable buckets and Cable Logistics uses supply/request carriers (Factorio Mod Portal: `mining-ropeway`, `cable-logistics`). Here the empty bucket at the next pedestal is the permission to move. A gap in the dance shows where capacity ran out.

## Goals / Non-Goals

**Goals:** Make the same local rule explain motion, jams and recovery. Let Factorio own item data, power buffers and frame playback. Make the inactive cost independent of the number of sleeping intermediate arms.

**Non-Goals:** No separately crafted buckets, independent return lane, filters, destination reservations, global clock recalculation, cycle solver, diagonal or adjustable reach, upgrades, fluids or passengers. No shared transport framework.

## Decisions

### Layout instead of a routing editor

Use one item per role: `tg-brigade-arm`, `tg-brigade-junction`, `tg-brigade-station`. Use the same footprint and grid alignment for all. The fork faces forward, opposite the intake. A loader sends forward, an unloader takes from behind. An arm sends forward and takes one input from behind or either side. Multiple inputs stop acceptance and raise a native force alert. Renew only indexed conflicts and stop renewal after the last repair or removal. Opposed outputs never connect.

Use a reversible T: a splitter takes from behind and feeds left/right; a merger takes from left/right and feeds forward. Rotate to orient; expose a single localized mode toggle on stations and junctions. Reject mode changes with a nonempty bucket or station inventory or during a stroke. Show reach on placement or selection and actual links and roles in Alt-mode.

Check each cardinal direction at six tiles, then at twelve only if the nearer socket has no real brigade pedestal. Require reciprocal neighbors on the same surface and force. Removing a midpoint can expose a longer link. Preserve stored six-tile neighbors on upgrade; rebuild one end to discover a previously unrelated distant peer. Only pedestals need buildable ground: intervening belts, pipes, ground rails, cliffs and narrow water gaps need no collision changes. No special elevated-rail integration.

On build, rotate, removal or mode change, refresh only affected ports and immediate neighbors. Register filtered lifecycle events where supported; handle script-raised variants by name. Preserve orientation, mode and native wires on blueprint/revival, never copy a live bucket, energy credit, partner identity or schedule. Ghosts preview layout but never participate.

### One beat, one partner

Use a shared 40-tick beat as the initial tune. At the boundary, finish prior strokes and resets, service due stations, then select disjoint loaded-to-empty pairs from that snapshot. Select fairly at each T: a splitter offers to its next eligible side; a merger accepts its next eligible offer. Use stable side order, advance only on successful exchange and retry a losing offer next beat. No contention can reserve an arm twice. A split samples summed red/green virtual signals L and R relative to its facing: positive closes that side, zero or negative leaves it open. A change after selection affects only future strokes. A branch with space can accept a load even if its distant station is blocked.

| Time | Physical action | Authority |
| --- | --- | --- |
| Start | Both arms extend | Validate live ports, bucket contents and charge; reserve both identities and debit both buffers together. Sender owns cargo. |
| Midpoint | Couplers latch | Revalidate pair, then perform one checked `LuaItemStack.swap_stack` against the empty slot. Only success changes ownership and advances routing. |
| End | Wrists retract | Receiver can send on the next beat. Sender spends that next beat resetting, then can receive. |

A loaded relay therefore receives, passes and resets over three beats. A loader stages its next batch in the receiving phase and an unloader empties into its buffer in the passing phase; cap endpoint service at the same cycle even for a direct station pair. A partial unload keeps the remainder in the bucket and delays reset. A failed or invalid stroke releases both reservations without advancing routing or retrying the debit for that stroke. Already spent motion energy is not refunded. Power loss alone cannot cancel a paid stroke.

### Keep native stacks separate from station access

Use native station containers for ordinary inserters and a private single-slot Factorio inventory per machine for the bucket. Prefer `game.create_inventory(1)` **only after** proving normal spoilage, including effects that need a surface position, in the pinned engines. If it cannot do that, use an isolated entity-backed slot at the pedestal and prove it is inaccessible to inserters and players. `operable=false` alone is not that proof. Block delivery work if neither option preserves native behavior. Never serialize cargo as a name/count pair or use render objects as inventory.

At loading, choose the first occupied slot and fill from compatible stacks using bounded `transfer_stack` calls. Respect the native stack limit and proposed 30-item cap; never mix identities or reset freshness. Dispatch what is available on the next service opportunity, not after an indefinite full-load wait. At unloading use `LuaInventory.transfer_from_stack`, trusting actual moved count and residual slot, not a capacity prediction. Keep the bucket inaccessible to external edits even while station buffers change. Track natural spoil deadlines for sleeping cargo, reconcile the actual result and wake neighbors if a bucket empties. Distinguish legitimate spoilage from loss.

Use a native electric buffer per pedestal, with a non-producing electric-energy-interface companion where the visible prototype lacks power. Only junctions need a circuit input. Bind any helper to the owning unit, exclude it from independent placement, blueprint and mining, and remove it with the owner. Never share power across gaps. Check both balances before either debit. A charged disconnected pedestal can spend stored energy. Proposed draw is 10 kJ per participant per exchange, no idle motion drain.

### Schedule transitions, not frames

Keep machine records, booked pairs, due ticks, reset state and junction cursors in method-local `storage`. Schedule start/end and midpoint work only while due; use a slower check (initially once per 120 ticks) for empty sources, space-starved sinks, unfunded pairs and closed circuit gates with pending work. A ready station stays on the beat while working. A blocked relay sleeps until a neighbor frees, topology changes or a native spoil deadline arrives. Wake the immediate upstream candidate on release, not the entire line. Retire empty work lists and unregister unused periodic handlers. Restore registrations on load from saved state without mutating it in `on_load`.

Use original Blender-rendered directional extension, latch, return and reset clips. A bolted pivot and worn yellow wrist carry an open steel bucket or a raised, banded load. Both reaches fold to the same pose before turning. Repeat the initial frame of each half-stroke to account for native playback advancing before display; do not loop at contact or retraction. Sync `rendering.draw_animation` playback to the booked tick with bounded lifetime, not Lua arm positions each frame. Trigger one local clank per successful pair and restrained hydraulic sounds; stop stale clips on cancellation. Native inserters expose a read-only hand position and no paired swap control in the bundled 2.1.25 API. Keep them at the stations instead.

### Research and worked balance

Unlock all three recipes with one automation/logistic science technology after logistic science becomes available, when belts and pipes begin competing for crossings. Start with iron frames and gears, adding circuits to the controlled variants. Proposed single-output recipes: arm = 4 iron plates + 1 gear; station = 8 plates + 2 gears + 1 electronic circuit; junction = 1 arm + 1 gear + 1 circuit. No expansion ingredients.

Compare 48 tiles between station centers at 60 ticks/s, no productivity or belt stacking. The 2.1.25 base recipes use 2 iron per gear and 1 iron plus 3 cables per circuit (2 cables per copper). Assume a supplied source, a drained sink and existing electrical coverage; omit external feeding and extraction on both sides. Count both brigade endpoints.

| Route | Materials | Sustained useful throughput |
| --- | --- | --- |
| 48 yellow belts | 24 crafts of 1 plate + 1 gear = 72 iron | 15 items/s across both lanes |
| 8 six-tile spans, 7 arms, 2 stations | 7 x 6 + 2 x 13 = 68 iron, plus 3 copper | 30 plates x 60 / (3 x 40) = 15 items/s |
| 4 twelve-tile spans, 3 arms, 2 stations | 3 x 6 + 2 x 13 = 44 iron, plus 3 copper | 30 plates x 60 / (3 x 40) = 15 items/s |

The empty return is part of each swap, not another delivery. Four swaps cost 80 kJ per batch (40 kW), eight cost 160 kJ (80 kW), versus no belt power. Stations amortize poorly over short runs. Smaller stacks, sparse feed and contention reduce throughput. These are tuning estimates; verify sustained output after warm-up, not a preloaded first burst. Recalculate materials and rate together if tuning changes.

## Risks / Trade-offs

- **Removal at contact** → Identify the owner by the successful swap, not by elapsed time. Cancel bookings on deconstruction marking or invalidation. Use the actual mining buffer for private cargo, never duplicate station contents already handled by Factorio. On death recover at a safe nearby position; if placement or transfer fails, keep the residual in durable storage and alert the force with the location. Retry safe placement when room clears, even while disabled; no replacement machine required. Retain the identity and position for delayed destruction notifications; cleanup must be idempotent.
- **A closed loop can fill** → Without an empty neighbor it stops safely. Open a drain or remove a loaded unit to recover. No automatic rerouting or cargo deletion.
- **Perpetual retries or visual stutter** → Compare real update time and sleeping relay visits separately, including a blocked line beside a live one. Inspect the contact frame, scale and overlapping sound in a graphical client before producing the full directional set.

## Migration Plan

Default `tg-enable-mechanical-bucket-brigade` on. Add only method-local state on existing saves; compose entry points with any other method present at apply time. On disable keep prototypes resolvable, suppress unlocks and crafting, stop motion and cancel pending work on the current side of the swap. Existing units are inert but mineable. Keep buffers accessible and retain recovery through mining and pending salvage. Re-enable from actual contents and researched state, never replay a canceled stroke. Test transitions on copies; for rollback to a package lacking the prototypes, restore the pre-change save rather than removing the mod from a loaded factory.
