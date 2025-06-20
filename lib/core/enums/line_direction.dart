enum LineDirection {
  vertical,
  horizontal;

  static LineDirection fromIndex(int index) => LineDirection.values[index];
}
