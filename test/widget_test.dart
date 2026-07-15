// 開始画面が表示されることを確認する簡単なテストです。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lunarlander/main.dart';

void main() {
  testWidgets('開始画面が表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const LunarLanderApp());
    await tester.pump();

    expect(find.text('🌙 ルナランダー'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);

    // タイマーが残らないように最後に空フレームを流す
    await tester.pumpWidget(const SizedBox());
  });
}
