import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/data/model/tutorial_video.dart';
import 'package:simettrica/data/services/tutorial_videos_service.dart';

class TutorialVideosProvider extends BaseProvider {
  final TutorialVideosService service = TutorialVideosService();

  TutorialVideosProvider();

  List<TutorialVideo> _videos = [];
  TutorialVideo? _active;
  bool _inlinePlayerOpen = false;

  List<TutorialVideo> get videos => _videos;
  TutorialVideo? get activeVideo => _active;
  bool get inlinePlayerOpen => _inlinePlayerOpen;

  Future<void> load(Permission? permission) async {
    setLoadingState(LoadingState.loading);

    try {
      _videos = await service.getTutorialVideos(userPermission: permission);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  Future<void> refresh(Permission? permission) async {
    try {
      _videos = await service.refresh(userPermission: permission);
      notifyListeners();
    } catch (_) {}
  }

  void openInlinePlayer(TutorialVideo video) {
    _active = video;
    _inlinePlayerOpen = true;
    notifyListeners();
  }

  void closeInlinePlayer() {
    _inlinePlayerOpen = false;
    _active = null;
    notifyListeners();
  }

  void setActiveVideo(TutorialVideo? video) {
    _active = video;
    notifyListeners();
  }
}
