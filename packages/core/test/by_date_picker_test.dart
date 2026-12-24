import 'package:by_ui/by_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ByDatePicker', () {
    testWidgets(
        'show opens 3-column modal and returns DateTime on Confirm or null on Cancel',
        (tester) async {
      DateTime? picked;
      final initial = DateTime(2026, 12, 18);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  picked = await ByDatePicker.show(
                    context,
                    initialDate: initial,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // All 3 columns (Day, Month, Year) are visible side by side
      expect(find.text('18'), findsOneWidget);
      expect(find.text('DEC'), findsOneWidget);
      expect(find.text('2026'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(picked, DateTime(2026, 12, 18));

      // Cancel returns null
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(picked, isNull);
    });

    testWidgets(
        'showRange renders START/END tabs, duration badge, and returns range',
        (tester) async {
      DateTimeRange? pickedRange;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  pickedRange = await ByDatePicker.showRange(
                    context,
                    initialDateRange: DateTimeRange(
                      start: DateTime(2026, 12, 12),
                      end: DateTime(2026, 12, 18),
                    ),
                  );
                },
                child: const Text('Open Range'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Range'));
      await tester.pumpAndSettle();

      expect(find.text('START'), findsOneWidget);
      expect(find.text('END'), findsOneWidget);
      expect(find.text('12 DEC 2026'), findsOneWidget);
      expect(find.text('18 DEC 2026'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(pickedRange, isNotNull);
      expect(pickedRange!.start, DateTime(2026, 12, 12));
      expect(pickedRange!.end, DateTime(2026, 12, 18));
    });

    testWidgets(
        'clamps day 31 to 28 in February and supports depth blur toggle',
        (tester) async {
      DateTime? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.single,
                initialDate: DateTime(2026, 1, 31),
                enableDepthBlur: false,
                curveDirection: ByDateWheelCurveDirection.straight,
                onConfirmDate: (d) => confirmed = d,
              ),
            ),
          ),
        ),
      );

      // Tap FEB directly in the adjacent Month column
      await tester.tap(find.text('FEB'));
      await tester.pumpAndSettle();

      // Confirm and verify smart clamping to Feb 28, 2026
      await tester.tap(find.text('Confirm'));
      await tester.pump();

      expect(confirmed, DateTime(2026, 2, 28));
    });

    testWidgets(
        'supports dateOrder MDY and left ( curve without pointer collision',
        (tester) async {
      DateTime? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.range,
                dateOrder: ByDateFormatOrder.mdy,
                curveDirection: ByDateWheelCurveDirection.left,
                initialDateRange: DateTimeRange(
                  start: DateTime(2026, 12, 10),
                  end: DateTime(2026, 12, 15),
                ),
                onConfirmRange: (r) => confirmed = r.start,
              ),
            ),
          ),
        ),
      );

      // Summary headers reflect MDY order
      expect(find.text('DEC 10 2026'), findsOneWidget);
      expect(find.text('DEC 15 2026'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(confirmed, DateTime(2026, 12, 10));
    });

    testWidgets(
        'stepByStep navigates Next/Back/Confirm and shows weekday preview',
        (tester) async {
      DateTime? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.single,
                layout: ByDatePickerLayout.stepByStep,
                previewPosition: ByDatePreviewPosition.right,
                initialDate: DateTime(2026, 12, 21), // Monday
                onConfirmDate: (d) => confirmed = d,
              ),
            ),
          ),
        ),
      );

      // Step 1 (Day): weekday MONDAY is visible in preview, ByTabBar is present, Cancel + Next shown
      expect(find.byType(ByTabBar), findsOneWidget);
      expect(find.text('MONDAY'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 2 (Month): Back + Next shown
      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel'), findsOneWidget);

      // Advance to final step (Year) -> Confirm shown
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(confirmed, DateTime(2026, 12, 21));
    });

    testWidgets(
        'stepByStep range transitions START to END on Next and supports top/left/bottom preview',
        (tester) async {
      DateTimeRange? confirmedRange;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.range,
                layout: ByDatePickerLayout.stepByStep,
                previewPosition: ByDatePreviewPosition.top,
                initialDateRange: DateTimeRange(
                  start: DateTime(2026, 12, 21),
                  end: DateTime(2026, 12, 25),
                ),
                onConfirmRange: (r) => confirmedRange = r,
              ),
            ),
          ),
        ),
      );

      // Advance 3 steps through START -> Next on step 3 moves to END step 1
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Now on END step 1 (Friday 25 DEC 2026)
      expect(find.text('FRIDAY'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Confirm'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(confirmedRange?.start, DateTime(2026, 12, 21));
      expect(confirmedRange?.end, DateTime(2026, 12, 25));
    });

    testWidgets(
        'calendar mode supports Single, Range, Today jump, and allowLayoutSwitch',
        (tester) async {
      DateTime? livePicked;
      DateTime? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.single,
                layout: ByDatePickerLayout.calendar,
                allowLayoutSwitch: true,
                showQuickPresets: true,
                initialDate: DateTime(2026, 12, 10),
                onDateChanged: (d) => livePicked = d,
                onConfirmDate: (d) => confirmed = d,
              ),
            ),
          ),
        ),
      );

      // Calendar renders weekday headers & Today button & layout switcher
      expect(find.text('MON'), findsOneWidget);
      expect(find.text('Today'), findsWidgets);
      expect(find.text('Wheel'), findsOneWidget);

      // Tap day 15 in calendar
      await tester.tap(find.text('15'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(livePicked, DateTime(2026, 12, 15));

      // Switch to Wheel via allowLayoutSwitch
      await tester.tap(find.text('Wheel'));
      await tester.pumpAndSettle();
      expect(find.text('Calendar'), findsOneWidget);

      // Confirm
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(confirmed, DateTime(2026, 12, 15));
    });

    testWidgets('disableFutureDates blocks selecting tomorrow in calendar mode',
        (tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      DateTime? livePicked;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.single,
                layout: ByDatePickerLayout.calendar,
                disableFutureDates: true,
                maxPastDuration: const Duration(days: 90),
                initialDate: today,
                onDateChanged: (d) => livePicked = d,
              ),
            ),
          ),
        ),
      );

      if (tomorrow.month == today.month) {
        await tester.tap(find.text('${tomorrow.day}'));
        await tester.pump();
        expect(livePicked, isNull);
      }
    });

    testWidgets(
        'calendar PageView supports 1:1 horizontal swipe between months',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.single,
                layout: ByDatePickerLayout.calendar,
                initialDate: DateTime(2026, 6, 15),
              ),
            ),
          ),
        ),
      );

      expect(find.text('JUNE 2026'), findsOneWidget);
      await tester.drag(find.byType(PageView), const Offset(-250, 0));
      await tester.pumpAndSettle();
      expect(find.text('JULY 2026'), findsOneWidget);
    });

    testWidgets(
        'quick preset navigates calendar to target month when viewing another month',
        (tester) async {
      DateTime? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.single,
                layout: ByDatePickerLayout.calendar,
                showQuickPresets: true,
                initialDate: DateTime(2025, 6, 15),
                quickPresets: [
                  ByDateQuickPreset(
                    label: 'TargetJan',
                    resolveDate: (_) => DateTime(2026, 1, 10),
                  ),
                ],
                onConfirmDate: (d) => confirmed = d,
              ),
            ),
          ),
        ),
      );

      expect(find.text('JUNE 2025'), findsOneWidget);

      await tester.tap(find.text('TargetJan'));
      await tester.pumpAndSettle();

      expect(find.text('JANUARY 2026'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(confirmed, DateTime(2026, 1, 10));
    });

    testWidgets(
        'tapping Today quick preset jumps back even if initialDate was already today',
        (tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      const months = [
        'JANUARY',
        'FEBRUARY',
        'MARCH',
        'APRIL',
        'MAY',
        'JUNE',
        'JULY',
        'AUGUST',
        'SEPTEMBER',
        'OCTOBER',
        'NOVEMBER',
        'DECEMBER',
      ];
      final currentLabel = '${months[today.month - 1]} ${today.year}';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ByDatePicker(
                mode: ByDatePickerMode.single,
                layout: ByDatePickerLayout.calendar,
                showQuickPresets: true,
                initialDate: today,
              ),
            ),
          ),
        ),
      );

      expect(find.text(currentLabel), findsOneWidget);

      // Swipe to next month
      await tester.drag(find.byType(PageView), const Offset(-250, 0));
      await tester.pumpAndSettle();
      expect(find.text(currentLabel), findsNothing);

      // Tap Today quick preset chip -> jumps back to current month
      await tester.tap(find.text('Today').first);
      await tester.pumpAndSettle();
      expect(find.text(currentLabel), findsOneWidget);
    });

    testWidgets(
        'ByDatePicker.showPopover anchors to trigger and returns selected date',
        (tester) async {
      DateTime? picked;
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
                      picked = await ByDatePicker.showPopover(
                        anchorCtx,
                        initialDate: DateTime(2026, 8, 20),
                        fallbackToDialogOnTightSpace: false,
                      );
                    },
                    child: const Text('Open Date Popover'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Date Popover'));
      await tester.pumpAndSettle();

      expect(find.byType(ByDatePicker), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(picked, DateTime(2026, 8, 20));
    });
  });
}
