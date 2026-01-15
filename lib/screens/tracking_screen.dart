import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'feedback_screen.dart';

class TrackingScreen extends StatelessWidget {
  final String orderId;

  const TrackingScreen({super.key, required this.orderId});

  int _getStepIndex(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return 0;
      case 'preparing': return 1;
      case 'delivered': return 2;
      case 'cancelled': return -1; 
      default: return 0;
    }
  }

  String _translateStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return "قيد الانتظار";
      case 'preparing': return "يتم التحضير";
      case 'delivered': return "تم التوصيل";
      case 'cancelled': return "تم الإلغاء";
      default: return status;
    }
  }

  Future<void> _cancelOrder(BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('Orders')
          .doc(orderId)
          .update({'order_status': 'cancelled'});
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم إلغاء الطلب بنجاح"), backgroundColor: Colors.red),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("فشل الإلغاء: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("تتبع الطلب", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('Orders').doc(orderId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("لم يتم العثور على بيانات الطلب"));
          }

          var orderData = snapshot.data!.data() as Map<String, dynamic>;
          String status = orderData['order_status'] ?? 'pending';
          int currentStep = _getStepIndex(status);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                _buildOrderInfoCard(orderId, status),
                const SizedBox(height: 40),

                if (status == 'cancelled')
                  _buildCancelledState()
                else
                  _buildOrderTimeline(currentStep),

                const SizedBox(height: 50),

                if (status == 'pending')
                  _buildCancelButton(context),

                if (status == 'delivered')
                  _buildFeedbackButton(context, orderData),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderInfoCard(String id, String status) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: status == 'cancelled' ? Colors.red[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status == 'cancelled' ? Colors.red.shade100 : Colors.orange.shade100),
      ),
      child: Row(
        children: [
          Icon(
            status == 'cancelled' ? Icons.cancel_outlined : Icons.delivery_dining, 
            color: status == 'cancelled' ? Colors.red : Colors.orange, 
            size: 40
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("طلب #${id.substring(0, 6).toUpperCase()}", 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("الحالة: ${_translateStatus(status)}", 
                    style: TextStyle(color: status == 'cancelled' ? Colors.red[800] : Colors.orange[800], fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTimeline(int currentStep) {
    List<Map<String, dynamic>> steps = [
      {"title": "قيد الانتظار", "icon": Icons.access_time},
      {"title": "يتم التحضير", "icon": Icons.restaurant},
      {"title": "تم التوصيل", "icon": Icons.check_circle},
    ];

    return Column(
      children: List.generate(steps.length, (index) {
        bool isCompleted = index <= currentStep;
        bool isLast = index == steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: isCompleted ? Colors.orange : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(steps[index]['icon'], size: 18, color: Colors.white),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 50,
                    color: isCompleted ? Colors.orange : Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 20),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                steps[index]['title'],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted ? Colors.black : Colors.grey,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildCancelledState() {
    return Column(
      children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 80),
        const SizedBox(height: 10),
        const Text("نعتذر، تم إلغاء هذا الطلب", 
            style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold)),
        Text("يمكنك التواصل مع الدعم الفني لمزيد من التفاصيل", 
            style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("إلغاء الطلب"),
            content: const Text("هل أنت متأكد من رغبتك في إلغاء الطلب؟"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("تراجع")),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _cancelOrder(context);
                }, 
                child: const Text("نعم، إلغاء", style: TextStyle(color: Colors.red))
              ),
            ],
          ),
        );
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red,
        side: const BorderSide(color: Colors.red),
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: const Text("إلغاء الطلب", style: TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildFeedbackButton(BuildContext context, Map<String, dynamic> orderData) {
    return ElevatedButton(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FeedbackScreen(
            orderId: orderId,
            restaurantId: orderData['restaurant_id'],
          ),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        minimumSize: const Size(double.infinity, 50),
      ),
      child: const Text("تقييم التجربة", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
}