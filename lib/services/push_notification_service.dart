import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class PushNotificationService {
  // TODO: Paste Your REST API Key here from the OneSignal Dashboard
  static const String appId = "8c2154a5-7088-450f-822d-248ff1199866";

  static Future<void> initialize() async {
    if (appId == "PASTE_YOUR_APP_ID_HERE" || kIsWeb) {
      debugPrint("OneSignal is not configured or running on Web. Skipping initialization.");
      return;
    }

    try {
      // Remove this method to stop OneSignal Debugging
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      OneSignal.initialize(appId);

      // Request permission to send push notifications
      OneSignal.Notifications.requestPermission(true);
    } catch (e) {
      debugPrint("Error initializing OneSignal: $e");
    }
  }

  /// Sets the external ID to identify the user for targeted push notifications
  static void login(String userId) {
    if (appId == "PASTE_YOUR_APP_ID_HERE" || kIsWeb) return;
    OneSignal.login(userId);
  }

  /// Removes the external ID (call this on logout)
  static void logout() {
    if (appId == "PASTE_YOUR_APP_ID_HERE" || kIsWeb) return;
    OneSignal.logout();
  }

  /// Sends a push notification to a specific user (or "admin") using OneSignal REST API.
  static Future<void> sendNotification({
    required String targetExternalId,
    required String title,
    required String message,
  }) async {
    if (kIsWeb) {
      debugPrint("Skipping push notification on Web: $title - $message");
      return;
    }

    try {
      final response = await Supabase.instance.client.functions.invoke(
        'send-notification',
        body: {
          'targetExternalId': targetExternalId,
          'title': title,
          'message': message,
        },
      );

      if (response.status == 200) {
        debugPrint('Push notification sent successfully to $targetExternalId');
      } else {
        debugPrint('Failed to send push notification: ${response.data}');
      }
    } catch (e) {
      debugPrint('Error sending push notification: $e');
    }
  }
}
