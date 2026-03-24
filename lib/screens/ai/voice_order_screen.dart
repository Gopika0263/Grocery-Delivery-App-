// lib/screens/ai/voice_order_screen.dart
import 'package:flutter/material.dart';
import '../../data/mock_data.dart';

class VoiceOrderScreen extends StatefulWidget {
  @override
  State<VoiceOrderScreen> createState() => _VoiceOrderScreenState();
}

class _VoiceOrderScreenState extends State<VoiceOrderScreen>
    with SingleTickerProviderStateMixin {
  bool _isListening = false;
  String _spokenText = '';
  List<MockProduct> _suggestedProducts = [];
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  final TextEditingController _textCtrl = TextEditingController();

  // Simulated AI suggestions based on keywords
  final Map<String, List<String>> _aiMap = {
    'tomato': ['p1'],
    'onion': ['p2'],
    'potato': ['p3'],
    'milk': ['p7'],
    'curd': ['p8'],
    'rice': ['p5'],
    'dal': ['p6'],
    'oil': ['p12'],
    'bread': ['p11'],
    'butter': ['p9'],
    'sugar': ['p13'],
    'tea': ['p15'],
    'vegetables': ['p1', 'p2', 'p3', 'p4'],
    'dairy': ['p7', 'p8', 'p9'],
    'breakfast': ['p7', 'p11', 'p9'],
    'cooking': ['p1', 'p2', 'p12', 'p13', 'p14'],
  };

  @override
  void initState() {
    super.initState();
    _pulseCtrl =
        AnimationController(vsync: this, duration: Duration(milliseconds: 800));
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.2)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  void _toggleListening() {
    setState(() => _isListening = !_isListening);
    if (_isListening) {
      _pulseCtrl.repeat(reverse: true);
      debugPrint('Mic clicked — AI Listening...');
    } else {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }
  }

  void _processText(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _spokenText = text;
      _isListening = false;
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    });

    final lower = text.toLowerCase();
    final Set<String> foundIds = {};
    _aiMap.forEach((keyword, ids) {
      if (lower.contains(keyword)) foundIds.addAll(ids);
    });

    final List<MockProduct> results = [];
    for (final shop in mockShops) {
      for (final p in shop.products) {
        if (foundIds.contains(p.id)) results.add(p);
      }
    }

    setState(() => _suggestedProducts = results);
  }

  void _addSuggestedToCart(MockProduct product) {
    // Find which shop has this product
    MockShop? foundShop;
    for (final shop in mockShops) {
      if (shop.products.any((p) => p.id == product.id)) {
        foundShop = shop;
        break;
      }
    }
    if (foundShop != null) {
      addToCart(product, foundShop);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${product.emoji} ${product.name} added to cart!'),
        backgroundColor: Color(0xFF2E7D32),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF6FAF6),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(children: [
          Icon(Icons.smart_toy, size: 22),
          SizedBox(width: 8),
          Text('AI Voice Order', style: TextStyle(fontWeight: FontWeight.w700)),
        ]),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(children: [
          SizedBox(height: 20),

          // Mic area
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(children: [
              Text(
                _isListening
                    ? '🎙️ Listening...'
                    : 'Tap mic & say what you need',
                style: TextStyle(
                    color: Colors.white70, fontSize: 13, letterSpacing: 0.5),
              ),
              SizedBox(height: 24),
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (ctx, child) => Transform.scale(
                    scale: _isListening ? _pulseAnim.value : 1.0, child: child),
                child: GestureDetector(
                  onTap: _toggleListening,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening ? Colors.redAccent : Colors.white,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 20,
                            offset: Offset(0, 6))
                      ],
                    ),
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none_rounded,
                      size: 42,
                      color: _isListening ? Colors.white : Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Text(
                _isListening ? 'Tap again to stop' : 'Speak your order',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
            ]),
          ),

          SizedBox(height: 20),

          // OR type it
          Row(children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('OR TYPE',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
            Expanded(child: Divider()),
          ]),

          SizedBox(height: 12),

          // Text input
          Row(children: [
            Expanded(
              child: TextField(
                controller: _textCtrl,
                decoration: InputDecoration(
                  hintText: 'e.g. I need milk, tomato and rice',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
            SizedBox(width: 10),
            GestureDetector(
              onTap: () => _processText(_textCtrl.text),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.send_rounded, color: Colors.white, size: 22),
              ),
            ),
          ]),

          // Quick suggestions
          SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _QuickChip(
                label: '🥛 Dairy items', onTap: () => _processText('dairy')),
            _QuickChip(
                label: '🥦 Vegetables',
                onTap: () => _processText('vegetables')),
            _QuickChip(
                label: '🍳 Cooking basics',
                onTap: () => _processText('cooking')),
            _QuickChip(
                label: '🍳 Breakfast', onTap: () => _processText('breakfast')),
          ]),

          // Results
          if (_spokenText.isNotEmpty) ...[
            SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF2E7D32).withOpacity(0.3)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.record_voice_over,
                          color: Color(0xFF2E7D32), size: 18),
                      SizedBox(width: 6),
                      Text('You said:',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ]),
                    SizedBox(height: 4),
                    Text('"$_spokenText"',
                        style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 14,
                            color: Colors.black87)),
                  ]),
            ),
            SizedBox(height: 16),
            if (_suggestedProducts.isEmpty)
              Center(
                  child: Text('😕 No products found. Try different keywords.',
                      style: TextStyle(color: Colors.grey)))
            else ...[
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('AI Suggestions (${_suggestedProducts.length})',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: () {
                    for (final p in _suggestedProducts) {
                      _addSuggestedToCart(p);
                    }
                  },
                  child: Text('Add All',
                      style: TextStyle(color: Color(0xFF2E7D32))),
                ),
              ]),
              ..._suggestedProducts.map((p) => Container(
                    margin: EdgeInsets.only(bottom: 8),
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
                      Text(p.emoji, style: TextStyle(fontSize: 28)),
                      SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(p.name,
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                            Text('${p.unit} · ₹${p.price.toStringAsFixed(0)}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          ])),
                      GestureDetector(
                        onTap: () => _addSuggestedToCart(p),
                        child: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Color(0xFF2E7D32),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('Add',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ]),
                  )),
            ],
          ],
          SizedBox(height: 30),
        ]),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  _QuickChip({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Color(0xFF2E7D32).withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0xFF2E7D32).withOpacity(0.3)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Color(0xFF2E7D32),
                fontWeight: FontWeight.w500)),
      ),
    );
  }
}
