// lib/screens/owner/owner_home_screen.dart
import 'package:flutter/material.dart';
import '../../data/mock_data.dart';
import 'add_product_screen.dart';

class OwnerHomeScreen extends StatefulWidget {
  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pendingCount = pendingOrders.length;

    final pages = [
      _OwnerDashboard(onRefresh: () => setState(() {})),
      _OwnerOrdersTab(onRefresh: () => setState(() {})),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
              icon: Icon(Icons.store_outlined),
              activeIcon: Icon(Icons.store),
              label: 'My Store'),
          BottomNavigationBarItem(
              icon: Stack(clipBehavior: Clip.none, children: [
                Icon(Icons.receipt_long_outlined),
                if (pendingCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                          color: Colors.red, shape: BoxShape.circle),
                      child: Center(
                          child: Text('$pendingCount',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 9))),
                    ),
                  ),
              ]),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Orders'),
        ],
      ),
    );
  }
}

// ─── Owner Dashboard ──────────────────────────────────────────────────────────
class _OwnerDashboard extends StatefulWidget {
  final VoidCallback onRefresh;
  _OwnerDashboard({required this.onRefresh});
  @override
  State<_OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<_OwnerDashboard> {
  void _deleteProduct(MockProduct p) {
    setState(() => ownerShop.products.remove(p));
  }

  void _toggleStock(MockProduct p) {
    setState(() => p.stock = p.stock == 0 ? 10 : 0);
  }

  void _toggleShopOpen() {
    setState(() => ownerShop.isOpen = !ownerShop.isOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${ownerShop.name}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text('Owner Dashboard',
              style: TextStyle(fontSize: 10, color: Colors.white70)),
        ]),
        actions: [
          Switch(
            value: ownerShop.isOpen,
            onChanged: (_) => _toggleShopOpen(),
            activeColor: Colors.greenAccent,
          ),
          SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddProductScreen()),
        ).then((_) => setState(() {})),
        backgroundColor: Color(0xFF2E7D32),
        icon: Icon(Icons.add, color: Colors.white),
        label: Text('Add Product', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Stats
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(children: [
              _StatCard(
                  label: 'Products',
                  value: '${ownerShop.products.length}',
                  icon: '📦',
                  color: Colors.blue.shade50),
              SizedBox(width: 12),
              _StatCard(
                  label: "Today's Orders",
                  value: '${mockOrders.length}',
                  icon: '🛒',
                  color: Colors.green.shade50),
              SizedBox(width: 12),
              _StatCard(
                  label: 'Revenue',
                  value:
                      '₹${mockOrders.fold(0.0, (s, o) => s + o.total).toStringAsFixed(0)}',
                  icon: '💰',
                  color: Colors.orange.shade50),
            ]),
          ),

          // Shop info card
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05), blurRadius: 8)
                ],
              ),
              child: Row(children: [
                Text(ownerShop.emoji, style: TextStyle(fontSize: 36)),
                SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(ownerShop.address,
                          style: TextStyle(fontSize: 13, color: Colors.grey)),
                      SizedBox(height: 4),
                      Row(children: [
                        Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                        SizedBox(width: 3),
                        Text('${ownerShop.rating}',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        SizedBox(width: 10),
                        Icon(Icons.location_on, size: 13, color: Colors.grey),
                        SizedBox(width: 2),
                        Text('${ownerShop.distanceKm} km from center',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ]),
                    ])),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: ownerShop.isOpen
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(ownerShop.isOpen ? '🟢 Open' : '🔴 Closed',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ownerShop.isOpen ? Colors.green : Colors.red)),
                ),
              ]),
            ),
          ),

          // Products
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('My Products (${ownerShop.products.length})',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),

          ownerShop.products.isEmpty
              ? Center(
                  child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(children: [
                    Text('📦', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 12),
                    Text('No products yet! Add your first product.',
                        style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ]),
                ))
              : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ownerShop.products.length,
                  itemBuilder: (context, i) {
                    final p = ownerShop.products[i];
                    return Container(
                      margin: EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6)
                        ],
                      ),
                      child: Row(children: [
                        Text(p.emoji, style: TextStyle(fontSize: 30)),
                        SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(p.name,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600)),
                              Text('${p.unit} · ₹${p.price.toStringAsFixed(0)}',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                              Text(
                                  p.stock == 0
                                      ? '❌ Out of Stock'
                                      : '✅ In Stock (${p.stock})',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: p.stock == 0
                                          ? Colors.red
                                          : Colors.green)),
                            ])),
                        GestureDetector(
                          onTap: () => _toggleStock(p),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: p.stock == 0
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              p.stock == 0 ? 'Mark In' : 'Mark Out',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: p.stock == 0
                                      ? Colors.green
                                      : Colors.orange,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text('Delete Product'),
                                content:
                                    Text('Remove ${p.name} from your store?'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text('Cancel')),
                                  TextButton(
                                    onPressed: () {
                                      _deleteProduct(p);
                                      Navigator.pop(context);
                                    },
                                    child: Text('Delete',
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Icon(Icons.delete_outline,
                              color: Colors.red.shade300, size: 20),
                        ),
                      ]),
                    );
                  }),
          SizedBox(height: 80),
        ]),
      ),
    );
  }
}

// ─── Owner Orders Tab ─────────────────────────────────────────────────────────
class _OwnerOrdersTab extends StatefulWidget {
  final VoidCallback onRefresh;
  _OwnerOrdersTab({required this.onRefresh});
  @override
  State<_OwnerOrdersTab> createState() => _OwnerOrdersTabState();
}

class _OwnerOrdersTabState extends State<_OwnerOrdersTab> {
  Color statusColor(String s) {
    if (s == 'Delivered') return Colors.green;
    if (s == 'On the way') return Colors.orange;
    if (s == 'Processing') return Colors.blue;
    if (s == 'Waiting for Confirmation') return Colors.deepOrange;
    if (s == 'Confirmed') return Colors.teal;
    if (s == 'Rejected') return Colors.red;
    return Colors.grey;
  }

  void _confirmOrder(MockOrder order) {
    setState(() {
      order.status = 'Processing';
      pendingOrders.remove(order);
    });
    widget.onRefresh();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('✅ Order ${order.id} confirmed!'),
      backgroundColor: Colors.green,
    ));
  }

  // ── NEW: Mark order as Delivered ──────────────────────────────────────────
  void _markDelivered(MockOrder order) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          Text('🎉', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text('Mark as Delivered?'),
        ]),
        content: Text(
          'Confirm that order ${order.id} has been delivered to ${order.customerName}?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2E7D32),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              setState(() => order.status = 'Delivered');
              widget.onRefresh();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('🎉 Order ${order.id} marked as Delivered!'),
                backgroundColor: Colors.green.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                margin: EdgeInsets.all(16),
              ));
            },
            child:
                Text('Yes, Delivered', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _rejectOrder(MockOrder order) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Reject Order?'),
        content: Text('Are you sure you want to reject order ${order.id}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(
            onPressed: () {
              setState(() {
                order.status = 'Rejected';
                pendingOrders.remove(order);
              });
              widget.onRefresh();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('❌ Order ${order.id} rejected.'),
                backgroundColor: Colors.red,
              ));
            },
            child: Text('Reject', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(MockOrder order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
            SizedBox(height: 16),
            Text('Order Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            SizedBox(height: 16),
            _DetailRow('Order ID', order.id),
            _DetailRow('Customer', order.customerName),
            _DetailRow('Phone', order.customerPhone),
            _DetailRow('Items', order.items.join(', ')),
            _DetailRow('Total', '₹${order.total.toStringAsFixed(0)}'),
            _DetailRow('Delivery', 'FREE 🎉'),
            _DetailRow('Payment', order.paymentMethod),
            _DetailRow('Delivery Address', order.deliveryAddress),
            SizedBox(height: 16),

            // Waiting for Confirmation → Confirm / Reject
            if (order.status == 'Waiting for Confirmation') ...[
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _rejectOrder(order);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Colors.red.withOpacity(0.3))),
                      child: Center(
                          child: Text('❌ Reject',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w700))),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _confirmOrder(order);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                          color: Color(0xFF2E7D32),
                          borderRadius: BorderRadius.circular(12)),
                      child: Center(
                          child: Text('✅ Confirm',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700))),
                    ),
                  ),
                ),
              ]),
            ],

            // Processing → Mark as Delivered
            if (order.status == 'Processing') ...[
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  _markDelivered(order);
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                      child: Text('🚀 Mark as Delivered',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15))),
                ),
              ),
            ],

            SizedBox(height: 8),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Text('Incoming Orders',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: mockOrders.isEmpty
          ? Center(
              child: Text('No orders yet!',
                  style: TextStyle(color: Colors.grey, fontSize: 16)))
          : Column(children: [
              // Pending Orders Alert Banner
              if (pendingOrders.isNotEmpty)
                Container(
                  margin: EdgeInsets.all(12),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.deepOrange.withOpacity(0.4)),
                  ),
                  child: Row(children: [
                    Icon(Icons.notifications_active,
                        color: Colors.deepOrange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                        child: Text(
                      '${pendingOrders.length} new order(s) waiting for your confirmation!',
                      style: TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    )),
                  ]),
                ),

              Expanded(
                child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                    itemCount: mockOrders.length,
                    itemBuilder: (ctx, i) {
                      final o = mockOrders[i];
                      final isPending = o.status == 'Waiting for Confirmation';
                      final isProcessing = o.status == 'Processing';

                      return GestureDetector(
                        onTap: () => _showOrderDetails(o),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 10),
                          padding: EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: isPending
                                ? Border.all(color: Colors.deepOrange, width: 2)
                                : isProcessing
                                    ? Border.all(
                                        color: Colors.blue.shade300, width: 1.5)
                                    : null,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8)
                            ],
                          ),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(o.id,
                                          style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14)),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: statusColor(o.status)
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(o.status,
                                            style: TextStyle(
                                                color: statusColor(o.status),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600)),
                                      ),
                                    ]),
                                SizedBox(height: 6),
                                if (o.customerName.isNotEmpty)
                                  Text(
                                      '👤 ${o.customerName} · 📞 ${o.customerPhone}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade700)),
                                SizedBox(height: 4),
                                Text(o.items.join(' • '),
                                    style: TextStyle(fontSize: 13)),
                                if (o.deliveryAddress.isNotEmpty) ...[
                                  SizedBox(height: 4),
                                  Row(children: [
                                    Icon(Icons.location_on,
                                        size: 13, color: Colors.grey),
                                    SizedBox(width: 3),
                                    Expanded(
                                        child: Text(o.deliveryAddress,
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis)),
                                  ]),
                                ],
                                SizedBox(height: 6),
                                Row(children: [
                                  Text(o.date,
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                                  Spacer(),
                                  Text('₹${o.total.toStringAsFixed(0)}',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF2E7D32))),
                                ]),

                                // ── Waiting → Confirm / Reject buttons ──
                                if (isPending) ...[
                                  SizedBox(height: 10),
                                  Row(children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _rejectOrder(o),
                                        child: Container(
                                          padding:
                                              EdgeInsets.symmetric(vertical: 8),
                                          decoration: BoxDecoration(
                                              color:
                                                  Colors.red.withOpacity(0.08),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                  color: Colors.red
                                                      .withOpacity(0.3))),
                                          child: Center(
                                              child: Text('❌ Reject',
                                                  style: TextStyle(
                                                      color: Colors.red,
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600))),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _confirmOrder(o),
                                        child: Container(
                                          padding:
                                              EdgeInsets.symmetric(vertical: 8),
                                          decoration: BoxDecoration(
                                              color: Color(0xFF2E7D32),
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          child: Center(
                                              child: Text('✅ Confirm',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600))),
                                        ),
                                      ),
                                    ),
                                  ]),
                                ],

                                // ── Processing → Mark as Delivered button ──
                                if (isProcessing) ...[
                                  SizedBox(height: 10),
                                  GestureDetector(
                                    onTap: () => _markDelivered(o),
                                    child: Container(
                                      width: double.infinity,
                                      padding:
                                          EdgeInsets.symmetric(vertical: 9),
                                      decoration: BoxDecoration(
                                        color: Color(0xFF2E7D32),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                          child: Text('🚀 Mark as Delivered',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 13,
                                                  fontWeight:
                                                      FontWeight.w600))),
                                    ),
                                  ),
                                ],
                              ]),
                        ),
                      );
                    }),
              ),
            ]),
    );
  }
}

// ─── Detail Row Widget ────────────────────────────────────────────────────────
class _DetailRow extends StatelessWidget {
  final String label, value;
  _DetailRow(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 100,
          child:
              Text(label, style: TextStyle(color: Colors.grey, fontSize: 13)),
        ),
        Expanded(
            child: Text(value,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
      ]),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value, icon;
  final Color color;
  _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(icon, style: TextStyle(fontSize: 20)),
          SizedBox(height: 4),
          Text(value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade700)),
        ]),
      ),
    );
  }
}
