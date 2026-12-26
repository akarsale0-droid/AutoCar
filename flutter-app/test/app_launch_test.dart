import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_market/main.dart';

void main() {
  testWidgets('App launches directly on home (splash bypassed)', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: AutoMarketApp()));
    await tester.pump();
    // Splash is bypassed: the app must open straight on the home shell
    // without any timer/animation/audio dependency.
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull, reason: 'no exception on direct home launch');
    expect(find.text('الرئيسية'), findsWidgets, reason: 'home shell rendered');
  });
}
