import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/learn/learn_level.dart';
import 'package:lichess_mobile/src/model/learn/learn_progress.dart';
import 'package:lichess_mobile/src/model/learn/learn_stage_controller.dart';
import 'package:lichess_mobile/src/model/learn/learn_stages.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

final class _FakeSoundService() implements SoundService {
  final List<(Sound sound, double volume)> played = [];

  @override
  Future<void> play(Sound sound, {double volume = 1.0}) async {
    played.add((sound, volume));
  }

  @override
  Future<void> playCaptureSound(Variant variant, {double volume = 1.0}) async {}

  @override
  Future<void> changeTheme(dynamic theme, {bool playSound = false}) async {}

  @override
  Future<void> release() async {}
}

class _FakeLearnProgressNotifier() extends LearnProgressNotifier {
  @override
  Future<LearnProgress> build() async => LearnProgress.empty;

  @override
  Future<void> saveScore(LearnStage stage, int levelIndex, int score) async {}
}

void main() {
  late _FakeSoundService soundService;
  late ProviderContainer container;
  late LearnStage stage;

  setUp(() {
    soundService = _FakeSoundService();
    stage = learnStages.first;

    container = ProviderContainer(
      overrides: [
        soundServiceProvider.overrideWith((ref) => soundService),
        learnProgressProvider.overrideWith(_FakeLearnProgressNotifier.new),
      ],
    );
    addTearDown(container.dispose);
  });

  test('toggleMute coupe les sons du stage sans toucher aux timers résiduels', () async {
    final provider = learnStageControllerProvider(stage);
    container.read(provider);

    // Laisse passer le scheduleMicrotask initial de build().
    await Future<void>.delayed(Duration.zero);
    final countBeforeMute = soundService.played.length;
    expect(countBeforeMute, greaterThan(0));

    container.read(provider.notifier).toggleSoundMuted();
    expect(container.read(provider).isSoundMuted, isTrue);

    final dests = container.read(provider).level.playerDests;
    final entry = dests.entries.firstWhere((e) => e.value.isNotEmpty);
    final legalMove = NormalMove(from: entry.key, to: entry.value.first);

    container.read(provider.notifier).onUserMove(legalMove);

    expect(soundService.played.length, equals(countBeforeMute));
  });

  test('goToLevel conserve isSoundMuted', () async {
    final provider = learnStageControllerProvider(stage);
    container.read(provider);
    await Future<void>.delayed(Duration.zero);

    container.read(provider.notifier).toggleSoundMuted();
    container.read(provider.notifier).goToLevel(0);

    expect(container.read(provider).isSoundMuted, isTrue);
  });
}
