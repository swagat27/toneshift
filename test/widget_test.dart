import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:toneshift/main.dart';

void main() {
  const channel = MethodChannel('com.toneshift/native');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('ToneShift shows masked key and prominent accessibility disclosure', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    bool openedSettings = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      switch (call.method) {
        case 'hasApiKey':
          return true;
        case 'getMaskedApiKey':
          return '••••••••7890';
        case 'isAccessibilityEnabled':
          return false;
        case 'getPresets':
          return jsonEncode([
            {'id': 'shorten', 'label': 'Shorten', 'instruction': 'Make it short.'},
          ]);
        case 'getUsageLog':
          return '[]';
        case 'openAccessibilitySettings':
          openedSettings = true;
          return true;
        default:
          return null;
      }
    });

    await tester.pumpWidget(const ToneShiftApp());
    await tester.pumpAndSettle();

    expect(find.text('ToneShift'), findsOneWidget);
    expect(find.textContaining('••••••••7890'), findsOneWidget);
    expect(find.text('Shorten'), findsOneWidget);

    await tester.tap(find.text('Enable floating pill'));
    await tester.pumpAndSettle();

    expect(find.text('Enable ToneShift Floating Pill'), findsOneWidget);
    expect(find.text('Continue to Settings'), findsOneWidget);
    expect(openedSettings, isFalse);

    await tester.tap(find.text('Continue to Settings'));
    await tester.pumpAndSettle();
    expect(openedSettings, isTrue);
  });

  testWidgets('ToneShift surfaces storage errors cleanly on saveApiKey failure', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      switch (call.method) {
        case 'hasApiKey':
          return false;
        case 'getMaskedApiKey':
          return null;
        case 'isAccessibilityEnabled':
          return false;
        case 'getPresets':
          return '[]';
        case 'getUsageLog':
          return '[]';
        case 'saveApiKey':
          throw PlatformException(
            code: 'STORAGE_ERROR',
            message: 'Encrypted storage is unavailable on this device.',
          );
        default:
          return null;
      }
    });

    await tester.pumpWidget(const ToneShiftApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'AIzaSyDummyKeyForTest12345');
    await tester.ensureVisible(find.text('Save key'));
    await tester.tap(find.text('Save key'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Encrypted storage is unavailable on this device.'), findsOneWidget);
  });
}
