class YouTubeUtils {
  static String? extractVideoId(String url) {
    try {
      final uri = Uri.parse(url);
      final host = uri.host.toLowerCase();
      if (host.contains('youtu.be')) {
        return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
      }
      if (host.contains('youtube.com')) {
        if (uri.queryParameters['v'] != null) return uri.queryParameters['v'];
        // /embed/ID ou /shorts/ID
        if (uri.pathSegments.contains('embed') ||
            uri.pathSegments.contains('shorts')) {
          return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : null;
        }
      }
    } catch (_) {}
    return null;
  }

  static bool isShortUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.pathSegments.contains('shorts');
    } catch (_) {
      return false;
    }
  }

  static String buildThumbnail(String videoId, {String quality = 'hqdefault'}) {
    return 'https://img.youtube.com/vi/$videoId/$quality.jpg';
  }
}
