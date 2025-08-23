import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/data/model/tutorial_video.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/tutorial/providers/tutorial_videos_provider.dart';
import 'package:simettrica/features/tutorial/widgets/tutorial_video_card.dart';
import 'package:simettrica/features/tutorial/widgets/tutorial_video_player_sheet.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

class TutorialVideosScreen extends StatefulWidget {
  const TutorialVideosScreen({super.key});

  @override
  State<TutorialVideosScreen> createState() => _TutorialVideosScreenState();
}

class _TutorialVideosScreenState extends State<TutorialVideosScreen> {
  @override
  void initState() {
    super.initState();

    final provider = context.read<TutorialVideosProvider>();
    final userPermission = context.read<UserProvider>().user?.permission;

    WidgetsBinding.instance
        .addPostFrameCallback((_) => provider.load(userPermission));

    AnalyticsService.logScreenView(screenName: 'tutorial_videos_screen');
  }

  Future<void> _refresh() async {
    final prov = context.read<TutorialVideosProvider>();
    final userPerm = context.read<UserProvider>().user?.permission;
    await prov.refresh(userPerm);
  }

  Future<void> _openVideo(TutorialVideo video) async {
    // Analytics que você já usa (mantenha se quiser)
    AnalyticsService.logUserEngagement(
      action: 'tutorial_video_opened_inline',
      category: 'tutorial',
      label: video.id,
    );

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => YouTubeVideoSheet(video: video),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    final colorScheme = Theme.of(context).colorScheme;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colorScheme.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Consumer<TutorialVideosProvider>(
      builder: (context, prov, _) {
        return Scaffold(
          appBar: DefaultAppBar(
            title: loc.tutorialVideos,
            backgroundColor: colorScheme.surface,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refresh,
                tooltip: loc.refresh,
              ),
            ],
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: _buildBody(prov, loc),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(TutorialVideosProvider prov, AppLocalizations loc) {
    if (prov.state == LoadingState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (prov.state == LoadingState.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 64),
            const SizedBox(height: 16),
            Text(loc.errorLoadingVideos, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final userPerm = context.read<UserProvider>().user?.permission;
                prov.load(userPerm);
              },
              child: Text(loc.tryAgain),
            ),
          ],
        ),
      );
    }

    if (prov.videos.isEmpty) {
      return Center(child: Text(loc.noVideosAvailable));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: prov.videos.length,
      itemBuilder: (c, i) {
        final v = prov.videos[i];
        return TutorialVideoCard(
          video: v,
          onTap: () => _openVideo(v),
        );
      },
    );
  }
}
