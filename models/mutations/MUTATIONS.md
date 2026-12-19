# Brainrot Fighter — how mutated eggs look (Golden / Rainbow)

On the egg field, every field egg can also spawn **Golden** or **Rainbow**. A mutated egg is the base egg's 3D model
plus extra see-through layers that spin, a white shine every few seconds and small sparkles. This file explains how
to draw one exactly as the game does. All the numbers are in [`mutations.json`](mutations.json). They are generated
from the game's config every time this site is built, so read the numbers from the JSON and don't copy them from here.

Files in this folder:

| file | what |
|---|---|
| `mutations.json` | every number below, plus the list of mutated eggs (`MutatedEggs`) |
| `GoldSum.png`, `GoldDiff.png` | Golden gradient (dark amber → pale gold → back), tiles seamlessly |
| `RainbowSum.png`, `RainbowDiff.png` | Rainbow gradient (red → pink → back), tiles seamlessly |
| `sparkle.png` | white 4-point sparkle sprite (stand-in for Roblox's built-in sparkle texture) |

The `Sum` image is `f((x + y) mod 1)` and `Diff` is `f((x − y) mod 1)`, where `f` goes through the colours and back,
so `f(1 − t) = f(t)`. Egg layers only use `Sum`. `Diff` is only needed to paint flat faces (brainrots, decorations).
Use linear filtering and repeat wrapping for these 4 images. They are smooth gradients, not pixel art.

## Conventions

- **Transparency** is Roblox style: 0 = opaque, 1 = invisible. Opacity = `1 − Transparency`.
- **Colours** are sRGB 0–255.
- **Studs**: in the game a field egg is `EggHeightStuds` (3.6) studs tall. The egg glb files are 1.2796 units tall,
  so 1 stud = `StudToGlb` glb units.
- **Time** is in seconds. Angles: Y is up, right-handed (same as glTF).

## 1. Which eggs

`mutations.json → MutatedEggs`: one entry per mutated egg, with `Id` (`<BaseId>_<Mutation>`, e.g. `ThunderEgg_Golden`),
`Name` (Portuguese name used in the game), `BaseId`, `Mutation` (`Golden` or `Rainbow`) and `Glb` (the base egg's model,
`eggs/<BaseId>.glb`). The Diamond egg never spawns mutated. In `index.json` the base eggs that have mutated versions
list them in `Mutations`.

Field chance per egg-field swap: `Mutations.<id>.FieldChancePerSwap`. A mutated egg is never smaller than a random
value between `MutatedEggMinSize[0]`% and `MutatedEggMinSize[1]`%.

## 2. The shell (the base egg)

Draw the base egg glb as usual, then **multiply** the shell texture by `Egg.ShellTint` (in the game this is the mesh's
vertex colour).

## 3. Layers on top of the shell

`Egg.Layers` lists the layers in drawing order (first = closest to the shell). Every layer:

- uses **the same shape as the shell** (same geometry, same UVs), scaled by `Scale` around the egg's centre;
- is see-through with `Transparency`, drawn after the shell. Don't write depth for it, otherwise the layer above
  would be hidden;
- `Texture` = image mapped with the shell's UVs. The egg UVs go from u = −1 to 0, so use repeat wrapping. The UVs
  follow the glTF convention: if you load the image on its own, don't flip it vertically. A layer that has a texture
  shows the image (multiplied by its colour, normally white). A layer without a texture is a plain `Color`;
- `Material` / `Reflectance`: `Metal` with `Reflectance` 0.3 is a shiny, reflective gold. In PBR terms, about
  metalness 0.7–0.9 and roughness 0.3–0.4 with an environment map. `SmoothPlastic` is a normal matte-ish surface,
  not metallic;
- `SpinTurnsPerSecond`: the layer spins around the egg's vertical axis through its centre, angle
  `−time × SpinTurnsPerSecond × 2π` radians (so a negative rotation around +Y). 0 = still. The shell itself does not
  spin.

**Golden** has 2 layers:
1. `MutationLayer`: plain gold metal, scale 1.03, half transparent, still.
2. `MutationStripeLayer`: `GoldSum.png`, scale 1.045 (always a bit bigger than layer 1, so the two never overlap),
   half transparent, spinning.

**Rainbow** has 1 layer:
1. `MutationLayer`: `RainbowSum.png`, scale 1.03, Transparency 0.55, spinning.

## 4. The shine (white flash)

`Egg.Shine`: `Every`, `Duration`, `Color`. Each egg has its own timer:

```
first shine starts at a random time between 0 and Every (each egg on its own rhythm)
a shine lasts Duration seconds:  t = (now − start) / Duration  (0 → 1)
glow = sin(t · π)               (0 → 1 → 0)
when it ends, the next one starts Every seconds later (period = Duration + Every)
```

While it lasts, each layer changes by its `OnShine` (outside a shine, glow = 0 and nothing changes):

| OnShine field | effect |
|---|---|
| `ColorMix` | colour = lerp(`Color`, `Shine.Color`, glow × ColorMix) (Golden metal layer: it turns almost white) |
| `TransparencyFade` | Transparency = T + (1 − T) × glow × TransparencyFade (Golden gradient layer: fades out, so the white of the metal layer under it shows **on top of** the gold) |
| `TransparencyClear` | Transparency = T × (1 − glow × TransparencyClear) (Rainbow: the layer gets stronger) |
| `Brighten` | image colour × (1 + glow × Brighten) (Rainbow: the gradient gets brighter, values above 1 are fine) |

T = the layer's `Transparency`.

## 5. Sparkles

`Egg.Sparkles`. Every random `Every[0]..Every[1]` seconds a burst of `Count` sparkles:

- **Where**: each sparkle starts at a random point (uniform) inside the bounding box of one of the layers, picked at
  random (≈ the egg's box × 1.03).
- **Size**: `peak = clamp(H × SizeOfHeight, SizeClampStuds[0], SizeClampStuds[1])` studs. H is the height of the egg
  model in studs, egg plus decorations: 3.6 for a normal-size egg, so peak ≈ 0.65 studs. Each sparkle's width over
  its life follows `SizeCurve` (pairs of life fraction and fraction of peak, linear in between: 0 → peak at 25% →
  0).
- **Life**: random `Lifetime[0]..Lifetime[1]` s.
- **Motion**: random direction over the whole sphere, starting speed random `SpeedTimesSize[0..1]` × peak studs/s.
  The speed halves every `1 / Drag` s (Roblox drag: v = v0 · 2^(−Drag · age)). Upward acceleration of
  `RiseTimesSize` × peak studs/s².
- **Spin**: starting angle random `Rotation` (degrees), spin speed random `RotSpeed` deg/s. The sprite always faces
  the camera.
- **Fade**: `TransparencyCurve` (opaque until 70% of its life, then fades out).
- **Colour**: Golden uses `Colors` as a gradient over its life (0, 0.5, 1). Rainbow has `RandomHue`: one random hue
  per sparkle, with that saturation and value, the same for its whole life.
- **Glow**: `LightEmission` 1 = fully additive (Golden), 0.4 = mostly normal blending with a bit of additive
  (Rainbow). The colour is multiplied by `Brightness`.
- **Texture**: `sparkle.png`.

Sparkles only show in the world. Card previews in the game's menus only get the shine.

## 6. Decorations (and mutated brainrots)

Most egg glbs have no decorations. `CrystalEgg.glb` has its ice base. In the game an egg's decorations (nest, ice,
lightning...) mutate too, in the same way as a mutated brainrot. This is `Mutations.<id>.Decor`:

- **Golden**: each solid block becomes gold metal (`PartColor`, `Material`, `Reflectance`). Its own texture is drawn on
  top, multiplied by `TextureTint`, with `TextureTransparency` (pixel ≈ mix(metal, texel × TextureTint,
  1 − TextureTransparency)). Then the gold gradient goes over everything (`Stripes`, see below). Neon parts stay
  glowing, only their colour turns gold. Textured mesh pieces (the Crystal egg's inner core) are just tinted by
  `TextureTint`.
- **Rainbow**: blocks keep their own colours and textures (opaque). The rainbow gradient goes over them (`Stripes`).
  Mesh pieces don't change.

**Gradient over decorations / brainrots** (`Decor.Stripes`): it runs through the whole model as if it were one piece:

```
p = point in the model's own space (origin: egg centre for eggs, centre of the feet for brainrots)
H = model height
t = dot(p, normalize(Direction)) / H × Spread − time × SpeedTurnsPerSecond
gradient colour = f(t mod 1)          (f = the Sum image along its first row, or along any line where x + y = t)
drawn on top with opacity 1 − Transparency
```

**Shine on decorations** (`Decor.Shine`): a light band crosses the model diagonally. It is not the egg's flash, and it
has its own timer, with the same `Every` / `Duration` rule:

```
along = (y + (x + W/2) × 0.5) / (H + W × 0.5)    (x, y in the model's own space; W = model width, H = height)
front = −Width + t × (1 + 2 × Width)              (t = 0 → 1 over Duration)
k     = smoothstep(clamp(1 − |along − front| / Width, 0, 1))
block colour   = lerp(PartColor, Shine.Color, k × PartMix)
texture tint   = lerp(TextureTint, Shine.Color, k × TextureMix)
gold gradient  Transparency = T + (1 − T) × k × ShineFade   (Golden only: the white shows on top of the gold)
```

The game measures `along` once per block (at its centre). Measuring per pixel gives a smoother band of the same
size. Decorations also get their own sparkles (same `Sparkles` rules).

## 7. On the egg field (not needed in a viewer)

A beam of light rises from a mutated egg: `Egg.FieldBeam`. Golden uses a fixed colour, Rainbow cycles the hue.
