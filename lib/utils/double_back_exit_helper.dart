bool isSecondBackPressWithinWindow({
  required DateTime? lastBackPress,
  required DateTime currentPress,
  required Duration exitTimeWindow,
}) {
  if (lastBackPress == null) return false;

  final elapsed = currentPress.difference(lastBackPress);
  return !elapsed.isNegative && elapsed <= exitTimeWindow;
}
