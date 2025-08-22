import 'dart:convert';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/data/model/tutorial_video.dart';

class TutorialVideosService {
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
  
  static const String _tutorialVideosKey = 'tutorial_videos';
  
  // Default videos configuration
  static const Map<String, dynamic> _defaultVideos = {
    "videos": [
      {
        "id": "video_1",
        "title": "Como Utilizar o Simettrica - Básico",
        "description": "Aprenda os primeiros passos para usar o aplicativo de simetria",
        "youtubeUrl": "https://youtube.com/shorts/example1",
        "thumbnailUrl": "https://img.youtube.com/vi/example1/maxresdefault.jpg",
        "targetAudience": ["regular", "ambassador"],
        "order": 1
      },
      {
        "id": "video_2", 
        "title": "Posicionamento Correto da Câmera",
        "description": "Dicas de como posicionar corretamente a câmera para melhor análise",
        "youtubeUrl": "https://youtube.com/shorts/example2",
        "thumbnailUrl": "https://img.youtube.com/vi/example2/maxresdefault.jpg",
        "targetAudience": ["regular", "ambassador"],
        "order": 2
      },
      {
        "id": "video_3",
        "title": "Ferramentas para Embaixadores",
        "description": "Como usar as ferramentas específicas para embaixadores",
        "youtubeUrl": "https://youtube.com/shorts/example3",
        "thumbnailUrl": "https://img.youtube.com/vi/example3/maxresdefault.jpg",
        "targetAudience": ["ambassador"],
        "order": 3
      }
    ]
  };

  TutorialVideosService() {
    _initializeRemoteConfig();
  }

  Future<void> _initializeRemoteConfig() async {
    try {
      await _remoteConfig.setDefaults({
        _tutorialVideosKey: jsonEncode(_defaultVideos),
      });
      
      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: const Duration(hours: 1),
      ));
      
      await _remoteConfig.fetchAndActivate();
    } catch (e) {
      // If remote config fails, we'll use defaults
      print('Error initializing remote config for tutorial videos: $e');
    }
  }

  Future<List<TutorialVideo>> getTutorialVideos({Permission? userPermission}) async {
    try {
      // Ensure config is initialized
      await _initializeRemoteConfig();
      
      final String configJson = _remoteConfig.getString(_tutorialVideosKey);
      
      Map<String, dynamic> videosData;
      if (configJson.isEmpty) {
        videosData = _defaultVideos;
      } else {
        videosData = jsonDecode(configJson) as Map<String, dynamic>;
      }
      
      final List<dynamic> videosJson = videosData['videos'] as List<dynamic>;
      
      List<TutorialVideo> videos = videosJson
          .map((json) => TutorialVideo.fromJson(json as Map<String, dynamic>))
          .toList();
      
      // Filter videos based on user permission
      if (userPermission != null) {
        final String permissionString = userPermission.name;
        videos = videos.where((video) {
          return video.targetAudience.contains(permissionString);
        }).toList();
      }
      
      // Sort by order
      videos.sort((a, b) => a.order.compareTo(b.order));
      
      return videos;
    } catch (e) {
      print('Error fetching tutorial videos: $e');
      // Return default videos if there's an error
      final List<dynamic> videosJson = _defaultVideos['videos'] as List<dynamic>;
      List<TutorialVideo> videos = videosJson
          .map((json) => TutorialVideo.fromJson(json as Map<String, dynamic>))
          .toList();
      
      if (userPermission != null) {
        final String permissionString = userPermission.name;
        videos = videos.where((video) {
          return video.targetAudience.contains(permissionString);
        }).toList();
      }
      
      videos.sort((a, b) => a.order.compareTo(b.order));
      return videos;
    }
  }

  Future<void> refreshConfig() async {
    try {
      await _remoteConfig.fetchAndActivate();
    } catch (e) {
      print('Error refreshing remote config: $e');
    }
  }
}