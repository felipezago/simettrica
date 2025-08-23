import 'dart:math';

import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/services/ad_service.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

const List<String> dicas = [
  "Iluminação uniforme ajuda a manter a consistência entre análises.",
];

class SymmetrySuccessPage extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback? onShare;
  final bool canShare;

  const SymmetrySuccessPage({
    required this.onBack,
    super.key,
    this.onShare,
  }) : canShare = onShare != null;

  Future<void> startSymmetry(BuildContext context) async {
    final AdService adService = AdService();

    // TODO: centralize logic
    AnalyticsService.logUserEngagement(
      action: 'symmetry_opened',
      category: 'navigation',
    );

    final UserProvider userProvider = context.read<UserProvider>();
    await userProvider.checkUserPermission();

    final bool canUse = await userProvider.canUse();
    final bool isRewarded = await userProvider.isRewarded();
    final bool isPremium = userProvider.isPremium;

    if (!context.mounted) return;
    if (!canUse) {
      AnalyticsService.logUserEngagement(
        action: 'limit_reached',
        category: 'symmetry_analysis',
      );

      return await showLimitExceededDialog(
        context,
        isRewarded: isRewarded,
        onRewarded: () {
          userProvider.setRewarded();
          Navigator.of(context).pushReplacement(
            SlideRightRoute(
              page: SymmetryAnalyzer(),
            ),
          );
        },
      );
    }

    if (!isPremium && userProvider.qtyUsed >= 1) {
      AnalyticsService.logAdViewed(
        adType: 'interstitial',
        placement: 'before_analysis_home',
      );

      final loaderOverlay = context.loaderOverlay;
      loaderOverlay.show();

      // Intercala entre rewarded e interstitial para não cansar o usuário
      if (userProvider.qtyUsed % 2 == 0) {
        await adService.showRewardedAd(
          context,
          onRewarded: () async {
            loaderOverlay.hide();
            if (context.mounted) {
              await navigateToSymmetry(context);
            }
          },
        );
      } else {
        await adService.showInterstitialAd(
          context,
          onAdClosed: () async {
            loaderOverlay.hide();
            if (context.mounted) {
              await navigateToSymmetry(context);
            }
          },
        );
      }
      return;
    }

    await navigateToSymmetry(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),

            // Ícone / animação de sucesso
            _SuccessIcon(),
            const SizedBox(height: 16),
            Text(
              "Análise finalizada!",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                "Sua imagem foi salva com sucesso. Vamos iniciar uma nova análise?",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            // Espaço de crescimento futuro (ex.: percentual, dicas, etc.)
            const Spacer(),
            const _FuturePlaceholderArea(),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => startSymmetry(context),
                      label: const Text("Nova análise"),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (canShare)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.share),
                        onPressed: onShare,
                        label: const Text("Compartilhar"),
                      ),
                    ),
                  if (canShare) const SizedBox(height: 12),
                  TextButton(
                    onPressed: onBack,
                    child: const Text("Voltar"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessIcon extends StatefulWidget {
  @override
  State<_SuccessIcon> createState() => _SuccessIconState();
}

class _SuccessIconState extends State<_SuccessIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ScaleTransition(
      scale: _scale,
      child: CircleAvatar(
        radius: 42,
        backgroundColor: colorScheme.primaryContainer,
        child: Icon(
          Icons.check_rounded,
          size: 48,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _FuturePlaceholderArea extends StatelessWidget {
  const _FuturePlaceholderArea();

  @override
  Widget build(BuildContext context) {
    // Simples e discreto; pode virar dicas / percentuais / badges no futuro
    final style = Theme.of(context).textTheme.bodySmall;
    final dica = dicas[Random().nextInt(dicas.length)];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Opacity(
        opacity: 0.6,
        child: Text(
          "Dica: $dica",
          style:
              style?.copyWith(color: Theme.of(context).colorScheme.onSurface),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
