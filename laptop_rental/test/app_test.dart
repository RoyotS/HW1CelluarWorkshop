import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_rental/main.dart';

// What main.dart must have for these tests to pass:
// 1. A class RentalApp (const RentalApp()) that runs the whole app.
// 2. Exactly 3 TextFields, in this order: name, computers, hours.
// 3. Two CheckboxListTiles, and a ListView around the whole screen.
// 4. The texts below, written exactly the same.
// 5. The result card shows the amounts with money(), e.g. "141.00".
// 6. The errors from parseRequest are shown on the screen.
// 7. kStudentIds = ['123456789', ''] -> personal limit 29.
// 8. Every SnackBar: removeCurrentSnackBar() before showSnackBar().

// ---- texts on the screen ----
const tCharger = 'מטען נוסף (5 ש"ח למחשב)';
const tBag = 'תיק נשיאה (8 ש"ח למחשב)';
const tCalc = 'חישוב עלות';
const tConfirm = 'אישור השכרה';
const tNew = 'השכרה חדשה';
// title of the result card
const tCard = 'פירוט העלות';

// ---- SnackBar messages ----
const tCalcFirst = 'יש לחשב את עלות ההשכרה לפני האישור.';
const tChanged = 'הפרטים השתנו מאז החישוב. יש לחשב מחדש לפני האישור.';
const tAlready = 'ההשכרה כבר אושרה. כדי לאשר שוב יש להתחיל השכרה חדשה.';

// ---- errors from your rental_logic.dart ----
const tNotWhole = 'Not Integer Number';
const tOverLimit = 'Over the personal limit by hours';

// Set up the app with a larger test screen
Future<void> setupApp(WidgetTester t) async {
  await t.binding.setSurfaceSize(const Size(800, 1200));

  addTearDown(() async {
    await t.binding.setSurfaceSize(null);
  });

  await t.pumpWidget(const RentalApp());
  await t.pumpAndSettle();
}

// types into the 3 text fields: name, computers, hours
Future<void> fill(WidgetTester t, String name, String pcs, String hrs) async {
  await t.enterText(find.byType(TextField).at(0), name);
  await t.enterText(find.byType(TextField).at(1), pcs);
  await t.enterText(find.byType(TextField).at(2), hrs);
  await t.pump();
}

// scrolls to a widget with this text and taps it
Future<void> tapText(WidgetTester t, String text) async {
  final f = find.text(text);
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await t.pump();
}

void main() {
  testWidgets('calculate shows the 4 amounts with 2 decimals', (t) async {
    await setupApp(t);
    // 3 computers, 4 hours, charger + bag (row 3, 4, ✓, ✓ in the table)
    await fill(t, 'Dana', '3', '4');
    await tapText(t, tCharger);
    await tapText(t, tBag);
    await tapText(t, tCalc);

    await t.pumpAndSettle();

    expect(find.text(tCard), findsOneWidget);
    expect(find.textContaining('120.00'), findsOneWidget); // before discount
    expect(find.textContaining('39.00'), findsOneWidget); // accessories
    expect(find.textContaining('18.00'), findsOneWidget); // discount
    expect(find.textContaining('141.00'), findsOneWidget); // total
  });

  testWidgets('confirm before calculate -> error, no result', (t) async {
    await setupApp(t);
    await tapText(t, tConfirm);
    expect(find.text(tCalcFirst), findsOneWidget);
    expect(find.text(tCard), findsNothing);
  });

  testWidgets('invalid input -> field error and no result', (t) async {
    await setupApp(t);
    await fill(t, 'Dana', '2.5', '3');
    await tapText(t, tCalc);
    expect(find.text(tNotWhole), findsOneWidget);
    expect(find.text(tCard), findsNothing);
  });

  testWidgets(
    'change after calculate hides the result and requires recalculation',
    (t) async {
      await setupApp(t);
      await fill(t, 'Dana', '2', '3');
      await tapText(t, tCalc);
      expect(find.text(tCard), findsOneWidget);

      // change the hours after calculating
      await t.enterText(find.byType(TextField).at(2), '5');
      await t.pump();
      expect(find.text(tCard), findsNothing);

      await tapText(t, tConfirm);
      expect(find.text(tChanged), findsOneWidget);
    },
  );

  testWidgets('confirm once, second confirm blocked, new rental resets', (
    t,
  ) async {
    await setupApp(t);
    await fill(t, 'Dana', '2', '3');
    await tapText(t, tCalc);

    // first confirm: no error
    await tapText(t, tConfirm);
    expect(find.text(tCalcFirst), findsNothing);
    expect(find.text(tChanged), findsNothing);

    // second confirm: blocked
    await tapText(t, tConfirm);
    expect(find.text(tAlready), findsOneWidget);

    // new rental: everything is empty again
    await tapText(t, tNew);
    expect(find.text('Dana'), findsNothing);
    expect(find.text(tCard), findsNothing);

    // after the reset there is nothing to confirm
    await tapText(t, tConfirm);
    expect(find.text(tCalcFirst), findsOneWidget);
  });

  testWidgets('personal limit blocks rental (limit 22)',
    (t) async {
      await setupApp(t);

      // 3 x 8 = 24 > 22 -> blocked
      await fill(t, 'Dana', '3', '8');
      await tapText(t, tCalc);

      expect(find.text(tOverLimit), findsOneWidget);
      expect(find.text(tCard), findsNothing);

      // 3 x 7 = 21 <= 22 -> allowed
      await fill(t, 'Dana', '3', '7');
      await tapText(t, tCalc);

      expect(find.text(tOverLimit), findsNothing);
      expect(find.text(tCard), findsOneWidget);
    },
  );
}
