import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_switches.dart';

void main() {
  late DebugSwitches switches;

  setUp(() => switches = DebugSwitches());

  test('both switches start off', () {
    expect(switches.failNextLoad, isFalse);
    expect(switches.failNextSave, isFalse);
    expect(switches.takeFailNextLoad(), isFalse);
    expect(switches.takeFailNextSave(), isFalse);
  });

  test('failNextLoad fires exactly once, then resets itself', () {
    switches.failNextLoad = true;

    expect(switches.takeFailNextLoad(), isTrue);
    expect(switches.failNextLoad, isFalse);
    expect(switches.takeFailNextLoad(), isFalse);
  });

  test('failNextSave fires exactly once, then resets itself', () {
    switches.failNextSave = true;

    expect(switches.takeFailNextSave(), isTrue);
    expect(switches.failNextSave, isFalse);
    expect(switches.takeFailNextSave(), isFalse);
  });

  test('the switches are independent', () {
    switches.failNextSave = true;

    expect(switches.takeFailNextLoad(), isFalse);
    expect(switches.takeFailNextSave(), isTrue);
  });
}
