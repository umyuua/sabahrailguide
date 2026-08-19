class MyPlan {
  final int? id;
  final String sessionId;
  final String name;
  final int packageID;
  final double totalprice;
  final int numofpax;
  final DateTime createdAt;

  MyPlan({
    this.id,
    required this.sessionId,
    required this.name,
    required this.packageID,
    required this.totalprice,
    required this.numofpax,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'name': name,
      'packageID': packageID,
      'totalprice': totalprice,
      'numofpax': numofpax,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
