import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CropStatsPage extends StatelessWidget {
  const CropStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'إحصائيات الأرباح',
          style: GoogleFonts.tajawal(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xff388e3c),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('sales').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final sales = snapshot.data!.docs;
          if (sales.isEmpty) {
            return Center(
              child: Text("لا توجد مبيعات", style: GoogleFonts.tajawal()),
            );
          }

          double totalEarnings = 0;
          for (var sale in sales) {
            totalEarnings += (sale['price'] ?? 0).toDouble();
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.monetization_on,
                    size: 100,
                    color: Colors.green.shade600,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "إجمالي الأرباح",
                    style: GoogleFonts.tajawal(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "$totalEarnings جنيه",
                    style: GoogleFonts.tajawal(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
