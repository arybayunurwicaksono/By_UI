import 'dart:async';

import 'package:by_ui/by_ui.dart';
import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ByTextField', () {
    testWidgets('renders all variants and sizes without errors',
        (tester) async {
      for (final variant in ByTextFieldVariant.values) {
        for (final size in ByTextFieldSize.values) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: ByTextField(
                    label: 'Field ${variant.name}',
                    hintText: 'Enter text',
                    variant: variant,
                    size: size,
                  ),
                ),
              ),
            ),
          );
          expect(find.text('Field ${variant.name}'), findsOneWidget);
        }
      }
    });

    testWidgets('debounce triggers typing pulse then error or valid state',
        (tester) async {
      final states = <ByTextFieldState>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField(
                label: 'Password',
                type: ByTextFieldType.password,
                debounceDuration: const Duration(milliseconds: 500),
                onStateChanged: states.add,
                validator: (value) {
                  if (value.length < 8) return 'Minimal 8 karakter';
                  return null;
                },
              ),
            ),
          ),
        ),
      );

      // Focus and type invalid password
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();

      expect(states.contains(ByTextFieldState.typing), isTrue);

      // Wait for debounce to elapse
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump(const Duration(milliseconds: 50));

      expect(states.last, ByTextFieldState.error);
      // Dual suffix: both obscure icon and error info icon are visible
      expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);

      // Hover error info icon to open ByTooltip with error text
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(
        tester.getCenter(find.byIcon(Icons.info_outline_rounded)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Minimal 8 karakter'), findsOneWidget);

      await gesture.moveTo(Offset.zero);
      await tester.pump();
      await gesture.removePointer();

      // Now enter a valid password
      await tester.enterText(find.byType(TextField), 'Abc123!@#');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pump(const Duration(milliseconds: 50));

      expect(states.last, ByTextFieldState.valid);
      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
    });

    testWidgets(
        'type password masks with * and toggles obscureText on suffix eye icon tap',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField(
                type: ByTextFieldType.password,
                hintText: 'Secret',
              ),
            ),
          ),
        ),
      );

      TextField field = tester.widget(find.byType(TextField));
      expect(field.obscureText, isTrue);
      expect(field.obscuringCharacter, '*');

      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pump();

      field = tester.widget(find.byType(TextField));
      expect(field.obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
    });

    testWidgets('supports custom width, height, padding, and borderRadius',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField(
                width: 310.0,
                height: 64.0,
                padding: const EdgeInsets.symmetric(horizontal: 22.0),
                borderRadius: BorderRadius.circular(20.0),
                hintText: 'Custom size',
              ),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(ByTextField));
      expect(size.width, 310.0);
      expect(size.height, greaterThanOrEqualTo(64.0));
    });

    testWidgets('supports customizable per-state pulse and motion intensity',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField(
                hintText: 'Custom effects',
                enableFocusPulse: true,
                enableTypingPulse: false,
                enableValidPulse: true,
                enableErrorPulse: false,
                focusEffect: ByTextFieldMotionEffect.shake,
                validEffect: ByTextFieldMotionEffect.scalePop,
                errorEffect: ByTextFieldMotionEffect.shakeAndTilt,
                scalePopFactor: 0.05,
                shakeDistance: 10.0,
                tiltAngle: 0.04,
                debounceDuration: const Duration(milliseconds: 300),
                validator: (v) => v.isEmpty ? 'Required' : null,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'ok');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ByTextField), findsOneWidget);
    });

    testWidgets(
        'supports nod, squashPop, ambientGlow, tintFlash, and hoverSheen',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField(
                hintText: 'All animations',
                focusEffect: ByTextFieldMotionEffect.squashPop,
                validEffect: ByTextFieldMotionEffect.nod,
                errorEffect: ByTextFieldMotionEffect.shakeAndTilt,
                enableAmbientGlow: true,
                enableTintFlash: true,
                enableHoverSheen: true,
                debounceDuration: const Duration(milliseconds: 250),
                validator: (v) => v.length < 2 ? 'Too short' : null,
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.byType(ByTextField)));
      await tester.pump();

      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'ok');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.byType(ByTextField), findsOneWidget);

      await gesture.removePointer();
    });

    testWidgets(
        'ByTextField.search triggers debounced onSearch and clearEffect',
        (tester) async {
      String? lastQuery;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField.search(
                clearEffect: ByTextFieldClearEffect.scatter,
                debounceDuration: const Duration(milliseconds: 300),
                onSearch: (q) => lastQuery = q,
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.search_rounded), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.pump();
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 350));
      expect(lastQuery, 'flutter');

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(lastQuery, '');
      await tester.pump(const Duration(milliseconds: 550));
    });

    testWidgets('type number filters non-digit characters', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField(
                type: ByTextFieldType.number,
                hintText: 'Age',
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '12ab34');
      await tester.pump();
      final TextField field = tester.widget(find.byType(TextField));
      expect(field.controller!.text, '1234');
    });

    testWidgets(
        'isLoading uses periodic ByDynamicBorderLayer pulse instead of suffix spinner',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField.search(
                isLoading: true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(ByDynamicBorderLayer), findsOneWidget);
    });

    testWidgets(
        'search does not pulse while typing, pulses during async onSearch, and stops when done',
        (tester) async {
      final completer = Completer<void>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTextField.search(
                debounceDuration: const Duration(milliseconds: 300),
                onSearch: (q) => completer.future,
              ),
            ),
          ),
        ),
      );

      // While typing (before debounce): NO pulse
      await tester.enterText(find.byType(TextField), 'dart');
      await tester.pump();
      expect(find.byType(ByDynamicBorderLayer), findsNothing);

      // After debounce: async onSearch is running -> loading pulse active
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(ByDynamicBorderLayer), findsOneWidget);

      // When search completes -> pulse stops
      completer.complete();
      await tester.pump();
      expect(find.byType(ByDynamicBorderLayer), findsNothing);
    });
  });
}
