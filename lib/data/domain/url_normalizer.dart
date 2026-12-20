/// Pure URL validation and normalization used for duplicate detection.
///
/// The original URL the user entered is always the one displayed and opened.
/// The normalized form is stored only in `items.normalized_url`.
library;

const Set<String> _trackingParams = <String>{'fbclid', 'gclid'};

/// Returns a normalized URL string, or `null` when [raw] is not a valid
/// absolute http/https URL with a non-empty host.
///
/// Rules: lowercase scheme and host, strip fragment, strip default ports
/// (80/443), remove tracking params (`utm_*`, `fbclid`, `gclid`), remove a
/// trailing slash on a bare path, keep all other query params (in order).
String? normalizeUrl(String raw) {
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final Uri? uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasScheme) return null;
  final String scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return null;
  final String host = uri.host.toLowerCase();
  if (host.isEmpty) return null;

  final bool isDefaultPort =
      !uri.hasPort ||
      (scheme == 'http' && uri.port == 80) ||
      (scheme == 'https' && uri.port == 443);

  final String path = uri.path == '/' ? '' : uri.path;

  final List<String> keptQuery = <String>[];
  uri.queryParametersAll.forEach((String key, List<String> values) {
    final String lower = key.toLowerCase();
    if (lower.startsWith('utm_') || _trackingParams.contains(lower)) return;
    for (final String value in values) {
      keptQuery.add(
        value.isEmpty
            ? Uri.encodeQueryComponent(key)
            : '${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value)}',
      );
    }
  });

  final StringBuffer out = StringBuffer()
    ..write(scheme)
    ..write('://')
    ..write(host);
  if (!isDefaultPort) {
    out
      ..write(':')
      ..write(uri.port);
  }
  out.write(path);
  if (keptQuery.isNotEmpty) {
    out
      ..write('?')
      ..write(keptQuery.join('&'));
  }
  return out.toString();
}

/// True when [raw] is a valid absolute http/https URL with a host.
bool isValidWebUrl(String raw) => normalizeUrl(raw) != null;

/// True when [raw] uses a scheme that is explicitly rejected.
bool hasRejectedScheme(String raw) {
  final Uri? uri = Uri.tryParse(raw.trim());
  if (uri == null || !uri.hasScheme) return false;
  final String scheme = uri.scheme.toLowerCase();
  return scheme != 'http' && scheme != 'https';
}
