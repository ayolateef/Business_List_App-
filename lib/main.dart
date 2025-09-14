import 'package:business_list_app/features/business/data/repositories/business_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/theme.dart';
import 'core/utils/hive_init.dart';
import 'features/business/data/repositories/booking_repository.dart';
import 'features/business/providers/booking_provider.dart';
import 'features/business/providers/business_provider.dart';
import 'features/business/ui/screens/booking_confirmation_screen.dart';
import 'features/business/ui/screens/business_list_screen.dart';
import 'features/business/ui/screens/business_detail_screen.dart';
import 'features/business/ui/screens/calender_screen.dart';
import 'features/business/ui/screens/profile_screen.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHive();
  final businessRepository = BusinessRepository();
  await businessRepository.initHive();
  final bookingRepository = BookingRepository();
  await bookingRepository.initHive();
  runApp(MyApp(
    businessRepository: businessRepository,
    bookingRepository: bookingRepository,
  ));
}

class MyApp extends StatelessWidget {
  final BusinessRepository businessRepository;
  final BookingRepository bookingRepository;

  const MyApp({
    super.key,
    required this.businessRepository,
    required this.bookingRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BusinessProvider(businessRepository),
        ),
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
            debugShowCheckedModeBanner: false,
            theme: CustomTheme.themeData,
            initialRoute: '/',
            routes: {
              '/': (context) => const BusinessListScreen(),
              '/details': (context) => const BusinessDetailScreen(),
              '/calendar': (context) => const CalendarScreen(),
              '/confirmation': (context) => const BookingConfirmationScreen(),
              '/profile': (context) => const ProfileScreen(),
            },
          );
        },
      ),
    );
  }
}