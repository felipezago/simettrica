enum ScreenIndex {
  home(0),
  customers(1),
  settings(2);

  final int value;
  const ScreenIndex(this.value);

  static ScreenIndex byIndex(index) =>
      ScreenIndex.values.firstWhere((e) => e.value == index);
}
