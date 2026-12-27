import 'dart:convert';

import 'package:hiddify/utils/idna.dart';
import 'package:hiddify/utils/validators.dart';

typedef ProfileLink = ({String url, String name});

// TODO: test and improve
abstract class LinkParser {
  static String generateSubShareLink(String url, [String? name]) {
    final uri = Uri.tryParse(url);
    if (uri == null) return '';
    // replace keeps port and userinfo, which the Uri constructor drops
    return uri.replace(fragment: name).toString();
  }

  // protocols schemas
  static const protocols = ['aexva', 'hiddify', 'v2ray', 'v2rayn', 'v2rayng', 'clash', 'clashmeta', 'sing-box'];

  /// The subscription link in [link], its host in ASCII: a host in another script is fetched,
  /// stored, and shown to confirm a deep link as `xn--...`, which a look-alike letter can not hide.
  static ProfileLink? parse(String link) {
    if ((link.trim().toLowerCase().startsWith('aexva:') ? deep(link) : simple(link) ?? deep(link)) case (:final url, :final name)) return (url: normalizeUrlHost(url), name: name);
    return null;
  }

  static ProfileLink? simple(String link) {
    if (!isUrl(link)) return null;
    final uri = Uri.parse(link.trim());
    return (url: uri.toString(), name: uri.queryParameters['name'] ?? '');
  }

  static ProfileLink? deep(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return null;
    final queryParams = uri.queryParameters;
    switch (uri.scheme) {
      case 'aexva':
        return parseAexvaImport(uri);
      case 'hiddify':
        if (queryParams.containsKey('url')) {
          // Doc form: hiddify://install-config?url=<uri>#<name> — the name lives
          // in the fragment. Prefer an explicit `name=` param, else the fragment.
          final name = (queryParams['name']?.isNotEmpty ?? false) ? queryParams['name']! : uri.fragment;
          return (url: queryParams['url']!, name: name);
        } else {
          return (url: uri.path.substring(1) + (uri.hasQuery ? "?${uri.query}" : ""), name: uri.fragment);
        }
      case 'v2ray' || 'v2rayn' || 'v2rayng' || 'clash' || 'clashmeta' || 'sing-box':
        return queryParams.containsKey('url') ? (url: queryParams['url']!, name: queryParams['name'] ?? '') : null;
      default:
        return null;
    }
  }
}

String safeDecodeBase64(String str) {
  try {
    return utf8.decode(base64Decode(str));
  } catch (e) {
    return str;
  }
}

/// The AEXVA application subscription format; do not send its headers to arbitrary hosts.
bool isAexvaSubscriptionEndpoint(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host == 'sub.aexva.shop' &&
      uri.userInfo.isEmpty &&
      (!uri.hasPort || uri.port == 443) &&
      !uri.hasFragment &&
      uri.pathSegments.isNotEmpty &&
      uri.pathSegments.any((segment) => segment.isNotEmpty);
}

ProfileLink? parseAexvaImport(Uri uri) {
  if (uri.host != 'import' ||
      uri.userInfo.isNotEmpty ||
      uri.hasPort ||
      uri.hasQuery ||
      uri.hasFragment ||
      uri.pathSegments.length != 2 ||
      uri.pathSegments.first != 'v1') {
    return null;
  }
  final token = uri.pathSegments.last;
  if (token.length > 4096 || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(token)) return null;
  try {
    final url = utf8.decode(base64Url.decode(base64Url.normalize(token)));
    return isAexvaSubscriptionEndpoint(url) ? (url: url, name: '') : null;
  } on FormatException {
    return null;
  }
}
