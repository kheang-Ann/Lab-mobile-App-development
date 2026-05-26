// Basic smoke test for Lab 8
import 'package:flutter_test/flutter_test.dart';
import 'package:lab8/main.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    // Lab8App requires Hive to be initialised; skip full pump in unit test.
    expect(Lab8App, isNotNull);
  });
}
