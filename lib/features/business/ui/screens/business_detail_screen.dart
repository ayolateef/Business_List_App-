import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme.dart';
import '../../data/models/business.dart';

class BusinessDetailScreen extends StatelessWidget {
  const BusinessDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final business = ModalRoute.of(context)!.settings.arguments as Business;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          business.name,
          style: CustomTheme.headline1.copyWith(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Location: ${business.location}',
              style: CustomTheme.bodyText1,
            ),
            SizedBox(height: 8.h),
            Text(
              'Contact: ${business.contactNumber}',
              style: CustomTheme.bodyText1,
            ),
          ],
        ),
      ),
    );
  }
}