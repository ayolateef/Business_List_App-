import 'package:business_list_app/features/business/data/models/business.dart';
import 'package:business_list_app/features/business/data/models/slot.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';


import '../../features/business/data/models/bookings.dart';
import '../../features/business/data/models/pending_bookings.dart';



Future<void> initHive() async {
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  try {
    Hive.registerAdapter(BusinessAdapter());
    Hive.registerAdapter(SlotAdapter());
    Hive.registerAdapter(BookingAdapter());
    Hive.registerAdapter(PendingBookingAdapter());
  } on HiveError catch (_) {
    print('Adapters are already registered, skipping registration.');

  }
}