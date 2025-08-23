import 'dart:async';
import 'dart:convert';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/data/model/tutorial_video.dart';

class TutorialVideosService {
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
  static const String _tutorialVideosKey = 'tutorial_videos';

  bool _settingsApplied = false;
  Completer<void>? _initCompleter;
  List<TutorialVideo>? _cache;
  DateTime? _lastFetch;

  Future<void> _initializeRemoteConfig() async {
    if (_initCompleter != null) {
      return _initCompleter!.future;
    }
    _initCompleter = Completer();
    try {
      if (!_settingsApplied) {
        await _remoteConfig.setConfigSettings(
          RemoteConfigSettings(
            fetchTimeout: const Duration(seconds: 25),
            minimumFetchInterval: const Duration(minutes: 30),
          ),
        );
        _settingsApplied = true;
      }
      await _remoteConfig.fetchAndActivate();
      _initCompleter!.complete();
    } catch (e) {
      _initCompleter!.complete();
    }
  }

  Future<List<TutorialVideo>> getTutorialVideos({
    Permission? userPermission,
    bool forceRefresh = false,
  }) async {
    await _initializeRemoteConfig();

    final now = DateTime.now();
    if (!forceRefresh &&
        _cache != null &&
        _lastFetch != null &&
        now.difference(_lastFetch!) < const Duration(minutes: 10)) {
      return _filtered(_cache!, userPermission);
    }

    try {
      final raw = _remoteConfig.getString(_tutorialVideosKey);
      if (raw.isEmpty) {
        _cache = [];
        _lastFetch = now;
        return _filtered(_cache!, userPermission);
      }

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final list = (decoded['videos'] as List<dynamic>)
          .map((e) => TutorialVideo.fromJson(e as Map<String, dynamic>))
          .toList();

      list.sort((a, b) => a.order.compareTo(b.order));
      _cache = list;
      _lastFetch = now;

      return _filtered(list, userPermission);
    } catch (e) {
      return _filtered(_cache ?? [], userPermission);
    }
  }

  List<TutorialVideo> _filtered(List<TutorialVideo> list, Permission? perm) {
    if (perm == null || perm == Permission.admin) return list;
    final p = perm.name;
    return list.where((v) => v.targetAudience.contains(p)).toList();
  }

  Future<List<TutorialVideo>> refresh({
    Permission? userPermission,
  }) async {
    await _remoteConfig.fetchAndActivate();
    return getTutorialVideos(
        userPermission: userPermission, forceRefresh: true);
  }
}
