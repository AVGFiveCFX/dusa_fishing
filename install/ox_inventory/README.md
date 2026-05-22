# ox_inventory — Dusa Fishing items

## Quick install

1. Open `ox_inventory/data/items.lua`.
2. Copy every entry from `items.lua` in this folder into that file (merge keys; do not duplicate names).
3. Add PNG icons under `ox_inventory/web/images/` (filename = item name, e.g. `worm.png`).
4. Restart `ox_inventory` and `dusa_fishing`.

## Exports (must match resource folder name)

| Item | Export |
|------|--------|
| `rod_1` … `rod_4` | `dusa_fishing.useRod` |
| `worm`, `shrimp_lure`, `illegalbait` | `dusa_fishing.useBait` |
| `tackle_box` | `dusa_fishing.useTackleBox` |

`consume = 0` on baits/rods because the script removes or toggles items itself.

## Optional: merge via fxmanifest

Some servers load extra item files from `ox_inventory`. If you use a custom items loader, point it at `items.lua` here instead of editing the main file.
