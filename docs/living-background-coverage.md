# Living background coverage

All 60 original AVIF illustrations have registered motion masks and separate atmospheric profiles. The 22 islands have 10 stages each and can be played in either world. The same campaign stage resolves to the same landscape across all six game modes. The art inventory covers 148 adult and 91 children's game images, including 169 SVGs, six map markers and four game-piece sheets. The AVIFs account for 3,877,967 bytes. The 60 masks, 15 shared terrain extensions and two windmill sheets add 1,870,914 source bytes. The original paintings are unchanged.

## Where the player sees them

| Surface | Background behavior |
| --- | --- |
| Journey | The hero sanctuary follows the recommended island. The figure, gradient and controls sit above the effects. |
| Legacy world selection and companion armory | The academy and meadow use their own light and atmosphere, with a separate world choice for each card. |
| Map, island notice and atlas | Each route has three independently visible panels. Small landscape previews use 176 or 352 px decodes according to device pixel ratio, with sparse motion. |
| Orchard Rush, Prism Putt, Treasure Quest | Each Flutter board uses the current stage landscape. Practice uses village, archive and harbor for adults, meadow, beach and meadow for kids. |
| Spell Forge, Rune Bridge, Boss Battle | Transparent Flame playfields sit above the cached landscape. Practice uses forge, grove and academy for adults and storybook, meadow and storybook for kids. The bridge river and portal follow the simulation clock. |
| Onboarding | The five-step start flow has a procedural aurora and no AVIF backdrop. Its accessibility controls remain intact. |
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

The table uses the landmark keys in [map_scenery.dart](../lib/features/home/presentation/widgets/map/map_scenery.dart). Each cell represents a separate source image and profile. The banks retain their authored proportions. Wider views reveal more of a precomputed clearing. The effects fade before the lower overlap. These tables describe the supplementary details. See [the motion annotations](../tool/scenery.json) for the exact displacement, light and exclusion regions.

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
| mill | Turning sails, wheat, leaves, window light and wheel spray | Turning sails, flowers, pollen and butterflies |
| oasis | Blown sand, water, spray and leaves | Sand, pool, waterfall and bubbles near elephants |
| orrery | Stars, sphere light and golden core | Stars, orbital shimmer and observatory window |
| portal | Arcane light, portal pulse, falls and glints | Stars, rainbow doorway light and petals |
| railway | Snow, locomotive steam, station glow and glints | Snow, toy train steam, headlight and station lamp |
| sails | Current, wakes and sunlight | Ripples, glints and bubbles between toy boats |
| shipyard | Harbor ripples and dock light | Ripples, reflections and bubbles by the quay |
| sphinx | Two layers of dust and gold glints | Sand, headdress glints and a butterfly near the kitten |

## How the image moves

[EnvironmentImage](../lib/core/environment/environment_image.dart) uses the existing AVIF provider and borrows the decoded image from Flutter. [LivingLayer](../lib/core/environment/living_layer.dart) requests the mask when the scene can animate. Its clock drives both image motion and the original atmospheric painter. The clock stops offscreen, behind another route, in an inactive tab and during application suspension. Either accessibility motion flag selects the still painting.

[EnvironmentRenderer](../lib/core/environment/environment_renderer.dart) shares one compiled [fragment program](../shaders/environment.frag) and keeps separate sampler bindings for each painting. Sampling uses local source pixels. The two velocity channels move water, falls and molten material. Wind bends vegetation and fabric with a spatial phase offset. Radiance pulses and moving shadows modulate existing light. The shader clamps source sampling and preserves premultiplied alpha. Procedural skies have no source painting and retain their existing renderer.

The two windmills have independent, registered sheets. Each pairs a small restored background with four copies of the original intact sail and its painted spindle. The two roof plates in `tool/plates` were generated from crops of the corresponding paintings. They are only build inputs. The rotor and plate are composited together beneath the adjacent panel. Reduced motion uses the untouched mill. Painted characters, doors, wheel structures and load-bearing architecture stay fixed.

### Layout and memory

Map space uses 492 × 1024 source pixels per panel at a vertical pitch of 864. Left and right banks translate apart, with the original 56 px on each side of the join feathered into a centered crop of a 1024 × 1024 clearing. Both axes have the same scale. The full width is capped at 1404 source pixels by increasing scrollable height on wider screens. The existing road, hero and stage markers continue to share one spline. Narrow maps use a center crop. Where a subject crosses the overlap, its lower panel supplies a foreground outline. The panel above clips only that shape out of its translucent fringe. This keeps the hedgehog in front of the basket on Wildpaw Isle and Emerald Wilds. The same clip applies in shader, mesh and still modes without another decoded texture.

The camera follows the hero when centered, and preserves a manually inspected section across resizing. Landscape paintings use a uniform cover crop.

The road and scenery scroll behind the map header. The interactive layer uses a paint-time clip that tracks the scroll position and moves a platform’s caption and stars out of view with it. The HUD breakpoint includes safe-area padding and the side gutters. Noto Sans Arabic is bundled as a fallback for Persian labels and the graphics selector, including on an offline CanvasKit install. Its [SIL Open Font License](../assets/fonts/NotoSansArabic-OFL.txt) is packaged with it.

Masks are roughly one third of the original dimensions per axis. The scenery cache uses a 20 MiB retention budget. It counts a panel as 2 MiB, a clearing as 4 MiB, and auxiliary textures by decoded size. Active and pending images can exceed this budget during transitions. Preview images use Flutter's ordinary cache. The normal renderer samples the painting and mask, with a clearing sampler only needed for extended areas. A scene owns its mask, optional rotor sheet, shaders and mesh buffers. It never disposes the parent Image's borrowed handle.

### Quality and fallback

Settings persist an optional `environmentQuality` field. Older saves and unknown presets use Automatic. The limits below apply to painting, independently of simulation timing.

| Preset | Paint rate ceiling | Main path |
| --- | ---: | --- |
| Automatic | 60, 30 or 24 Hz | Sustained cadence pressure lowers particle density and selects a textured mesh. Recovery is slower and uses a separate threshold. |
| Low | 24 Hz | Mesh, sparse atmosphere |
| Medium | 30 Hz | Mesh, moderate atmosphere |
| High | 60 Hz | Shader |
| Ultra | Display rate up to 120 Hz | Shader, full atmosphere |

[MotionMesh](../lib/core/environment/motion_mesh.dart) reads the mask once and samples it on a roughly 16 px grid. It updates UVs and vertex colors only for active nodes. The mesh retains the painting at native resolution. Fine reflections and lighting are simpler than in the fragment program. Thumbnails keep a small shader or use their static image. If a shader fails, full scenes try the mesh. If a mask or both backends fail, the original art and atmospheric details remain. Diagnostics are issued once per resource. A failed clearing decode falls back to a uniform crop. No gameplay logic depends on the environment.

### Adding or replacing artwork

1. Place an AVIF in its world and register the route in `MapArtStyle.landmarks` or `RealmArt.resolve`. Keep the panel overlap and trail clear. Add supplementary atmospheric fields to [scenery.dart](../lib/core/environment/scenery.dart).
2. In [scenery.json](../tool/scenery.json) use a world, folder and name relative to `assets/images` without a suffix. Set biome and wind, plus a shared ground type for panels. A swatch is an unobstructed source rectangle in pixels. Use null to borrow the other swatches for the same world and material.
3. Mask rectangles and polygons use percentages of the untrimmed painting. The generator gates leaves, flowers, grass, water, falls and lava by local color. Fabric and sway taper at the bottom. Flow entries start with horizontal and vertical velocity followed by the polygon. Lights use center and radius in percent of width. Protect zones veto motion. Optional rotors specify pivot, radius, blade contour, hub, plate placement and angular speed in source units. An optional `foreground` polygon traces an object in the top 160 source pixels of a panel, on a single bank. Use `[x, y]` pairs in original pixels. Keep the subject inside a motion protection zone so its edge stays registered.
4. With Python 3.11+, NumPy, SciPy and Pillow 12+ with AVIF support, run `python3 tool/prepare_scenery.py`. Commit the generated Dart catalog, masks, ground and any required layer assets. PNG red encodes lateral flow around 128, green downward flow, blue emission, and inverse alpha the free vegetation weight. Alpha stays at least 128 to preserve color precision. The generator quilts native-scale swatches with overlapping minimum-error patches. Inspect both joins and the alpha boundary before shipping.

## Verification

- `python3 tool/prepare_scenery.py --check` compares the source inventory, generated definitions, decoded mask values and texture dimensions.
- `flutter analyze --no-fatal-infos` and `flutter test --no-pub` exercise the campaign, both rendering backends, still fallback, disposal, motion settings, quality changes, six boards, resizing and hero interaction. [The artwork tests](../test/widget/animated_art_test.dart) compare frames with the atmospheric renderer switched off before checking the effects separately.
- `python3 tool/build_web_release.py` stages a locally servable version with one universal CanvasKit runtime. The native seed, alternate web engines and symbols are excluded. The renderer and artwork require no external host. A browser still needs access to a served copy of the app.
- `python3 tool/profile_living_web.py` exercises production widgets in local headless Chrome with software WebGL. It checks shader binding, coverage and pixel changes, then logs 90-frame samples, intervals over 25 ms and image-cache counts after 30 switches. The cache counter excludes allocator, JS heap and GPU memory. The environment samples exclude startup and capture work. Session samples include game logic, HUD and characters.

Physical GPU timing, battery use, Apple and Windows rendering and store package sizes require platform-specific checks. The Chrome software renderer measures delivered browser frames. It does not certify 60 Hz on a phone.
