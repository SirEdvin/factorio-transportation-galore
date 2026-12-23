# Tasks

## 1. Remove the four-tick jump

- [x] 1.1 In `tests/magnetic.lua` sample every tick, including unchanged positions, on both passive straights. Replace the 0.8-tile jump assertion and fourth-tick capture filter. Reproduce the holds on `dd72dd2` with `python3 -B tools/smoke.py tests/magnetic.lua`; compare the first cold position with the uninterrupted next tick, not an assumed frozen frame. Use this same shuttle for the handoff checks below.
- [x] 1.2 Add magnetic dispatch to `transportation-galore/on-tick.lua` and change magnetic `control.lua` and `motion.lua` to advance one tick only when active. Require 0.2/0.3 tiles per tick within native precision at 12/18 tiles/s and no change to station polling. In a mixed scene, start and stop movement independently of postal transfers, quantum pulse clearing and courier travel; require all three to continue without edits to those methods.
- [x] 1.3 Extend `tests/magnetic-safety.lua` and run `python3 -B tools/smoke.py tests/magnetic-safety.lua --direct-ticks 2600`. Exercise multiple boundaries within a tick, denied braking, paid restart, an overspeed runout and a swept impact. Require correct event order, exact charges, stopping positions and cargo totals, not the previous callback times.

## 2. Carry the shell through the station

- [x] 2.1 In magnetic `traffic.lua`, `motion.lua` and `cargo.lua`, add timed sending and receiving on the same inventory. Trace all four transitions of the shuttle: intermediate positions, exact sockets, no track progress before exit, no public inventory or circuit receipt before settlement, and one launch/first boost debit per leg. Verify a missing route or insufficient power prevents departure without charge.
- [x] 2.2 Hold the berth through transfer, guard service and `gui.lua` claims including stale buttons, and release the berth only when clear. Force a service check during arrival and queue a follower at a full receiver. Check partial unloading, clearing the buffer, empty return, inserter-fed stock waiting until settlement and a second successful trip. Confirm an overrun never enters receiving.
- [x] 2.3 Blend the hull and item offsets together along the fork and rollers. Run the shuttle with `--demo` and `--demo-space-age`, inspecting consecutive frames at both ends in all station orientations. Show uncaptioned slow-motion close-ups and a normal-speed round trip, plus idle and working views beside vanilla equipment at normal zoom with Alt off. Verify routing cues separately. Tune until there is no deck snap, detached icon or false pause; obtain visual approval before integration.
- [x] 2.4 Update the `README.md` shuttle example and linked demonstration to show the approved timing, full receiver and reuse. Verify the documented layout works in the client and playback preserves consecutive movement samples rather than the old four-tick cadence.

## 3. Preserve trips and recovery

- [x] 3.1 Restore active registrations and transfer progress through the magnetic lifecycle hooks. Compare separate cold saves and multiplayer late joins during sending and receiving with uninterrupted traces for position, berth, energy and custody. Upgrade a pre-change save with docked, parked and moving shells; verify no rewind, repeated launch or extra transfer.
- [x] 3.2 Route interruption through existing cleanup and salvage. Remove a station by hand, robot and damage during each phase, break the outgoing support, and hit a transferring shell. Check actual recovery position, one owner per stack, no stale locks, replayed impacts or extra credit. Robot-build a rotated copy mid-transfer and verify settings and port orientation but no live state or energy.
- [x] 3.3 Disable magnetic freight on a copy with active transfers and other working methods. Verify recovery exactly once, no residual movement or damage, continued unrelated service and no trip replay after re-enabling.

## 4. Check the complete installation

- [x] 4.1 Build with `python3 -B tools/build.py`; verify the versioned ZIP includes `LICENSE`. Run the above checks against the final package in isolated Factorio 2.1.25 base and Space Age profiles. Record archive identity, completed scenarios and clean exits separately from visual approval.
- [x] 4.2 Run `python3 -B tools/smoke.py tests/magnetic-rate.lua --direct-ticks 50000`. Retain the 60-tile paced return, 2,400 ore in 600 seconds and 102.5 kJ/ore checks against the 44-robot comparison. Record first receipt, continuous and economy results separately. Update the magnetic figures in `README.md` and `docs/transport-balance.md` from measured windows, labeling older results.
- [x] 4.3 Benchmark the same factory and measurement windows with magnetic freight disabled, enabled but unbuilt, fully idle and running a small shuttle. Compare active results with `dd72dd2`; report engine, unit counts and update times for both profiles. Check negligible idle overhead, no motion callbacks after drain and no dependence on dormant track length. Investigate regressions rather than lowering the motion cadence.
