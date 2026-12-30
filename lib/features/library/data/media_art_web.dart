/// The web media session resolves the same bundled artwork without dart:io.
class MediaArt {
  static const size = 512;
  Future<Uri> resolve(String asset) async => Uri.base.resolve('assets/$asset');
}
