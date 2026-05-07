import 'package:flutter/material.dart';
import 'package:pod_player/pod_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:simettrica/data/model/tutorial_video.dart';
import 'package:simettrica/core/tools/youtube_utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class YouTubeVideoSheet extends StatefulWidget {
  final TutorialVideo video;

  const YouTubeVideoSheet({super.key, required this.video});

  @override
  State<YouTubeVideoSheet> createState() => _YouTubeVideoSheetState();
}

class _YouTubeVideoSheetState extends State<YouTubeVideoSheet> {
  late PodPlayerController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  bool get _isShorts => YouTubeUtils.isShortUrl(widget.video.youtubeUrl);

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _controller = PodPlayerController(
        playVideoFrom: PlayVideoFrom.youtube(widget.video.youtubeUrl),
        podPlayerConfig: const PodPlayerConfig(
          autoPlay: true,
          isLooping: false,
          videoQualityPriority: [720, 360],
        ),
      )..initialise().then((_) {
          if (mounted) {
            setState(() => _isLoading = false);
          }
        }).catchError((error) {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _hasError = true;
            });
          }
        });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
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
                            child: _hasError
                                ? _buildErrorWidget(loc, colorScheme)
                                : _isLoading
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : PodVideoPlayer(
                                        controller: _controller,
                                        videoAspectRatio:
                                            _isShorts ? 9 / 16 : 16 / 9,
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

  Widget _buildErrorWidget(AppLocalizations loc, ColorScheme colorScheme) {
    return Container(
      color: colorScheme.errorContainer,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: colorScheme.onErrorContainer,
            ),
            const SizedBox(height: 8),
            Text(
              loc.videoNotAvailableInApp,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onErrorContainer,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                final uri = Uri.parse(widget.video.youtubeUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                }
              },
              icon: const Icon(Icons.open_in_new),
              label: Text(loc.openOnYoutube),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
