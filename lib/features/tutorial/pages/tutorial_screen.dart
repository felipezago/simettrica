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
                                color: colorScheme.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: colorScheme.primary.withOpacity(0.2),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: colorScheme.primary.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: _buildTutorialIllustration(index, colorScheme, localization),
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

  Widget _buildTutorialIllustration(int index, ColorScheme colorScheme, AppLocalizations localization) {
    switch (index) {
      case 0:
        return _buildPositioningIllustration(colorScheme);
      case 1:
        return _buildCameraIllustration(colorScheme);
      case 2:
        return _buildAnalysisIllustration(colorScheme, localization);
      case 3:
        return _buildResultsIllustration(colorScheme, localization);
      default:
        return _buildDefaultIllustration(colorScheme);
    }
  }

  Widget _buildPositioningIllustration(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Face outline
          Container(
            width: 120,
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: colorScheme.primary, width: 3),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Stack(
              children: [
                // Eyes
                Positioned(
                  top: 40,
                  left: 25,
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 25,
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                // Eyebrows (highlighted)
                Positioned(
                  top: 25,
                  left: 20,
                  child: Container(
                    width: 25,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Positioned(
                  top: 25,
                  right: 20,
                  child: Container(
                    width: 25,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                // Nose
                Positioned(
                  top: 65,
                  left: 55,
                  child: Container(
                    width: 10,
                    height: 20,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.primary, width: 2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                // Mouth
                Positioned(
                  bottom: 30,
                  left: 45,
                  child: Container(
                    width: 30,
                    height: 8,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.primary, width: 2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lightbulb, color: colorScheme.secondary, size: 20),
              const SizedBox(width: 8),
              Icon(Icons.camera_alt, color: colorScheme.primary, size: 24),
              const SizedBox(width: 8),
              Icon(Icons.lightbulb, color: colorScheme.secondary, size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCameraIllustration(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Camera viewfinder
          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              border: Border.all(color: colorScheme.primary, width: 3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                // Grid lines
                CustomPaint(
                  size: const Size(double.infinity, 180),
                  painter: GridPainter(color: colorScheme.primary.withOpacity(0.3)),
                ),
                // Face in viewfinder
                Center(
                  child: Container(
                    width: 80,
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.primary, width: 2),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Eyebrows
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              width: 15,
                              height: 4,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            Container(
                              width: 15,
                              height: 4,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Eyes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Focus indicator
                Positioned(
                  top: 40,
                  left: 60,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.green, width: 2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Camera button
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: colorScheme.onSurface, width: 3),
            ),
            child: Icon(
              Icons.camera_alt,
              color: colorScheme.onPrimary,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisIllustration(ColorScheme colorScheme, AppLocalizations localization) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Analysis screen mockup
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border.all(color: colorScheme.primary, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                // Face with analysis lines
                Center(
                  child: Stack(
                    children: [
                      // Face
                      Container(
                        width: 100,
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: colorScheme.onSurface.withOpacity(0.3), width: 2),
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      // Symmetry line
                      Positioned(
                        left: 50,
                        top: 0,
                        child: Container(
                          width: 2,
                          height: 120,
                          color: Colors.red,
                        ),
                      ),
                      // Analysis points
                      ...List.generate(6, (index) => Positioned(
                        left: 20 + (index % 3) * 30,
                        top: 20 + (index ~/ 3) * 40,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                        ),
                      )),
                    ],
                  ),
                ),
                // Loading indicator
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: LinearProgressIndicator(
                    value: 0.7,
                    backgroundColor: colorScheme.onSurface.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.analytics, color: colorScheme.primary, size: 24),
              const SizedBox(width: 8),
              Text(
                localization.tutorialAnalyzing,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsIllustration(ColorScheme colorScheme, AppLocalizations localization) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Results card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border.all(color: colorScheme.primary, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                // Score
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '85%',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.check_circle, color: Colors.green, size: 24),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  localization.tutorialGoodSymmetry,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                // Mini bars
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMiniBar(localization.tutorialHeight, 0.8, Colors.blue),
                    _buildMiniBar(localization.tutorialWidth, 0.9, Colors.green),
                    _buildMiniBar(localization.tutorialShape, 0.7, Colors.orange),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Share buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.share, color: colorScheme.primary, size: 20),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.save_alt, color: colorScheme.primary, size: 20),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.print, color: colorScheme.primary, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniBar(String label, double value, Color color) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 30,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 40,
              height: 30 * value,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildDefaultIllustration(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getStepIcon(0),
            size: 64,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Ilustração do Tutorial',
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

// Add a simple grid painter for the camera viewfinder
class GridPainter extends CustomPainter {
  final Color color;

  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    // Vertical lines
    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 2 / 3, 0),
      Offset(size.width * 2 / 3, size.height),
      paint,
    );

    // Horizontal lines
    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 2 / 3),
      Offset(size.width, size.height * 2 / 3),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}