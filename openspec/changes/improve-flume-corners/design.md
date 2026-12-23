# Design

## Context

`network.lua` already links actual upstream ports and rebuilds affected components after edits. `display.lua` draws a square bed, an exit-facing current and separate rims. `traffic.lua` assigns the downstream seat at departure, then moves the native cargo box between tile centers. The hull and item are attached to that box. A turn therefore spans parts of two separately authorized moves, and the second one may be blocked.

## Goals / Non-Goals

**Goals:** Use one definition of a bend for the walls, fluid and crate path. Keep each original seat, arrival tick and cargo owner, including while stopped halfway around a bend.

**Non-Goals:** No every-tick smoothing, crate rotation, new entity, junction redesign, reservation ahead of the next seat, or change to the shared tick dispatcher. Placement ghosts may keep their directional preview until the actual connections exist.

## Decisions

### Derive the elbow from connected ports

Classify a channel during the existing link refresh, not during movement. Exactly one connected incoming side perpendicular to the facing direction identifies a left or right bend. Use the actual sending port, including a sluice's side outlet, not just the neighbor's facing. A rear inlet, no inlet or multiple inlets uses the existing drawing. Do not infer an inlet from the display's fallback opening. A missing downstream tile stops flow but does not erase the channel's facing.

Generate the rounded steel rim and dry bed in `art/flumes/model.py`, and bend the existing foam and current in `art/flumes/pack.py`. Match the straight channel's opening width at both seams. Reuse orientations and opposite flow directions where lighting permits. Register the assets in `data.lua` and select them in `view.section` instead of superimposing an elbow on straight rims. Retain the fluid tint, fault freeze, queue-independent current, Alt markers and layer order. Native animation, not per-tick sprite replacement, carries the flow.

### Split the curve at the existing seat boundary

Use the inlet and outlet edge midpoints as the ends of a quadratic curve with the tile center as control point. Its midpoint is the bend's waiting position. The path meets both straight runs tangentially. Start with this profile and tune its radius against the actual crate footprint before locking the art.

- In the first half of a paid hop, travel from the source waiting position to the shared edge. In the second half, travel from that edge to the target waiting position. Use a straight half for a non-bend endpoint. Two adjacent bends therefore share a seam, not a diagonal shortcut.
- Sample the existing elapsed fraction at the existing two-tick beat. Keep fully straight hops on the current linear path. Move the native box once per sample; do not move only the visible sprite. A shorter geometric path does not buy an earlier arrival.
- Stop at the bend midpoint until granted the next seat. Do not reserve the exit in advance or consume a second pump pulse for the curve. A single arc across both hops would let a crate cross a blocked exit.
- Capture the necessary endpoint geometry with the paid move, not references to mutable neighbors. Preserve the actual resting position for the next departure. A rebuild may redraw the channel but must not reproject an occupied crate. Resume from its retained progress or join the next valid path from its retained position. Preserve existing removal and salvage ownership.

### Keep the existing economy

The ordinary channel already unlocks after Logistics and Fluid handling. A bend consumes that same item, so old layouts and robot builds need no retrofit. On the README's 100-tile run the standard loop with 205 channels, three machines, 52 crates, five pipes and an offshore pump costs 345 iron, 18 copper and 26 wood. That is 345/1,150 = 30% of the iron for 100 fast belts at 30 ore/s, with 832 water initially and 60 kW in operation. No new recipe or research is justified.

## Risks / Trade-offs

- Tight successive turns crowded the full-size hulls in the blocked hairpin. → Use the smaller travelling sprite chosen during review, not a flatter curve or fewer seats. The revised preview uses 0.58 hull scale, 0.37 cargo scale and a -0.15 tile vertical cargo offset on the entire loop. Refresh existing hulls and cargo on upgrade as well as newly launched crates. Keep inventory icons and salvage unchanged.
- Straight water can show through, or foam can run backwards. → Check dry, flowing and stopped states in each orientation with both fluids, then obtain visual approval before integration.
- `tests/flumes.lua` uses an exact corner-center coordinate to detect a return. → Replace that witness with ordered passage through the bend and the unchanged pump and loader positions, retaining identity and inventory checks.

## Migration Plan

Use the existing configuration refresh to rederive channel shapes. Verify that upgrading a populated save actually triggers the refresh; do not rely on a same-version sprite swap to redraw saved render objects. Preserve older moves without curve metadata on their original straight segment until the paid hop ends. Test cold reload separately from upgrade, including a queued crate. Back up the save and matching mod before upgrade; roll back by restoring both together.
