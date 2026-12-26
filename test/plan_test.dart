import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/main.dart';

void main() {
  test('empty, partial and complete schedules', () {
    expect(progress(0, 0), 0);
    expect(progress(1, 4), .25);
    expect(progress(3, 3), 1);
  });
  testWidgets('sign in and registration share a masked password field', (
    t,
  ) async {
    await t.pumpWidget(const MaterialApp(home: Login()));
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(
      t.widget<TextField>(find.byType(TextField).last).obscureText,
      isTrue,
    );
  });
}
