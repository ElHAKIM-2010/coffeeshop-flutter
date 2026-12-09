import 'package:coffeeshop_flutter/services/api_service.dart';

class User {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;

  User({required this.id, required this.name, required this.email, required this.phone, required this.role});

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'],
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'] ?? '',
        role: j['role'] ?? '',
      );
}

class Menu {
  final int id;
  final int? categoryId;
  final String name;
  final String description;
  final double price;
  final String image;
  final int stock;
  final bool isAvailable;
  final String? categoryName;

  Menu({
    required this.id,
    this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.stock,
    required this.isAvailable,
    this.categoryName,
  });

  factory Menu.fromJson(Map<String, dynamic> j) => Menu(
        id: j['id'],
        categoryId: j['category_id'],
        name: j['name'] ?? '',
        description: j['description'] ?? '',
        price: (j['price'] ?? 0).toDouble(),
        image: j['image'] ?? '',
        stock: j['stock'] ?? 0,
        isAvailable: j['is_available'] == 1,
        categoryName: j['category_name'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'image': image,
        'stock': stock,
        'is_available': isAvailable ? 1 : 0,
      };
}

class Category {
  final int id;
  final String name;
  final String description;

  Category({required this.id, required this.name, required this.description});

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'],
        name: j['name'] ?? '',
        description: j['description'] ?? '',
      );
}

class OrderItem {
  final int id;
  final int orderId;
  final int menuId;
  final int quantity;
  final double price;
  final double subtotal;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.menuId,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        id: j['id'],
        orderId: j['order_id'],
        menuId: j['menu_id'],
        quantity: j['quantity'],
        price: (j['price'] ?? 0).toDouble(),
        subtotal: (j['subtotal'] ?? 0).toDouble(),
      );
}

class Order {
  final int id;
  final int userId;
  final String orderNumber;
  final String orderType;
  final double totalPrice;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.userId,
    required this.orderNumber,
    required this.orderType,
    required this.totalPrice,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'],
        userId: j['user_id'],
        orderNumber: j['order_number'] ?? '',
        orderType: j['order_type'] ?? '',
        totalPrice: (j['total_price'] ?? 0).toDouble(),
        status: j['status'] ?? '',
        notes: j['notes'],
        createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
        items: (j['items'] as List? ?? [])
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Payment {
  final int id;
  final int orderId;
  final String paymentMethod;
  final String paymentStatus;
  final double amount;
  final String? transactionReference;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.orderId,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.amount,
    this.transactionReference,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: j['id'],
        orderId: j['order_id'],
        paymentMethod: j['payment_method'] ?? '',
        paymentStatus: j['payment_status'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        transactionReference: j['transaction_reference'],
        createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
      );
}

class DashboardStats {
  final double totalRevenue;
  final int totalOrders;
  final int totalMenus;
  final int totalCustomers;

  DashboardStats({
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalMenus,
    required this.totalCustomers,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        totalRevenue: (j['total_revenue'] ?? 0).toDouble(),
        totalOrders: j['total_orders'] ?? 0,
        totalMenus: j['total_menus'] ?? 0,
        totalCustomers: j['total_customers'] ?? 0,
      );
}
