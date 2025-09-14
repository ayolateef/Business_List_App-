import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:business_list_app/features/business/data/models/business.dart';

import '../../../../core/theme.dart';

class BusinessDetailScreen extends StatelessWidget {
  const BusinessDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final business = ModalRoute.of(context)!.settings.arguments as Business;

    return Scaffold(
      appBar: AppBar(
        title: Text(business.name, style: CustomTheme.headline1),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${business.name}', style: CustomTheme.bodyText1),
            SizedBox(height: 8.h),
            Text('Location: ${business.locations}', style: CustomTheme.bodyText1),
            SizedBox(height: 8.h),
            Text('Contact: ${business.contactNumber}', style: CustomTheme.bodyText1),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/calendar', arguments: {'businessId': business.name});
              },
              child: Text('Book a Slot', style: CustomTheme.bodyText1),
            ),
          ],
        ),
      ),
    );
  }
}