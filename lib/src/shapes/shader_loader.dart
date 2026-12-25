import 'dart:ui' show FragmentProgram;

/// Cached loader for `shiori_ui`'s GLSL fragment shaders.
///
/// Each loader attempts the package asset key first
/// (`packages/shiori_ui/shaders/<name>.frag`), falls back to the local asset
/// key (`shaders/<name>.frag`), and returns `null` if shaders are unavailable
/// (for example in widget tests or unsupported backends) so procedural
/// `CustomPainter` fallbacks can render seamlessly.
abstract final class ShioriShaders {
  static const String _tiffanyPackageAsset =
      'packages/shiori_ui/shaders/tiffany_glass.frag';
  static const String _tiffanyLocalAsset = 'shaders/tiffany_glass.frag';

  static const String _parchmentPackageAsset =
      'packages/shiori_ui/shaders/gilded_parchment.frag';
  static const String _parchmentLocalAsset = 'shaders/gilded_parchment.frag';

  static Future<FragmentProgram?>? _tiffanyFuture;
  static Future<FragmentProgram?>? _parchmentFuture;

  static FragmentProgram? _cachedTiffany;
  static FragmentProgram? _cachedParchment;

  /// Synchronously returns the cached Tiffany stained-glass program once loaded.
  static FragmentProgram? get cachedTiffanyGlass => _cachedTiffany;

  /// Synchronously returns the cached gilded parchment program once loaded.
  static FragmentProgram? get cachedGildedParchment => _cachedParchment;

  /// Loads and caches the Tiffany *Favrile* iridescent stained-glass shader.
  ///
  /// Returns `null` if the shader cannot be loaded in the current environment.
  static Future<FragmentProgram?> loadTiffanyGlass() {
    return _tiffanyFuture ??= _loadProgram(
      packageKey: _tiffanyPackageAsset,
      localKey: _tiffanyLocalAsset,
    ).then((FragmentProgram? program) {
      _cachedTiffany = program;
      return program;
    });
  }

  /// Loads and caches the cotton-rag gilded parchment backdrop shader.
  ///
  /// Returns `null` if the shader cannot be loaded in the current environment.
  static Future<FragmentProgram?> loadGildedParchment() {
    return _parchmentFuture ??= _loadProgram(
      packageKey: _parchmentPackageAsset,
      localKey: _parchmentLocalAsset,
    ).then((FragmentProgram? program) {
      _cachedParchment = program;
      return program;
    });
  }

  static Future<FragmentProgram?> _loadProgram({
    required String packageKey,
    required String localKey,
  }) async {
    try {
      return await FragmentProgram.fromAsset(packageKey);
    } on Object {
      // Fall through to local app-relative key when running directly from source.
    }

    try {
      return await FragmentProgram.fromAsset(localKey);
    } on Object {
      return null;
    }
  }
}
