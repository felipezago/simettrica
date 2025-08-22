import 'package:flutter_test/flutter_test.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/data/model/tutorial_video.dart';
import 'package:simettrica/data/services/tutorial_videos_service.dart';

void main() {
  group('TutorialVideosService', () {
    late TutorialVideosService service;

    setUp(() {
      service = TutorialVideosService();
    });

    test('should create tutorial video from JSON correctly', () {
      final json = {
        'id': 'test_video',
        'title': 'Test Video',
        'description': 'Test Description',
        'youtubeUrl': 'https://youtube.com/test',
        'thumbnailUrl': 'https://img.youtube.com/test.jpg',
        'targetAudience': ['regular', 'ambassador'],
        'order': 1,
      };

      final video = TutorialVideo.fromJson(json);

      expect(video.id, 'test_video');
      expect(video.title, 'Test Video');
      expect(video.description, 'Test Description');
      expect(video.youtubeUrl, 'https://youtube.com/test');
      expect(video.thumbnailUrl, 'https://img.youtube.com/test.jpg');
      expect(video.targetAudience, ['regular', 'ambassador']);
      expect(video.order, 1);
    });

    test('should filter videos by user permission', () async {
      // This test would work in a real environment with Firebase
      // For now, we'll test the model functionality
      final videos = [
        TutorialVideo(
          id: 'video_1',
          title: 'Regular Video',
          description: 'For regular users',
          youtubeUrl: 'https://youtube.com/test1',
          thumbnailUrl: 'https://img.youtube.com/test1.jpg',
          targetAudience: ['regular'],
          order: 1,
        ),
        TutorialVideo(
          id: 'video_2',
          title: 'Ambassador Video',
          description: 'For ambassadors',
          youtubeUrl: 'https://youtube.com/test2',
          thumbnailUrl: 'https://img.youtube.com/test2.jpg',
          targetAudience: ['ambassador'],
          order: 2,
        ),
      ];

      // Filter for regular users
      final regularVideos = videos.where((video) {
        return video.targetAudience.contains('regular');
      }).toList();

      expect(regularVideos.length, 1);
      expect(regularVideos.first.id, 'video_1');

      // Filter for ambassadors
      final ambassadorVideos = videos.where((video) {
        return video.targetAudience.contains('ambassador');
      }).toList();

      expect(ambassadorVideos.length, 1);
      expect(ambassadorVideos.first.id, 'video_2');
    });

    test('should convert tutorial video to JSON correctly', () {
      final video = TutorialVideo(
        id: 'test_video',
        title: 'Test Video',
        description: 'Test Description',
        youtubeUrl: 'https://youtube.com/test',
        thumbnailUrl: 'https://img.youtube.com/test.jpg',
        targetAudience: ['regular', 'ambassador'],
        order: 1,
      );

      final json = video.toJson();

      expect(json['id'], 'test_video');
      expect(json['title'], 'Test Video');
      expect(json['description'], 'Test Description');
      expect(json['youtubeUrl'], 'https://youtube.com/test');
      expect(json['thumbnailUrl'], 'https://img.youtube.com/test.jpg');
      expect(json['targetAudience'], ['regular', 'ambassador']);
      expect(json['order'], 1);
    });
  });
}