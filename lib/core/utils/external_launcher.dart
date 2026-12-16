import 'package:flutter/services.dart';

class ExternalLauncher {
  ExternalLauncher._();

  static const MethodChannel _channel =
      MethodChannel('com.chittortech.police_legal_assistant/external');

  static Future<bool> openUrl(String url) async {
    try {
      final ok = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openEmail({
    required String to,
    required String subject,
    required String body,
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>('openEmail', {
        'to': to,
        'subject': subject,
        'body': body,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> getAndroidRelease() async {
    try {
      return await _channel.invokeMethod<String>('androidRelease');
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getAppVersion() async {
    try {
      return await _channel.invokeMethod<String>('appVersion');
    } catch (_) {
      return null;
    }
  }
}

