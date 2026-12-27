import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/main.dart';
import 'package:flutter/material.dart';

void main() {
  test('Bounded task titles', () {
    expect(validTitle('  '), isFalse);
    expect(validTitle('a' * 160), isTrue);
    expect(validTitle('a' * 161), isFalse);
  });
  testWidgets('Missing credentials do not reach Firebase', (t) async {
    await t.pumpWidget(const MaterialApp(home: Login()));
    await t.tap(find.text('Sign in'));
    await t.pump();
    expect(find.text('Enter your email and password.'), findsOneWidget);
  });
}
