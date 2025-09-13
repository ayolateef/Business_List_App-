import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/business/data/models/business.dart';

Future<void> initHive() async {
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  
  // Register Hive adapter for Business
  Hive.registerAdapter(BusinessAdapter());
}