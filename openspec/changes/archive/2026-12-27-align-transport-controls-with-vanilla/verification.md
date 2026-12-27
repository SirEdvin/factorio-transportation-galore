# Transport controls — implementation checks

Factorio 2.1.25, base and Space Age. The unreleased player ZIP includes the
root LICENSE. SHA-256: `b9aa91b1d1c511686e8c6aa4ed90cc0310ff72f04840b06a7520f809854cade2`.
This is not the published ZIP of the same version. Use a separate mods
directory and a copy of the save. See the [upgrade notes](../../../../README.md).

## Windows

The graphical clients ran at 1280×720, at 100% and 75% UI scale in both
editions. Each row below has local, externally wired and disconnected
captures from the same open window. `transport-windows` uses real clicks
and Escape; the companion attaches and removes a red wire. The vanilla
fast inserter and roboport are the reference windows. The separate
`transport-shortcuts` check opens each shortcut and clears focus or the
cursor before the next one.

| Method | Window checked | Interaction or shortcut |
|---|---|---|
| Brigade | Crane, link list and circuit pane | Select endpoints; Escape restores the same window |
| Flumes | Pump reserve and channel | Four native slots, compact panel, Pass/Take/Put |
| Couriers | Loader with native stock | Ctrl+Shift+G, close back to play |
| Biters | Colony loader and gate | Link shortcut puts the tool on the cursor; Q clears it |
| Exchange | Chamber inventory and circuit settings | Panel recenters when the wire changes |
| Postal | Post stock and green condition | Manager shortcut, close without Save |
| Magnetic | Station inventory | Ctrl+Shift+M on coil, switch and empty ground for recovery |

The review sets include the English labels, native inventory panes and
shortcut states. No duplicate settings window or leftover Apply/Save action
was observed. Narrow pump windows stack the circuit pane below the controls.
Captures were supplied separately for review, not bundled or treated as user
approval.

Focused interaction checks during development complement the window sweep:
`flume-focus` exercised filter removal, Shift transfer, split and drag,
permission revocation during an edit and loss of focus on deconstruction.
`brigade-window` and `flume-wires` used two connected players in both
editions. Independent windows stayed usable; editing a linked peer invalidated
the stale view and cleared targeting. These checks were not repeated at every
scale after the layout adjustments.

## Recovery and plans

- `transport-suspension` cold-loaded a loaded mail rack, a carrying worker,
  a moving shell and synchronizing chambers with the corresponding method
  separately disabled. A powered crane still delivered 30 plates. Recovery
  and re-enable checks accounted for mail and kits, the worker and its
  energy, the shell and ore, and both chamber inventories. Held requests
  did not replay the exchange; a fresh pair of requests succeeded.
- `courier-recovery` and `flume-transfer` covered the other three switches,
  including paid work, split cargo and the unaffected route. Earlier
  `brigade-recovery` and `brigade-fluid` checks covered removal and heat.
  The 0.1.2 transfer upgrade used a loop without retired equipment. The
  older courier, biter, postal, magnetic and quantum upgrade fixtures used
  0.1.1. None promises conversion of retired layouts.
- `transport-plans --direct-ticks 5000` built two copies of each of seven
  machines per edition using construction robots. A test-only bridge invokes
  the real blueprint writers because scripted capture skips the player event.
  Source stock stayed put, both copies started empty, and only the wired copy
  saw signal A = 137. Supported settings pastes were checked in both directions;
  the post was checked by construction, not settings paste.
- `item-contacts --direct-ticks 150` compared direct admission with native
  inserter pickup in both editions. The last pass used only this smoke check
  and the blueprint smoke above. No new graphical or timing runs were needed.

See [transport measurements](../../../../docs/transport-balance.md#explicit-links-and-demand-aware-delivery-unreleased)
for the earlier timed build, workloads and separate handler checks.
