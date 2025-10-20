import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class CropListPage extends StatefulWidget {
  const CropListPage({super.key});

  @override
  State<CropListPage> createState() => _CropListPageState();
}

class _CropListPageState extends State<CropListPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _showAddCropDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final quantityController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "🌱 إضافة محصول جديد",
          style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          // ✅ لتجنب overflow في الحقول
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nameController, "اسم المحصول", Icons.eco),
              _buildTextField(
                priceController,
                "سعر الطن (جنيه)",
                Icons.money,
                type: TextInputType.number,
              ),
              _buildTextField(
                quantityController,
                "الكمية (طن)",
                Icons.scale,
                type: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("إلغاء", style: GoogleFonts.tajawal()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  priceController.text.isNotEmpty &&
                  quantityController.text.isNotEmpty) {
                await _firestore.collection('crops').add({
                  'name': nameController.text,
                  'price': double.parse(priceController.text),
                  'quantity': double.parse(quantityController.text),
                  'totalEarnings': 0.0,
                });
                Navigator.pop(context);
              }
            },
            child: Text("إضافة", style: GoogleFonts.tajawal()),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.green),
          labelText: label,
          labelStyle: GoogleFonts.tajawal(),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Future<void> _deleteCrop(String id) async {
    await _firestore.collection('crops').doc(id).delete();
  }

  Future<void> _sellCrop(DocumentSnapshot crop) async {
    final data = crop.data() as Map<String, dynamic>;
    double quantity = data['quantity'];
    double price = data['price'];
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "بيع كمية من ${data['name']}",
          style: GoogleFonts.tajawal(),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "الكمية المباعة (طن)"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              final soldQty = double.tryParse(controller.text) ?? 0;
              if (soldQty > 0 && soldQty <= quantity) {
                final total = soldQty * price;
                await _firestore.collection('crops').doc(crop.id).update({
                  'quantity': quantity - soldQty,
                  'totalEarnings': (data['totalEarnings'] ?? 0) + total,
                });
                await _firestore.collection('sales').add({
                  'name': data['name'],
                  'price': total,
                  'date': DateTime.now(),
                });
                Navigator.pop(context);
              }
            },
            child: Text("بيع", style: GoogleFonts.tajawal()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'إدارة المحاصيل',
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
        stream: _firestore.collection('crops').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('حدث خطأ'));
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final crops = snapshot.data!.docs;
          if (crops.isEmpty) {
            return Center(
              child: Text(
                'لا توجد محاصيل مضافة بعد',
                style: GoogleFonts.tajawal(),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: crops.length,
            itemBuilder: (context, index) {
              final crop = crops[index];
              final data = crop.data() as Map<String, dynamic>;
              return Card(
                elevation: 5,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.grass,
                    color: Colors.green,
                    size: 40,
                  ),
                  title: Text(
                    data['name'] ?? '',
                    style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "الكمية: ${data['quantity']} طن\nالسعر: ${data['price']} جنيه",
                    style: GoogleFonts.tajawal(),
                  ),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.shopping_cart,
                          color: Colors.green,
                        ),
                        onPressed: () => _sellCrop(crop),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                "تحذير",
                                style: GoogleFonts.tajawal(),
                              ),
                              content: Text(
                                "هل تريد حذف هذا المحصول؟",
                                style: GoogleFonts.tajawal(),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: Text(
                                    "إلغاء",
                                    style: GoogleFonts.tajawal(),
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: Text(
                                    "حذف",
                                    style: GoogleFonts.tajawal(),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) await _deleteCrop(crop.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green.shade700,
        onPressed: _showAddCropDialog,
        icon: const Icon(
          Icons.eco_rounded,
          color: Colors.white,
          size: 28,
        ), 
        label: Text(
          "إضافة محصول",
          style: GoogleFonts.tajawal(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}