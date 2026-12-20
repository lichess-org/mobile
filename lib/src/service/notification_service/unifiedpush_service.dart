import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/notifications/notifications.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/notification_service/notification_service.dart';
import 'package:unifiedpush/unifiedpush.dart' hide PushMessage;
import 'package:unifiedpush/unifiedpush.dart' as unifiedpush show PushMessage;

/// Notification service implementation using UnifiedPush
class UnifiedPushService(super.ref) extends NotificationService {
  @override
  Future<bool> register() async {
    notificationLogger.info('Register the application for the first time');
    final canRegister = await UnifiedPush.tryUseCurrentOrDefaultDistributor();
    if (canRegister) {
      await UnifiedPush.register(vapid: kLichessVapidPublicKey);
      return true;
    } else {
      notificationLogger.info('Could not find a distributor');
      return false;
    }
  }

  @override
  Future<void> unregister() async {
    notificationLogger.info('Unregister the application');
    await UnifiedPush.unregister();
  }

  @override
  Future<void> start() async {
    startAuthEventListener();

    // TODO: Request notification permission from the UI instead, as UnifiedPush can start the
    // service in the background without an attached Android activity.
    try {
      await ref
          .read(notificationDisplayProvider)
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } on Exception catch (e, st) {
      notificationLogger.warning('Notification permission request failed', e, st);
    }

    final isRegistered = await UnifiedPush.initialize(
      onNewEndpoint: onNewEndpoint,
      onMessage: onMessage,
    );
    if (isRegistered) {
      UnifiedPush.register(vapid: kLichessVapidPublicKey);
    } else {
      if (ref.read(isLoggedInProvider)) {
        register();
      }
    }
  }

  @override
  bool shouldShow(ParsedPushMessage message, {required bool fromBackground}) {
    if (message is CorresChallengeCreatePushMessage && !fromBackground) return false;
    return message.hasDisplayableNotification;
  }

  void onNewEndpoint(PushEndpoint endpoint, String instance) {
    final pubKeySet = endpoint.pubKeySet;
    if (pubKeySet == null) {
      notificationLogger.warning('No public key found');
      return;
    }

    final body = {
      'endpoint': endpoint.url,
      'keys': {'auth': pubKeySet.auth, 'p256dh': pubKeySet.pubKey},
    };

    ref
        .withClient(
          (client) => client.post(
            Uri(path: '/push/subscribe'),
            body: jsonEncode(body),
            headers: {'Content-Type': 'application/json'},
          ),
        )
        .then((response) {
          final statusCode = response.statusCode;
          if (200 <= statusCode && statusCode < 300) {
            notificationLogger.info('New endpoint sent successfully');
          } else {
            notificationLogger.warning(
              'New endpoint sent but request failed with status code $statusCode',
            );
          }
        })
        .onError<Exception>((e, st) {
          notificationLogger.warning('Failed to send new endpoint, e, st');
        });
  }

  void onMessage(unifiedpush.PushMessage message, String instance) {
    notificationLogger.info('Received a push message');

    final PushMessage pushMessage;
    try {
      pushMessage = message.toPushMessage();
    } on FormatException catch (e, st) {
      notificationLogger.warning('Received invalid UnifiedPush message', e, st);
      return;
    }

    final AppLifecycleState? appState = WidgetsBinding.instance.lifecycleState;
    if (appState == null) {
      notificationLogger.warning('Could not detect app lifecycle state');
    }
    final inForeground = appState == AppLifecycleState.resumed;

    unawaited(processPushMessage(pushMessage, fromBackground: !inForeground));
  }
}

extension on unifiedpush.PushMessage {
  PushMessage toPushMessage() {
    final json = jsonDecode(utf8.decode(content));
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Invalid push message');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Missing or invalid push message data');
    }

    final notification = switch (json['notification']) {
      null => null,
      {'title': String? title, 'body': String? body} => PushNotification(title: title, body: body),
      _ => throw const FormatException('Invalid push notification'),
    };

    return PushMessage(data: data, notification: notification);
  }
}
