import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../database/db_helper.dart';
import '../models/package.dart';

Future<Uint8List> loadImageFromAssets(String path) async {
  final data = await rootBundle.load(path);
  return data.buffer.asUint8List();
}

Future<void> preloadPackages() async {
  // 🔒 Prevent duplicate preload
  final isEmpty = await DBHelper.isPackageTableEmpty();
  if (!isEmpty) {
    debugPrint('Package table already has data. Skipping preload.');
    return;
  }

  debugPrint('Preloading packages...');

  final img1 = await loadImageFromAssets('assets/sgbenoni.jpg');
  final img2 = await loadImageFromAssets('assets/tenom.jpeg');
  final img3 = await loadImageFromAssets('assets/dmlrayoh.jpg');
  final img4 = await loadImageFromAssets('assets/wkdride.png');

  await DBHelper.insertPackage(
    Package(
      packagename: 'Train to Muara Sungai Benoni',
      details:
          '✓ Operating Hours: 4.00pm-8.00pm (4 hours), Every Saturday\n'
          '✓ Tg. Aru Station – Benoni River Estuary – Tg. Aru Station (84.5KM)\n'
          '✓ Passenger Capacity: 160 people\n'
          '✓ VULCAN 6016/6015 + 5 carts + 1 pantry and LOCO 6105 / LOCO 7001\n'
          '✓ Purpose: To provide passengers with an invaluable experience by riding a steam-powered train which is the only steam train operating in Sabah while enjoying the sunset view at the Benoni River Estuary, Papar',
      fee: 100.00,
      image: img1,
    ),
  );

  await DBHelper.insertPackage(
    Package(
      packagename: 'Weekend Getaway to Tenom',
      details:
          '✓ Operating Hours:\n8.00am - 12.00pm (4hrs), Friday, Tg. Aru Station - Tenom Station\n12.00pm - 4.00pm (4hrs), Sunday, Tenom Station - Tg. Aru Station\n'
          '✓ Passenger Capacity: 300 people\n'
          '✓ DMU8901/DMU8902/DMU8903\n'
          '✓ Purpose: To provide express train services from Tg. Aru Station to Tenom Station on Fridays and back to Tg. Aru Station on Sundays. Meanwhile, on Saturdays passengers have the opportunity to follow the Down Memory Lane package from Tenom Station to Rayoh Station',
      fee: 49.00,
      image: img2,
    ),
  );

  await DBHelper.insertPackage(
    Package(
      packagename: 'Down Memory Lane Rayoh',
      details:
          '✓ Operating Hours: 10:30am-1:00pm, every Saturday\n'
          '✓  Tenom Station – Rayoh Station – Tenom Station (42KM)\n'
          '✓ Passenger Capacity: 210 people\n'
          '✓  VULCAN 6015, LOCO 5101 or LOCO 5205 + 4 wagons (Diesel Train Trailer)\n'
          '✓ Purpose: To provide passengers with the opportunity to experience the natural environment by traveling along the Padas River by train. Also, have the opportunity to experience the famous white-water rafting area in Southeast Asia',
      fee: 39.00,
      image: img3,
    ),
  );

  await DBHelper.insertPackage(
    Package(
      packagename: 'Weekend Bicycle Ride',
      details:
          '✓ Operating Hours: 6.00am–9.00am (3 hours), 1x a week, every Saturday\n'
          '✓ Tg. Aru Station – Papar Station – Tg. Aru Station (33KM)\n'
          '✓ Passenger Capacity: 120 people\n'
          '✓ LSB3411, LSB3353 + 3 carriages\n'
          '✓ Purpose: To provide services not only for passengers/cyclists but also for bicycle carriages to lift bicycles to their intended destination',
      fee: 10.00,
      image: img4,
    ),
  );
}
