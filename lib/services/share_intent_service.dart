import 'package:flutter/services.dart';

class ShareIntentService {
  static const MethodChannel _channel =
      MethodChannel('com.checkpricebyudit.app/share');

  /// Fetches any product link shared into the app at launch and subscribes to
  /// future links while the app is open.
  void listen(void Function(String sharedText) onSharedText) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedText') {
        final text = call.arguments as String?;
        if (text != null && text.trim().isNotEmpty) {
          onSharedText(text.trim());
        }
      }
    });

    _channel.invokeMethod<String>('getInitialSharedText').then((initial) {
      if (initial != null && initial.trim().isNotEmpty) {
        onSharedText(initial.trim());
      }
    }).catchError((_) {
      // Ignored on platforms without the Android share handler.
    });
  }
}
