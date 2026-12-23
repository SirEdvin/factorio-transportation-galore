# Design

## Context

At `dd72dd2`, magnetic `control.lua:11-26` calls `motion.step(4)` every fourth tick. `motion.lua:123-151` handles boundaries inside the batch but places moving inventory boxes only at its end. `cargo.lua:32-60` attaches both sprites to the box and switches the deck offset instantly. `traffic.lua:101-158` jumps between deck and port; a receiver can unload and start the return in one service call. See `proposal.md` for the player-visible effect.

## Goals / Non-Goals

**Goals:** Use one physical position for cargo, traffic and display. Reuse the solver, station geometry, sprites and service checks. Make the four handoffs of a round trip independently observable and resumable.

**Non-Goals:** No interpolated ghost, new vehicle prototype, speed cap, curve redesign, balance compensation, animation toggle or new scheduler. Tick fidelity does not promise a particular client frame rate or sub-tile steps at every speed.

## Decisions

### Advance one tick, only while active

Add a magnetic slot to `transportation-galore/on-tick.lua` after the existing postal and quantum calls. Preserve their order and independent registration. Do not claim `on_nth_tick(1)`: couriers already own it. Magnetic `listen` registers while a shell is traveling, running out or transferring, including after load. Leave the 11-tick station service and its three buckets alone.

Use the existing one-tick budget in `motion.step(1)`, retaining ordered substeps, swept hits, lock requests and speed changes. Do not extrapolate a sprite beyond the last cleared boundary. At 60 tiles/s a tick still covers one tile; the improvement is removing the three frozen ticks, not making fast freight look slow.

### Make station travel a phase of the same shell

```text
settled -> sending -> guideway -> valid catch -> receiving -> settled
                         |
                         +-> existing wait, restart or runout
```

Store an optional transfer on the shell: direction, station and revision, endpoints, start tick and duration. Keep transfers in active motion, not in the serviceable docked state. Use the existing station lock to exclude a second shell and role/address edits; distinguish occupancy from eligibility for loading, unloading and GUI claims. Reject stale claim buttons too. Keep one native inventory throughout, including spoilage.

- **Send:** In `traffic.start`, require the current route, first section reservation, funding and successful first boost before committing. Keep the existing single debit and store the funded energy for track entry, not as station travel speed or extra impact energy. Hold the source until the fork clears. Start at the deck, end exactly at `route[1].entry`, then use the paid speed without firing the first coil again. If blocked before commitment, stay docked and uncharged.
- **Receive:** Only after the existing lock, address, support and catch-energy checks in `enter` succeed, dissipate the residual catch energy and move from the incoming socket to the deck. Preserve the occupied berth while clearing the approach behind the shell. Do not call the ordinary release-all path in a way that wakes traffic into a free berth. Only settlement publishes a docked shell to `C.watch` and service. A successful unload may schedule sending immediately, but the new departure still starts at rest on the deck.
- **Advance:** Derive progress from simulation ticks, not rendered frames. Spend each tick once: a new phase starts at its exact endpoint and does not also consume a full tick of the next phase. Include transfer displacement in collision handling rather than treating a shell on the fork as stationary or running the guideway solver on a zero-length station step. Cancel the phase and release its locks on impact or retirement. A broken station or lost exit during transfer uses existing salvage at the actual position; once on track, existing derailment rules apply. Never refund a spent pulse or regenerate from station motion.

### Follow the hardware

Use `path.lua` sockets, not screen-relative left/right guesses. In station-local space move laterally from the deck into the sending lane and curve out along the fork; enter along the roller lane and curve inward on arrival. Use a short eased path with a tangent along the lane at the socket, accelerating away from rest or slowing into rest. Blend the common hull/item offset between the raised deck and track instead of toggling the half-tile lift. Keep both attached to the existing moving box; use the existing boost and braking cues, not overlays.

Start with **12 ticks per transfer** as a visual trial, not a contract. That adds 48 transfer ticks per round trip before service alignment. Check consecutive native frames on rotated stations and tune the duration and path together. Do not hide a bad handoff by sampling only every fourth tick.

### Keep the existing comparison honest

The Robotics and Electric energy accumulators unlock and existing recipes already price a powered fixed route against dedicated robots. No new parts or research are needed to move the same shell. The prior 60-tile comparison in `docs/transport-balance.md:143-156,195-198` uses two stations, 106 rails, eight coils and one shell (1,998.2 iron / 1,327 copper) versus two ports, two chests and 44 robots (2,035.2 / 1,327).

At 50 ore every 12.5 seconds, four full boosts, two launches and four fully recovered brakes cost `(4 × 1500 + 2 × 162.5 − 4 × 300) / 50 = 102.5 kJ/ore`, or 410 kW at 4 ore/s. Robots previously drew 856.88 kW at that demand. Recheck the paced cycle including return. Remeasure first receipt and continuous and economy rates separately; the old 209-tick first receipt is not a deadline.

## Risks / Trade-offs

- More active callbacks and different contention timing → compare against the original package, including queued restarts, collisions and idle costs. Preserve physical limits, not the old batch timestamps.
- A stale transfer could survive removal or be collected twice → clear it through the common leave/retire path, including disable and stale UI interactions. Never copy it in blueprints.
- Added time can miss a service window → measure whole cycles. If the paced reference fails, review timing rather than weakening the fixture or adjusting prices.

## Migration Plan

Absent transfer data means ordinary legacy state. Resume existing moving, stopped and docked shells as found. Rebind the active handler on load without mutating storage; reconcile invalid owners during configuration change. Compare saves taken inside both phases with uninterrupted runs. Test disable and re-enable on a populated copy. Roll back with the previous package and its pre-upgrade save, not a downgrade of a save containing transfers.
