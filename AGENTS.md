# Transportation Galore

## When asked for the next transport method

1. Review this mod and research similar Factorio mods before choosing one new way to move items, fluids or players. Borrow ideas, not assets.
2. Use one branch, one OpenSpec change and one pull request. Follow the design criteria in `openspec/config.yaml`. Keep this on-request workflow here.
3. Implement the complete trip in `transportation-galore/`.
4. Test delivery and an unavailable destination in Factorio. Check for lost or duplicated cargo or stranded players. Test save and reload if a trip stores state.
5. Document a working example in `README.md` and attach a short in-game demonstration to the PR.

Start only on request. Do not schedule work or make up skipped weeks.

## Implementation

- Prefer native Factorio simulation over Lua. Use filtered events where possible, avoid repeated world scans and stop tick handlers when they have no work.
- Prefix new prototype names with `tg-`. Group each method's code and assets together. Share code only when methods actually need it.
- Create original industrial artwork that fits Factorio. Keep editable Blender sources outside the mod package.

## Verification tools

- Keep packaging simple. Use a small script to build a versioned ZIP from `transportation-galore/` only, using the name and version in `info.json`.
- Use a reusable headless test harness with isolated saves and mod directories for the base game and Space Age.
- Reuse the same benchmark setup for the baseline, no units built, idle units and a small active installation. Report the engine version, unit counts and update time.
- Use the graphical client to check visuals and record the gameplay demonstration.
