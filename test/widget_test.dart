import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unitrack_students/app.dart';
import 'package:unitrack_students/core/config/developer_profile.dart';

void main() {
  Future<SharedPreferences> createPrefs() async {
    SharedPreferences.setMockInitialValues({});
    return SharedPreferences.getInstance();
  }

  testWidgets(
    'renders seeded students, filters by search, toggles FA/EN, and navigates tabs',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prefs = await createPrefs();
      await tester.pumpWidget(UniTrackApp(prefs: prefs));
      await tester.pumpAndSettle();

      // Default locale is Persian (RTL) and seeded sample students appear.
      expect(find.text(DeveloperProfile.appNameFa), findsWidgets);
      expect(find.text('سارا محمدی'), findsOneWidget);

      // Search narrows results live.
      await tester.enterText(find.byType(TextField).first, 'شیراز');
      await tester.pumpAndSettle();
      expect(find.text('مهسا کریمی'), findsOneWidget);
      expect(find.text('سارا محمدی'), findsNothing);

      // Clear search via Clear filters button.
      await tester.tap(find.text('پاک‌سازی فیلترها'));
      await tester.pumpAndSettle();
      expect(find.text('سارا محمدی'), findsOneWidget);

      // Toggle language to English (LTR) with 1 tap.
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text(DeveloperProfile.appNameEn), findsWidgets);
      expect(find.text('Add Student'), findsOneWidget);

      // Switch to Dashboard tab.
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      expect(find.text('Total Students'), findsOneWidget);
      expect(find.text('GPA Distribution'), findsOneWidget);

      // Switch to Settings & About tab and check personalized developer card.
      await tester.tap(find.text('Settings & About'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(DeveloperProfile.developerNameEn),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(DeveloperProfile.developerNameEn), findsOneWidget);
      expect(find.text(DeveloperProfile.developerEmail), findsOneWidget);
    },
  );

  testWidgets(
    'Add Student form validates required fields and adapts on desktop width',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prefs = await createPrefs();
      await tester.pumpWidget(UniTrackApp(prefs: prefs));
      await tester.pumpAndSettle();

      // Desktop layout renders NavigationRail instead of bottom NavigationBar.
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Open Add Student form.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Submit with empty name & city -> inline validation messages appear.
      final saveButton = find.text('ثبت دانشجو');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('لطفاً نام دانشجو را وارد کنید'), findsOneWidget);
      expect(find.text('لطفاً نام شهر را وارد کنید'), findsOneWidget);
    },
  );
}
