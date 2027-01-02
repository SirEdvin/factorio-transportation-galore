# Transportation Galore

## When asked for the next transport method

1. Review this mod and research similar Factorio mods before choosing one new way to move items, fluids or players. Borrow ideas, not assets.
2. Use one branch, one OpenSpec change and one pull request. Follow the design criteria in `openspec/config.yaml`. Keep this on-request workflow here.
3. Implement the complete trip in `transportation-galore/`.
4. Test delivery and an unavailable destination in Factorio. Check for lost or duplicated cargo or stranded players. Test save and reload if a trip stores state.
5. Document a working example in `README.md` and attach a short in-game demonstration to the PR. Show production that depends on the deliveries, or a useful player journey, not just a transfer between test chests.

Start only on request. Do not schedule work or make up skipped weeks. Merge or release only when explicitly requested.

## Designing for players

- Before implementation, compare the method with its best vanilla alternative. Explain when the advantage is worth the trade-off and when it is not. Choose the challenge to fit the mechanic, not a prescribed type of constraint.
- Distinguish complex decisions from confusing controls. Designing a routing policy can be the challenge; finding the settings or understanding why a route stopped should not be.
- Make the ordinary case work on placement without opening a window or connecting wires whenever practical. Circuits should extend or restrict normal operation.
- Keep only meaningful decisions. Infer settings from orientation, connections, stock or supplied signals where possible. Do not add a toggle for a choice the player has already made.
- Prefer direct connections to existing buildings and one configurable machine over specialized variants. Before adding an entity, explain why existing equipment cannot do the job.
- Use `docs/transport-balance.md` for examples of complete factory comparisons, not fixed pricing targets.

## Controls and windows

- Follow `docs/transport-controls.md`. Inspect the closest vanilla interaction in the graphical client first. Match gestures, layout, feedback and keyboard behavior, not just colors.
- Use arithmetic combinator operands for limits, inserter slots for filters, requester sections for item requests and roboport conventions for fleets. Add only controls the mechanic needs.
- Use native placement, rotation and flip shortcuts instead of duplicate orientation controls. Show reach while building and use real inventory slots for player-accessible stock.
- Show circuit controls only when wired. Separate settings, live status and predictions. Put explanations in tooltips and operating faults in entity status or native alerts.
- Apply each selection or confirmed value immediately, never a partial number. Escape cancels the picker without losing unrelated work. Avoid machine-wide Apply buttons. Confirm destructive actions.
- Before a shared redesign, capture all affected windows, including shortcut-only panels, beside vanilla equivalents. Compare terminology, spacing, previews, inventory access and circuit behavior across methods.
- Show populated before-and-after windows at normal UI scale. Check compact layouts separately. As a player, build and configure a route, interrupt it and watch it recover.

## Implementation

- Prefer native Factorio simulation over Lua. Use filtered events where possible, avoid repeated world scans and stop tick handlers when they have no work.
- Prefix new prototype names with `tg-`. Group each method's code and assets together. Share code only when methods actually need it.
- Unless requested, skip legacy save, machinery and blueprint compatibility, migrations and historical upgrade tests. Document breaks, draining, rebuilding and safe rollback. Revisit this policy around 0.5.0.
- Protect cargo and players in the current version through save/reload, blueprint use, deconstruction and disabling or re-enabling a method.

## Interruption and recovery

- Track who owns cargo, carriers and reservations throughout the trip. Revalidate the destination and permissions at handoff. A failed transfer must leave each remainder recoverable with exactly one owner.
- Identify what wakes each wait. Test recovery after relevant changes to power, research, wiring, inventory, equipment or network topology, including changes that leave item counts unchanged.
- Let ordinary congestion clear automatically without alert spam. Make genuine faults visible and actionable. Do not hide blocked deliveries in invisible overflow storage.

## Visual design and review

- Create original industrial artwork in Blender. Keep editable sources outside the mod package. Match nearby vanilla machines in scale, lighting, shadows and wear.
- Give each method a distinct silhouette and working mechanism. Distinguish roles and upgrades by hardware, never color alone. Show orientation and direction through intakes, outlets, motion and visible cargo without opening a window.
- Keep repeated route tiles quieter than the carrier. Avoid permanent arrow trails and per-tile chevrons. If needed, put a small direction cue on the empty model. Show routing aids during placement, on selection or in Alt-mode.
- Never draw text, IDs, statistics or text-like glyphs in the world, even in previews or Alt-mode. Use windows and tooltips instead.
- Watch pickup, travel, delivery and return in real time. Check acceleration, handoffs, turns, congestion, orientation and character layering for jitter, gaps, clipping or disappearing cargo.
- Before integrating each design, show the user uncaptioned in-game views of an idle and a working route beside vanilla equipment at normal zoom, with Alt-mode off. Check that the carrier and cargo stand out without overlays. Verify routing cues separately, then get visual approval. A passing smoke test is not visual approval.
- Get separate approval for models and interfaces. Approval covers only the design or batch shown. Inspect icons at normal UI scale and verify approved artwork in the final ZIP, including how the game combines icon layers.

## Verification and delivery

- Track implementation, functional checks and visual approval separately. Before declaring work missing, compare the checklist with source, merged changes and later specs. Record superseded requirements and never count deferred tests as passed.
- Use focused smoke tests for narrow changes. Expand coverage for shared transfer or persistence changes. Keep the full safety and benchmark checks for new methods; reuse results only when the relevant build and setup are unchanged.
- Check sibling methods and their regression fixtures when changing shared behavior. Use `tools/smoke.py` for isolated headless tests in the base game and Space Age. See `README.md` under Local testing.
- Build the versioned ZIP from `transportation-galore/` using `tools/build.py`, the name and version in `info.json` and the root `LICENSE` inside the packaged mod directory. Before a PR, verify a clean checkout reproduces the tested package.
- Reuse the same benchmark setup for the baseline, no units built, idle units and a small active installation. Report the engine version, unit counts and update time.
- Record demonstrations in the graphical client. Where practical, carry intermediates between production stages. Verify that production depends on deliveries and continues after reload.
- Choose Alt-mode to suit the showcase, keep captions player-facing and inspect the encoded video for jitter, dropped frames and readability.
- Keep temporary saves, renders, recordings and test runs outside the repo. Remove only your own temporary outputs when no longer needed. Preserve editable art, requested deliverables, playable demo saves, pending review evidence and other sessions' worktrees.

## RepoWise

In the shared workspace, pass `repo="factorio-transportation-galore"` to RepoWise tools. The default points to a different mod.

<!-- REPOWISE_DISTILL:START — Do not edit below this line. Auto-generated by Repowise. -->
For any question about this codebase, call a Repowise tool first (get_answer for how/where/why questions, search_codebase for an identifier, get_context for callers or a file).

### Output Distillation

- Prefer `repowise distill <cmd>` for noisy commands: test runs, builds, `git status`/`log`/`diff`, searches, file listings. It runs the command unchanged (exit code preserved) and prints a compact, errors-first rendering; every error line survives.
- Output may contain a marker like `[repowise#a1b2c3d4e5f6: 230 lines omitted (~6.1k tokens); restore: repowise expand a1b2c3d4e5f6]`. The omitted content is fully preserved: run `repowise expand <ref>` to retrieve it, or `repowise expand <ref> -q <regex>` for just the matching lines.
- Never re-run a command to see omitted output; expand the marker instead.
- For structure-level questions about a large indexed file ("what's in here", "which function handles X"), `get_context(["path"], include=["skeleton"])` returns the file with bodies elided (every signature plus the bodies of the most central symbols) at a fraction of the cost of a full Read.
<!-- REPOWISE_DISTILL:END -->
