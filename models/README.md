# Brainrot Fighter — 3D models

Every egg and brainrot of the Roblox game **Brainrot Fighter**, free to download.

- [`index.json`](index.json): the list. Each entry has `Id`, `Name` and `Files` (paths relative to this folder).
  Brainrots also have `Rarity`, `Bones` and `Animations`; eggs have `Where` and `Price`.
- **New looks**: brainrots with a new model and texture have `"New": true`; `NewBrainrots.List` has all their ids.
  `"InGame": false` = the new look is not in the game yet.
- `"DefaultMutation": "Golden"` (Beegy): it is never normal, always Golden or Rainbow. Its Golden keeps the model's own
  colours (no gold layers, only the sparkles).
- Viewer: open this folder in a browser (`index.html`); `?id=<Id>` shows only one model.

| file | what |
|---|---|
| `*.glb` | glTF 2.0 binary with the texture inside (Blender, three.js, Unity, Godot, Roblox Import 3D...) |
| `brainrots/<Id>/<Id>.bbmodel` | original Blockbench project |
| `brainrots/<Id>/<Id>.animation.json` | animations (Blockbench / Bedrock format; bone names = glb node names) |
| `*.png` | textures (pixel art: use nearest-neighbour filtering) |
| `eggs/egg.obj` | mesh with UVs of every egg except the Diamond (`DiamondEgg.obj`) and Nature (`NatureEgg.obj`) eggs |
| `eggs/uv/*.png` | UV layouts to paint over: `egg.png` (every egg that uses `egg.obj`), `DiamondEgg.png`, `NatureEgg.png`, `CrystalIce.png` (ice of the Crystal egg); `Files.uv` in `index.json` says which one |

Brainrot glb: 16 Blockbench pixels = 1 unit, feet at y = 0, one node per bone, no animation baked in.
Egg glb: 1.2796 units tall, centred. The Crystal egg has two layers (transparent shell + inner core).

Mutated eggs (Golden / Rainbow): [`mutations/MUTATIONS.md`](mutations/MUTATIONS.md) explains how to draw them exactly like
the game (see-through layers over the egg, gradient images, spin, white shine, sparkles); every number is in
[`mutations/mutations.json`](mutations/mutations.json), the images are in `mutations/`. `index.json → MutatedEggs` lists them.

Links:
- `https://mmds1.github.io/brainrot-simulator/models/index.json`
- `https://mmds1.github.io/brainrot-simulator/models/eggs/<Id>.glb`
- `https://mmds1.github.io/brainrot-simulator/models/brainrots/<Id>/<Id>.glb`
