import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


import '../../../../core/theme.dart';
import '../../data/models/bookings.dart';
import '../../providers/booking_provider.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final bookingId = args['bookingId'] as String;

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking Confirmation', style: CustomTheme.headline1),
      ),
      body: Selector<BookingProvider, Booking?>(
        selector: (_, provider) => provider.bookings.firstWhere((b) => b.id == bookingId),
        builder: (context, booking, child) {
          if (booking == null) {
            return Center(child: Text('Booking not found', style: CustomTheme.bodyText1));
          }
          return Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Booking Confirmed!', style: CustomTheme.headline2),
                SizedBox(height: 16.h),
                Text('Business ID: ${booking.businessId}', style: CustomTheme.bodyText1),
                Text('Location: ${booking.locationId}', style: CustomTheme.bodyText1),
                Text('Slot ID: ${booking.slotId}', style: CustomTheme.bodyText1),
                Text('Time: ${booking.bookingTime}', style: CustomTheme.bodyText1),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/profile'),
                  child: Text('View Profile', style: CustomTheme.bodyText1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}