# Island art and companion expansion

## Campaign landscapes

Each of the 28 islands has an exclusive landscape in each world. The same island keeps its identity across its ten lessons, all six games, atlas tile, notice and preview. Practice mode retains its existing defaults. The source of truth is [RealmArt.islands](../lib/core/widgets/realm_scene.dart).

| Island | Citadel | Animal Kingdom |
| --- | --- | --- |
| Wildpaw Isle | grove | meadow |
| Feast Harbor | banquet | shortcake |
| Emerald Wilds | greenheart | rainwood |
| Prism Reef | prismatic | rainreef |
| Hearthstone Village | village | cosyvillage |
| Tailor's Cove | silkshore | patchwork |
| Cobble Cottage Isle | lanternhouse | teacottage |
| Wayfarer's Archipelago | harbor | airmail |
| Clockwork Quay | clockport | beach |
| Apothecary Atoll | physic | mint |
| Artisan's Dockyard | dockworks | toydocks |
| Scholar's Spire | academy | storybook |
| Merchant Guild Isle | exchange | penny |
| Parley Point | echoes | seasong |
| Summit of Trials | trial | peaklet |
| Crown of Honor | honor | regalia |
| Isle of Riddles | labyrinth | puzzles |
| Astral Observatory | observatory | moonbear |
| Frostbound Fjord | frost | snow |
| Hourglass Sands | dunes | caramel |
| Wyrmfire Forge | forge | warmwing |
| Celestial Archive | archive | dreamstack |
| Stormglass Reach | stormglass | drizzle |
| Lantern Opera | footlights | puppetshow |
| Amber Basin | amberhall | nestling |
| Jade Highlands | teahouse | picniccup |
| Moonfen Crossing | mangrove | marsh |
| Kitewind Bluffs | skylark | whorl |

### Source and registration

The 12 original landscapes are unchanged. The 44 additional scenes are original OpenAI ImageGen illustrations made for this project. The art direction pairs luminous fantasy gouache with handmade felt dioramas. Each location was composed separately on a production sheet. Each full panel was exported once, with a six-pixel guard against neighbouring art, to a 756 × 500 AVIF. There are 20 new Citadel paintings and 24 new Animal Kingdom paintings. The existing 75 KiB average budget per Citadel landscape remains in effect.

The registered [mask regions](../tool/scenery.json) are authored in source percentages. For example, Clockwork Quay separates the canal current from the boat hulls and the clock dial, while Emerald Wilds keeps raindrops off the mushroom door. Use [prepare_scenery.py](../tool/prepare_scenery.py) to rebuild masks. The [atmosphere profiles](../lib/core/environment/scenery.dart) follow each painting's aspect ratio.

Stormglass Reach pairs a brass observatory above a gorge with a rain garden built around a boot. The courier follows the sag of the suspension bridge behind the near cable. The garden keeps the duck and paper boat still while the mill spillway flows. Lantern Opera pairs a maple theater with a puppet fair. The backstage scholar and the mouse walk on the rear edge of their respective stages. The two original vector masks for the Citadel encounters fit the Channel Captain and Song Envoy rigs. Animal Kingdom uses Clover and Peaches with their own hats and back pieces.

Amber Basin follows an excavation from the amber hoist to a fossil hall. In Animal Kingdom a dinosaur slide leads to a hatchery under the palms. A skink takes diagonal steps and its tail follows its hips. Jade Highlands climbs through the tea harvest. The felt route winds from a jam mill to a tower of teacups. Monarch butterflies alternate flapping and gliding over the flowers. Both routes have original vector masks for Talas and Meilin. Pip and Boba wear the new Dino Daycare and Picnic Host sets in the children’s encounters.

Moonfen Crossing follows a lost lullaby from a lantern boat past a heron fountain to a moon shrine. The felt river leads from a frog with a banjo to an otter under a patchwork sail. Fireflies flash above the water. On Kitewind Bluffs a falcon kite escapes over the mill and the wheat harvest. The toy route leads from a biplane to a sheep balloon. The bows on each moving kite follow its turn with a delay. Neyra and Avel have fitted masks. Ripple the otter and Tufty the lamb have original face and body drawings for their encounters.

The Skylark mill uses an ImageGen clean plate registered to the painted hub at (607, 102). The moving layer reuses the lower left sail around the four spokes. With motion off, the original still supplies all four sails. The felt Moonfen painting uses a separate ImageGen pass to place both ducklings clear of the level markers.

### Verification

- `python3 tool/audit_island_art.py` compares exact file hashes and 99-bit luminance DCT fingerprints against every other full illustration, reflection, and 70–90% central and corner crops. A distance of 10 bits or less flags a pair for review. This is a screening tool. Review composition, focal subjects and joins visually as well.
- `python3 tool/prepare_scenery.py --check` verifies inventory, mask registration and generated definitions.
- `flutter test --no-pub test/session/atlas_expansion_test.dart test/svg/world_inventory_test.dart test/widget/animated_art_test.dart test/widget/map_overlap_test.dart` exercises stage routing, reachable art, motion, fallback and overlap.
- `python3 tool/profile_living_web.py` checks the registered landscapes in both orientations using a software-rendered release build.

## Scrolling terrain

There are 168 unique map paintings across 56 routes. The original 48 paintings each appear on a single route. The 84 new paintings replace repeated assignments. Stormglass Reach, Lantern Opera, Amber Basin, Jade Highlands, Moonfen Crossing and Kitewind Bluffs add another 36 paintings. Each world has 28 separate wide-screen clearings. The [route table](../lib/features/home/presentation/widgets/map/map_scenery.dart) lists the landmarks from summit to shore.

| Island | Summit | Middle | Shore |
| --- | --- | --- | --- |
| Wildpaw Isle | guardian | canopy | brook |
| Feast Harbor | beacon | bakery | market |
| Emerald Wilds | owlgate | willow | apiary |
| Prism Reef | coral | sails | shipyard |
| Hearthstone Village | clock | cloth | mill |
| Tailor's Cove | velvet | indigo | bobbin |
| Cobble Cottage Isle | kitchen | hearth | pottery |
| Wayfarer's Archipelago | aerodrome | lagoon | compass |
| Clockwork Quay | carillon | ferry | quayside |
| Apothecary Atoll | elixir | spring | herbalist |
| Artisan's Dockyard | drydock | sawmill | ropes |
| Scholar's Spire | library | orrery | portal |
| Merchant Guild Isle | treasury | auction | caravan |
| Parley Point | semaphore | letters | echo |
| Summit of Trials | peak | cable | basecamp |
| Crown of Honor | throne | joust | rose |
| Isle of Riddles | sphinx | bazaar | oasis |
| Astral Observatory | zodiac | comet | stargazer |
| Frostbound Fjord | railway | glacier | lodge |
| Hourglass Sands | sundial | kites | dhow |
| Wyrmfire Forge | lava | foundry | citadel |
| Celestial Archive | cosmos | scrolls | ink |
| Stormglass Reach | tempest | cistern | mooring |
| Lantern Opera | proscenium | carousel | costumes |
| Amber Basin | frill | digsite | amberlift |
| Jade Highlands | verdure | millpond | teacart |
| Moonfen Crossing | moonroot | heron | goldprow |
| Kitewind Bluffs | haycart | windrose | kestrel |

The new ImageGen paintings were composed in sets of three with a central lane reserved for the route. Each panel uses 492 × 1024 source pixels from one illustration. The upper painting at each of the 112 joins carries a contour mask in its existing AVIF alpha channel. A graph cut follows the painted edges in the 160-pixel overlap. The blend is restricted to antialiasing and short transitions on similar textures. The original Wildpaw hedgehog retains its independent foreground clip.

When adjusting an island, edit the source-pixel guides in [map_joins.json](../tool/map_joins.json) where the automatic boundary would intersect an important object. Run these steps in order.

1. Run `python3 tool/prepare_map_joins.py` to register adjacent panels. It preserves the compressed colour stream, verifies the decoded RGB and writes the new coverage losslessly. It supports the two single-frame AVIF layouts used here.
2. Run `python3 tool/prepare_scenery.py` to register the motion masks. The safe displacement area depends on the opacity of the join. Both tools accept `--check` for verification without rewriting assets.
3. Run `flutter test --no-pub test/widget/map_overlap_test.dart test/widget/map_scenery_test.dart test/widget/animated_art_test.dart`. Review both joins in each orientation, including the first frame after rotating.

Wide views use the same three paintings and a single non-tiling clearing sampled from that route. The active route resolves this shared texture in advance so it is ready when the device rotates. In [scenery.json](../tool/scenery.json), optional `bankSplit` coordinates place the opening in unobstructed ground. The first and last 160 pixels of adjacent paintings share an identical split. Between the ends, the shader, mesh and still renderer move the opening through the lane while keeping both banks at source scale. This keeps overhanging branches together. No source sheets, contour guides or extra mask textures ship with the app.

## Home gallery

The six original Home settings each have two separately composed ImageGen paintings. The portrait camera uses 1024 × 1536 pixels and the landscape camera uses 1536 × 1024. The 12 AVIFs occupy 2,012,520 bytes together. The still image, mask, articulated layers and atmospheric fields all use one cover transform with the same focal point. The Buttonberry mill uses separately registered pivots and clean plates for its two viewpoints. Only the compiled layer textures ship with the game.

Each world offers three of these settings, its 28 island views and one option that follows the current journey. The two selections persist independently. Existing saves start on the terrace or at Buttonberry. A picker tile uses a small still thumbnail. Only the selected background runs a live scene. The foreground character and the controls stay outside the backdrop painter.

See [SanctuaryArt](../lib/core/environment/sanctuary_art.dart), the [profiles](../lib/core/environment/sanctuary_profiles.dart) and the [Home interaction test](../test/widget/responsive_sanctuary_test.dart). The test checks the bounds and hit targets of the active character and actions at 12 viewport sizes, including 844 × 390, in English and Persian.

## Wildlife and passersby

All 236 paintings have at least one passage. The 276 paths use 22 original articulated designs drawn in Dart. They include migratory swifts, gulls, owls, hummingbirds, bats, bees, moths, monarch butterflies, fireflies, dragonflies, skinks, koi, reef fish, mice, rabbits, crabs, kites, planes, balloons, couriers, climbers and scholars. Each path specifies its own endpoints, height, scale and pace in the original picture. The clock is shared with the existing atmosphere layer. The stride follows the distance walked, and wings, legs and fins have separate joints. Characters turn on their route and keep their opaque centers.

The map paths stay on one side of the route and outside the 160-pixel join. On wider maps each endpoint stays attached to its bank. [Foreground polygons](../lib/core/environment/sanctuary_rails.dart) clip only the traveler under bridge rails, banners and dock posts. The base artwork, foreground texture and original hedgehog clip are independent. Thumbnails skip the visitors. Reduced motion keeps the still illustration, and lower quality reduces fine details.

[Traveler tests](../test/widget/traveler_test.dart) check coverage, separation between nearby paths, bank bounds, intersecting foregrounds, reversals, silhouettes and the five quality settings. For an art change, inspect the start, middle and end of each path on its full picture and the cropped view. Check that feet land on a walkable surface and aquatic life stays in the water.

## Expedition wardrobe

Each island and each original Home setting has a matching outfit for its world. The two worlds offer 82 outfits, 410 fitted pieces and 161 animated accents in total. Trying on or equipping a costume never unlocks its scenery. Players can apply a backdrop in the fitting room once they have reached the island or have access to the Home scene.

The [Garden drawings](../tool/wardrobe/couture.py) include layered skirts, knitwear and ballet slippers. The [Playdate drawings](../tool/wardrobe/playdate.py) pair animal costumes with soft toys, bows and bags. Every hero in the corresponding world can wear each piece. The catalog interleaves these looks with the original outfits. Steady handhelds follow the wrist through a shorter arc during reactions. Nima uses a version of the original head illustration with the goggles removed when wearing headgear.

The five [formal looks](../tool/wardrobe/formal.py) include a pinstripe suit, an ivory tuxedo, a jade pantsuit, academic robes and a tweed skirt suit. Equipping a tailored outfit selects the corresponding hero’s [formal portrait](../tool/wardrobe/portraits.py) and keeps the original animated eyes. Removing the outfit restores the usual face, even if the hat stays on. The [school and recital collection](../tool/wardrobe/recital.py) has three looks for animal characters. Right-hand items render over the glove or paw, below the face. The adult grip follows the wrist as the body breathes.

The illustrations in [tool/wardrobe](../tool/wardrobe/) are original vector drawings for this project. Each design has a setting, a palette, five independent pieces, English and Persian names, and motion anchors in the existing 360 × 460 rig. Shared drawing tools keep hand placement and soles consistent across the human silhouettes. Animal costumes layer over the original bodies, with the toys in front of the paws. Paint order keeps the eyes and faces clear. The rig switches to a new set only when all layers are ready.

The [catalog](../lib/features/companions/domain/services/companion_catalog.dart) combines existing equipment with the new pieces. A look has no purchase or bonus of its own. Its items follow the established five slots and price bands. The two inventories, hero selection and currency remain separate concerns. The [motion painter](../lib/features/companions/presentation/painters/gear_painter.dart) runs inside each host transform on the companion's existing clock. For example, the pinwheel spins at the end of its own moving handle and the tiny moth follows the orchid. Reduced motion keeps the fitted pose and tap callbacks.

Use `python3 tool/wardrobe/build.py` followed by `flutter gen-l10n` when changing the patterns or labels. Only the compiled SVGs, catalog and translations are needed at runtime. Check the result with `python3 tool/wardrobe/build.py --check`, `flutter test --no-pub test/svg` and `flutter test --no-pub test/progression/companion_progression_test.dart`. The tests cover geometry, valid hands and headwear, locale coverage, motion, all characters, per-piece coin deductions, shared bonuses and save round trips.
