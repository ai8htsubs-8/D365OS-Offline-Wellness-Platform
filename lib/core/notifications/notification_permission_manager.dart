import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../exceptions/failure.dart';
import '../exceptions/result.dart';

abstract interface class NotificationPermissionClient {
  Future<bool> requestPermission();
  Future<bool> areNotificationsEnabled();
}

final class NotificationPermissionManager {
  const NotificationPermissionManager({required this.client});

  final NotificationPermissionClient client;

  Future<Result<bool>> requestPermission() async {
    try {
      return Result<bool>.success(await client.requestPermission());
    } on Object catch (error) {
      return Result<bool>.failure(
        UnknownFailure(
          message: 'Unable to request notification permission',
          cause: error,
        ),
      );
    }
  }

  Future<Result<bool>> areNotificationsEnabled() async {
    try {
      return Result<bool>.success(await client.areNotificationsEnabled());
    } on Object catch (error) {
      return Result<bool>.failure(
        UnknownFailure(
          message: 'Unable to read notification permission',
          cause: error,
        ),
      );
    }
  }
}

final class FlutterNotificationPermissionClient
    implements NotificationPermissionClient {
  const FlutterNotificationPermissionClient(this.plugin);

  final FlutterLocalNotificationsPlugin plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) {
      return false;
    }
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    if (!Platform.isAndroid) {
      return false;
    }
    return await _android?.areNotificationsEnabled() ?? false;
  }
}

final class FixedNotificationPermissionClient
    implements NotificationPermissionClient {
  const FixedNotificationPermissionClient(this.granted);

  final bool granted;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<bool> areNotificationsEnabled() async => granted;
}
