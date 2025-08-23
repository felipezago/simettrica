import 'package:simettrica/core/tools/youtube_utils.dart';

class TutorialVideo {
  final String id;
  final String title;
  final String description;
  final String youtubeUrl;
  final String thumbnailUrl;
  final List<String> targetAudience;
  final int order;

  // Conveniências derivadas
  String? get videoId => YouTubeUtils.extractVideoId(youtubeUrl);
  String get effectiveThumbnail =>
      (thumbnailUrl.trim().isNotEmpty && videoId != null)
          ? thumbnailUrl
          : (videoId != null ? YouTubeUtils.buildThumbnail(videoId!) : '');

  const TutorialVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.youtubeUrl,
    required this.thumbnailUrl,
    required this.targetAudience,
    required this.order,
  });

  factory TutorialVideo.fromJson(Map<String, dynamic> json) {
    return TutorialVideo(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      youtubeUrl: json['youtubeUrl'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      targetAudience: List<String>.from(json['targetAudience'] as List),
      order: json['order'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'youtubeUrl': youtubeUrl,
      'thumbnailUrl': thumbnailUrl,
      'targetAudience': targetAudience,
      'order': order,
    };
  }

  TutorialVideo copyWith({
    String? title,
    String? description,
    Duration? duration,
  }) {
    return TutorialVideo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      youtubeUrl: youtubeUrl,
      thumbnailUrl: thumbnailUrl,
      targetAudience: targetAudience,
      order: order,
    );
  }
}
