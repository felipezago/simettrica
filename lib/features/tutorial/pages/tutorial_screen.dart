import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/model/tutorial_step.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/tutorial_service.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';

class TutorialScreen extends StatefulWidget {
  final Customer? customer;
  final VoidCallback? onSkip;
  final VoidCallback? onComplete;

  const TutorialScreen({
    super.key,
    this.customer,
    this.onSkip,
    this.onComplete,
  });

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> with TickerProviderStateMixin {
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
        imagePath: 'assets/tutorial/step1.png',
      ),
      TutorialStep(
        title: localization.tutorialStep2Title,
        description: localization.tutorialStep2Description,
        imagePath: 'assets/tutorial/step2.png',
      ),
      TutorialStep(
        title: localization.tutorialStep3Title,
        description: localization.tutorialStep3Description,
        imagePath: 'assets/tutorial/step3.png',
      ),
      TutorialStep(
        title: localization.tutorialStep4Title,
        description: localization.tutorialStep4Description,
        imagePath: 'assets/tutorial/step4.png',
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
    
    if (widget.onSkip != null) {
      widget.onSkip!();
    } else {
      _navigateToSymmetryAnalyzer();
    }
  }

  Future<void> _completeTutorial() async {
    AnalyticsService.logUserEngagement(
      action: 'tutorial_completed',
      category: 'onboarding',
    );
    
    await TutorialService.markTutorialAsCompleted();
    
    if (widget.onComplete != null) {
      widget.onComplete!();
    } else {
      _navigateToSymmetryAnalyzer();
    }
  }

  void _navigateToSymmetryAnalyzer() {
    Navigator.of(context).pushReplacement(
      SlideRightRoute(
        page: SymmetryAnalyzer(customer: widget.customer),
      ),
    );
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
              // Header with progress and skip button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Progress indicator
                    Text(
                      localization.tutorialStepIndicator(_currentStep + 1, _steps.length),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    // Skip button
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
              
              // Progress bar
              Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: LinearProgressIndicator(
                  value: (_currentStep + 1) / _steps.length,
                  backgroundColor: colorScheme.onSurface.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                ),
              ),
              
              // Tutorial content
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
                    return Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          
                          // Step image (placeholder for now)
                          Expanded(
                            flex: 3,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: colorScheme.primary.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _getStepIcon(index),
                                      size: 64,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Screenshot ${index + 1}',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Step content
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                Text(
                                  step.title,
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  step.description,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: colorScheme.onSurface.withOpacity(0.8),
                                    height: 1.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    // Previous button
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
                    
                    // Next/Finish button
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

  IconData _getStepIcon(int index) {
    switch (index) {
      case 0:
        return Icons.person_pin_circle;
      case 1:
        return Icons.camera_alt;
      case 2:
        return Icons.analytics;
      case 3:
        return Icons.assessment;
      default:
        return Icons.help;
    }
  }
}