// lib/screens/customer/orders_screen.dart
import 'package:flutter/material.dart';
import '../../data/mock_data.dart';

class CustomerOrdersScreen extends StatelessWidget {
  Color statusColor(String s) {
    if (s == 'Delivered') return Colors.green;
    if (s == 'On the way') return Colors.orange;
    if (s == 'Processing') return Colors.blue;
    return Colors.grey;
  }

  IconData statusIcon(String s) {
    if (s == 'Delivered') return Icons.check_circle_outline;
    if (s == 'On the way') return Icons.delivery_dining;
    if (s == 'Processing') return Icons.access_time;
    return Icons.help_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Text('My Orders', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: mockOrders.isEmpty
          ? Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  Text('📦', style: TextStyle(fontSize: 64)),
                  SizedBox(height: 16),
                  Text('No orders yet!',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey)),
                ]))
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: mockOrders.length,
              itemBuilder: (context, i) {
                final o = mockOrders[i];
                return Container(
                  margin: EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2))
                    ],
                  ),
                  padding: EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(o.id,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14)),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor(o.status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(statusIcon(o.status),
                                          size: 12,
                                          color: statusColor(o.status)),
                                      SizedBox(width: 4),
                                      Text(o.status,
                                          style: TextStyle(
                                              color: statusColor(o.status),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600)),
                                    ]),
                              ),
                            ]),
                        SizedBox(height: 6),
                        Text(o.items.join(', '),
                            style:
                                TextStyle(fontSize: 13, color: Colors.black87)),
                        SizedBox(height: 4),
                        Row(children: [
                          Icon(Icons.store_outlined,
                              size: 13, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(o.shopName,
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                          Spacer(),
                          Text(o.date,
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                          SizedBox(width: 12),
                          Text('₹${o.total.toStringAsFixed(0)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2E7D32),
                                  fontSize: 14)),
                        ]),
                      ]),
                );
              },
            ),
    );
  }
}
