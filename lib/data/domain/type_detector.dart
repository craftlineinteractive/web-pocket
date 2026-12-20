import '../models/item_type.dart';

// Rule-based item type detection from a URL. Pure Dart, no network.
//
// Used only as a PRESELECTION in S06; the user can change the type before
// saving. Types match MOCKUP.md (Website, Social, Video, Image, Article,
// Note, Other/Custom).

const Set<String> _videoHosts = <String>{
  'youtube.com',
  'youtu.be',
  'vimeo.com',
};

const Set<String> _socialHosts = <String>{
  'x.com',
  'twitter.com',
  'instagram.com',
  'facebook.com',
  'linkedin.com',
  'reddit.com',
  'threads.net',
};

const Set<String> _imageExtensions = <String>{
  '.png',
  '.jpg',
  '.jpeg',
  '.gif',
  '.webp',
  '.bmp',
  '.svg',
  '.avif',
};

bool _hostMatches(String host, Set<String> domains) {
  for (final String domain in domains) {
    if (host == domain || host.endsWith('.$domain')) return true;
  }
  return false;
}

// Returns the preselected [ItemType] for [rawUrl].
//
// Video hosts -> video, social hosts -> social, image file extensions ->
// image, everything else (including invalid/empty URLs) -> website.
ItemType detectItemTypeFromUrl(String? rawUrl) {
  if (rawUrl == null || rawUrl.trim().isEmpty) return ItemType.website;
  final Uri? uri = Uri.tryParse(rawUrl.trim());
  if (uri == null || uri.host.isEmpty) return ItemType.website;
  final String host = uri.host.toLowerCase();
  if (_hostMatches(host, _videoHosts)) return ItemType.video;
  if (_hostMatches(host, _socialHosts)) return ItemType.social;
  final String path = uri.path.toLowerCase();
  for (final String ext in _imageExtensions) {
    if (path.endsWith(ext)) return ItemType.image;
  }
  return ItemType.website;
}
