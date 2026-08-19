import 'package:flutter/material.dart';
import '../../database/db_helper.dart';

class MyPlanPage extends StatefulWidget {
  final String sessionId;
  final double remainingBudget;
  final ValueChanged<double> onBudgetChanged;

  const MyPlanPage({
    super.key,
    required this.sessionId,
    required this.remainingBudget,
    required this.onBudgetChanged,
  });

  @override
  State<MyPlanPage> createState() => _MyPlanPageState();
}

class _MyPlanPageState extends State<MyPlanPage> {
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    const double contentMaxWidth = 600;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: DBHelper.getMyPlan(widget.sessionId), // <-- join query
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("No plans found"));
            }

            final plans = snapshot.data!;
            final totalPrice = plans.fold<double>(
              0,
              (sum, plan) => sum + (plan['totalprice'] as num),
            );

            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Center(
                        child: Container(
                          width: screenWidth < contentMaxWidth
                              ? screenWidth * 0.9
                              : contentMaxWidth,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 20,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 24),

                              /// Title
                              const Text(
                                "Your plan within budget:",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),

                              /// Table Header
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                color: Colors.grey.shade300,
                                child: const Row(
                                  children: [
                                    Expanded(flex: 4, child: Text("Package")),
                                    Expanded(flex: 2, child: Text("Pax")),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        "Price",
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                    Expanded(flex: 1, child: Text("")),
                                  ],
                                ),
                              ),

                              ...plans.map(
                                (plan) => _planRow(
                                  package: plan['packagename'],
                                  pax: plan['numofpax'].toString(),
                                  price:
                                      "RM${(plan['totalprice'] as num).toStringAsFixed(2)}",
                                  onDelete: () async {
                                    // Show confirmation dialog
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Confirm Deletion'),
                                        content: Text(
                                          'Are you sure you want to remove "${plan['packagename']}" from your plan?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(
                                              context,
                                            ).pop(false), // cancel
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.of(
                                              context,
                                            ).pop(true), // confirm
                                            child: const Text(
                                              'Delete',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm != true) {
                                      return; // user cancelled
                                    }
                                    // proceed with deletion
                                    final double deletedPrice =
                                        (plan['totalprice'] as num).toDouble();
                                    await DBHelper.deleteMyPlan(
                                      plan['id'],
                                      widget.sessionId,
                                    );

                                    widget.onBudgetChanged(
                                      widget.remainingBudget + deletedPrice,
                                    );

                                    setState(() {}); // refresh UI
                                  },
                                ),
                              ),

                              const Divider(thickness: 1.2),

                              /// Total
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    const Expanded(
                                      flex: 6,
                                      child: Text(
                                        "TOTAL",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        "RM${totalPrice.toStringAsFixed(2)}",
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Spacer(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// Reusable row widget
  static Widget _planRow({
    required String package,
    required String pax,
    required String price,
    required VoidCallback onDelete,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text(package)),
          Expanded(flex: 2, child: Text(pax)),
          Expanded(flex: 2, child: Text(price, textAlign: TextAlign.end)),
          Expanded(
            flex: 1,
            child: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete, // now this works
            ),
          ),
        ],
      ),
    );
  }
}
