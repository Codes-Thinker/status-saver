import 'package:flutter_test/flutter_test.dart';
import 'package:watsapp_status_sever/utils/double_back_exit_helper.dart';

void main() {
  const exitTimeWindow = Duration(seconds: 2);
  final firstPress = DateTime(2026, 1, 1);

  test('does not exit without a previous back press', () {
    expect(
      isSecondBackPressWithinWindow(
        lastBackPress: null,
        currentPress: firstPress,
        exitTimeWindow: exitTimeWindow,
      ),
      isFalse,
    );
  });

  test('allows a second press within the exit window', () {
    expect(
      isSecondBackPressWithinWindow(
        lastBackPress: firstPress,
        currentPress: firstPress.add(const Duration(seconds: 2)),
        exitTimeWindow: exitTimeWindow,
      ),
      isTrue,
    );
  });

  test('does not allow a press after the exit window', () {
    expect(
      isSecondBackPressWithinWindow(
        lastBackPress: firstPress,
        currentPress: firstPress.add(const Duration(milliseconds: 2001)),
        exitTimeWindow: exitTimeWindow,
      ),
      isFalse,
    );
  });
}
