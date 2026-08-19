import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../database/db_helper.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: Future.wait([
            DBHelper.getAllPlan(),
            DBHelper.getTopPackage(),
          ]),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData) {
              return const Center(child: Text('No data available'));
            }

            final List<Map<String, dynamic>> userPlans =
                List<Map<String, dynamic>>.from(snapshot.data![0]);
            final List<Map<String, dynamic>> topPackages =
                List<Map<String, dynamic>>.from(snapshot.data![1]);

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Welcome (username via SharedPreferences)
                  FutureBuilder<SharedPreferences>(
                    future: SharedPreferences.getInstance(),
                    builder: (context, spSnapshot) {
                      final username = spSnapshot.hasData
                          ? spSnapshot.data!.getString('admin_username') ??
                                'Admin'
                          : 'Admin';
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.waving_hand,
                                size: 32,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Welcome, $username',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // My Plans section
                  const Text(
                    "Recent User's My Plan",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  userPlans.isEmpty
                      ? const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: Text('No user plans yet')),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: MediaQuery.of(context).size.width,
                            ),
                            child: DataTable(
                              columnSpacing: 20,
                              columns: const [
                                DataColumn(label: Text('Name')),
                                DataColumn(label: Text('Package')),
                                DataColumn(label: Text('Pax')),
                                DataColumn(label: Text('Created')),
                              ],
                              rows: userPlans.take(4).map((plan) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      SizedBox(
                                        width: 60, // smaller name column
                                        child: Text(
                                          plan['name'].toString(),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 130, // slightly reduced
                                        child: Text(
                                          plan['packagename'].toString(),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width: 40,
                                        child: Text(
                                          plan['numofpax'].toString(),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      SizedBox(
                                        width:
                                            100, // increased so it fits "x ago"
                                        child: Text(
                                          _formatTimestamp(
                                            plan['createdAt'].toString(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),

                  const SizedBox(height: 24),

                  /// Top 3 Packages
                  const Text(
                    'Top 3 Most Added Package',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  topPackages.isEmpty
                      ? const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: Text('No packages available')),
                          ),
                        )
                      : Column(
                          children: topPackages.asMap().entries.map((entry) {
                            final index = entry.key;
                            final pkg = entry.value;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getMedalColor(index),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(pkg['packageName']),
                                trailing: Chip(
                                  label: Text('${pkg['total']} added'),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Helpers
  static String _formatTimestamp(String timestamp) {
    try {
      final date = DateTime.parse(timestamp);
      final diff = DateTime.now().difference(date);

      if (diff.inDays > 0) return '${diff.inDays}d ago';
      if (diff.inHours > 0) return '${diff.inHours}h ago';
      if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
      return 'Just now';
    } catch (_) {
      return timestamp;
    }
  }

  static Color _getMedalColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey;
      case 2:
        return Colors.brown;
      default:
        return Colors.blue;
    }
  }
}
