/// Waveform bar heights generator matching the exact algorithm from buodo.html.
abstract final class WaveformGenerator {
  /// Generates a list of [n] bar heights (fractions between 0.18 and 0.98) deterministically for a given [id].
  static List<double> generateBars(String id, {int n = 38}) {
    int h = 0;
    for (int i = 0; i < id.length; i++) {
      h = ((h * 31) + id.codeUnitAt(i)) & 0xFFFFFFFF;
    }

    final List<double> heights = [];
    for (int i = 0; i < n; i++) {
      h = ((h * 1103515245) + 12345) & 0xFFFFFFFF;
      final int v = 18 + ((h >> 8) % 80);
      heights.add(v / 100.0);
    }
    return heights;
  }
}
