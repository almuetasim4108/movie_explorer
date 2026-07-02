import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FirebaseOAuthConfig {
  const FirebaseOAuthConfig._();

  static const _channel = MethodChannel('movie_explorer/firebase_config');

  static Future<String?> androidWebClientId() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }

    final clientId = await _channel.invokeMethod<String>('defaultWebClientId');

    return clientId?.trim().isEmpty ?? true ? null : clientId?.trim();
  }
}
