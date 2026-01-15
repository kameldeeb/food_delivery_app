import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackScreen extends StatefulWidget {
  final String orderId;
  final String restaurantId;

  const FeedbackScreen({super.key, required this.orderId, required this.restaurantId});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  double _rating = 5.0;
  final TextEditingController _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تقييم الطلب")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // Stretch contents
          children: [
            const Text(
              "اختر التقييم:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Slider(
              value: _rating,
              min: 1,
              max: 5,
              divisions: 4,
              label: _rating.toString(),
              onChanged: (value) => setState(() => _rating = value),
              activeColor: Colors.orange,
              inactiveColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: "تعليقك",
                border: OutlineInputBorder(),
              ),
              maxLines: 4, 
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final userId = FirebaseAuth.instance.currentUser?.uid;
                if (userId == null) {
                  return;
                }

                await FirebaseFirestore.instance.collection('Reviews').add({
                  'user_id': userId,
                  'restaurant_id': widget.restaurantId,
                  'order_id': widget.orderId,
                  'rating': _rating,
                  'comment': _commentController.text,
                  'created_at': FieldValue.serverTimestamp(),
                });
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), 
              ),
              child: const Text("إرسال", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}