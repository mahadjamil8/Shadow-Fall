GLIMMER LOOT - Free Animated Pixel Art Pack 64x64
by AssetStash

8 animated 64x64 sprites with soft 3D-style shading:
  coin_spin      8 frames  loop   gold coin turning on its axis
  gem_float      8 frames  loop   faceted gem hovering and turning, with a twinkle
  potion_bubble  8 frames  loop   glass flask, sloshing liquid and rising bubbles
  heart_beat     6 frames  loop   double-beat heart (health / life)
  magic_orb      8 frames  loop   crystal ball with swirling energy and orbiting motes
  torch_flame    8 frames  loop   standing torch with flickering flame and embers
  chest_open     8 frames  once   chest rattles, opens and shows its gold
  slime_idle     8 frames  loop   squash-and-stretch slime

FOLDERS
  with_shadow/   sprites with a soft ground shadow (semi-transparent pixels)
  no_shadow/     the same sprites without the shadow, for your own shadows
    frames/      every frame as its own 64x64 PNG
    sheets/      one horizontal strip per animation + JSON (frame rects,
                 per-frame duration in ms, loop flag)
    sheets_4x/   the same strips upscaled 4x with crisp pixels
    atlas.png    everything in one image, one animation per row (+ atlas.json)
  preview/       GIF previews at 4x and a sheet with every frame

TIPS
  - Scale by whole numbers (2x, 3x, 4x) with nearest-neighbour filtering
    (Godot: Filter Off / Nearest; Unity: Filter Mode Point, Compression None;
    GameMaker: turn off interpolation).
  - Light comes from the top left on every sprite, so they all fit together.
  - The torch and the magic orb have a soft glow halo around them. Every other
    sprite has a clean outline and nothing outside it except the optional shadow.
  - chest_open plays once; hold the last frame to keep it open.

LICENSE
  Free for personal and commercial games. Don't re-upload or resell the
  sprites themselves. Full text in LICENSE.txt (English + Polish).
