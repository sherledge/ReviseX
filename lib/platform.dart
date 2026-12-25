import 'package:flutter/services.dart';

/// Sharing and opening files. The Android side is in MainActivity.kt.
class Phone {
  static const _channel = MethodChannel('revisex/phone');

  /// Shares a picture with a caption.
  static Future<void> shareImage(Uint8List png, String text) => _channel.invokeMethod('shareImage', {'png': png, 'text': text});

  /// Lets the user choose a text file. Null if they chose none.
  static Future<({String name, String text})?> openText() async {
    final r = await _channel.invokeMapMethod<String, String>('openText');
    return r == null ? null : (name: r['name'] ?? 'Notes', text: r['text'] ?? '');
  }

  /// Saves a text file where the user chooses. False if they cancelled.
  static Future<bool> saveText(String name, String text) async => await _channel.invokeMethod<bool>('saveText', {'name': name, 'text': text}) ?? false;
}
