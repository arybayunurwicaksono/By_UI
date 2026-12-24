import 'package:by_ui/by_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ByTimeRange', () {
    test('calculates standard and overnight durations accurately', () {
      const standard = ByTimeRange(
        start: TimeOfDay(hour: 9, minute: 0),
        end: TimeOfDay(hour: 17, minute: 30),
      );
      expect(standard.isOvernight, isFalse);
      expect(standard.duration(), const Duration(hours: 8, minutes: 30));

      const overnight = ByTimeRange(
        start: TimeOfDay(hour: 22, minute: 0),
        end: TimeOfDay(hour: 6, minute: 0),
      );
      expect(overnight.isOvernight, isTrue);
      expect(overnight.duration(allowOvernight: false), Duration.zero);
      expect(
        overnight.duration(allowOvernight: true),
        const Duration(hours: 8),
      );
    });
  });

  group('ByTimePicker Widget Tests', () {
    testWidgets('renders multiWheel 12h AM/PM and confirms initial time',
        (tester) async {
      TimeOfDay? confirmed;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTimePicker(
                mode: ByTimePickerMode.single,
                layout: ByTimePickerLayout.multiWheel,
                format: ByTimeFormat.h12,
                initialTime: const TimeOfDay(hour: 14, minute: 30),
                onConfirmTime: (t) => confirmed = t,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AM'), findsOneWidget);
      expect(find.text('PM'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(confirmed, const TimeOfDay(hour: 14, minute: 30));
    });

    testWidgets('supports stepByStep layout Next / Back / Confirm flow',
        (tester) async {
      TimeOfDay? confirmed;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTimePicker(
                mode: ByTimePickerMode.single,
                layout: ByTimePickerLayout.stepByStep,
                format: ByTimeFormat.h12,
                initialTime: const TimeOfDay(hour: 9, minute: 15),
                onConfirmTime: (t) => confirmed = t,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('HR'), findsOneWidget);
      expect(find.text('MIN'), findsOneWidget);
      expect(find.text('AM/PM'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Back'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(confirmed, const TimeOfDay(hour: 9, minute: 15));
    });

    testWidgets('switches between Wheel and Analog dial and toggles AM/PM',
        (tester) async {
      TimeOfDay? latest;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTimePicker(
                mode: ByTimePickerMode.single,
                layout: ByTimePickerLayout.multiWheel,
                allowLayoutSwitch: true,
                format: ByTimeFormat.h12,
                initialTime: const TimeOfDay(hour: 8, minute: 0),
                onTimeChanged: (t) => latest = t,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Analog'));
      await tester.pumpAndSettle();

      expect(find.byType(ByAnalogClockView), findsOneWidget);
      expect(find.text('08'), findsOneWidget);
      expect(find.text('00'), findsOneWidget);

      await tester.tap(find.text('PM'));
      await tester.pumpAndSettle();

      expect(latest, const TimeOfDay(hour: 20, minute: 0));
    });

    testWidgets('analog dial supports press, hold, and drag before release',
        (tester) async {
      TimeOfDay? latest;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTimePicker(
                mode: ByTimePickerMode.single,
                layout: ByTimePickerLayout.analog,
                format: ByTimeFormat.h12,
                autoSwitchToMinute: true,
                initialTime: const TimeOfDay(hour: 12, minute: 0),
                onTimeChanged: (t) => latest = t,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dialFinder = find
          .descendant(
            of: find.byType(ByAnalogClockView),
            matching: find.byType(GestureDetector),
          )
          .last;
      final center = tester.getCenter(dialFinder);

      // Press at 12 o'clock, hold, and drag to 3 o'clock (hour = 3)
      final gesture = await tester.startGesture(center + const Offset(0, -80));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveTo(center + const Offset(80, 0));
      await tester.pump(const Duration(milliseconds: 50));

      expect(latest, const TimeOfDay(hour: 15, minute: 0));

      // Release switches to minute mode without altering the dragged hour
      await gesture.up();
      await tester.pumpAndSettle();

      expect(latest, const TimeOfDay(hour: 15, minute: 0));
    });

    testWidgets('range mode displays START/END tabs and overnight duration',
        (tester) async {
      ByTimeRange? confirmedRange;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTimePicker(
                mode: ByTimePickerMode.range,
                layout: ByTimePickerLayout.analog,
                format: ByTimeFormat.h24,
                allowOvernightRange: true,
                initialTimeRange: const ByTimeRange(
                  start: TimeOfDay(hour: 22, minute: 0),
                  end: TimeOfDay(hour: 6, minute: 0),
                ),
                onConfirmRange: (r) => confirmedRange = r,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('START  22:00'), findsOneWidget);
      expect(find.text('END  06:00'), findsOneWidget);
      expect(find.text('8h 00m (Overnight)'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(
        confirmedRange,
        const ByTimeRange(
          start: TimeOfDay(hour: 22, minute: 0),
          end: TimeOfDay(hour: 6, minute: 0),
        ),
      );
    });

    testWidgets('enforces minTime, maxTime, and minuteInterval clamping',
        (tester) async {
      TimeOfDay? confirmed;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByTimePicker(
                mode: ByTimePickerMode.single,
                layout: ByTimePickerLayout.multiWheel,
                format: ByTimeFormat.h24,
                minuteInterval: 15,
                initialTime: const TimeOfDay(hour: 6, minute: 22),
                minTime: const TimeOfDay(hour: 8, minute: 0),
                maxTime: const TimeOfDay(hour: 18, minute: 0),
                onConfirmTime: (t) => confirmed = t,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(confirmed, const TimeOfDay(hour: 8, minute: 0));
    });

    testWidgets('ByTimePicker.show modal returns selected TimeOfDay',
        (tester) async {
      TimeOfDay? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await ByTimePicker.show(
                    context,
                    initialTime: const TimeOfDay(hour: 10, minute: 45),
                  );
                },
                child: const Text('Launch'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();

      expect(find.byType(ByTimePicker), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(result, const TimeOfDay(hour: 10, minute: 45));
    });

    testWidgets(
        'ByTimePicker.showPopover anchors to trigger and returns selected time',
        (tester) async {
      TimeOfDay? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Builder(
                  builder: (anchorCtx) => ElevatedButton(
                    onPressed: () async {
                      result = await ByTimePicker.showPopover(
                        anchorCtx,
                        initialTime: const TimeOfDay(hour: 16, minute: 20),
                        fallbackToDialogOnTightSpace: false,
                      );
                    },
                    child: const Text('Open Time Popover'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Time Popover'));
      await tester.pumpAndSettle();

      expect(find.byType(ByTimePicker), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(result, const TimeOfDay(hour: 16, minute: 20));
    });
  });
}
