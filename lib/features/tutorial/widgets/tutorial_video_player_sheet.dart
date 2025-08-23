import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:simettrica/data/model/tutorial_video.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class YouTubeVideoSheet extends StatefulWidget {
  final TutorialVideo video;

  const YouTubeVideoSheet({super.key, required this.video});

  @override
  State<YouTubeVideoSheet> createState() => _YouTubeVideoSheetState();
}

class _YouTubeVideoSheetState extends State<YouTubeVideoSheet> {
  late YoutubePlayerController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    final id = widget.video.videoId ?? '';
    _controller = YoutubePlayerController.fromVideoId(
      videoId: id,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        enableCaption: true,
        strictRelatedVideos: true,
        playsInline: true,
      ),
    )..listen((value) {
        if (value.playerState == PlayerState.playing && !_ready) {
          setState(() => _ready = true);
        }
      });
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final player = YoutubePlayer(controller: _controller);
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        minChildSize: 0.40,
        initialChildSize: 0.55,
        maxChildSize: 0.70,
        builder: (_, scroll) {
          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: CustomScrollView(
              controller: scroll,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              children: [
                                Positioned.fill(child: player),
                                if (!_ready)
                                  const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.video.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurface,
                                    ),
                              ),
                            ),
                            IconButton(
                              tooltip: loc.openOnYoutube,
                              icon: Icon(
                                Icons.open_in_new_rounded,
                                color: colorScheme.onSurface,
                              ),
                              onPressed: () async {
                                final uri = Uri.parse(widget.video.youtubeUrl);
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              },
                            ),
                            IconButton(
                              tooltip: loc.close,
                              icon: Icon(
                                Icons.close_rounded,
                                color: colorScheme.onSurface,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.video.description,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                    height: 1.25,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
              ],
            ),
          );
        },
      ),
    );
  }
}
