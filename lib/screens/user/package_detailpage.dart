import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/db_helper.dart';
import '../../models/myplan.dart';

class DetailPage extends StatefulWidget {
  final String sessionId;
  final int packageid;
  final double currentbudget;
  final String name;

  const DetailPage({
    super.key,
    required this.sessionId,
    required this.name,
    required this.packageid,
    required this.currentbudget,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Map<String, dynamic>?> _packageFuture;
  final TextEditingController _pax = TextEditingController();

  double totalPrice = 0.0;
  bool _paxError = false;

  @override
  void initState() {
    super.initState();
    _packageFuture = DBHelper.getPackageById(widget.packageid);
  }

  void _calculateTotal(double fee) {
    final pax = int.tryParse(_pax.text) ?? 0;
    setState(() {
      totalPrice = pax * fee;
    });
  }

  void _handleSave(double currentBudget) {
    if (totalPrice > currentBudget) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Budget Exceeded'),
          content: Text(
            'Total price (RM ${totalPrice.toStringAsFixed(2)}) exceeds '
            'your remaining budget (RM ${currentBudget.toStringAsFixed(2)}).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final double updatedBudget = currentBudget - totalPrice;

    final myPlan = MyPlan(
      sessionId: widget.sessionId,
      name: widget.name,
      packageID: widget.packageid,
      totalprice: totalPrice,
      numofpax: int.tryParse(_pax.text)!,
      createdAt: DateTime.now(),
    );

    DBHelper.saveMyPlan(myPlan);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Plan saved successfully')));

    Navigator.pop(context, updatedBudget);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    const double contentMaxWidth = 300;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 255, 161, 30),
        title: FutureBuilder<Map<String, dynamic>?>(
          future: _packageFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            return Text(
              snapshot.data!['packagename'],
              style: GoogleFonts.montserrat(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: _packageFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final pkg = snapshot.data!;
            final double fee = (pkg['fee'] as num).toDouble();
            final Uint8List imageBytes = pkg['image'];

            return SingleChildScrollView(
              child: Center(
                child: Container(
                  width: screenWidth < contentMaxWidth
                      ? screenWidth * 0.9
                      : contentMaxWidth,
                  padding: const EdgeInsets.fromLTRB(16, 50, 16, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          imageBytes,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Center(
                        child: Text(
                          pkg['packagename'],
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const Divider(height: 30),

                      Text(
                        'Details',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pkg['details'],
                        style: GoogleFonts.montserrat(fontSize: 13),
                      ),

                      const Divider(height: 30),

                      Text(
                        'Fee per pax',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('RM ${fee.toStringAsFixed(2)}'),

                      const Divider(height: 30),

                      Text(
                        'Number of pax:',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 160,
                        child: TextField(
                          controller: _pax,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => _calculateTotal(fee),
                          decoration: InputDecoration(
                            hintText: 'Enter number',
                            errorText: _paxError
                                ? 'Enter a valid number'
                                : null,
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        'Total Price',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('RM ${totalPrice.toStringAsFixed(2)}'),

                      const SizedBox(height: 24),

                      Center(
                        child: ElevatedButton(
                          onPressed: () async {
                            setState(() {
                              _paxError =
                                  _pax.text.isEmpty ||
                                  double.tryParse(_pax.text) == null;
                            });
                            if (!_paxError) {
                              _handleSave(widget.currentbudget);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              255,
                              161,
                              30,
                            ),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            'Save To My Plan',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
