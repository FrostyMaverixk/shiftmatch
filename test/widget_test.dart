import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftmatch/main.dart';
import 'package:shiftmatch/services/location_service.dart';
import 'package:shiftmatch/state/app_state.dart';
import 'package:shiftmatch/utils/geo.dart';

class _NoLocationProvider extends LocationProvider {
  const _NoLocationProvider();

  @override
  Future<GeoPoint?> currentLocation() async => null;
}

Widget _app() => ShiftMatchApp(
      appState: AppState(locationProvider: const _NoLocationProvider()),
    );

void main() {
  testWidgets('Welcome screen renders brand and navigates to Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());

    expect(
      find.text('Flexible gig work that fits\na student\u2019s real schedule'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Christian!'), findsOneWidget);
    expect(find.text('Work Smarter,\nNot Harder'), findsOneWidget);
    expect(find.text('Cafe Horizon'), findsOneWidget);
  });

  testWidgets('Browse Gigs supports live search filtering',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gigs'));
    await tester.pumpAndSettle();

    expect(find.text('Browse Gigs'), findsOneWidget);
    expect(find.text('Cafe Horizon'), findsOneWidget);
    expect(find.text('TechZone PH'), findsOneWidget);
    expect(find.text('GreenMart Grocery'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('StudyHub Coworking')).dy,
      lessThan(tester.getTopLeft(find.text('TechZone PH')).dy),
    );

    await tester.enterText(find.byType(TextField), 'GreenMart');
    await tester.pumpAndSettle();

    expect(find.text('GreenMart Grocery'), findsOneWidget);
    expect(find.text('TechZone PH'), findsNothing);
  });

  testWidgets('Job Details opens Employer Reviews screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Cafe Horizon').first);
    await tester.tap(find.text('Cafe Horizon').first);
    await tester.pumpAndSettle();

    expect(find.text('Job Details'), findsOneWidget);
    expect(find.text('Barista / Crew'), findsOneWidget);
    expect(find.text('About the Job'), findsOneWidget);
    expect(find.text('Requirements'), findsOneWidget);
    expect(find.text('Update Shift / Re-apply'), findsOneWidget);

    await tester.tap(find.text('(32 reviews)'));
    await tester.pumpAndSettle();

    expect(find.text('Employer Reviews'), findsOneWidget);
    expect(find.text('4.6'), findsNWidgets(2));
    expect(find.text('Maria S.'), findsOneWidget);
    expect(find.text('James T.'), findsOneWidget);
    expect(find.text('Ella D.'), findsOneWidget);
  });

  testWidgets('Schedule screen detects conflict and resolves via switch',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Schedule & Conflict Alert'), findsOneWidget);
    expect(find.text('Your Weekly Schedule'), findsOneWidget);
    expect(find.text('Schedule Conflict Detected'), findsOneWidget);
    expect(find.text('View Alternative Shifts'), findsOneWidget);

    await tester.ensureVisible(find.text('View Alternative Shifts'));
    await tester.tap(find.text('View Alternative Shifts'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Switch').first);
    await tester.pumpAndSettle();

    expect(
      find.text('All Clear \u2014 No Schedule Conflicts'),
      findsOneWidget,
    );
  });

  testWidgets('My Applications tabs and Profile screen render correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My\nApplications'));
    await tester.pumpAndSettle();

    expect(find.text('My Applications'), findsOneWidget);
    expect(find.text('Cafe Horizon'), findsOneWidget);
    expect(find.text('TechZone PH'), findsOneWidget);

    await tester.tap(find.text('Accepted'));
    await tester.pumpAndSettle();
    expect(find.text('GreenMart Grocery'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Christian Paul'), findsOneWidget);
    expect(find.text('BSIT Student \u2022 WVSU'), findsOneWidget);
    expect(find.text('Personal Information'), findsOneWidget);
  });
}
