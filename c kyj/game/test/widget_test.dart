// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:game/main.dart';

void main() {
  testWidgets('앱이 홈 화면으로 시작한다', (WidgetTester tester) async {
    await tester.pumpWidget(const PickPlayApp());

    expect(find.text('PickPlay'), findsOneWidget);
    expect(find.text('실시간 동접'), findsOneWidget);
  });
}
