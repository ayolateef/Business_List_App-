import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme.dart';
import '../../data/models/bookings.dart';
import '../../providers/booking_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Bookings', style: CustomTheme.headline1),
      ),
      body: Selector<BookingProvider, List<Booking>>(
        selector: (_, provider) => provider.bookings,
        builder: (context, bookings, child) {
          if (bookings.isEmpty) {
            return Center(child: Text('No bookings yet', style: CustomTheme.bodyText1));
          }
          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return ListTile(
                title: Text('Booking ID: ${booking.id}', style: CustomTheme.bodyText1),
                subtitle: Text(
                  'Business: ${booking.businessId}, Location: ${booking.locationId}, Time: ${booking.bookingTime}',
                  style: CustomTheme.bodyText2,
                ),
              );
            },
          );
        },
      ),
    );
  }
}