import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'features/business/providers/business_provider.dart';
import 'features/business/ui/screens/business_detail_screen.dart';
import 'features/business/ui/screens/business_list_screen.dart';

import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


void main() {
  runApp(const BusinessApp());
}

class BusinessApp extends StatelessWidget {
  const BusinessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => BusinessProvider()),
          ],
          child: MaterialApp(
            title: 'Business List',
            debugShowCheckedModeBanner: false,
            theme: CustomTheme.themeData,
            home: const BusinessListScreen(),
            routes: {
              '/details': (context) => const BusinessDetailScreen(),
            },
          ),
        );
      },
    );
  }
}
