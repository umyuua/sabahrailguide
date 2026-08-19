import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/db_helper.dart';
import 'package_detailpage.dart';

class ExplorePage extends StatelessWidget {
  final String sessionId;
  final String name;
  final double remainingBudget;
  final ValueChanged<double> onBudgetChanged;

  const ExplorePage({
    super.key,
    required this.sessionId,
    required this.name,
    required this.remainingBudget,
    required this.onBudgetChanged,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const double contentMaxWidth = 360;

    return SafeArea(
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: DBHelper.getPackagesWithinBudget(remainingBudget),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("We're sorry! No packages available"),
            );
          }

          final packages = snapshot.data!;

          return Center(
            child: SizedBox(
              width: screenWidth < contentMaxWidth
                  ? screenWidth * 0.95
                  : contentMaxWidth,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
                children: [
                  Text(
                    'Hi, $name',
                    style: GoogleFonts.montserrat(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Packages For You',
                    style: GoogleFonts.montserrat(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Here are some package recommendations from us, specially tailored to your budget!',
                    style: GoogleFonts.montserrat(fontSize: 15),
                  ),
                  const SizedBox(height: 14),

                  /// Remaining Budget
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color.fromARGB(255, 252, 147, 0),
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Remaining Budget Left:\nRM ${remainingBudget.toStringAsFixed(2)}',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Packages
                  ...packages.map((pkg) {
                    final Uint8List imageBytes = pkg['image'];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black54),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 150,
                            width: double.infinity,
                            child: Image.memory(imageBytes, fit: BoxFit.cover),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pkg['packagename'],
                                  style: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'RM ${pkg['fee'].toStringAsFixed(2)} per person',
                                ),
                                const SizedBox(height: 10),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton(
                                    onPressed: () async {
                                      final result =
                                          await Navigator.push<double>(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => DetailPage(
                                                sessionId: sessionId,
                                                name: name,
                                                packageid: pkg['id'],
                                                currentbudget: remainingBudget,
                                              ),
                                            ),
                                          );

                                      if (result != null) {
                                        onBudgetChanged(result);
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: const Color.fromARGB(
                                        255,
                                        255,
                                        161,
                                        30,
                                      ),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Text(
                                      'See More',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
