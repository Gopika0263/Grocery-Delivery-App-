// lib/screens/customer/cart_screen.dart
import 'package:flutter/material.dart';
import '../../data/mock_data.dart';

class CartScreen extends StatefulWidget {
  // Called after order is placed → parent switches to Orders tab
  final VoidCallback? onOrderPlaced;
  const CartScreen({this.onOrderPlaced});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  void _proceedToCheckout() {
    if (globalCart.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => CheckoutScreen(onOrderPlaced: widget.onOrderPlaced)),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Text('My Cart', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: globalCart.isEmpty
          ? Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  Text('🛒', style: TextStyle(fontSize: 64)),
                  SizedBox(height: 16),
                  Text('Your cart is empty',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Add items from nearby shops',
                      style: TextStyle(color: Colors.grey)),
                ]))
          : Column(children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: globalCart.length,
                  itemBuilder: (context, i) {
                    final item = globalCart[i];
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
                          ]),
                      child: Row(children: [
                        Text(item.product.emoji,
                            style: TextStyle(fontSize: 28)),
                        SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(item.product.name,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600)),
                              Text('${item.shop.name}',
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.grey)),
                              Text(
                                  '₹${item.product.price} × ${item.quantity} = ₹${(item.product.price * item.quantity).toStringAsFixed(0)}',
                                  style: TextStyle(
                                      color: Color(0xFF2E7D32),
                                      fontWeight: FontWeight.w600)),
                            ])),
                        GestureDetector(
                          onTap: () =>
                              setState(() => removeFromCart(item.product.id)),
                          child: Icon(Icons.delete_outline,
                              color: Colors.red.shade300),
                        ),
                      ]),
                    );
                  },
                ),
              ),
              // Summary
              Container(
                color: Colors.white,
                padding: EdgeInsets.all(16),
                child: Column(children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal',
                            style: TextStyle(color: Colors.grey, fontSize: 14)),
                        Text('₹${cartTotal.toStringAsFixed(0)}',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                      ]),
                  SizedBox(height: 4),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Delivery fee',
                            style: TextStyle(color: Colors.grey, fontSize: 14)),
                        Row(children: [
                          Text('₹20 ',
                              style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 13,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough)),
                          Text('FREE 🎉',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: Colors.green)),
                        ]),
                      ]),
                  Divider(height: 20),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        Text('₹${cartTotal.toStringAsFixed(0)}',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: Color(0xFF2E7D32))),
                      ]),
                  SizedBox(height: 14),
                  GestureDetector(
                    onTap: _proceedToCheckout,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                          child: Text('Proceed to Checkout →',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700))),
                    ),
                  ),
                ]),
              ),
            ]),
    );
  }
}

// ─── Checkout Screen ──────────────────────────────────────────────────────────
class CheckoutScreen extends StatefulWidget {
  final VoidCallback? onOrderPlaced;
  const CheckoutScreen({this.onOrderPlaced});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  String _paymentMethod = 'Cash on Delivery';

  final List<String> _paymentOptions = [
    'Cash on Delivery',
    'UPI',
    'Online Banking',
  ];

  void _confirmOrder() {
    if (_nameCtrl.text.isEmpty ||
        _phoneCtrl.text.isEmpty ||
        _addressCtrl.text.isEmpty ||
        _pincodeCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please fill all required fields!'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    if (_phoneCtrl.text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Enter a valid 10-digit phone number!'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final fullAddress =
        '${_addressCtrl.text.trim()}, ${_landmarkCtrl.text.trim().isNotEmpty ? _landmarkCtrl.text.trim() + ', ' : ''}Pincode: ${_pincodeCtrl.text.trim()}';

    final newOrder = MockOrder(
      id: '#NK${1050 + mockOrders.length}',
      shopName: globalCart.first.shop.name,
      status: 'Waiting for Confirmation',
      date: 'Today',
      items: globalCart.map((c) => '${c.product.name} x${c.quantity}').toList(),
      total: cartTotal,
      customerName: _nameCtrl.text.trim(),
      customerPhone: _phoneCtrl.text.trim(),
      deliveryAddress: fullAddress,
      paymentMethod: _paymentMethod,
    );

    mockOrders.insert(0, newOrder);
    pendingOrders.insert(0, newOrder);
    globalCart.clear();

    // Show confirmation screen, then go back to Orders tab
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderConfirmationScreen(
          order: newOrder,
          onGoToOrders: () {
            // Pop back to root (CustomerHomeScreen) and switch to Orders tab
            Navigator.of(context).popUntil((route) => route.isFirst);
            widget.onOrderPlaced?.call();
          },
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
        title: Text('Checkout', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Order Summary Card
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.receipt_long, color: Color(0xFF2E7D32), size: 18),
                SizedBox(width: 8),
                Text('Order Summary',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ]),
              SizedBox(height: 10),
              ...globalCart.map((item) => Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              '${item.product.emoji} ${item.product.name} ×${item.quantity}',
                              style: TextStyle(fontSize: 13)),
                          Text(
                              '₹${(item.product.price * item.quantity).toStringAsFixed(0)}',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600)),
                        ]),
                  )),
              Divider(),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Delivery',
                    style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text('FREE 🎉',
                    style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ]),
              SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Total',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text('₹${cartTotal.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2E7D32))),
              ]),
            ]),
          ),

          SizedBox(height: 20),

          Text('📍 Delivery Details',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 12),

          _CheckoutLabel('Full Name *'),
          _CheckoutField(
              controller: _nameCtrl,
              hint: 'உங்கள் பெயர் / Your name',
              icon: Icons.person_outline),
          SizedBox(height: 12),

          _CheckoutLabel('Phone Number *'),
          _CheckoutField(
              controller: _phoneCtrl,
              hint: '10-digit mobile number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              maxLength: 10),
          SizedBox(height: 12),

          _CheckoutLabel('Delivery Address *'),
          _CheckoutField(
              controller: _addressCtrl,
              hint: 'House No, Street, Area...',
              icon: Icons.home_outlined,
              maxLines: 2),
          SizedBox(height: 12),

          _CheckoutLabel('Landmark (Optional)'),
          _CheckoutField(
              controller: _landmarkCtrl,
              hint: 'Near temple, school, etc.',
              icon: Icons.location_on_outlined),
          SizedBox(height: 12),

          _CheckoutLabel('Pincode *'),
          _CheckoutField(
              controller: _pincodeCtrl,
              hint: '600071',
              icon: Icons.pin_outlined,
              keyboardType: TextInputType.number,
              maxLength: 6),

          SizedBox(height: 20),

          Text('💳 Payment Method',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 12),

          ..._paymentOptions.map((option) => GestureDetector(
                onTap: () => setState(() => _paymentMethod = option),
                child: Container(
                  margin: EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _paymentMethod == option
                          ? Color(0xFF2E7D32)
                          : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04), blurRadius: 6)
                    ],
                  ),
                  child: Row(children: [
                    Text(
                      option == 'Cash on Delivery'
                          ? '💵'
                          : option == 'UPI'
                              ? '📱'
                              : '🏦',
                      style: TextStyle(fontSize: 20),
                    ),
                    SizedBox(width: 12),
                    Text(option,
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    Spacer(),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _paymentMethod == option
                              ? Color(0xFF2E7D32)
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: _paymentMethod == option
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            )
                          : null,
                    ),
                  ]),
                ),
              )),

          SizedBox(height: 24),

          GestureDetector(
            onTap: _confirmOrder,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                  child: Text('Place Order 🎉',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700))),
            ),
          ),
          SizedBox(height: 30),
        ]),
      ),
    );
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────
class _CheckoutLabel extends StatelessWidget {
  final String text;
  _CheckoutLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87)),
      );
}

class _CheckoutField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;

  _CheckoutField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: maxLength,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          prefixIcon: Icon(icon, color: Color(0xFF2E7D32), size: 20),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          counterText: '',
        ),
      ),
    );
  }
}

// ─── Order Confirmation Screen ────────────────────────────────────────────────
class OrderConfirmationScreen extends StatelessWidget {
  final MockOrder order;
  final VoidCallback? onGoToOrders;
  OrderConfirmationScreen({required this.order, this.onGoToOrders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(children: [
            SizedBox(height: 20),
            Text('🎉', style: TextStyle(fontSize: 80)),
            SizedBox(height: 16),
            Text('Order Placed!',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2E7D32))),
            SizedBox(height: 8),
            Text('Waiting for shop owner to confirm',
                style: TextStyle(fontSize: 14, color: Colors.grey)),
            SizedBox(height: 24),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(children: [
                Icon(Icons.access_time, color: Colors.orange),
                SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Waiting for Confirmation',
                          style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w700)),
                      Text('The shop owner will confirm your order shortly',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ])),
              ]),
            ),
            SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05), blurRadius: 8)
                ],
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Order ID',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 13)),
                          Text(order.id,
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                        ]),
                    SizedBox(height: 8),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Shop',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 13)),
                          Text(order.shopName,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                        ]),
                    SizedBox(height: 8),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 13)),
                          Text('₹${order.total.toStringAsFixed(0)}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: Color(0xFF2E7D32))),
                        ]),
                    SizedBox(height: 8),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Delivery',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 13)),
                          Text('FREE 🎉',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: Colors.green)),
                        ]),
                    Divider(height: 20),
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.location_on,
                              size: 16, color: Color(0xFF2E7D32)),
                          SizedBox(width: 6),
                          Expanded(
                              child: Text(order.deliveryAddress,
                                  style: TextStyle(fontSize: 13))),
                        ]),
                    SizedBox(height: 6),
                    Row(children: [
                      Icon(Icons.phone, size: 16, color: Color(0xFF2E7D32)),
                      SizedBox(width: 6),
                      Text(order.customerPhone, style: TextStyle(fontSize: 13)),
                    ]),
                    SizedBox(height: 6),
                    Row(children: [
                      Icon(Icons.payment, size: 16, color: Color(0xFF2E7D32)),
                      SizedBox(width: 6),
                      Text(order.paymentMethod, style: TextStyle(fontSize: 13)),
                    ]),
                  ]),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF2E7D32).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                Text('🏍️', style: TextStyle(fontSize: 24)),
                SizedBox(width: 10),
                Text(
                    'Estimated delivery: 30–45 minutes\nafter owner confirmation',
                    style: TextStyle(fontSize: 13, color: Colors.black87)),
              ]),
            ),
            SizedBox(height: 32),
            GestureDetector(
              onTap: onGoToOrders,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  color: Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Track My Order',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// Keep old OrderSuccessScreen for compatibility
class OrderSuccessScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('🎉', style: TextStyle(fontSize: 80)),
          SizedBox(height: 16),
          Text('Order Placed!',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2E7D32))),
          SizedBox(height: 40),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              decoration: BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('Track Order',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }
}
