import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


import '../../../../core/theme.dart';
import '../../providers/booking_provider.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final businessId = args['businessId'] as String;
    final locations = ['location_1', 'location_2'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Available Slots', style: CustomTheme.headline1.copyWith(color: Colors.white)),
      ),
      body: Consumer<BookingProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: DropdownButton<String>(
                  value: provider.selectedLocationId ?? locations[0],
                  items: locations.map((location) => DropdownMenuItem(
                    value: location,
                    child: Text(location, style: CustomTheme.bodyText2),
                  )).toList(),
                  onChanged: (value) {
                    provider.setLocationId(value!);
                    provider.fetchSlots(businessId, value);
                  },
                ),
              ),
              if (provider.isLoading)
                Center(child: CircularProgressIndicator(color: CustomTheme.primaryColor)),
              if (provider.error != null)
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      Text(
                        provider.error!,
                        style: CustomTheme.bodyText1.copyWith(color: CustomTheme.errorColor),
                      ),
                      ElevatedButton(
                        onPressed: () => provider.fetchSlots(businessId, provider.selectedLocationId ?? locations[0]),
                        child: Text('Retry', style: CustomTheme.buttonText),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.availableSlots.length,
                  itemBuilder: (context, index) {
                    final slot = provider.availableSlots[index];
                    return ListTile(
                      title: Text(
                        '${slot.startTime.toString()} - ${slot.endTime.toString()}',
                        style: CustomTheme.bodyText1,
                      ),
                      subtitle: Text(slot.isAvailable ? 'Available' : 'Booked', style: CustomTheme.bodyText2),
                      trailing: slot.isAvailable
                          ? ElevatedButton(
                        onPressed: () async {
                          final success = await provider.bookSlot(slot.id, 'user_1', businessId, slot.locationId);
                          if (success && provider.bookings.isNotEmpty) {
                            Navigator.pushNamed(
                              context,
                              '/confirmation',
                              arguments: {'bookingId': provider.bookings.last.id},
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to book slot', style: CustomTheme.bodyText2),
                                backgroundColor: CustomTheme.errorColor,
                              ),
                            );
                          }
                        },
                        child: Text('Book', style: CustomTheme.buttonText),
                      )
                          : null,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}