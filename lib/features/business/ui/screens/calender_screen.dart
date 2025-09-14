import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/theme.dart';
import '../../data/models/slot.dart';
import '../../providers/booking_provider.dart';
import '../widgets/animated_button.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late ScaffoldMessengerState _scaffoldMessenger;
  late NavigatorState _navigator;
  String? _lastBusinessId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.of(context);
    _navigator = Navigator.of(context);

    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final businessId = args['businessId'] as String;
    final provider = context.read<BookingProvider>();

    // Defer fetchLocations and fetchSlots to after the build phase
    if (_lastBusinessId != businessId || provider.locations.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          provider.fetchLocations(businessId).then((_) {
            if (mounted && provider.selectedLocationId != null) {
              provider.fetchSlots(businessId, provider.selectedLocationId!);
            } else if (mounted) {
              _scaffoldMessenger.showSnackBar(
                SnackBar(
                  content: Text('No locations available for this business'),
                  backgroundColor: CustomTheme.errorColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              );
            }
          }).catchError((e) {
            if (mounted) {
              _scaffoldMessenger.showSnackBar(
                SnackBar(
                  content: Text('Failed to load locations: $e'),
                  backgroundColor: CustomTheme.errorColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              );
            }
          });
          _lastBusinessId = businessId;
        }
      });
    }
  }

  void _handleBookSlot(BuildContext context, String slotId, String businessId, String locationId) async {
    final provider = context.read<BookingProvider>();
    final success = await provider.bookSlot(slotId, 'user_1', businessId, locationId);
    if (!success && mounted) {
      _scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Failed to book slot', style: CustomTheme.bodyText2),
          backgroundColor: CustomTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: () => _handleBookSlot(context, slotId, businessId, locationId),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final businessId = args['businessId'] as String;

    return Scaffold(
      backgroundColor: CustomTheme.backgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: CustomTheme.backgroundGradient,
        ),
        child: Column(
          children: [
            AppBar(
              title: Text('Book a Slot', style: CustomTheme.headline1.copyWith(color: Colors.white)),
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: CustomTheme.buttonGradient,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8.r,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Selector<BookingProvider, (List<String>, String?, bool)>(
                  selector: (_, provider) => (provider.locations, provider.selectedLocationId, provider.isLoading),
                  builder: (context, state, child) {
                    final (locations, selectedLocationId, isLoading) = state;
                    if (isLoading) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                        child: Text('Loading locations...', style: CustomTheme.bodyText1),
                      );
                    }
                    if (locations.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                        child: Text('No locations available', style: CustomTheme.bodyText1),
                      );
                    }
                    return DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedLocationId ?? locations[0],
                        items: locations.map((location) {
                          return DropdownMenuItem(
                            value: location,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(location, style: CustomTheme.bodyText1),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          context.read<BookingProvider>().setLocationId(value!);
                          context.read<BookingProvider>().fetchSlots(businessId, value);
                        },
                        isExpanded: true,
                        icon: Icon(Icons.arrow_drop_down, color: CustomTheme.primaryColor),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: Selector<BookingProvider, (List<Slot>, bool, String?)>(
                selector: (_, provider) => (provider.availableSlots, provider.isLoading, provider.error),
                builder: (context, state, child) {
                  final (slots, isLoading, error) = state;
                  if (isLoading) {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: ListView.builder(
                        itemCount: 5,
                        itemBuilder: (context, index) {
                          return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              child: Container(
                                height: 80.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              )
                          );
                        },
                      ),
                    );
                  }
                  if (error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, color: CustomTheme.errorColor, size: 48.sp),
                          SizedBox(height: 8.h),
                          Text(
                            'Error: $error',
                            style: CustomTheme.bodyText1.copyWith(color: CustomTheme.errorColor),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16.h),
                          ScaleTransitionButton(
                            onPressed: () => context.read<BookingProvider>().fetchSlots(businessId, context.read<BookingProvider>().selectedLocationId ?? ''),
                            child: Text('Retry', style: CustomTheme.buttonText),
                          ),
                        ],
                      ),
                    );
                  }
                  if (slots.isEmpty) {
                    return Center(
                      child: Text('No slots available', style: CustomTheme.bodyText1),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    itemCount: slots.length,
                    itemBuilder: (context, index) {
                      final slot = slots[index];
                      return AnimatedSlotCard(
                        slot: slot,
                        businessId: businessId,
                        onBook: () => _handleBookSlot(context, slot.id, businessId, slot.locationId),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedSlotCard extends StatefulWidget {
  final Slot slot;
  final String businessId;
  final VoidCallback onBook;

  const AnimatedSlotCard({
    required this.slot,
    required this.businessId,
    required this.onBook,
    super.key,
  });

  @override
  State<AnimatedSlotCard> createState() => _AnimatedSlotCardState();
}

class _AnimatedSlotCardState extends State<AnimatedSlotCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isBooking = false;
  bool _isBookedSuccessfully = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() async {
    if (_isBooking || !widget.slot.isAvailable) return;

    setState(() {
      _isBooking = true;
    });

    widget.onBook(); // Trigger booking logic

    // Wait for booking to complete
    await Future.delayed(const Duration(milliseconds: 1000));

    if (mounted) {
      setState(() {
        _isBooking = false;
        _isBookedSuccessfully = context.read<BookingProvider>().bookings.isNotEmpty &&
            context.read<BookingProvider>().bookings.last.slotId == widget.slot.id;
      });
    }
  }

  void _navigateToConfirmation() {
    if (mounted) {
      Navigator.of(context).pushNamed(
        '/confirmation',
        arguments: {'bookingId': context.read<BookingProvider>().bookings.last.id},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: !widget.slot.isAvailable || _isBooking ? null : (_) => _controller.forward(),
      onTapUp: !widget.slot.isAvailable || _isBooking ? null : (_) => _controller.reverse(),
      onTapCancel: !widget.slot.isAvailable || _isBooking ? null : () => _controller.reverse(),
      onTap: !widget.slot.isAvailable || _isBooking ? null : _handleTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          child: ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            title: Text(
              '${widget.slot.startTime.hour}:${widget.slot.startTime.minute.toString().padLeft(2, '0')} - '
                  '${widget.slot.endTime.hour}:${widget.slot.endTime.minute.toString().padLeft(2, '0')}',
              style: CustomTheme.bodyText1.copyWith(
                color: widget.slot.isAvailable && !_isBooking ? CustomTheme.primaryColor : Colors.grey,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isBooking
                      ? 'Booking...'
                      : widget.slot.isAvailable
                      ? 'Available'
                      : 'Booked',
                  style: CustomTheme.bodyText2.copyWith(
                    color: _isBooking ? Colors.orange : widget.slot.isAvailable ? Colors.green : Colors.grey,
                  ),
                ),
                if (_isBookedSuccessfully)
                  GestureDetector(
                    onTap: _navigateToConfirmation,
                    child: Text(
                      'Booking Confirmed! Check Profile',
                      style: CustomTheme.bodyText2.copyWith(
                        color: CustomTheme.primaryColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
            trailing: _isBooking
                ? CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(CustomTheme.primaryColor),
              strokeWidth: 2,
            )
                : widget.slot.isAvailable
                ? Icon(Icons.event_available, color: CustomTheme.primaryColor)
                : Icon(Icons.check_circle, color: Colors.green),
          ),
        ),
      ),
    );
  }
}