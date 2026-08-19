import 'dart:typed_data';

class Package {
  final int? id;
  final String packagename;
  final String details;
  final double fee;
  final Uint8List image;

  Package({
    this.id,
    required this.packagename,
    required this.details,
    required this.fee,
    required this.image,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'packagename': packagename,
      'details': details,
      'fee': fee,
      'image': image,
    };
  }
}
