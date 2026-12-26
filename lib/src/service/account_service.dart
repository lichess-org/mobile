import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart' show LichessBinding;
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/notifications/notifications.dart'
    show LocalNotification, PlaybanNotification;
import 'package:lichess_mobile/src/model/user/user.dart' show TemporaryBan, User;
import 'package:lichess_mobile/src/service/notification_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart' show currentNavigatorKeyProvider;
import 'package:lichess_mobile/src/view/play/playban.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:material_ui/material_ui.dart' show Navigator, Text, showAdaptiveDialog;

/// The delay before refreshing the account again when the server still reports an expired playban.
const _kPlaybanRetryDelay = Duration(minutes: 1);

/// A provider for [AccountService].
final accountServiceProvider = Provider<AccountService>((Ref ref) {
  final service = AccountService(ref);
  ref.onDispose(() {
    service.dispose();
  });
  return service;
}, name: 'AccountServiceProvider');

class AccountService(final Ref _ref) {
  ProviderSubscription<AsyncValue<User?>>? _accountProviderSubscription;
  ProviderSubscription<User?>? _profileSubscription;
  StreamSubscription<(NotificationResponse, LocalNotification)>? _notificationResponseSubscription;
  Timer? _refreshTimer;

  /// Stream of bookmark changes for the current user.
  final StreamController<(GameId, bool)> _bookmarkChangesController = StreamController.broadcast();

  /// Stream of bookmark changes for the current user.
  Stream<(GameId, bool)> get bookmarkChanges => _bookmarkChangesController.stream;

  /// The key of the date of the last playban the user was notified of.
  static String _playbanStorageKey(UserId userId) => '$_playbanStorageKeyPrefix$userId';
  static const _playbanStorageKeyPrefix = 'account.playban_notification_date.';

  /// The key older app versions stored that date under, whatever the account.
  static const _legacyPlaybanStorageKey = 'account.playban_notification_date';

  void start() {
    // The profile of the account the user switches away from is stored with its session, for the
    // account switcher.
    _profileSubscription = _ref.listen<User?>(accountProvider.select((account) => account.value), (
      _,
      profile,
    ) {
      if (profile != null) {
        unawaited(_ref.read(authControllerProvider.notifier).rememberProfile(profile));
      }
    }, fireImmediately: true);

    _accountProviderSubscription = _ref.listen(accountProvider, (previous, account) {
      // While the account loads, the value is still the one of the previous account.
      if (account is AsyncData<User?>) _onAccountLoaded(previous?.value, account.value);
    });

    _notificationResponseSubscription = NotificationService.responseStream.listen((data) {
      final (_, notification) = data;
      switch (notification) {
        case PlaybanNotification(:final playban):
          showPlaybanDialog(playban);
        case _:
          break;
      }
    });
  }

  void _onAccountLoaded(User? previous, User? user) {
    final prefs = LichessBinding.instance.sharedPreferences;
    final hasChanged = previous?.id != user?.id;
    if (hasChanged) {
      _refreshTimer?.cancel();
      // Remove the notifications about the other accounts. Their dates stay stored, so that they
      // are not shown again when the user switches back.
      final currentKey = user != null ? _playbanStorageKey(user.id) : null;
      for (final key in prefs.keys) {
        if (!key.startsWith(_playbanStorageKeyPrefix) || key == currentKey) continue;
        if (prefs.getString(key) case final date?) _cancelPlaybanNotification(DateTime.parse(date));
      }
    }
    if (user == null) return;

    final key = _playbanStorageKey(user.id);
    final storedDate = prefs.getString(key);
    final notifiedDate = storedDate != null ? DateTime.parse(storedDate) : null;

    if (user.playban case final playban?) {
      final isNew = notifiedDate != playban.date;
      if (isNew) {
        final date = playban.date.toIso8601String();
        prefs.setString(key, date);
        if (prefs.getString(_legacyPlaybanStorageKey) != date) {
          _ref.read(notificationServiceProvider).show(PlaybanNotification(playban));
        }
      }
      if (isNew || hasChanged || _refreshTimer?.isActive != true) {
        final timeLeft = playban.date.add(playban.duration).difference(clock.now());
        _refreshTimer?.cancel();
        final delay = switch (timeLeft) {
          _ when timeLeft <= Duration.zero => _kPlaybanRetryDelay,
          _ when timeLeft > playban.duration => playban.duration,
          _ => timeLeft,
        };
        _refreshTimer = Timer(delay, () {
          _ref.invalidate(accountProvider);
        });
      }
    } else {
      _refreshTimer?.cancel();
      for (final storageKey in [key, _legacyPlaybanStorageKey]) {
        if (prefs.getString(storageKey) case final date?) {
          _cancelPlaybanNotification(DateTime.parse(date));
          prefs.remove(storageKey);
        }
      }
    }
  }

  void _cancelPlaybanNotification(DateTime date) {
    _ref.read(notificationServiceProvider).cancel(date.toIso8601String().hashCode);
  }

  void dispose() {
    _refreshTimer?.cancel();
    _accountProviderSubscription?.close();
    _profileSubscription?.close();
    _notificationResponseSubscription?.cancel();
    _bookmarkChangesController.close();
  }

  Future<void> showPlaybanDialog(TemporaryBan playban) async {
    final context = _ref.read(currentNavigatorKeyProvider).currentContext;
    if (context == null || !context.mounted) return;

    return await showAdaptiveDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return PlatformAlertDialog(
          content: PlaybanMessage(playban: playban, centerText: true),
          actions: [
            PlatformDialogAction(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> setGameBookmark(GameId id, {required bool bookmark}) async {
    final authUser = _ref.read(authControllerProvider);
    if (authUser == null) return;

    await _ref.read(accountRepositoryProvider).bookmark(id, bookmark: bookmark);

    _ref.invalidate(accountProvider);
    _bookmarkChangesController.add((id, bookmark));
  }
}
