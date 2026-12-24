import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:logging/logging.dart';
import 'package:sound_effect/sound_effect.dart';

/// Maximum number of concurrent sounds that can be played.
const _kMaxConcurrentStreams = 2;

final _soundEffectPlugin = SoundEffect();

final _logger = Logger('SoundService');

// Must match name of files in assets/sounds/standard
enum Sound() {
  move,
  capture,
  explosion,
  lowTime,
  dong,
  error,
  confirmation,
  puzzleStormEnd,
  clock,
  berserk,

  // Sounds of the learn feature, which exist in the standard theme only.
  learnTake,
  learnLevelStart,
  learnLevelEnd,
  learnStageStart,
  learnStageEnd,
  learnFailure,
}

/// A provider for [SoundService].
final soundServiceProvider = Provider<SoundService>((Ref ref) {
  final service = SoundService(ref);
  ref.onDispose(() => service.release());
  return service;
}, name: 'SoundServiceProvider');

final _extension = Platform.isIOS ? 'aifc' : 'mp3';

const Set<Sound> _emtpySet = {};

final _linuxSoundPlayer = _LinuxSoundPlayer();

/// Linux audio player using system audio backends (pw-play, paplay, or aplay).
class _LinuxSoundPlayer() {
  final Map<String, String> _soundPaths = {};
  String? _playerCmd;

  void initialize() {
    if (_hasCmd('pw-play')) {
      _playerCmd = 'pw-play';
    } else if (_hasCmd('paplay')) {
      _playerCmd = 'paplay';
    } else if (_hasCmd('aplay')) {
      _playerCmd = 'aplay';
    }
  }

  bool _hasCmd(String cmd) {
    if (File('/usr/bin/$cmd').existsSync() || File('/usr/local/bin/$cmd').existsSync()) {
      return true;
    }
    try {
      final res = Process.runSync('which', [cmd]);
      return res.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  Future<void> load(SoundTheme theme, String soundId, String fullPath) async {
    try {
      final tmpDir = Directory('${Directory.systemTemp.path}/lichess_sounds');
      if (!tmpDir.existsSync()) {
        tmpDir.createSync(recursive: true);
      }
      final destFile = File('${tmpDir.path}/${theme.name}_$soundId.$_extension');
      if (!destFile.existsSync()) {
        final byteData = await rootBundle.load(fullPath);
        await destFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      }
      _soundPaths[soundId] = destFile.path;
    } catch (e) {
      _logger.warning('Failed to cache Linux sound $soundId ($fullPath):', e);
    }
  }

  void play(String soundId, {double volume = 1.0}) {
    final filePath = _soundPaths[soundId];
    if (filePath == null || _playerCmd == null) return;

    final vol = volume.clamp(0.0, 1.0);
    if (_playerCmd == 'pw-play') {
      Process.start('pw-play', ['--volume=$vol', filePath]);
    } else if (_playerCmd == 'paplay') {
      final paVol = (vol * 65536).toInt();
      Process.start('paplay', ['--volume=$paVol', filePath]);
    } else {
      Process.start(_playerCmd!, [filePath]);
    }
  }

  void release() {
    _soundPaths.clear();
  }
}

/// Loads all sounds of the given [SoundTheme].
Future<void> _loadAllSounds(SoundTheme soundTheme, {Set<Sound> excluded = _emtpySet}) async {
  await Future.wait(
    Sound.values.where((s) => !excluded.contains(s)).map((sound) => _loadSound(soundTheme, sound)),
  );
}

/// Loads a single sound from the given [SoundTheme].
Future<void> _loadSound(SoundTheme theme, Sound sound) async {
  final themePath = 'assets/sounds/${theme.name}';
  const standardPath = 'assets/sounds/standard';
  final soundId = sound.name;
  final file = '$soundId.$_extension';
  String fullPath = '$themePath/$file';
  // If the sound file is not found in the theme, fallback to the standard theme.
  try {
    await rootBundle.load(fullPath);
  } catch (_) {
    fullPath = '$standardPath/$file';
  }
  if (Platform.isLinux) {
    await _linuxSoundPlayer.load(theme, soundId, fullPath);
  } else {
    await _soundEffectPlugin.load(soundId, fullPath);
  }
}

/// Service to play game sounds.
class SoundService(final Ref _ref) {
  /// The theme of the loaded sounds, or of the ones to load once [_lastLoad] completes.
  SoundTheme? _theme;

  /// The last theme load, which the next one waits for: they release the player and load the same
  /// sound ids, so two concurrent ones would leave sounds missing, or from both themes.
  Future<void> _lastLoad = Future<void>.value();

  bool _isPlayerInitialized = false;

  /// Loads the sounds of the current sound theme, and follows it when the account changes.
  ///
  /// This should be called once when the app starts.
  void start() {
    _ref.listen(generalPreferencesProvider.select((prefs) => prefs.soundTheme), (_, theme) {
      // Already loaded when the user picked the theme in the settings, which calls [changeTheme].
      if (theme != _theme) changeTheme(theme);
    }, fireImmediately: true);
  }

  /// Play the given sound if sound is enabled.
  Future<void> play(Sound sound, {double volume = 1.0}) async {
    assert((volume >= 0.0) && (volume <= 1.0));
    final isEnabled = _ref.read(generalPreferencesProvider).isSoundEnabled;
    final finalVolume = _ref.read(generalPreferencesProvider).masterVolume * volume;
    if (!isEnabled || finalVolume == 0.0) {
      return;
    }
    if (Platform.isLinux) {
      _linuxSoundPlayer.play(sound.name, volume: finalVolume);
    } else {
      _soundEffectPlugin.play(sound.name, volume: finalVolume);
    }
  }

  /// Play the capture sound for the given chess [variant].
  Future<void> playCaptureSound(Variant variant, {double volume = 1.0}) async {
    await play(variant == Variant.atomic ? Sound.explosion : Sound.capture, volume: volume);
  }

  /// Change the sound theme and optionally play a move sound.
  ///
  /// This will release the previous sounds and load the new ones.
  ///
  /// If [playSound] is true, a move sound will be played.
  Future<void> changeTheme(SoundTheme theme, {bool playSound = false}) {
    _theme = theme;
    return _lastLoad = _lastLoad.then((_) => _loadTheme(theme, playSound: playSound));
  }

  /// Loads the sounds of [theme], unless another theme was chosen meanwhile.
  Future<void> _loadTheme(SoundTheme theme, {required bool playSound}) async {
    if (theme != _theme) return;
    try {
      await _resetPlayer();
      await _loadSound(theme, Sound.move);
      if (theme != _theme) return;
      if (playSound) {
        play(Sound.move);
      }
      await _loadAllSounds(theme, excluded: {Sound.move});
    } catch (e, st) {
      _logger.warning('Failed to load the $theme sounds:', e, st);
    }
  }

  /// Makes the player ready to load sounds, without the ones it had.
  Future<void> _resetPlayer() async {
    if (Platform.isLinux) {
      _isPlayerInitialized ? _linuxSoundPlayer.release() : _linuxSoundPlayer.initialize();
    } else {
      if (_isPlayerInitialized) await _soundEffectPlugin.release();
      await _soundEffectPlugin.initialize(maxStreams: _kMaxConcurrentStreams);
    }
    _isPlayerInitialized = true;
  }

  Future<void> release() async {
    if (Platform.isLinux) {
      _linuxSoundPlayer.release();
    } else {
      await _soundEffectPlugin.release();
    }
  }
}
