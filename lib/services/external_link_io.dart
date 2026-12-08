import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('formsaathi/external_link');

Future<bool> openExternalLink(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return false;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return await _channel.invokeMethod<bool>('open', {'url': uri.toString()}) ??
        false;
  }
  return false;
}
