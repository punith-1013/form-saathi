import 'dart:js_interop';
import 'dart:js_interop_unsafe';

Future<bool> openExternalLink(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return false;
  final window = globalContext['window'] as JSObject?;
  if (window == null) return false;
  final opened = window.callMethodVarArgs<JSAny?>('open'.toJS, <JSAny?>[
    uri.toString().toJS,
    '_blank'.toJS,
    'noopener'.toJS,
  ]);
  return opened != null && !opened.isUndefinedOrNull;
}
