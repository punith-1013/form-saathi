import 'external_link_stub.dart'
    if (dart.library.io) 'external_link_io.dart'
    if (dart.library.js_interop) 'external_link_web.dart'
    as platform;

/// Opens an HTTPS address in the system browser when the platform supports it.
class ExternalLinkService {
  static Future<bool> open(String url) => platform.openExternalLink(url);
}
