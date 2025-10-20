
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'المبيعات',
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
        stream: firestore.collection('sales').orderBy('date').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final sales = snapshot.data!.docs;
          if (sales.isEmpty) {
            return Center(
              child: Text("لا توجد مبيعات", style: GoogleFonts.tajawal()),
            );
          }

          final dailyProfits = <String, double>{};
          for (var sale in sales) {
            final data = sale.data() as Map<String, dynamic>;
            final date = (data['date'] as Timestamp).toDate();
            final key = "${date.day}/${date.month}";
            dailyProfits[key] = (dailyProfits[key] ?? 0) + (data['price'] ?? 0);
          }

          final spots = <FlSpot>[];
          int i = 0;
          for (var entry in dailyProfits.entries) {
            spots.add(FlSpot(i.toDouble(), entry.value));
            i++;
          }

          return SingleChildScrollView(

            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: true),
                      borderData: FlBorderData(show: true),
                      titlesData: FlTitlesData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          spots: spots,
                          color: Colors.green,
                          barWidth: 3,
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.green.withOpacity(0.2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "الأرباح اليومية",
                  style: GoogleFonts.tajawal(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sales.length,
                  itemBuilder: (context, index) {
                    final data = sales[index].data() as Map<String, dynamic>;
                    final date = (data['date'] as Timestamp).toDate();
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: const Icon(
                          Icons.shopping_basket,
                          color: Colors.green,
                        ),
                        title: Text(
                          "${data['name']} - ${data['price']} جنيه",
                          style: GoogleFonts.tajawal(),
                        ),
                        subtitle: Text(
                          "التاريخ: ${date.day}/${date.month}/${date.year}",
                          style: GoogleFonts.tajawal(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}