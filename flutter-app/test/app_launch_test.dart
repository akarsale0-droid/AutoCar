import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_market/main.dart';

void main() {
  testWidgets('App launches: splash shows then home renders', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: AutoMarketApp()));
    await tester.pump();
    // New splash design: navy background with the "Store Car" wordmark
    // (letters appear one by one; the Semantics label carries full text).
    expect(find.bySemanticsLabel('Store Car'), findsWidgets,
        reason: 'splash brand visible');
    // advance past splash animation + navigation timer (3.2s drive + 0.9s settle)
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull, reason: 'no exception during splash->home');
    expect(find.text('الرئيسية'), findsWidgets, reason: 'home shell rendered');
  });
}
