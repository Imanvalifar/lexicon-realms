# Living background coverage

All 60 AVIF illustrations have hand-placed motion profiles. The 22 islands have 10 stages each and can be played in either world. The same campaign stage resolves to the same landscape across all six game modes. The art inventory covers 148 adult and 91 children's game images, including 169 SVGs, six map markers and four game-piece sheets. The AVIFs account for 3,877,967 bytes. The animation layers add no raster files.

## Where the player sees them

| Surface | Background behavior |
| --- | --- |
| Journey | The hero sanctuary follows the recommended island. The figure, gradient and controls sit above the effects. |
| World selection and companion armory | The academy and meadow use their own light and atmosphere, with a separate world choice for each card. |
| Map, island notice and atlas | Each route has three independently visible panels. Small landscape previews use 176 px decodes and sparse motion. |
| Orchard Rush, Prism Putt, Treasure Quest | Each Flutter board uses the current stage landscape. Practice uses village, archive and harbor for adults, meadow, beach and meadow for kids. |
| Spell Forge, Rune Bridge, Boss Battle | Transparent Flame playfields sit above the cached landscape. Practice uses forge, grove and academy for adults and storybook, meadow and storybook for kids. The bridge river and portal follow the simulation clock. |
| Home shell, placement intro and exam, results, store, book and story libraries | Procedural starlight in the adult world and slow cloud wisps with pollen in the kids’ world. The shell's animation stops under the map. |

Launch icons, operating system splash imagery, hero layers, markers, HUD art and game pieces are outside the environmental pass. The trail is stationary to keep it aligned with touch targets.

## Landscape profiles

The source aspect ratio determines the center crop. All positions are relative to the original painting. The effect canvas clips to the view.

| World | Scene | Motion | Protected details |
| --- | --- | --- | --- |
| Adult | academy | Stars, moonlight and petals | Moon silhouette, towers and steps |
| Adult | archive | Two falls, violet light and glints | Floating islands, papers and brass rings |
| Adult | dunes | Sand, moving haze, pool ripples and hourglass light | Flags, palms and hourglass frame |
| Adult | forge | Embers, plume above the volcano and molten glow | Dragon, arches and rock |
| Adult | frost | Snow, reflections, ice glints and a narrow fall | Ice palace and aurora |
| Adult | grove | Three cascades, butterflies, pollen and leaves | Tree canopy and stone gate |
| Adult | harbor | Sunset haze, water glints, two lanterns and petals | Lighthouse, rigging and hulls |
| Adult | village | Leaves, two warm lights, river and spray | Water wheel, house and bridge |
| Kids | beach | Cloud wisps, waves, warm light, pollen and butterflies | Lighthouse and origami boat |
| Kids | meadow | Window and hanging light, petals, pollen and butterflies | Tree house, fruit and swing |
| Kids | snow | Snow, chimney wisps, window glow and ice glints | Igloo, small houses and snowy banks |
| Kids | storybook | Magical orbs, stars, window light and butterflies | Book, rainbow and moon |

## Map panels

The table uses the landmark keys in [map_scenery.dart](../lib/features/home/presentation/widgets/map/map_scenery.dart). Each cell represents a separate source image and profile. The banks retain their authored width on wide views. A piecewise transform expands the middle channel, and the effects fade out before the lower overlap.

| Landmark | Adult world | Kids’ world |
| --- | --- | --- |
| bakery | Petals, oven glow and harbor water | Petals, bakery window and butterflies |
| bazaar | Airborne sand, brass glints and lights | Sand, stall lights and sparkles above the goods |
| beacon | Dust, beacon glow and shore ripples | Pollen, red lighthouse glow and sailboat wakes |
| brook | Falls, pool, pollen and butterflies | Two-tier stream, petals and butterflies near mushrooms |
| canopy | Leaves, pollen, tree-house light and butterfly | Pollen, butterflies and two tree-house lights |
| citadel | Torch embers, two flames and gold glints | Petals, crown glints and butterflies by the toy castle |
| clock | Petals, dial glints and canal water | Petals, creek, lamp and cuckoo-clock glints |
| cloth | Leaves, petals and pollen between stalls | Pollen, petals and a butterfly near the fabric |
| coral | Ripples, bubbles and shell glints | Ripples, bubbles and coral glints |
| foundry | Forge sparks, smoke and molten light | Pollen, workshop lamp and toy sparkles |
| glacier | Snow, ice shimmer and blue light | Snow, castle window and ice glints |
| guardian | Pollen, leaves, crystals and butterfly | Petals, two crystal clusters and butterflies around the panda |
| lava | Dragon glow, embers and red crystals | Petals, sugar-crystal glints and butterflies near the cake |
| library | Magic, library windows and glints | Book lights, sparks and glowing windows |
| lodge | Snow, two cabin lights and chimney plume | Snow, cabin lights and a soft plume |
| market | Dust, leaves and pollen | Butterflies, drifting leaves and pollen near fruit |
| mill | Leaves, butterflies, window light and wheel spray | Pollen, petals and butterflies in the garden |
| oasis | Blown sand, water, spray and leaves | Sand, pool, waterfall and bubbles near elephants |
| orrery | Stars, sphere light and golden core | Stars, orbital shimmer and observatory window |
| portal | Arcane light, portal pulse, falls and glints | Stars, rainbow doorway light and petals |
| railway | Snow, locomotive steam, station glow and glints | Snow, toy train steam, headlight and station lamp |
| sails | Current, wakes and sunlight | Ripples, glints and bubbles between toy boats |
| shipyard | Harbor ripples and dock light | Ripples, reflections and bubbles by the quay |
| sphinx | Two layers of dust and gold glints | Sand, headdress glints and a butterfly near the kitten |

**Remaining artwork needs.** No scene is missing a profile. Separate cutouts and clean plates would be needed to articulate the painted animals, doors, awnings, foliage, flags, sails, water wheels or windmill blades. Those forms remain still. The renderer never warps or duplicates the illustration to simulate movement.

## Implementation and extension

1. Put new opaque or alpha-bearing AVIF artwork under the appropriate world. Keep the existing source aspect for any replacement unless the profile is updated too.
2. In [scenery.dart](../lib/core/environment/scenery.dart), add a landscape with its actual width divided by height, or a panel to the correct world catalog. Each field supplies a motion type, count and source rectangle in percentages. Speed and scale are optional. A zero-size field locates a fixed light.
3. Link a landscape through `RealmArt.resolve` or a panel through `MapArtStyle.landmarks`. Check the narrowest crop and the bottom overlap. The [renderer](../lib/core/environment/scenery_renderer.dart) contains no asset paths.
4. Run the tests below and review the result with reduced motion both on and off.

[LivingLayer](../lib/core/environment/living_layer.dart) isolates repainting from the base image and game UI. Paths, shaders and motion parameters are reused. The image provider retains ten recently used full-size keys and skips live or pending images when evicting old landscapes. Thumbnails use the regular image cache. Island selection warms the next three panels before switching. The clock stops when its app, tab, route or scroll area is inactive. It discards elapsed time while paused, bounds a long frame to 50 ms, and fades optional effects down when frames repeatedly miss the display cadence. Reduced motion removes the environmental painter. No simulation input, gameplay timer or score depends on the environment clock.

Small web characters reuse up to 24 cropped textures made from their SVG layers. Larger views retain vector rendering. Each transform, including blinking, still runs separately. The Chrome probe compares both starting characters against the source vector layers after the session measurements.

## Verification

- `flutter test test/svg/world_inventory_test.dart` verifies world ownership, all reachable sprites and campaign coverage. It rejects missing art, unused images and identical files within or across worlds.
- `flutter test test/widget/animated_art_test.dart` decodes every AVIF and compares the original and two animated frames at two aspect ratios. It checks visible pixel differences, overlay coverage, overlap protection and balanced canvas saves.
- `flutter test test/widget/living_layer_test.dart` checks pause, resume, motion preferences, scrolling, quality recovery and retained clock state.
- `flutter test test/widget/game_hero_integration_test.dart` exercises six real session boards in both worlds and rotates through phone sizes. Map tests cover stage alignment, camera and hero movement.
- `python3 tool/profile_living_web.py` builds an independent release entry point, exercises production scenery widgets in local headless Chrome, verifies frame changes, measures 90 delivered frame intervals per sample and checks image-cache references after 30 more scene switches. A second pass loads the bundled vocabulary seed and mounts the world selector and all six game session pages. It waits for the HUD to enter play and for the environmental clock to advance. The shipping client uses its own entry point. The Flutter release workflow logs these results under `SCENERY`.

### Measured cache and frame delivery

The [December 28 Chrome run](https://github.com/Imanvalifar/lexicon-realms/actions/runs/52238847847) used 90 delivered frames per sample on a GitHub runner with SwiftShader. All 60 motion checks passed. After all backgrounds had been visited, decoded image-cache bytes held steady at 19,100,064 over 30 additional switches, down from 104,191,344 before the retention limit. Live and pending image counts were zero after unmounting. Clearing the cache released the remaining entries.

| Sample before web shadow tuning | Mean FPS |
| --- | ---: |
| Grove / Snow | 59.2 / 59.4 |
| Adult map / Kids’ map, stationary camera | 53.1 / 60.0 |
| World selector | 21.5 |
| Orchard Rush / Rune Bridge / Treasure Quest | 59.3 / 49.7 / 43.9 |
| Spell Forge / Boss Battle / Prism Putt | 49.0 / 47.0 / 46.2 |

The selector was the slowest sample. The next revision uses offset shadows on the web selector, game prompt and Prism Putt controls to avoid repeatedly compositing large blurred regions. See the [latest release run](https://github.com/Imanvalifar/lexicon-realms/actions/workflows/flutter.yml) for the corresponding measurements.

Frame rates vary with hardware and browser load. The first software WebGL pass isolates scenery. Session samples include the game, characters and HUD, with audio off and no input during timing. Cache counters track retained Flutter images and do not measure total process or GPU memory. Physical 60 Hz and 120 Hz device profiling and iOS visual review remain release checks for a device lab.
