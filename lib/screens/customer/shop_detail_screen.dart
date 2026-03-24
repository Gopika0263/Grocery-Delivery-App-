// lib/screens/customer/shop_detail_screen.dart
import 'package:flutter/material.dart';
import '../../data/mock_data.dart';
import 'cart_screen.dart';

class ShopDetailScreen extends StatefulWidget {
  final MockShop shop;
  ShopDetailScreen({required this.shop});
  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen> {
  Map<String, int> _quantities = {};

  int qty(String id) => _quantities[id] ?? 0;

  void _add(MockProduct p) {
    setState(() {
      _quantities[p.id] = qty(p.id) + 1;
      addToCart(p, widget.shop);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.emoji} ${p.name} added to cart!'),
        backgroundColor: Color(0xFF2E7D32),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _remove(MockProduct p) {
    if (qty(p.id) == 0) return;
    setState(() {
      _quantities[p.id] = qty(p.id) - 1;
      if (_quantities[p.id] == 0) removeFromCart(p.id);
    });
  }

  Map<String, List<MockProduct>> get grouped {
    final Map<String, List<MockProduct>> map = {};
    for (final p in widget.shop.products) {
      map.putIfAbsent(p.category, () => []).add(p);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: Text(widget.shop.name,
            style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          Stack(children: [
            IconButton(
              onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => CartScreen()))
                  .then((_) => setState(() {})),
              icon: Icon(Icons.shopping_cart_outlined),
            ),
            if (globalCart.isNotEmpty)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration:
                      BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Center(
                      child: Text('${globalCart.length}',
                          style: TextStyle(color: Colors.white, fontSize: 10))),
                ),
              ),
          ]),
        ],
      ),
      body: Column(children: [
        // Shop Info
        Container(
          color: Colors.white,
          padding: EdgeInsets.all(14),
          child: Row(children: [
            Text(widget.shop.emoji, style: TextStyle(fontSize: 36)),
            SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(widget.shop.ownerName + "'s Store",
                      style: TextStyle(fontSize: 13, color: Colors.grey)),
                  Text(widget.shop.address,
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                  SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                    SizedBox(width: 3),
                    Text('${widget.shop.rating}',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                    SizedBox(width: 10),
                    Icon(Icons.access_time, size: 13, color: Colors.green),
                    SizedBox(width: 3),
                    Text('30-45 min delivery',
                        style: TextStyle(fontSize: 12, color: Colors.green)),
                  ]),
                ])),
          ]),
        ),

        // Products list
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(12),
            children: grouped.entries.map((entry) {
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(entry.key,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2E7D32))),
                    ),
                    ...entry.value.map((p) => _ProductTile(
                          product: p,
                          quantity: qty(p.id),
                          onAdd: () => _add(p),
                          onRemove: () => _remove(p),
                        )),
                  ]);
            }).toList(),
          ),
        ),

        // Bottom cart bar
        if (globalCart.isNotEmpty)
          GestureDetector(
            onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => CartScreen()))
                .then((_) => setState(() {})),
            child: Container(
              width: double.infinity,
              margin: EdgeInsets.all(12),
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${globalCart.length}',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
                SizedBox(width: 12),
                Text('View Cart',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
                Spacer(),
                Text('₹${cartTotal.toStringAsFixed(0)}',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final MockProduct product;
  final int quantity;
  final VoidCallback onAdd, onRemove;
  _ProductTile(
      {required this.product,
      required this.quantity,
      required this.onAdd,
      required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: Offset(0, 2))
        ],
      ),
      child: Row(children: [
        Text(product.emoji, style: TextStyle(fontSize: 32)),
        SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.name,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          Text(product.unit,
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          SizedBox(height: 2),
          Text('₹${product.price.toStringAsFixed(0)}',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2E7D32))),
        ])),
        if (product.stock == 0)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8)),
            child: Text('Out of Stock',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          )
        else if (quantity == 0)
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('ADD',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          )
        else
          Row(children: [
            GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                    color: Color(0xFF2E7D32).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.remove, color: Color(0xFF2E7D32), size: 18),
              ),
            ),
            SizedBox(width: 10),
            Text('$quantity',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            SizedBox(width: 10),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                    color: Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.add, color: Colors.white, size: 18),
              ),
            ),
          ]),
      ]),
    );
  }
}
