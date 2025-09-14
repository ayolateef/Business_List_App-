import 'package:business_list_app/core/theme.dart';
import 'package:business_list_app/features/business/data/models/bookings.dart';
import 'package:business_list_app/features/business/data/models/slot.dart';
import 'package:business_list_app/features/business/data/repositories/booking_repository.dart';
import 'package:business_list_app/features/business/providers/booking_provider.dart';
import 'package:business_list_app/features/business/ui/screens/calender_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:business_list_app/core/utils/hive_init.dart';
import 'package:mockito/mockito.dart';
import 'package:shimmer/shimmer.dart';

// Mock Connectivity for offline testing
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:business_list_app/core/utils/hive_init.dart';
import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';


// Mock BookingProvider
class MockBookingProvider extends Mock implements BookingProvider {
  @override
  List<Slot> get availableSlots => _availableSlots;
  final List<Slot> _availableSlots = [
    Slot(
      id: 'slot_1',
      businessId: 'business_1',
      startTime: DateTime.now(),
      endTime: DateTime.now().add(Duration(hours: 1)),
      isAvailable: true,
      locationId: 'location_1',
    ),
  ];

  @override
  List<Booking> get bookings => _bookings;
  List<Booking> _bookings = [];

  @override
  bool get isLoading => false;

  @override
  String? get error => null;

  @override
  String? get selectedLocationId => 'location_1';

  @override
  void setLocationId(String locationId) {
    // No-op for mock
  }

  @override
  Future<void> fetchSlots(String businessId, String locationId) async {
    // No-op for mock
  }
}

// Mock Connectivity for offline testing
class MockConnectivityPlatform extends Mock implements ConnectivityPlatform {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return [ConnectivityResult.none];
  }
}
void main() {
  setUpAll(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await initHive();
    // Register mock connectivity
    final mockConnectivity = MockConnectivityPlatform();
    ConnectivityPlatform.instance = mockConnectivity;
  });

  testWidgets('CalendarScreen displays slots and handles booking without errors', (WidgetTester tester) async {
    final bookingRepository = BookingRepository();
    await bookingRepository.initHive();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => BookingProvider(bookingRepository),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              theme: CustomTheme.themeData,
              initialRoute: '/calendar',
              onGenerateRoute: (settings) {
                if (settings.name == '/calendar') {
                  return MaterialPageRoute(
                    builder: (_) => const CalendarScreen(),
                    settings: const RouteSettings(arguments: {'businessId': 'business_1'}),
                  );
                }
                if (settings.name == '/confirmation') {
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Confirmation')),
                  );
                }
                return null;
              },
            );
          },
        ),
      ),
    );

    // Wait for slots to load
    await tester.pumpAndSettle();

    // Verify slots are displayed
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(AnimatedSlotCard), findsWidgets);
    expect(find.textContaining('Available'), findsWidgets);
    expect(find.byType(ScaleTransitionButton), findsWidgets);

    // Verify white background
    expect(find.byType(Scaffold), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, CustomTheme.backgroundColor); // White

    // Verify gradient background
    expect(find.byType(Container).first, findsOneWidget);
    final container = tester.widget<Container>(find.byType(Container).first);
    expect(container.decoration, isA<BoxDecoration>().having((d) => d.gradient, 'gradient', CustomTheme.backgroundGradient));

    // Verify shimmer loading
    expect(find.byType(Shimmer), findsNothing);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => BookingProvider(bookingRepository)..fetchSlots('business_1', 'location_1'),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              theme: CustomTheme.themeData,
              initialRoute: '/calendar',
              onGenerateRoute: (settings) {
                if (settings.name == '/calendar') {
                  return MaterialPageRoute(
                    builder: (_) => const CalendarScreen(),
                    settings: const RouteSettings(arguments: {'businessId': 'business_1'}),
                  );
                }
                if (settings.name == '/confirmation') {
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Confirmation')),
                  );
                }
                return null;
              },
            );
          },
        ),
      ),
    );
    expect(find.byType(Shimmer), findsOneWidget);
    await tester.pumpAndSettle();

    // Verify dropdown styling
    expect(find.byType(DropdownButton), findsOneWidget);
    final dropdownContainer = find.ancestor(of: find.byType(DropdownButton), matching: find.byType(Container));
    expect(dropdownContainer, findsOneWidget);

    // Test booking via Available badge
    await tester.tap(find.text('Available').first);
    await tester.pumpAndSettle();
    expect(find.text('Confirmation'), findsOneWidget);
    expect(find.textContaining('Booked'), findsWidgets);
    expect(find.byType(SnackBar), findsNothing);

    // Test booking via Book button
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => BookingProvider(bookingRepository),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              theme: CustomTheme.themeData,
              initialRoute: '/calendar',
              onGenerateRoute: (settings) {
                if (settings.name == '/calendar') {
                  return MaterialPageRoute(
                    builder: (_) => const CalendarScreen(),
                    settings: const RouteSettings(arguments: {'businessId': 'business_1'}),
                  );
                }
                if (settings.name == '/confirmation') {
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Confirmation')),
                  );
                }
                return null;
              },
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ScaleTransitionButton, 'Book').first);
    await tester.pumpAndSettle();
    expect(find.text('Confirmation'), findsOneWidget);
    expect(find.textContaining('Booked'), findsWidgets);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('CalendarScreen handles failed booking with SnackBar', (WidgetTester tester) async {
    final bookingRepository = BookingRepository();
    await bookingRepository.initHive();

    // Simulate a failed booking with a mock provider
    final mockProvider = MockBookingProvider();
    when(mockProvider.bookSlot(any as String, any as String, any as String, any as String)).thenThrow(Exception('Booking failed'));   await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => mockProvider),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              theme: CustomTheme.themeData,
              initialRoute: '/calendar',
              onGenerateRoute: (settings) {
                if (settings.name == '/calendar') {
                  return MaterialPageRoute(
                    builder: (_) => const CalendarScreen(),
                    settings: const RouteSettings(arguments: {'businessId': 'business_1'}),
                  );
                }
                if (settings.name == '/confirmation') {
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Confirmation')),
                  );
                }
                return null;
              },
            );
          },
        ),
      ),
    );

    // Wait for slots to load
    await tester.pumpAndSettle();

    // Test failed booking via Available badge
    await tester.tap(find.text('Available').first);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Failed to book slot'), findsOneWidget);
    expect(find.text('Confirmation'), findsNothing);

    // Test failed booking via Book button
    await tester.tap(find.widgetWithText(ScaleTransitionButton, 'Book').first);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Failed to book slot'), findsOneWidget);
    expect(find.text('Confirmation'), findsNothing);
  });

  testWidgets('CalendarScreen handles booking (offline)', (WidgetTester tester) async {
    final bookingRepository = BookingRepository();
    await bookingRepository.initHive();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => BookingProvider(bookingRepository),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              theme: CustomTheme.themeData,
              initialRoute: '/calendar',
              onGenerateRoute: (settings) {
                if (settings.name == '/calendar') {
                  return MaterialPageRoute(
                    builder: (_) => const CalendarScreen(),
                    settings: const RouteSettings(arguments: {'businessId': 'business_1'}),
                  );
                }
                if (settings.name == '/confirmation') {
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Confirmation')),
                  );
                }
                return null;
              },
            );
          },
        ),
      ),
    );

    // Wait for slots to load
    await tester.pumpAndSettle();

    // Test offline booking via Available badge
    await tester.tap(find.text('Available').first);
    await tester.pumpAndSettle();
    expect(find.text('Confirmation'), findsOneWidget);
    expect(find.textContaining('Booked'), findsWidgets);

    // Verify booking stored in Hive
    final bookingBox = await Hive.openBox<Booking>('bookings');
    expect(bookingBox.values.length, greaterThan(0));
    expect(bookingBox.values.first.id, contains('offline_'));
  });
}