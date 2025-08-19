class TutorialStep {
  final String title;
  final String description;
  final String? imagePath;

  const TutorialStep({
    required this.title,
    required this.description,
    this.imagePath,
  });
}