// lib/data/mock_data.dart

class MockProduct {
  final String id, name, category, unit, emoji;
  final double price;
  int stock;

  MockProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.emoji,
    required this.price,
    required this.stock,
  });
}

class MockShop {
  final String id, name, ownerName, address, emoji;
  final double rating, distanceKm;
  bool isOpen;
  final List<MockProduct> products;

  MockShop({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.address,
    required this.emoji,
    required this.rating,
    required this.distanceKm,
    required this.isOpen,
    required this.products,
  });
}

class CartItem {
  final MockProduct product;
  final MockShop shop;
  int quantity;

  CartItem({required this.product, required this.shop, this.quantity = 1});
}

class MockOrder {
  final String id, shopName, date;
  String status; // mutable so owner can update
  final List<String> items;
  final double total;

  // New customer delivery fields
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String paymentMethod;

  MockOrder({
    required this.id,
    required this.shopName,
    required this.status,
    required this.date,
    required this.items,
    required this.total,
    this.customerName = '',
    this.customerPhone = '',
    this.deliveryAddress = '',
    this.paymentMethod = 'Cash on Delivery',
  });
}

// ─── Global Cart ──────────────────────────────────────────────────────────────
List<CartItem> globalCart = [];

void addToCart(MockProduct product, MockShop shop) {
  final existing = globalCart.where((c) => c.product.id == product.id).toList();
  if (existing.isNotEmpty) {
    existing.first.quantity++;
  } else {
    globalCart.add(CartItem(product: product, shop: shop));
  }
}

void removeFromCart(String productId) {
  globalCart.removeWhere((c) => c.product.id == productId);
}

double get cartTotal =>
    globalCart.fold(0, (sum, c) => sum + c.product.price * c.quantity);

// ─── Pending Orders (waiting for owner confirmation) ──────────────────────────
List<MockOrder> pendingOrders = [];

// ─── Mock Orders ──────────────────────────────────────────────────────────────
List<MockOrder> mockOrders = [
  MockOrder(
    id: '#NK1042',
    shopName: 'Murugan Stores',
    status: 'Delivered',
    date: 'Mar 22',
    items: ['Tomato 1kg', 'Onion 500g', 'Potato 1kg'],
    total: 145,
    customerName: 'Ravi Kumar',
    customerPhone: '9876543210',
    deliveryAddress: '12, Anna Nagar, Avadi, Pincode: 600071',
    paymentMethod: 'Cash on Delivery',
  ),
  MockOrder(
    id: '#NK1038',
    shopName: 'Sri Mahal',
    status: 'On the way',
    date: 'Mar 23',
    items: ['Milk 1L', 'Curd 500g'],
    total: 100,
    customerName: 'Priya S',
    customerPhone: '9123456789',
    deliveryAddress: '45, Gandhi Road, Avadi, Pincode: 600071',
    paymentMethod: 'UPI',
  ),
  MockOrder(
    id: '#NK1035',
    shopName: 'Fresh Mart',
    status: 'Processing',
    date: 'Mar 24',
    items: ['Rice 5kg', 'Dal 1kg', 'Oil 1L'],
    total: 500,
    customerName: 'Suresh M',
    customerPhone: '9988776655',
    deliveryAddress: '8, Market Street, Avadi, Pincode: 600071',
    paymentMethod: 'Cash on Delivery',
  ),
];

// ─── Mock Shops & Products ────────────────────────────────────────────────────
final List<MockShop> mockShops = [
  MockShop(
    id: 's1',
    name: 'Murugan Stores',
    ownerName: 'Murugan',
    address: 'Anna Nagar, Avadi',
    emoji: '🛒',
    rating: 4.5,
    distanceKm: 0.3,
    isOpen: true,
    products: [
      MockProduct(
          id: 'p1',
          name: 'Tomato',
          category: 'Vegetables',
          unit: '1kg',
          emoji: '🍅',
          price: 40,
          stock: 20),
      MockProduct(
          id: 'p2',
          name: 'Onion',
          category: 'Vegetables',
          unit: '1kg',
          emoji: '🧅',
          price: 35,
          stock: 15),
      MockProduct(
          id: 'p3',
          name: 'Potato',
          category: 'Vegetables',
          unit: '1kg',
          emoji: '🥔',
          price: 30,
          stock: 25),
      MockProduct(
          id: 'p4',
          name: 'Carrot',
          category: 'Vegetables',
          unit: '500g',
          emoji: '🥕',
          price: 25,
          stock: 10),
      MockProduct(
          id: 'p5',
          name: 'Rice',
          category: 'Grains',
          unit: '5kg',
          emoji: '🍚',
          price: 280,
          stock: 8),
      MockProduct(
          id: 'p6',
          name: 'Dal',
          category: 'Grains',
          unit: '1kg',
          emoji: '🫘',
          price: 90,
          stock: 12),
    ],
  ),
  MockShop(
    id: 's2',
    name: 'Sri Mahal',
    ownerName: 'Selvam',
    address: 'Gandhi Road, Avadi',
    emoji: '🥦',
    rating: 4.2,
    distanceKm: 0.6,
    isOpen: true,
    products: [
      MockProduct(
          id: 'p7',
          name: 'Milk',
          category: 'Dairy',
          unit: '1L',
          emoji: '🥛',
          price: 60,
          stock: 30),
      MockProduct(
          id: 'p8',
          name: 'Curd',
          category: 'Dairy',
          unit: '500g',
          emoji: '🍶',
          price: 40,
          stock: 20),
      MockProduct(
          id: 'p9',
          name: 'Butter',
          category: 'Dairy',
          unit: '100g',
          emoji: '🧈',
          price: 55,
          stock: 10),
      MockProduct(
          id: 'p10',
          name: 'Paneer',
          category: 'Dairy',
          unit: '200g',
          emoji: '🧀',
          price: 80,
          stock: 8),
      MockProduct(
          id: 'p11',
          name: 'Bread',
          category: 'Bakery',
          unit: '1 loaf',
          emoji: '🍞',
          price: 35,
          stock: 15),
    ],
  ),
  MockShop(
    id: 's3',
    name: 'Fresh Mart',
    ownerName: 'Anbu',
    address: 'Market Street, Avadi',
    emoji: '🥕',
    rating: 4.7,
    distanceKm: 1.1,
    isOpen: true,
    products: [
      MockProduct(
          id: 'p12',
          name: 'Oil',
          category: 'Pantry',
          unit: '1L',
          emoji: '🫙',
          price: 130,
          stock: 20),
      MockProduct(
          id: 'p13',
          name: 'Sugar',
          category: 'Pantry',
          unit: '1kg',
          emoji: '🍬',
          price: 45,
          stock: 25),
      MockProduct(
          id: 'p14',
          name: 'Salt',
          category: 'Pantry',
          unit: '1kg',
          emoji: '🧂',
          price: 20,
          stock: 30),
      MockProduct(
          id: 'p15',
          name: 'Tea',
          category: 'Drinks',
          unit: '250g',
          emoji: '🍵',
          price: 65,
          stock: 15),
      MockProduct(
          id: 'p16',
          name: 'Coffee',
          category: 'Drinks',
          unit: '200g',
          emoji: '☕',
          price: 120,
          stock: 10),
      MockProduct(
          id: 'p17',
          name: 'Biscuits',
          category: 'Snacks',
          unit: '2 packs',
          emoji: '🍪',
          price: 30,
          stock: 40),
    ],
  ),
  MockShop(
    id: 's4',
    name: 'Anbu Kadai',
    ownerName: 'Rajan',
    address: 'Temple Road, Avadi',
    emoji: '🏪',
    rating: 3.9,
    distanceKm: 1.4,
    isOpen: false,
    products: [
      MockProduct(
          id: 'p18',
          name: 'Banana',
          category: 'Fruits',
          unit: '1 dozen',
          emoji: '🍌',
          price: 50,
          stock: 0),
      MockProduct(
          id: 'p19',
          name: 'Apple',
          category: 'Fruits',
          unit: '1kg',
          emoji: '🍎',
          price: 150,
          stock: 0),
    ],
  ),
];

// ─── Owner's Shop (for Shop Owner mode) ──────────────────────────────────────
MockShop ownerShop = mockShops[0];
