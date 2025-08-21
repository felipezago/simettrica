import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/model/tutorial_step.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/tutorial_service.dart';

class TutorialScreen extends StatefulWidget {
  final Customer? customer;
  final Function(BuildContext) onComplete;

  const TutorialScreen({
    required this.onComplete,
    super.key,
    this.customer,
  });

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _currentStep = 0;
  List<TutorialStep> _steps = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    AnalyticsService.logScreenView(screenName: 'tutorial_screen');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeTutorialSteps();
  }

  void _initializeTutorialSteps() {
    final localization = AppLocalizations.of(context)!;
    _steps = [
      TutorialStep(
        title: localization.tutorialStep1Title,
        description: localization.tutorialStep1Description,
        imagePath: 'assets/tutorial/step_1.png',
      ),
      TutorialStep(
        title: localization.tutorialStep2Title,
        description: localization.tutorialStep2Description,
        imagePath: 'assets/tutorial/step_2.png',
      ),
      TutorialStep(
        title: localization.tutorialStep3Title,
        description: localization.tutorialStep3Description,
        imagePath: 'assets/tutorial/step_3.png',
      ),
      TutorialStep(
        title: localization.tutorialStep4Title,
        description: localization.tutorialStep4Description,
        imagePath: 'assets/tutorial/step_4.png',
      ),
      TutorialStep(
        title: localization.tutorialStep5Title,
        description: localization.tutorialStep5Description,
        imagePath: 'assets/tutorial/step_5.png',
      ),
      TutorialStep(
        title: localization.tutorialStep6Title,
        description: localization.tutorialStep6Description,
        imagePath: 'assets/tutorial/step_6.png',
      ),
      TutorialStep(
        title: localization.tutorialStep7Title,
        description: localization.tutorialStep7Description,
        imagePath: 'assets/tutorial/step_7.png',
      ),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeTutorial();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _skipTutorial() async {
    AnalyticsService.logUserEngagement(
      action: 'tutorial_skipped',
      category: 'onboarding',
    );

    await TutorialService.markTutorialAsSkipped();

    if (mounted) {
      widget.onComplete(context);
    }
  }

  Future<void> _completeTutorial() async {
    AnalyticsService.logUserEngagement(
      action: 'tutorial_completed',
      category: 'onboarding',
    );

    await TutorialService.markTutorialAsCompleted();

    if (mounted) {
      widget.onComplete(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colorScheme.surface,
        statusBarIconBrightness: colorScheme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: colorScheme.brightness,
      ),
    );

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // Header com indicador de progresso e botão pular
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.tutorialStepIndicator(
                          _currentStep + 1, _steps.length),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withAlpha(179),
                      ),
                    ),
                    TextButton(
                      onPressed: _skipTutorial,
                      child: Text(
                        localization.tutorialSkipButton,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Barra de progresso
              Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: LinearProgressIndicator(
                  value: (_currentStep + 1) / _steps.length,
                  backgroundColor: colorScheme.onSurface.withAlpha(26),
                  valueColor:
                      AlwaysStoppedAnimation<Color>(colorScheme.primary),
                ),
              ),
              const SizedBox(height: 24),

              // Título do passo
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  _steps[_currentStep].title,
                  style: textTheme.headlineMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentStep = index;
                    });
                  },
                  itemCount: _steps.length,
                  itemBuilder: (context, index) {
                    final step = _steps[index];
                    final ScrollController descriptionScrollController =
                        ScrollController();

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 8.0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final imageWidget = Container(
                            constraints: BoxConstraints(
                              maxWidth: double.infinity,
                              maxHeight: constraints.maxHeight * 0.7,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: colorScheme.primary.withAlpha(50),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.primary.withAlpha(26),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                step.imagePath,
                                fit: BoxFit.contain,
                              ),
                            ),
                          );
                          final descriptionWidget = Expanded(
                            child: Scrollbar(
                              controller: descriptionScrollController,
                              thumbVisibility: true,
                              child: SingleChildScrollView(
                                controller: descriptionScrollController,
                                child: Container(
                                  alignment: Alignment.topCenter,
                                  child: Text(
                                    step.description,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color:
                                          colorScheme.onSurface.withAlpha(204),
                                      height: 1.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                          );

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              imageWidget,
                              const SizedBox(height: 24),
                              descriptionWidget,
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),

              // Botões de navegação
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousStep,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: colorScheme.primary),
                          ),
                          child: Text(
                            localization.tutorialPreviousButton,
                            style: textTheme.titleMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _nextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          _currentStep == _steps.length - 1
                              ? localization.tutorialFinishButton
                              : localization.tutorialNextButton,
                          style: textTheme.titleMedium?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
