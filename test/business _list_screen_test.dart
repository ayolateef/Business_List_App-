import 'package:business_list_app/core/theme.dart';
import 'package:business_list_app/features/business/ui/widgets/business_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:business_list_app/core/utils/hive_init.dart';
import 'package:business_list_app/features/business/data/models/business.dart';
import 'package:business_list_app/features/business/data/repositories/business_repository.dart';
import 'package:business_list_app/features/business/providers/business_provider.dart';
import 'package:business_list_app/features/business/ui/screens/business_list_screen.dart';
import 'package:shimmer/shimmer.dart';


void main() {
  setUpAll(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await initHive();
  });

  testWidgets('BusinessListScreen displays businesses and handles search with enhanced UI', (WidgetTester tester) async {
    final businessRepository = BusinessRepository();
    await businessRepository.initHive();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => BusinessProvider(businessRepository),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              theme: CustomTheme.themeData,
              routes: {
                '/details': (context) => const Scaffold(body: Text('Details')),
              },
              home: const BusinessListScreen(),
            );
          },
        ),
      ),
    );

    // Wait for businesses to load
    await tester.pumpAndSettle();

    // Verify businesses are displayed
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(AnimatedBusinessCard), findsWidgets);
    expect(find.text('No businesses found'), findsNothing);

    // Verify white background
    expect(find.byType(Scaffold), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, CustomTheme.backgroundColor); // White

    // Verify AnimatedBusinessCard parameters
    final businessCard = find.byType(AnimatedBusinessCard).first;
    final businessCardWidget = tester.widget<AnimatedBusinessCard>(businessCard);
    expect(businessCardWidget.item, isA<Business>());
    expect(businessCardWidget.getName.call(businessCardWidget.item), isA<String>());
    expect(businessCardWidget.getLocation.call(businessCardWidget.item), isA<String>());
    expect(businessCardWidget.getContact.call(businessCardWidget.item), isA<String>());

    // Verify search field border radius and shadow
    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);
    final textFieldContainer = find.ancestor(of: textField, matching: find.byType(Container));
    expect(textFieldContainer, findsOneWidget);
    final inputDecoration = tester.widget<TextField>(textField).decoration as InputDecoration;
    expect((inputDecoration.border as OutlineInputBorder).borderRadius, BorderRadius.circular(12.r));

    // Test search with no results
    await tester.enterText(textField, 'nonexistent');
    await tester.pump();
    expect(find.byType(Shimmer), findsOneWidget); // Verify shimmer loading
    await tester.pumpAndSettle(Duration(milliseconds: 500));
    expect(find.text('No search results found'), findsOneWidget);
    expect(find.byType(AnimatedBusinessCard), findsNothing);

    // Test search with results
    await tester.enterText(textField, 'Business');
    await tester.pump();
    expect(find.byType(Shimmer), findsOneWidget); // Verify shimmer loading
    await tester.pumpAndSettle(Duration(milliseconds: 500));
    expect(find.byType(AnimatedBusinessCard), findsWidgets);
    expect(find.text('No search results found'), findsNothing);

    // Test navigation to details
    await tester.tap(find.byType(AnimatedBusinessCard).first);
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);

    // Verify gradient background
    expect(find.byType(Container).first, findsOneWidget);
    final container = tester.widget<Container>(find.byType(Container).first);
    expect(container.decoration, isA<BoxDecoration>().having((d) => d.gradient, 'gradient', CustomTheme.backgroundGradient));
  });
}