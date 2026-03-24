// lib/screens/customer/home_screen.dart
// NammaKadai — Zepto-style complete home screen
// Uses CartItem(product, shop, quantity) as defined in mock_data.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/mock_data.dart';
import 'shop_detail_screen.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'nearby_screen.dart';
import 'profile_screen.dart';
import '../ai/voice_order_screen.dart';

// ════════════════════════════════════════════════════════════════════════════════
//  APP COLORS
// ════════════════════════════════════════════════════════════════════════════════
class NKColors {
  static const primary = Color(0xFF2E7D32);
  static const bg = Color(0xFFF4F6F4);
}

// ════════════════════════════════════════════════════════════════════════════════
//  ROOT — 6-tab shell (Home | Nearby | AI BOT | Cart | Orders | Profile)
// ════════════════════════════════════════════════════════════════════════════════
class CustomerHomeScreen extends StatefulWidget {
  final int initialTab;
  const CustomerHomeScreen({this.initialTab = 0});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeTab(
        onCartChanged: () => setState(() {}),
        onGoToCart: () => setState(() => _tab = 3),
      ),
      NearbyScreen(),
      VoiceOrderScreen(),
      CartScreen(
        onOrderPlaced: () => setState(() => _tab = 4),
      ),
      CustomerOrdersScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: NKColors.bg,
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: _NKBottomBar(
        current: _tab,
        onTap: (i) {
          HapticFeedback.selectionClick();
          setState(() => _tab = i);
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
//  BOTTOM NAV BAR  —  6 tabs
// ════════════════════════════════════════════════════════════════════════════════
class _NKBottomBar extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const _NKBottomBar({required this.current, required this.onTap});

  static const _items = [
    _BNItem(
        icon: Icons.home_outlined, active: Icons.home_rounded, label: 'Home'),
    _BNItem(
        icon: Icons.location_on_outlined,
        active: Icons.location_on_rounded,
        label: 'Nearby'),
    _BNItem(
        icon: Icons.smart_toy_outlined,
        active: Icons.smart_toy_rounded,
        label: 'AI BOT'),
    _BNItem(
        icon: Icons.shopping_cart_outlined,
        active: Icons.shopping_cart_rounded,
        label: 'Cart'),
    _BNItem(
        icon: Icons.receipt_long_outlined,
        active: Icons.receipt_long_rounded,
        label: 'Orders'),
    _BNItem(
        icon: Icons.person_outline,
        active: Icons.person_rounded,
        label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 64 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: Row(
        children: List.generate(_items.length, (i) {
          final sel = current == i;
          final isAiBot = i == 2;
          final isCart = i == 3;
          final cartCount = globalCart.length;

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(clipBehavior: Clip.none, children: [
                      AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                            horizontal: isAiBot ? 12 : 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: isAiBot
                              ? (sel
                                  ? NKColors.primary
                                  : NKColors.primary.withOpacity(0.12))
                              : (sel
                                  ? NKColors.primary.withOpacity(0.1)
                                  : Colors.transparent),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          sel ? _items[i].active : _items[i].icon,
                          size: 22,
                          color: isAiBot
                              ? (sel ? Colors.white : NKColors.primary)
                              : (sel ? NKColors.primary : Color(0xFFAAAAAA)),
                        ),
                      ),
                      // Cart badge
                      if (isCart && cartCount > 0)
                        Positioned(
                          top: -4,
                          right: -2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                                color: Colors.red, shape: BoxShape.circle),
                            child: Center(
                              child: Text('$cartCount',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ),
                    ]),
                    SizedBox(height: 2),
                    Text(_items[i].label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          color: isAiBot
                              ? NKColors.primary
                              : (sel ? NKColors.primary : Color(0xFFAAAAAA)),
                        )),
                  ]),
            ),
          );
        }),
      ),
    );
  }
}

class _BNItem {
  final IconData icon, active;
  final String label;
  const _BNItem(
      {required this.icon, required this.active, required this.label});
}

// ════════════════════════════════════════════════════════════════════════════════
//  HOME TAB
// ════════════════════════════════════════════════════════════════════════════════
class _HomeTab extends StatefulWidget {
  final VoidCallback onCartChanged;
  final VoidCallback onGoToCart;
  const _HomeTab({required this.onCartChanged, required this.onGoToCart});
  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  String _search = '';
  final _bannerCtrl = PageController(viewportFraction: 0.92);
  int _bannerPage = 0;

  static const _banners = [
    _Banner(
        title: 'Fresh Veggies Daily',
        sub: 'Tomato · Onion · Potato — farm fresh',
        badge: '🌿 Fresh Pick',
        emoji: '🥦',
        grad: [Color(0xFF11998E), Color(0xFF38EF7D)],
        shopId: 's1'),
    _Banner(
        title: 'Dairy Combo Deal',
        sub: 'Milk + Curd + Butter — Save ₹15',
        badge: '🥛 Save ₹15',
        emoji: '🥛',
        grad: [Color(0xFF4776E6), Color(0xFF8E54E9)],
        shopId: 's2'),
    _Banner(
        title: '5 kg Rice @ ₹280',
        sub: 'Premium Ponni Rice — Limited stock',
        badge: '⚡ Limited',
        emoji: '🍚',
        grad: [Color(0xFFcb2d3e), Color(0xFFef473a)],
        shopId: 's1'),
    _Banner(
        title: 'Pantry Essentials',
        sub: 'Oil · Sugar · Salt · Tea — best price',
        badge: '🏷️ Best Price',
        emoji: '🫙',
        grad: [Color(0xFFf7971e), Color(0xFFffd200)],
        shopId: 's3'),
  ];

  static const _cats = [
    _Cat('Fruits', '🍎', Color(0xFFFF6B6B), Color(0xFFFFEBEB)),
    _Cat('Vegetables', '🥦', Color(0xFF2ECC71), Color(0xFFE8F8F0)),
    _Cat('Dairy', '🥛', Color(0xFF3498DB), Color(0xFFE8F4FD)),
    _Cat('Grains', '🌾', Color(0xFFF39C12), Color(0xFFFEF5E7)),
    _Cat('Pantry', '🫙', Color(0xFF9B59B6), Color(0xFFF5EEF8)),
    _Cat('Snacks', '🍪', Color(0xFFE67E22), Color(0xFFFDF2E9)),
    _Cat('Drinks', '🍵', Color(0xFF1ABC9C), Color(0xFFE8F8F5)),
    _Cat('Bakery', '🍞', Color(0xFFE74C3C), Color(0xFFFDEDEC)),
    _Cat('Home Needs', '🧹', Color(0xFF546E7A), Color(0xFFECEFF1)),
    _Cat('Personal', '🧴', Color(0xFFEC407A), Color(0xFFFCE4EC)),
  ];

  @override
  void dispose() {
    _bannerCtrl.dispose();
    super.dispose();
  }

  void _openShop(String shopId) {
    final shop = mockShops.firstWhere((s) => s.id == shopId,
        orElse: () => mockShops.first);
    if (!shop.isOpen) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${shop.name} is currently closed 😔'),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ));
      return;
    }
    Navigator.push(context,
            MaterialPageRoute(builder: (_) => ShopDetailScreen(shop: shop)))
        .then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NKColors.bg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // ── APP BAR ───────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _NKAppBar(onCartTap: widget.onGoToCart),
            ),

            // ── SEARCH BAR ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: NKColors.primary,
                padding: EdgeInsets.fromLTRB(14, 0, 14, 14),
                child:
                    _SearchBox(onChanged: (v) => setState(() => _search = v)),
              ),
            ),

            // ═════════ SEARCH RESULTS ═════════
            if (_search.isNotEmpty) ..._searchResults(),

            // ═════════ HOME CONTENT ═════════
            if (_search.isEmpty) ...[
              SliverToBoxAdapter(child: SizedBox(height: 16)),

              // ── BANNERS ───────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Column(children: [
                  SizedBox(
                    height: 148,
                    child: PageView.builder(
                      controller: _bannerCtrl,
                      itemCount: _banners.length,
                      onPageChanged: (i) => setState(() => _bannerPage = i),
                      itemBuilder: (_, i) => _BannerCard(
                        banner: _banners[i],
                        isFirst: i == 0,
                        onTap: () => _openShop(_banners[i].shopId),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_banners.length, (i) {
                      final sel = _bannerPage == i;
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 250),
                        margin: EdgeInsets.only(right: 5),
                        width: sel ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: sel ? NKColors.primary : Color(0xFFDDDDDD),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 20),
                ]),
              ),

              // ── CATEGORIES HEADER ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text('Shop by Category',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87)),
                ),
              ),

              // ── CATEGORIES GRID ───────────────────────────────────────────
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.82,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final cat = _cats[i];
                      final count = mockShops.fold<int>(
                          0,
                          (s, sh) =>
                              s +
                              sh.products
                                  .where((p) => p.category == cat.name)
                                  .length);
                      return _CatCard(
                        cat: cat,
                        count: count,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  CategoryItemsScreen(category: cat)),
                        ).then((_) => setState(() {})),
                      );
                    },
                    childCount: _cats.length,
                  ),
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 22)),

              // ── NEARBY SHOPS ─────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Text('Nearby Shops',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87)),
                ),
              ),

              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _ShopCard(
                    shop: mockShops[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ShopDetailScreen(shop: mockShops[i])),
                    ).then((_) => setState(() {})),
                  ),
                  childCount: mockShops.length,
                ),
              ),

              SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          ],
        ),
      ),
    );
  }

  // ── Search results ─────────────────────────────────────────────────────────
  List<Widget> _searchResults() {
    final q = _search.toLowerCase();
    final results = <_ShopProduct>[];
    for (final shop in mockShops) {
      for (final p in shop.products) {
        if (p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q)) {
          results.add(_ShopProduct(shop: shop, product: p));
        }
      }
    }

    if (results.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(60),
            child: Column(children: [
              SizedBox(height: 20),
              Text('🔍', style: TextStyle(fontSize: 52)),
              SizedBox(height: 14),
              Text('No results for "$_search"',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center),
              SizedBox(height: 6),
              Text('Try searching something else',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            ]),
          ),
        ),
      ];
    }

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Text('${results.length} results for "$_search"',
              style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500)),
        ),
      ),
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => _ProductSearchCard(
            shop: results[i].shop,
            product: results[i].product,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ShopDetailScreen(shop: results[i].shop)),
            ).then((_) => setState(() {})),
          ),
          childCount: results.length,
        ),
      ),
      SliverToBoxAdapter(child: SizedBox(height: 30)),
    ];
  }
}

// ════════════════════════════════════════════════════════════════════════════════
//  CATEGORY ITEMS SCREEN
// ════════════════════════════════════════════════════════════════════════════════
class CategoryItemsScreen extends StatefulWidget {
  final _Cat category;
  const CategoryItemsScreen({required this.category});
  @override
  State<CategoryItemsScreen> createState() => _CategoryItemsScreenState();
}

class _CategoryItemsScreenState extends State<CategoryItemsScreen> {
  String _shopFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final cat = widget.category;

    final allItems = <_ShopProduct>[];
    for (final shop in mockShops) {
      for (final p in shop.products) {
        if (p.category == cat.name)
          allItems.add(_ShopProduct(shop: shop, product: p));
      }
    }

    final shopNames = <String>[
      'All',
      ...{for (final i in allItems) i.shop.name}
    ];
    final filtered = _shopFilter == 'All'
        ? allItems
        : allItems.where((i) => i.shop.name == _shopFilter).toList();

    return Scaffold(
      backgroundColor: NKColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Container(
            color: cat.accent,
            padding: EdgeInsets.fromLTRB(4, 10, 16, 16),
            child: Row(children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 20, color: cat.color),
                onPressed: () => Navigator.pop(context),
              ),
              Text(cat.emoji, style: TextStyle(fontSize: 30)),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat.name,
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87)),
                      Text(
                          '${allItems.length} items · ${shopNames.length - 1} shops',
                          style:
                              TextStyle(fontSize: 12, color: Colors.black45)),
                    ]),
              ),
            ]),
          ),
          if (shopNames.length > 2)
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: SizedBox(
                height: 32,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: shopNames.length,
                  itemBuilder: (_, i) {
                    final sel = _shopFilter == shopNames[i];
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _shopFilter = shopNames[i]);
                      },
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 180),
                        margin: EdgeInsets.only(right: 8),
                        padding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? cat.color : Color(0xFFF0F0F0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(shopNames[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: sel ? Colors.white : Colors.black54,
                            )),
                      ),
                    );
                  },
                ),
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(cat.emoji, style: TextStyle(fontSize: 56)),
                        SizedBox(height: 14),
                        Text('No items available',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.black54)),
                        SizedBox(height: 6),
                        Text('Check back later!',
                            style: TextStyle(
                                color: Colors.grey.shade400, fontSize: 13)),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(14, 14, 14, 30),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _ZeptoProductCard(
                      item: filtered[i],
                      accentColor: cat.color,
                      accentBg: cat.accent,
                      onShopTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                ShopDetailScreen(shop: filtered[i].shop)),
                      ).then((_) => setState(() {})),
                      onChanged: () => setState(() {}),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}

// ─── Zepto-style Product Card (grid) ──────────────────────────────────────────
class _ZeptoProductCard extends StatefulWidget {
  final _ShopProduct item;
  final Color accentColor;
  final Color accentBg;
  final VoidCallback onShopTap;
  final VoidCallback onChanged;
  const _ZeptoProductCard({
    required this.item,
    required this.accentColor,
    required this.accentBg,
    required this.onShopTap,
    required this.onChanged,
  });
  @override
  State<_ZeptoProductCard> createState() => _ZeptoProductCardState();
}

class _ZeptoProductCardState extends State<_ZeptoProductCard> {
  int get _qty {
    final p = widget.item.product;
    final shop = widget.item.shop;
    try {
      final c = globalCart
          .firstWhere((c) => c.product.id == p.id && c.shop.id == shop.id);
      return c.quantity;
    } catch (_) {
      return 0;
    }
  }

  void _add() {
    final p = widget.item.product;
    final shop = widget.item.shop;
    setState(() {
      final idx = globalCart
          .indexWhere((c) => c.product.id == p.id && c.shop.id == shop.id);
      if (idx >= 0) {
        final old = globalCart[idx];
        globalCart[idx] = CartItem(
            product: old.product, shop: old.shop, quantity: old.quantity + 1);
      } else {
        globalCart.add(CartItem(product: p, shop: shop, quantity: 1));
      }
    });
    widget.onChanged();
  }

  void _remove() {
    final p = widget.item.product;
    final shop = widget.item.shop;
    setState(() {
      final idx = globalCart
          .indexWhere((c) => c.product.id == p.id && c.shop.id == shop.id);
      if (idx >= 0) {
        final old = globalCart[idx];
        if (old.quantity <= 1) {
          globalCart.removeAt(idx);
        } else {
          globalCart[idx] = CartItem(
              product: old.product, shop: old.shop, quantity: old.quantity - 1);
        }
      }
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.item.product;
    final shop = widget.item.shop;
    final qty = _qty;

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 110,
            decoration: BoxDecoration(
              color: widget.accentBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(_emojiFor(p.category),
                      style: TextStyle(fontSize: 56)),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: shop.isOpen
                          ? Colors.green.shade600
                          : Colors.red.shade400,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(shop.isOpen ? 'In Stock' : 'Closed',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                SizedBox(height: 2),
                Text(p.unit,
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                SizedBox(height: 4),
                GestureDetector(
                  onTap: widget.onShopTap,
                  child: Row(children: [
                    Icon(Icons.storefront_outlined,
                        size: 11, color: NKColors.primary),
                    SizedBox(width: 3),
                    Expanded(
                      child: Text(shop.name,
                          style: TextStyle(
                              fontSize: 10,
                              color: NKColors.primary,
                              fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                ),
              ],
            ),
          ),
          Spacer(),
          Padding(
            padding: EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('₹${p.price.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87)),
                _GridQtyStepper(
                  qty: qty,
                  color: widget.accentColor,
                  enabled: shop.isOpen,
                  onAdd: _add,
                  onRemove: _remove,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Grid Qty Stepper ─────────────────────────────────────────────────────────
class _GridQtyStepper extends StatelessWidget {
  final int qty;
  final Color color;
  final bool enabled;
  final VoidCallback onAdd, onRemove;
  const _GridQtyStepper({
    required this.qty,
    required this.color,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8)),
        child: Text('Closed',
            style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade400,
                fontWeight: FontWeight.w600)),
      );
    }
    if (qty == 0) {
      return GestureDetector(
        onTap: onAdd,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(8)),
          child: Text('ADD',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12)),
        ),
      );
    }
    return Container(
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        GestureDetector(
            onTap: onRemove,
            child: SizedBox(
                width: 28,
                height: 32,
                child: Icon(Icons.remove, color: Colors.white, size: 14))),
        Text('$qty',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13)),
        GestureDetector(
            onTap: onAdd,
            child: SizedBox(
                width: 28,
                height: 32,
                child: Icon(Icons.add, color: Colors.white, size: 14))),
      ]),
    );
  }
}

// ─── Old list-style Item Card (kept for compatibility) ────────────────────────
class _ItemCard extends StatefulWidget {
  final _ShopProduct item;
  final Color accentColor;
  final VoidCallback onShopTap;
  final VoidCallback onChanged;
  const _ItemCard({
    required this.item,
    required this.accentColor,
    required this.onShopTap,
    required this.onChanged,
  });
  @override
  State<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<_ItemCard> {
  int get _qty {
    final p = widget.item.product;
    final shop = widget.item.shop;
    try {
      final c = globalCart.firstWhere(
        (c) => c.product.id == p.id && c.shop.id == shop.id,
      );
      return c.quantity;
    } catch (_) {
      return 0;
    }
  }

  void _add() {
    final p = widget.item.product;
    final shop = widget.item.shop;
    setState(() {
      final idx = globalCart
          .indexWhere((c) => c.product.id == p.id && c.shop.id == shop.id);
      if (idx >= 0) {
        final old = globalCart[idx];
        globalCart[idx] = CartItem(
            product: old.product, shop: old.shop, quantity: old.quantity + 1);
      } else {
        globalCart.add(CartItem(product: p, shop: shop, quantity: 1));
      }
    });
    widget.onChanged();
  }

  void _remove() {
    final p = widget.item.product;
    final shop = widget.item.shop;
    setState(() {
      final idx = globalCart
          .indexWhere((c) => c.product.id == p.id && c.shop.id == shop.id);
      if (idx >= 0) {
        final old = globalCart[idx];
        if (old.quantity <= 1) {
          globalCart.removeAt(idx);
        } else {
          globalCart[idx] = CartItem(
              product: old.product, shop: old.shop, quantity: old.quantity - 1);
        }
      }
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.item.product;
    final shop = widget.item.shop;
    final qty = _qty;

    return Container(
      margin: EdgeInsets.only(bottom: 10),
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
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: widget.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
                child: Text(_emojiFor(p.category),
                    style: TextStyle(fontSize: 32))),
          ),
          SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87)),
              SizedBox(height: 2),
              GestureDetector(
                onTap: widget.onShopTap,
                child: Text('📍 ${shop.name}',
                    style: TextStyle(
                        fontSize: 11,
                        color: NKColors.primary,
                        fontWeight: FontWeight.w500)),
              ),
              SizedBox(height: 5),
              Row(children: [
                Text('₹${p.price.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87)),
                SizedBox(width: 5),
                Text('/ ${p.unit}',
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color:
                        shop.isOpen ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(shop.isOpen ? '● In Stock' : '✕ Closed',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: shop.isOpen
                            ? Colors.green.shade700
                            : Colors.red.shade400,
                      )),
                ),
              ]),
            ]),
          ),
          SizedBox(width: 8),
          _QtyStepper(
            qty: qty,
            color: widget.accentColor,
            enabled: shop.isOpen,
            onAdd: _add,
            onRemove: _remove,
          ),
        ]),
      ),
    );
  }
}

// ─── Qty Stepper (list style) ─────────────────────────────────────────────────
class _QtyStepper extends StatelessWidget {
  final int qty;
  final Color color;
  final bool enabled;
  final VoidCallback onAdd, onRemove;
  const _QtyStepper({
    required this.qty,
    required this.color,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10)),
        child: Text('Closed',
            style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade400,
                fontWeight: FontWeight.w600)),
      );
    }
    if (qty == 0) {
      return GestureDetector(
        onTap: onAdd,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 9),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(10)),
          child: Text('ADD',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13)),
        ),
      );
    }
    return Container(
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        GestureDetector(
            onTap: onRemove,
            child: SizedBox(
                width: 34,
                height: 38,
                child: Icon(Icons.remove, color: Colors.white, size: 16))),
        Text('$qty',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15)),
        GestureDetector(
            onTap: onAdd,
            child: SizedBox(
                width: 34,
                height: 38,
                child: Icon(Icons.add, color: Colors.white, size: 16))),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
//  SHARED WIDGETS
// ════════════════════════════════════════════════════════════════════════════════

class _NKAppBar extends StatelessWidget {
  final VoidCallback onCartTap;
  const _NKAppBar({required this.onCartTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: NKColors.primary,
      padding: EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text('🛒', style: TextStyle(fontSize: 22))),
        ),
        SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('NammaKadai',
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.2)),
            Row(children: [
              Icon(Icons.location_on, size: 11, color: Colors.white60),
              SizedBox(width: 2),
              Text('Avadi, Tamil Nadu',
                  style: TextStyle(fontSize: 11, color: Colors.white60)),
            ]),
          ]),
        ),
        GestureDetector(
          onTap: onCartTap,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(13)),
              child: Icon(Icons.shopping_cart_outlined,
                  color: Colors.white, size: 22),
            ),
            if (globalCart.isNotEmpty)
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  width: 19,
                  height: 19,
                  decoration:
                      BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Center(
                    child: Text('${globalCart.length}',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _SearchBox({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: TextField(
        onChanged: onChanged,
        style: TextStyle(fontSize: 14, color: Colors.black87),
        decoration: InputDecoration(
          hintText: 'Search products, shops...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          prefixIcon:
              Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final _Banner banner;
  final bool isFirst;
  final VoidCallback onTap;
  const _BannerCard(
      {required this.banner, required this.isFirst, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(left: isFirst ? 16 : 8, right: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: banner.grad,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: banner.grad.last.withOpacity(0.3),
                blurRadius: 14,
                offset: Offset(0, 5))
          ],
        ),
        child: Stack(children: [
          Positioned(
              right: -20,
              top: -20,
              child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1)))),
          Positioned(
              right: 12,
              bottom: 8,
              child: Text(banner.emoji, style: TextStyle(fontSize: 56))),
          Padding(
            padding: EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(banner.badge,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
              SizedBox(height: 8),
              Text(banner.title,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.1)),
              SizedBox(height: 4),
              Text(banner.sub,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.85), fontSize: 11.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: Text('Order Now',
                    style: TextStyle(
                        color: banner.grad.first,
                        fontSize: 12,
                        fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _CatCard extends StatelessWidget {
  final _Cat cat;
  final int count;
  final VoidCallback onTap;
  const _CatCard({required this.cat, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: Offset(0, 2))
          ],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 50,
            height: 50,
            decoration:
                BoxDecoration(color: cat.accent, shape: BoxShape.circle),
            child:
                Center(child: Text(cat.emoji, style: TextStyle(fontSize: 24))),
          ),
          SizedBox(height: 7),
          Text(cat.name,
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          SizedBox(height: 2),
          Text('$count items',
              style: TextStyle(fontSize: 9.5, color: Colors.grey.shade400),
              textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  final MockShop shop;
  final VoidCallback onTap;
  const _ShopCard({required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: shop.isOpen ? onTap : null,
      child: Container(
        margin: EdgeInsets.fromLTRB(14, 0, 14, 10),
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
                  child: Text(shop.emoji, style: TextStyle(fontSize: 30))),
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
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                            fontSize: 12, color: Colors.grey.shade500)),
                    SizedBox(height: 6),
                    Row(children: [
                      Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                      SizedBox(width: 3),
                      Text('${shop.rating}',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                      SizedBox(width: 10),
                      Icon(Icons.near_me_outlined,
                          size: 13, color: Colors.grey.shade400),
                      SizedBox(width: 3),
                      Text('${shop.distanceKm} km',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500)),
                      SizedBox(width: 10),
                      Icon(Icons.inventory_2_outlined,
                          size: 13, color: Colors.grey.shade400),
                      SizedBox(width: 3),
                      Text('${shop.products.length} items',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500)),
                    ]),
                  ]),
            ),
            Icon(Icons.chevron_right_rounded,
                color: Colors.grey.shade300, size: 22),
          ]),
        ),
      ),
    );
  }
}

class _ProductSearchCard extends StatelessWidget {
  final MockShop shop;
  final MockProduct product;
  final VoidCallback onTap;
  const _ProductSearchCard(
      {required this.shop, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: EdgeInsets.all(14),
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
        child: Row(children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
                color: NKColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12)),
            child: Center(
                child: Text(_emojiFor(product.category),
                    style: TextStyle(fontSize: 24))),
          ),
          SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              Text('${shop.name} · ${product.category}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
            ]),
          ),
          Text('₹${product.price.toStringAsFixed(0)}',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: NKColors.primary)),
          SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded,
              color: Colors.grey.shade300, size: 20),
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
//  DATA MODELS
// ════════════════════════════════════════════════════════════════════════════════
class _Cat {
  final String name, emoji;
  final Color color, accent;
  const _Cat(this.name, this.emoji, this.color, this.accent);
}

class _Banner {
  final String title, sub, badge, emoji, shopId;
  final List<Color> grad;
  const _Banner({
    required this.title,
    required this.sub,
    required this.badge,
    required this.emoji,
    required this.grad,
    required this.shopId,
  });
}

class _ShopProduct {
  final MockShop shop;
  final MockProduct product;
  const _ShopProduct({required this.shop, required this.product});
}

String _emojiFor(String cat) {
  switch (cat) {
    case 'Fruits':
      return '🍎';
    case 'Vegetables':
      return '🥦';
    case 'Dairy':
      return '🥛';
    case 'Grains':
      return '🌾';
    case 'Pantry':
      return '🫙';
    case 'Snacks':
      return '🍪';
    case 'Drinks':
      return '🍵';
    case 'Bakery':
      return '🍞';
    case 'Home Needs':
      return '🧹';
    case 'Personal':
      return '🧴';
    default:
      return '📦';
  }
}
