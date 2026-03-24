// lib/screens/customer/profile_screen.dart
import 'package:flutter/material.dart';
import 'home_screen.dart'; // for NKColors
import 'orders_screen.dart';
import '../../main.dart'; // for RoleSelectScreen

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NKColors.bg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(children: [
            // Header
            Container(
              width: double.infinity,
              color: NKColors.primary,
              padding: EdgeInsets.fromLTRB(16, 20, 16, 28),
              child: Column(children: [
                // Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child:
                      Center(child: Text('👤', style: TextStyle(fontSize: 40))),
                ),
                SizedBox(height: 12),
                Text('Customer',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                SizedBox(height: 4),
                Text('Avadi, Tamil Nadu',
                    style: TextStyle(fontSize: 13, color: Colors.white70)),
              ]),
            ),

            SizedBox(height: 16),

            // Menu items
            _Section(title: 'My Account', items: [
              _MenuItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'My Orders',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CustomerOrdersScreen()))),
              _MenuItem(
                  icon: Icons.location_on_outlined,
                  label: 'Saved Addresses',
                  onTap: () {}),
              _MenuItem(
                  icon: Icons.payment_outlined,
                  label: 'Payment Methods',
                  onTap: () {}),
            ]),

            SizedBox(height: 12),

            _Section(title: 'Support', items: [
              _MenuItem(
                  icon: Icons.help_outline,
                  label: 'Help & Support',
                  onTap: () {}),
              _MenuItem(
                  icon: Icons.info_outline,
                  label: 'About NammaKadai',
                  onTap: () {}),
              _MenuItem(
                  icon: Icons.star_border_outlined,
                  label: 'Rate the App',
                  onTap: () {}),
            ]),

            SizedBox(height: 12),

            // Logout
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: GestureDetector(
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => RoleSelectScreen()),
                    (route) => false,
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded,
                            color: Colors.red.shade500, size: 20),
                        SizedBox(width: 8),
                        Text('Logout',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.red.shade500)),
                      ]),
                ),
              ),
            ),

            SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}

// ─── Section ──────────────────────────────────────────────────────────────────
class _Section extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade500)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 6,
                  offset: Offset(0, 2))
            ],
          ),
          child: Column(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final isLast = i == items.length - 1;
              return GestureDetector(
                onTap: item.onTap,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(
                            bottom:
                                BorderSide(color: Color(0xFFF0F0F0), width: 1)),
                  ),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: NKColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(item.icon, size: 18, color: NKColors.primary),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(item.label,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87)),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: Colors.grey.shade300, size: 20),
                  ]),
                ),
              );
            }),
          ),
        ),
      ]),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuItem(
      {required this.icon, required this.label, required this.onTap});
}
