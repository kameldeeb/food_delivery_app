import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'checkout_screen.dart'; 
import '../models/cart_item.dart'; 

class MenuScreen extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;

  const MenuScreen({super.key, required this.restaurantId, required this.restaurantName});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // خلفية مريحة للعين
      body: CustomScrollView(
        slivers: [
          // رأس الصفحة المتفاعل (SliverAppBar) يعطي طابعاً احترافياً عند التمرير
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.orange[800],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.restaurantName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
              centerTitle: true,
            ),
            actions: [
              _buildCartBadge(),
            ],
          ),
          
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('Restaurants')
                .doc(widget.restaurantId)
                .collection('Menus')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator(color: Colors.orange)),
                );
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: Text("لا توجد وجبات متاحة حالياً")),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.only(top: 15, bottom: 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      var item = snapshot.data!.docs[index];
                      return _buildModernMenuItem(item);
                    },
                    childCount: snapshot.data!.docs.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      // زر عائم للانتقال للسلة يظهر فقط إذا كانت السلة تحتوي عناصر
      floatingActionButton: globalCart.isNotEmpty 
          ? FloatingActionButton.extended(
              onPressed: () => _navigateToCheckout(),
              backgroundColor: Colors.orange[800],
              icon: const Icon(Icons.shopping_basket_outlined, color: Colors.white),
              label: const Text("عرض السلة", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildModernMenuItem(QueryDocumentSnapshot item) {
    // حساب كمية العنصر الحالي في السلة (اختياري لتحسين الـ UX)
    int quantity = globalCart.where((e) => e.menuId == item.id).length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // صورة الوجبة
              SizedBox(
                width: 110,
                child: Image.network(
                  item['image_url'],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => 
                      Container(color: Colors.grey[200], child: const Icon(Icons.fastfood, size: 40, color: Colors.grey)),
                ),
              ),
              // تفاصيل الوجبة
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item['item_name'],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['description'],
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${item['price']} ل.س",
                            style: TextStyle(
                              color: Colors.orange[900],
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          _buildAddButton(item, quantity),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton(QueryDocumentSnapshot item, int quantity) {
    return InkWell(
      onTap: () {
        setState(() {
          globalCart.add(CartItem(
            menuId: item.id, 
            itemName: item['item_name'], 
            price: item['price'].toDouble()
          ));
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.add, size: 18, color: Colors.orange[800]),
            if (quantity > 0) ...[
              const SizedBox(width: 4),
              Text("$quantity", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[800])),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildCartBadge() {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 28),
            onPressed: () => _navigateToCheckout(),
          ),
          if (globalCart.isNotEmpty)
            Positioned(
              right: 5,
              top: 5,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                child: Text(
                  '${globalCart.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _navigateToCheckout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(restaurantId: widget.restaurantId),
      ),
    ).then((_) => setState(() {}));
  }
}