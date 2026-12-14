/// Where an engine runs. At most one engine per native slot can be live in the process.
///
/// This is the only place in the app that names the native single-instance constraint;
/// everything above works with [EngineSpec] and never has to think about it. Two [EngineSpec]s
/// that resolve to the same native slot are the same spec, so a native slot can never be asked for
/// two engines through the ordinary engine plumbing.
enum EngineSlot() {
  /// Stockfish with its small NNUE network embedded in the binary.
  sfLight,

  /// The latest Stockfish, whose network is loaded from disk.
  sfLatest,

  /// Fairy-Stockfish: chess variants, and negative skill levels.
  fairy,

  /// Leela Chess Zero, which is also how Maia is played: Maia is LC0 with a
  /// Maia network.
  lc0,

  /// An engine reached over HTTP through the Lichess engine broker. Not a native library, so any
  /// number of them can be live at once.
  external,

  /// An Android Open Exchange (OEX) engine running in its own OS child process. Isolated from
  /// in-process native libraries, so multiple specs do not collide on globals.
  oex;

  bool get isNative => this != .external && this != .oex;
}
