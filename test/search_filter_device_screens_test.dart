import 'package:aoun/screens/Search/filter_screen.dart';
import 'package:aoun/screens/Search/search_results_screen.dart';
import 'package:aoun/screens/devices/device_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SearchResultsScreen', () {
    testWidgets('shows results and forwards filter taps', (tester) async {
      var filterTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: SearchResultsScreen(onFilterTap: () => filterTapped = true),
        ),
      );

      expect(find.text('نتائج البحث'), findsOneWidget);
      expect(find.text('ابحث عن جهاز أو جمعية..'), findsOneWidget);
      expect(find.text('اسم الجهاز'), findsWidgets);

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pump();

      expect(filterTapped, isTrue);
    });

    testWidgets('forwards the tapped result item', (tester) async {
      SearchResultItem? selectedItem;

      await tester.pumpWidget(
        MaterialApp(
          home: SearchResultsScreen(onItemTap: (item) => selectedItem = item),
        ),
      );

      await tester.tap(find.text('اسم الجهاز').first);

      expect(selectedItem?.title, 'اسم الجهاز');
      expect(selectedItem?.isDevice, isTrue);
      expect(selectedItem?.badgeText, 'متاح للاستعارة');
    });
  });

  testWidgets('FilterScreen applies selected filters', (tester) async {
    Map<String, dynamic>? appliedFilters;

    await tester.pumpWidget(
      MaterialApp(
        home: FilterScreen(onApply: (filters) => appliedFilters = filters),
      ),
    );

    await tester.tap(find.byType(DropdownButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('كراسي متحركة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('متاح للاستعارة'));
    await tester.pump();
    await tester.ensureVisible(find.text('تطبيق'));
    await tester.tap(find.text('تطبيق'));

    expect(appliedFilters, {
      'deviceType': 'كراسي متحركة',
      'governorate': null,
      'condition': null,
      'loan': true,
      'donation': false,
    });
  });

  testWidgets(
    'DeviceDetailsScreen shows supplied details and handles request',
    (tester) async {
      var requestSent = false;

      await tester.pumpWidget(
        MaterialApp(
          home: DeviceDetailsScreen(
            imageUrl: 'https://example.test/device.png',
            deviceType: 'كرسي متحرك',
            providerName: 'جمعية الأمل',
            loanDuration: 'أسبوع',
            conditionText: 'جيد',
            availabilityText: 'متاح غدًا',
            isAvailable: true,
            onSendRequest: () => requestSent = true,
          ),
        ),
      );

      expect(find.text('تفاصيل الجهاز'), findsOneWidget);
      expect(find.text('كرسي متحرك'), findsOneWidget);
      expect(find.text('جمعية الأمل'), findsOneWidget);
      expect(find.text('أسبوع'), findsOneWidget);
      expect(find.text('جيد'), findsOneWidget);
      expect(find.text('متاح غدًا'), findsOneWidget);

      await tester.ensureVisible(find.text('إرسال الطلب'));
      await tester.tap(find.text('إرسال الطلب'));

      expect(requestSent, isTrue);
    },
  );
}
