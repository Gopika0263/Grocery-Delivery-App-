// lib/screens/customer/nearby_screen.dart
import 'package:flutter/material.dart';
import '../../data/mock_data.dart';
import 'shop_detail_screen.dart';
import 'home_screen.dart'; // for NKColors

class NearbyScreen extends StatelessWidget {
  // Sort shops by distance
  List<MockShop> get _sorted =>
      List.of(mockShops)..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

  @override
  Widget build(BuildContext context) {
    final shops = _sorted;

    return Scaffold(
      backgroundColor: NKColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          // Header
          Container(
            color: NKColors.primary,
            padding: EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(children: [
              Text('📍', style: TextStyle(fontSize: 24)),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nearby Shops',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      Text('Avadi, Tamil Nadu',
                          style:
                              TextStyle(fontSize: 11, color: Colors.white60)),
                    ]),
              ),
            ]),
          ),

          // Shop list sorted by distance
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(14, 14, 14, 30),
              itemCount: shops.length,
              itemBuilder: (_, i) {
                final shop = shops[i];
                return GestureDetector(
                  onTap: shop.isOpen
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ShopDetailScreen(shop: shop)))
                      : null,
                  child: Container(
                    margin: EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: Offset(0, 2))
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Row(children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: shop.isOpen
                                ? NKColors.primary.withOpacity(0.08)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                              child: Text(shop.emoji,
                                  style: TextStyle(fontSize: 30))),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Expanded(
                                    child: Text(shop.name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: shop.isOpen
                                              ? Colors.black87
                                              : Colors.grey.shade400,
                                        )),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: shop.isOpen
                                          ? Colors.green.shade50
                                          : Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(shop.isOpen ? 'Open' : 'Closed',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: shop.isOpen
                                              ? Colors.green.shade700
                                              : Colors.red.shade400,
                                        )),
                                  ),
                                ]),
                                SizedBox(height: 3),
                                Text(shop.address,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500)),
                                SizedBox(height: 6),
                                Row(children: [
                                  Icon(Icons.star_rounded,
                                      size: 14, color: Colors.amber),
                                  SizedBox(width: 3),
                                  Text('${shop.rating}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                  SizedBox(width: 10),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: NKColors.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.near_me,
                                              size: 11,
                                              color: NKColors.primary),
                                          SizedBox(width: 3),
                                          Text('${shop.distanceKm} km',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: NKColors.primary,
                                              )),
                                        ]),
                                  ),
                                  SizedBox(width: 8),
                                  Text('${shop.products.length} items',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade400)),
                                ]),
                              ]),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            color: Colors.grey.shade300, size: 22),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
