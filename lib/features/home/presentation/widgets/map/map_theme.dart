import 'package:material_ui/material_ui.dart';

/// Campaign key for each island's scenery, trail and interface accents.
enum MapArtStyle {
  jungle,
  feast,
  wilds,
  prism,
  village,
  tailor,
  cottage,
  voyage,
  harbor,
  apothecary,
  dockyard,
  academy,
  guild,
  parley,
  summit,
  crown,
  riddle,
  astral,
  frost,
  dunes,
  forge,
  archive,
  weather,
  pageant,
  strata,
  tea,
  fen,
  breeze,
}

/// Complete hand-tuned colour story for one category treasure map.
///
/// The atlas, navigation, preview sheets and progress markers share it.
@immutable
class TreasureMapTheme {
  const TreasureMapTheme({
    required this.style,
    required this.paperTop,
    required this.paperBottom,
    required this.ink,
    required this.inkSoft,
    required this.sea,
    required this.seaDeep,
    required this.land,
    required this.landLight,
    required this.sand,
    required this.accent,
    required this.accentDark,
    required this.deskTop,
    required this.deskBottom,
    this.portraitTrail,
  });

  final MapArtStyle style;
  final Color paperTop;
  final Color paperBottom;
  final Color ink;
  final Color inkSoft;
  final Color sea;
  final Color seaDeep;
  final Color land;
  final Color landLight;
  final Color sand;
  final Color accent;
  final Color accentDark;
  final Color deskTop;
  final Color deskBottom;

  /// Horizontal fractions measured from the left of each narrow painting,
  /// from the first stage to the summit. The two worlds have different props.
  final ({List<double> adult, List<double> kid})? portraitTrail;
}

abstract final class TreasureMapThemes {
  static const _jungle = TreasureMapTheme(
    style: MapArtStyle.jungle,
    paperTop: Color(0xFFF4E8C6),
    paperBottom: Color(0xFFD8C28C),
    ink: Color(0xFF33281A),
    inkSoft: Color(0xFF6B5839),
    sea: Color(0xFF86B9A6),
    seaDeep: Color(0xFF4E8C86),
    land: Color(0xFF7FAE5B),
    landLight: Color(0xFFB4CE7E),
    sand: Color(0xFFEAD5A2),
    accent: Color(0xFFD9772B),
    accentDark: Color(0xFF9A4A12),
    deskTop: Color(0xFF15271F),
    deskBottom: Color(0xFF0A1614),
  );

  static const _feast = TreasureMapTheme(
    style: MapArtStyle.feast,
    paperTop: Color(0xFFF9EACD),
    paperBottom: Color(0xFFE3C18F),
    ink: Color(0xFF3A2618),
    inkSoft: Color(0xFF76573C),
    sea: Color(0xFF73B5C9),
    seaDeep: Color(0xFF3F7FA3),
    land: Color(0xFFE0A85C),
    landLight: Color(0xFFF2CC86),
    sand: Color(0xFFF4DDA9),
    accent: Color(0xFFD9483B),
    accentDark: Color(0xFF98271F),
    deskTop: Color(0xFF2B1810),
    deskBottom: Color(0xFF150B08),
  );

  static const _wilds = TreasureMapTheme(
    style: MapArtStyle.wilds,
    paperTop: Color(0xFFF2E9CD),
    paperBottom: Color(0xFFD3C394),
    ink: Color(0xFF2C2A1C),
    inkSoft: Color(0xFF5F5A3C),
    sea: Color(0xFF74ACA3),
    seaDeep: Color(0xFF3E7A76),
    land: Color(0xFF5FA05A),
    landLight: Color(0xFF9CC27A),
    sand: Color(0xFFE6D6A7),
    accent: Color(0xFFC0562F),
    accentDark: Color(0xFF843517),
    deskTop: Color(0xFF10211B),
    deskBottom: Color(0xFF081310),
  );

  static const _prism = TreasureMapTheme(
    style: MapArtStyle.prism,
    paperTop: Color(0xFFF9EDF0),
    paperBottom: Color(0xFFE5C9D9),
    ink: Color(0xFF32243A),
    inkSoft: Color(0xFF6E5A78),
    sea: Color(0xFF93B9EA),
    seaDeep: Color(0xFF5A82C4),
    land: Color(0xFFC7A5E0),
    landLight: Color(0xFFE3CCF2),
    sand: Color(0xFFF3E0EB),
    accent: Color(0xFFE0568A),
    accentDark: Color(0xFFA22E5D),
    deskTop: Color(0xFF21172C),
    deskBottom: Color(0xFF110C18),
  );

  static const _village = TreasureMapTheme(
    style: MapArtStyle.village,
    paperTop: Color(0xFFF7E9CA),
    paperBottom: Color(0xFFDDC196),
    ink: Color(0xFF35271B),
    inkSoft: Color(0xFF705A42),
    sea: Color(0xFF8BB4B1),
    seaDeep: Color(0xFF55837F),
    land: Color(0xFFC9A46A),
    landLight: Color(0xFFE5C994),
    sand: Color(0xFFEEDAB0),
    accent: Color(0xFFB4533B),
    accentDark: Color(0xFF7C3122),
    deskTop: Color(0xFF241C14),
    deskBottom: Color(0xFF120E0A),
  );

  static const _tailor = TreasureMapTheme(
    style: MapArtStyle.tailor,
    paperTop: Color(0xFFF8EADB),
    paperBottom: Color(0xFFE1C7AF),
    ink: Color(0xFF38262E),
    inkSoft: Color(0xFF765A66),
    sea: Color(0xFFA4B9D1),
    seaDeep: Color(0xFF6B83A6),
    land: Color(0xFFD6A0A8),
    landLight: Color(0xFFEFC8CD),
    sand: Color(0xFFF2DED1),
    accent: Color(0xFFC2416B),
    accentDark: Color(0xFF882544),
    deskTop: Color(0xFF261B23),
    deskBottom: Color(0xFF130D12),
  );

  static const _cottage = TreasureMapTheme(
    style: MapArtStyle.cottage,
    paperTop: Color(0xFFF7E8C5),
    paperBottom: Color(0xFFDBBF8F),
    ink: Color(0xFF33291A),
    inkSoft: Color(0xFF6B5C3F),
    sea: Color(0xFF87B8A9),
    seaDeep: Color(0xFF548A7E),
    land: Color(0xFFB7B36A),
    landLight: Color(0xFFDCD68F),
    sand: Color(0xFFECD7A7),
    accent: Color(0xFFB5652E),
    accentDark: Color(0xFF7E4218),
    deskTop: Color(0xFF221C13),
    deskBottom: Color(0xFF110E09),
  );

  static const _voyage = TreasureMapTheme(
    style: MapArtStyle.voyage,
    paperTop: Color(0xFFF3E6C3),
    paperBottom: Color(0xFFD5BC89),
    ink: Color(0xFF232C38),
    inkSoft: Color(0xFF5A6675),
    sea: Color(0xFF70AAC5),
    seaDeep: Color(0xFF3F7796),
    land: Color(0xFFC7B27A),
    landLight: Color(0xFFE3D3A0),
    sand: Color(0xFFE9D6A5),
    accent: Color(0xFFB23A2E),
    accentDark: Color(0xFF7C231B),
    deskTop: Color(0xFF121E2C),
    deskBottom: Color(0xFF090F18),
  );

  static const _harbor = TreasureMapTheme(
    style: MapArtStyle.harbor,
    paperTop: Color(0xFFF5E7C7),
    paperBottom: Color(0xFFD9BF91),
    ink: Color(0xFF2C2A24),
    inkSoft: Color(0xFF67604F),
    sea: Color(0xFF7CB0C1),
    seaDeep: Color(0xFF4A7F95),
    land: Color(0xFFB8A070),
    landLight: Color(0xFFD9C596),
    sand: Color(0xFFEAD6A7),
    accent: Color(0xFFD08A2E),
    accentDark: Color(0xFF945C14),
    deskTop: Color(0xFF1C1B23),
    deskBottom: Color(0xFF0D0D13),
  );

  static const _apothecary = TreasureMapTheme(
    style: MapArtStyle.apothecary,
    paperTop: Color(0xFFEFF1D9),
    paperBottom: Color(0xFFCCD3A9),
    ink: Color(0xFF273026),
    inkSoft: Color(0xFF5D6A58),
    sea: Color(0xFF80B8A9),
    seaDeep: Color(0xFF4D8679),
    land: Color(0xFF8FB36A),
    landLight: Color(0xFFC0D493),
    sand: Color(0xFFE4E3BD),
    accent: Color(0xFF7A4FA3),
    accentDark: Color(0xFF4E2E70),
    deskTop: Color(0xFF15211C),
    deskBottom: Color(0xFF0A1210),
  );

  static const _dockyard = TreasureMapTheme(
    style: MapArtStyle.dockyard,
    paperTop: Color(0xFFF2E5C9),
    paperBottom: Color(0xFFD6BE93),
    ink: Color(0xFF29292E),
    inkSoft: Color(0xFF63626A),
    sea: Color(0xFF7FA7BD),
    seaDeep: Color(0xFF4B748E),
    land: Color(0xFFB59A70),
    landLight: Color(0xFFD6BF96),
    sand: Color(0xFFE7D4A9),
    accent: Color(0xFFC25B2C),
    accentDark: Color(0xFF883A15),
    deskTop: Color(0xFF171F27),
    deskBottom: Color(0xFF0B1016),
  );

  static const _academy = TreasureMapTheme(
    style: MapArtStyle.academy,
    paperTop: Color(0xFFF4EBD5),
    paperBottom: Color(0xFFD9CAA7),
    ink: Color(0xFF242C3A),
    inkSoft: Color(0xFF5B6679),
    sea: Color(0xFF80A9CA),
    seaDeep: Color(0xFF4B7599),
    land: Color(0xFF9FAE86),
    landLight: Color(0xFFC8D3AE),
    sand: Color(0xFFE8DBBC),
    accent: Color(0xFF3F6E9E),
    accentDark: Color(0xFF23486E),
    deskTop: Color(0xFF151C29),
    deskBottom: Color(0xFF0A0F18),
  );

  static const _guild = TreasureMapTheme(
    style: MapArtStyle.guild,
    paperTop: Color(0xFFF7E8C1),
    paperBottom: Color(0xFFDEBF89),
    ink: Color(0xFF342A18),
    inkSoft: Color(0xFF6F5E3A),
    sea: Color(0xFF8BB0A9),
    seaDeep: Color(0xFF587F7A),
    land: Color(0xFFC9A85E),
    landLight: Color(0xFFE7CD8C),
    sand: Color(0xFFEFDBAA),
    accent: Color(0xFFA67C1E),
    accentDark: Color(0xFF6F500C),
    deskTop: Color(0xFF221B11),
    deskBottom: Color(0xFF110D08),
  );

  static const _parley = TreasureMapTheme(
    style: MapArtStyle.parley,
    paperTop: Color(0xFFF1E8CD),
    paperBottom: Color(0xFFD4C39B),
    ink: Color(0xFF26313A),
    inkSoft: Color(0xFF5B6975),
    sea: Color(0xFF80B1CA),
    seaDeep: Color(0xFF4B7E9E),
    land: Color(0xFF9FB08A),
    landLight: Color(0xFFC6D3B0),
    sand: Color(0xFFE7D9B5),
    accent: Color(0xFFC0503C),
    accentDark: Color(0xFF842D1F),
    deskTop: Color(0xFF141F29),
    deskBottom: Color(0xFF0A1017),
  );

  static const _summit = TreasureMapTheme(
    style: MapArtStyle.summit,
    paperTop: Color(0xFFEFEBE1),
    paperBottom: Color(0xFFCCC7BB),
    ink: Color(0xFF2B2F38),
    inkSoft: Color(0xFF616875),
    sea: Color(0xFF8DB0C3),
    seaDeep: Color(0xFF5A7E97),
    land: Color(0xFFA8A89A),
    landLight: Color(0xFFD0CEC2),
    sand: Color(0xFFE3DDCF),
    accent: Color(0xFFB5472E),
    accentDark: Color(0xFF7C2A18),
    deskTop: Color(0xFF181D25),
    deskBottom: Color(0xFF0C1015),
  );

  static const _crown = TreasureMapTheme(
    style: MapArtStyle.crown,
    paperTop: Color(0xFFF5E7C7),
    paperBottom: Color(0xFFD9BD8F),
    ink: Color(0xFF2E2330),
    inkSoft: Color(0xFF66556A),
    sea: Color(0xFF8D9FC5),
    seaDeep: Color(0xFF586A96),
    land: Color(0xFFB49A6A),
    landLight: Color(0xFFD7C192),
    sand: Color(0xFFEBD7A9),
    accent: Color(0xFF9B2335),
    accentDark: Color(0xFF681320),
    deskTop: Color(0xFF1D1321),
    deskBottom: Color(0xFF0E0910),
  );

  static const _riddle = TreasureMapTheme(
    style: MapArtStyle.riddle,
    paperTop: Color(0xFFEEE4CD),
    paperBottom: Color(0xFFD0C1A1),
    ink: Color(0xFF2B2536),
    inkSoft: Color(0xFF61586F),
    sea: Color(0xFF8B9FB1),
    seaDeep: Color(0xFF566B7E),
    land: Color(0xFFA39B7E),
    landLight: Color(0xFFC9C1A2),
    sand: Color(0xFFE3D7B9),
    accent: Color(0xFF5B3E8C),
    accentDark: Color(0xFF38225E),
    deskTop: Color(0xFF181520),
    deskBottom: Color(0xFF0B0910),
  );

  static const _astral = TreasureMapTheme(
    style: MapArtStyle.astral,
    paperTop: Color(0xFFDED8EA),
    paperBottom: Color(0xFFABA4C6),
    ink: Color(0xFF231D38),
    inkSoft: Color(0xFF5A5278),
    sea: Color(0xFF555A99),
    seaDeep: Color(0xFF2C2F5E),
    land: Color(0xFF7A6FB0),
    landLight: Color(0xFFA69CD4),
    sand: Color(0xFFCBC4E0),
    accent: Color(0xFFF0B94A),
    accentDark: Color(0xFFB07E1C),
    deskTop: Color(0xFF0B0C1B),
    deskBottom: Color(0xFF05060F),
  );

  static const _frost = TreasureMapTheme(
    style: MapArtStyle.frost,
    paperTop: Color(0xFFE9FAFF),
    paperBottom: Color(0xFF99C5DC),
    ink: Color(0xFF132C51),
    inkSoft: Color(0xFF3B6181),
    sea: Color(0xFF498FBB),
    seaDeep: Color(0xFF284E87),
    land: Color(0xFF81C9D0),
    landLight: Color(0xFFD6FFF6),
    sand: Color(0xFFF3F8FF),
    accent: Color(0xFF197DAC),
    accentDark: Color(0xFF0A4473),
    deskTop: Color(0xFF10244A),
    deskBottom: Color(0xFF071222),
  );

  static const _dunes = TreasureMapTheme(
    style: MapArtStyle.dunes,
    paperTop: Color(0xFFFFF3CC),
    paperBottom: Color(0xFFDB965B),
    ink: Color(0xFF4C2130),
    inkSoft: Color(0xFF8A4F47),
    sea: Color(0xFF25969E),
    seaDeep: Color(0xFF16516B),
    land: Color(0xFFD4914D),
    landLight: Color(0xFFFFCD78),
    sand: Color(0xFFFFEAB8),
    accent: Color(0xFFA84032),
    accentDark: Color(0xFF76273E),
    deskTop: Color(0xFF482339),
    deskBottom: Color(0xFF20111D),
  );

  static const _forge = TreasureMapTheme(
    style: MapArtStyle.forge,
    paperTop: Color(0xFFF8DCB0),
    paperBottom: Color(0xFFBA7A64),
    ink: Color(0xFF35192D),
    inkSoft: Color(0xFF713D47),
    sea: Color(0xFF8B3344),
    seaDeep: Color(0xFF401D33),
    land: Color(0xFF735568),
    landLight: Color(0xFFAB7780),
    sand: Color(0xFFF7AB59),
    accent: Color(0xFFFF8835),
    accentDark: Color(0xFFA93A27),
    deskTop: Color(0xFF351626),
    deskBottom: Color(0xFF180F1C),
  );

  static const _archive = TreasureMapTheme(
    style: MapArtStyle.archive,
    paperTop: Color(0xFFF4EEFF),
    paperBottom: Color(0xFFAE9AD6),
    ink: Color(0xFF271947),
    inkSoft: Color(0xFF584482),
    sea: Color(0xFF55499C),
    seaDeep: Color(0xFF302C64),
    land: Color(0xFF8C79B8),
    landLight: Color(0xFFC3B0E8),
    sand: Color(0xFFEDE5FF),
    accent: Color(0xFFFFD469),
    accentDark: Color(0xFFA36522),
    deskTop: Color(0xFF1E193F),
    deskBottom: Color(0xFF080C23),
  );

  static const _weather = TreasureMapTheme(
    style: MapArtStyle.weather,
    portraitTrail: (
      adult: [.49, .68, .45, .64, .35, .57, .37, .67, .535, .65],
      kid: [.35, .56, .36, .62, .455, .63, .35, .52, .32, .49],
    ),
    paperTop: Color(0xFFE5FAFF),
    paperBottom: Color(0xFF92BED6),
    ink: Color(0xFF0C2745),
    inkSoft: Color(0xFF31536C),
    sea: Color(0xFF2B638D),
    seaDeep: Color(0xFF112D55),
    land: Color(0xFF487698),
    landLight: Color(0xFF87B2CD),
    sand: Color(0xFFFFE2AF),
    accent: Color(0xFF62F5F8),
    accentDark: Color(0xFF116882),
    deskTop: Color(0xFF183B55),
    deskBottom: Color(0xFF091327),
  );

  static const _pageant = TreasureMapTheme(
    style: MapArtStyle.pageant,
    portraitTrail: (
      adult: [.45, .31, .49, .35, .61, .46, .59, .34, .57, .39],
      kid: [.66, .5, .675, .51, .67, .485, .59, .32, .414, .34],
    ),
    paperTop: Color(0xFFFFF2D2),
    paperBottom: Color(0xFFEEB89C),
    ink: Color(0xFF48102A),
    inkSoft: Color(0xFF813C43),
    sea: Color(0xFFA44351),
    seaDeep: Color(0xFF551A40),
    land: Color(0xFFC37154),
    landLight: Color(0xFFE4A168),
    sand: Color(0xFFFFE194),
    accent: Color(0xFFFFD669),
    accentDark: Color(0xFFA44629),
    deskTop: Color(0xFF501B2C),
    deskBottom: Color(0xFF200D24),
  );

  static const _strata = TreasureMapTheme(
    style: MapArtStyle.strata,
    portraitTrail: (
      adult: [.395, .32, .45, .39, .62, .49, .565, .42, .33, .46],
      kid: [.32, .505, .35, .57, .65, .51, .625, .545, .696, .57],
    ),
    paperTop: Color(0xFFFFF4CA),
    paperBottom: Color(0xFFE7A15A),
    ink: Color(0xFF4B2020),
    inkSoft: Color(0xFF923B25),
    sea: Color(0xFF29878E),
    seaDeep: Color(0xFF124B5D),
    land: Color(0xFFAB5730),
    landLight: Color(0xFFEA9557),
    sand: Color(0xFFFFD084),
    accent: Color(0xFF6FFAD1),
    accentDark: Color(0xFF17706F),
    deskTop: Color(0xFF803B2F),
    deskBottom: Color(0xFF34182F),
  );

  static const _tea = TreasureMapTheme(
    style: MapArtStyle.tea,
    portraitTrail: (
      adult: [.53, .67, .5, .63, .38, .486, .37, .62, .487, .63],
      kid: [.66, .603, .692, .403, .31, .395, .31, .435, .33, .475],
    ),
    paperTop: Color(0xFFFFF3C8),
    paperBottom: Color(0xFFBCDD88),
    ink: Color(0xFF143D36),
    inkSoft: Color(0xFF32564C),
    sea: Color(0xFF4EA99B),
    seaDeep: Color(0xFF165D62),
    land: Color(0xFF4D9650),
    landLight: Color(0xFFB6DD67),
    sand: Color(0xFFFFD49C),
    accent: Color(0xFFFFA375),
    accentDark: Color(0xFFBB3525),
    deskTop: Color(0xFF23513C),
    deskBottom: Color(0xFF0C2836),
  );

  static const _fen = TreasureMapTheme(
    style: MapArtStyle.fen,
    portraitTrail: (
      adult: [0.51, 0.68, 0.44, 0.61, 0.345, 0.399, 0.462, 0.422, 0.653, 0.5],
      kid: [
        0.591,
        0.51,
        0.385,
        0.476,
        0.328,
        0.357,
        0.319,
        0.415,
        0.367,
        0.451,
      ],
    ),
    paperTop: Color(0xFFEBF8E1),
    paperBottom: Color(0xFFA1DBC4),
    ink: Color(0xFF123B43),
    inkSoft: Color(0xFF166066),
    sea: Color(0xFF148D95),
    seaDeep: Color(0xFF072D42),
    land: Color(0xFF18765D),
    landLight: Color(0xFF69C58D),
    sand: Color(0xFFF9CD91),
    accent: Color(0xFFFFB449),
    accentDark: Color(0xFFB74D34),
    deskTop: Color(0xFF1E5254),
    deskBottom: Color(0xFF0A1F35),
  );

  static const _breeze = TreasureMapTheme(
    style: MapArtStyle.breeze,
    portraitTrail: (
      adult: [0.48, 0.68, 0.51, 0.314, 0.407, 0.298, 0.477, 0.373, 0.32, 0.276],
      kid: [0.69, 0.596, 0.533, 0.398, 0.298, 0.48, 0.35, 0.57, 0.699, 0.62],
    ),
    paperTop: Color(0xFFFFF5CE),
    paperBottom: Color(0xFFF6BF7F),
    ink: Color(0xFF512C30),
    inkSoft: Color(0xFF864733),
    sea: Color(0xFF48BDCC),
    seaDeep: Color(0xFF225A87),
    land: Color(0xFFDF9A43),
    landLight: Color(0xFFF7CB62),
    sand: Color(0xFFFFF5AE),
    accent: Color(0xFFF9514D),
    accentDark: Color(0xFF9B283C),
    deskTop: Color(0xFF804041),
    deskBottom: Color(0xFF462139),
  );

  static const Map<String, TreasureMapTheme> byKey = {
    'jungle': _jungle,
    'feast': _feast,
    'wilds': _wilds,
    'prism': _prism,
    'village': _village,
    'tailor': _tailor,
    'cottage': _cottage,
    'voyage': _voyage,
    'harbor': _harbor,
    'apothecary': _apothecary,
    'dockyard': _dockyard,
    'academy': _academy,
    'guild': _guild,
    'parley': _parley,
    'summit': _summit,
    'crown': _crown,
    'riddle': _riddle,
    'astral': _astral,
    'frost': _frost,
    'dunes': _dunes,
    'forge': _forge,
    'archive': _archive,
    'weather': _weather,
    'pageant': _pageant,
    'strata': _strata,
    'tea': _tea,
    'fen': _fen,
    'breeze': _breeze,
  };

  static TreasureMapTheme resolve(String key) => byKey[key] ?? _jungle;
}
