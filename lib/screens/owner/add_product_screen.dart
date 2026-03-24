// lib/screens/owner/add_product_screen.dart
import 'package:flutter/material.dart';
import '../../data/mock_data.dart';

class AddProductScreen extends StatefulWidget {
  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  String _selectedCategory = 'Vegetables';
  String _selectedEmoji = '🥦';

  final List<String> _categories = [
    'Vegetables',
    'Fruits',
    'Dairy',
    'Grains',
    'Pantry',
    'Snacks',
    'Drinks',
    'Bakery'
  ];

  final Map<String, String> _emojiMap = {
    'Vegetables': '🥦',
    'Fruits': '🍎',
    'Dairy': '🥛',
    'Grains': '🍚',
    'Pantry': '🫙',
    'Snacks': '🍪',
    'Drinks': '🧃',
    'Bakery': '🍞',
  };

  void _save() {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please fill name and price!'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final newProduct = MockProduct(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      category: _selectedCategory,
      unit: _unitCtrl.text.isEmpty ? '1 unit' : _unitCtrl.text.trim(),
      emoji: _selectedEmoji,
      price: double.tryParse(_priceCtrl.text) ?? 0,
      stock: int.tryParse(_stockCtrl.text) ?? 10,
    );

    ownerShop.products.add(newProduct);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('✅ ${newProduct.name} added successfully!'),
      backgroundColor: Color(0xFF2E7D32),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: Text('Add New Product',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Emoji picker
          Center(
            child: Column(children: [
              Text(_selectedEmoji, style: TextStyle(fontSize: 64)),
              SizedBox(height: 8),
              Text('Category Emoji',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
          ),
          SizedBox(height: 20),

          _Label('Product Name *'),
          _Field(controller: _nameCtrl, hint: 'e.g. Tomato'),
          SizedBox(height: 14),

          _Label('Category'),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCategory,
                isExpanded: true,
                onChanged: (val) {
                  setState(() {
                    _selectedCategory = val!;
                    _selectedEmoji = _emojiMap[val] ?? '📦';
                  });
                },
                items: _categories
                    .map((c) => DropdownMenuItem(
                        value: c, child: Text('${_emojiMap[c]} $c')))
                    .toList(),
              ),
            ),
          ),
          SizedBox(height: 14),

          _Label('Price (₹) *'),
          _Field(
              controller: _priceCtrl,
              hint: 'e.g. 40',
              keyboardType: TextInputType.number),
          SizedBox(height: 14),

          _Label('Unit'),
          _Field(controller: _unitCtrl, hint: 'e.g. 1kg, 500g, 1 dozen'),
          SizedBox(height: 14),

          _Label('Stock Quantity'),
          _Field(
              controller: _stockCtrl,
              hint: 'e.g. 20',
              keyboardType: TextInputType.number),
          SizedBox(height: 32),

          GestureDetector(
            onTap: _save,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                  child: Text('Save Product ✅',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700))),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  _Label(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87)),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  _Field(
      {required this.controller,
      required this.hint,
      this.keyboardType = TextInputType.text});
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
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
