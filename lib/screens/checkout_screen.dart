import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item.dart';
import 'tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final String restaurantId;

  const CheckoutScreen({super.key, required this.restaurantId});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  double get totalAmount {
    return globalCart.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("مراجعة الطلب", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: globalCart.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: globalCart.length,
                    itemBuilder: (c, i) => _buildModernCartItem(globalCart[i]),
                  ),
                ),
                _buildPriceSummary(),
              ],
            ),
    );
  }

  Widget _buildModernCartItem(CartItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // تفاصيل المنتج
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text("${item.price} ل.س", style: TextStyle(color: Colors.orange[800], fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Row(
            children: [
              _buildQtyBtn(Icons.remove, () {
                setState(() {
                  if (item.quantity > 1) {
                    item.quantity--;
                  } else {
                    globalCart.remove(item);
                  }
                });
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text("${item.quantity}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              _buildQtyBtn(Icons.add, () {
                setState(() {
                  item.quantity++;
                });
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: Colors.black),
      ),
    );
  }

  Widget _buildPriceSummary() {
    double deliveryFee = 5000; 

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _summaryRow("المجموع الفرعي", "$totalAmount ل.س"),
            _summaryRow("رسوم التوصيل", "$deliveryFee ل.س"),
            const Divider(height: 25),
            _summaryRow("الإجمالي الكلي", "${totalAmount + deliveryFee} ل.س", isTotal: true),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _processOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[800],
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: const Text("تأكيد وإرسال الطلب", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isTotal ? 18 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: isTotal ? 18 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.bold, color: isTotal ? Colors.orange[900] : Colors.black)),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text("سلتك فارغة حالياً", style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Future<void> _processOrder() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || globalCart.isEmpty) return;

    showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator()));

    try {
      double total = totalAmount;

      DocumentReference orderRef = await FirebaseFirestore.instance.collection('Orders').add({
        'user_id': user.uid,
        'restaurant_id': widget.restaurantId,
        'order_status': 'pending',
        'total_amount': total + 5000, 
        'created_at': FieldValue.serverTimestamp(),
      });

      for (var item in globalCart) {
        await orderRef.collection('Order_Items').add({
          'menu_id': item.menuId,
          'item_name': item.itemName,
          'quantity': item.quantity,
          'price': item.price,
        });
      }

      globalCart.clear();
      if (mounted) {
        Navigator.pop(context); 
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => TrackingScreen(orderId: orderRef.id)));
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("حدث خطأ: $e")));
    }
  }
}