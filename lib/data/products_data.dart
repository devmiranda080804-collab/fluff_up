import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final String section; // 'deals', 'topSelling', 'newArrivals'
  final double price;
  final double originalPrice;
  final double rating;
  final String discount;
  final bool outOfStock;
  final IconData icon;
  final Color iconColor;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.section,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.discount,
    this.outOfStock = false,
    required this.icon,
    required this.iconColor,
  });
}

class Consultant {
  final String id;
  final String name;
  final String role;
  final double rating;
  final String experience;
  final String description;

  const Consultant({
    required this.id,
    required this.name,
    required this.role,
    required this.rating,
    required this.experience,
    required this.description,
  });
}

// ── CATEGORIES ─────────────────────────────────────────────────────────────
const List<Map<String, dynamic>> categories = [
  {'label': 'Grooming', 'icon': Icons.content_cut, 'color': Color(0xFFFFF3E0)},
  {'label': 'Food', 'icon': Icons.restaurant, 'color': Color(0xFFE8F5E9)},
  {'label': 'Pet Bird', 'icon': Icons.flutter_dash, 'color': Color(0xFFE3F2FD)},
  {'label': 'Accessories', 'icon': Icons.shopping_bag_outlined, 'color': Color(0xFFFCE4EC)},
  {'label': 'Medicine', 'icon': Icons.medical_services_outlined, 'color': Color(0xFFEDE7F6)},
  {'label': 'Bath', 'icon': Icons.bathtub_outlined, 'color': Color(0xFFE0F7FA)},
];

// ── PRODUCTS ────────────────────────────────────────────────────────────────
const List<Product> allProducts = [
  // DEALS OF THE DAY
  Product(id: 'd1', name: 'Burke & Wills Plant Pet House', category: 'Accessories', section: 'deals', price: 15, originalPrice: 30, rating: 4.2, discount: 'Up to 50% Off', icon: Icons.home, iconColor: Colors.brown),
  Product(id: 'd2', name: 'Golden Dog Harness Small, Big', category: 'Accessories', section: 'deals', price: 11, originalPrice: 40, rating: 3.8, discount: 'Up to 30% Off', outOfStock: true, icon: Icons.pets, iconColor: Colors.orange),
  Product(id: 'd3', name: 'Premium Cat Food Bowl', category: 'Food', section: 'deals', price: 8, originalPrice: 20, rating: 4.5, discount: 'Up to 60% Off', icon: Icons.restaurant, iconColor: Colors.green),
  Product(id: 'd4', name: 'Dog Shampoo Natural', category: 'Grooming', section: 'deals', price: 12, originalPrice: 25, rating: 4.7, discount: 'Up to 52% Off', icon: Icons.soap, iconColor: Colors.blue),
  Product(id: 'd5', name: 'Cat Grooming Kit', category: 'Grooming', section: 'deals', price: 18, originalPrice: 35, rating: 4.3, discount: 'Up to 48% Off', icon: Icons.content_cut, iconColor: Colors.purple),
  Product(id: 'd6', name: 'Bird Cage Premium', category: 'Pet Bird', section: 'deals', price: 45, originalPrice: 80, rating: 4.6, discount: 'Up to 44% Off', icon: Icons.flutter_dash, iconColor: Colors.teal),

  // TOP SELLING
  Product(id: 't1', name: 'Dog Food - Chicken & Rice, Potato', category: 'Food', section: 'topSelling', price: 28, originalPrice: 35, rating: 4.2, discount: '20% Off', icon: Icons.restaurant, iconColor: Colors.orange),
  Product(id: 't2', name: 'Cat Treats Salmon Flavor', category: 'Food', section: 'topSelling', price: 15, originalPrice: 18, rating: 4.5, discount: '17% Off', icon: Icons.restaurant, iconColor: Colors.pink),
  Product(id: 't3', name: 'Pet Grooming Brush', category: 'Grooming', section: 'topSelling', price: 19, originalPrice: 25, rating: 4.3, discount: '24% Off', icon: Icons.brush, iconColor: Colors.purple),
  Product(id: 't4', name: 'Dog Collar Leather Premium', category: 'Accessories', section: 'topSelling', price: 35, originalPrice: 50, rating: 4.8, discount: '30% Off', icon: Icons.circle, iconColor: Colors.brown),
  Product(id: 't5', name: 'Bird Seed Mix Premium', category: 'Pet Bird', section: 'topSelling', price: 12, originalPrice: 15, rating: 4.1, discount: '20% Off', icon: Icons.eco, iconColor: Colors.green),
  Product(id: 't6', name: 'Pet Vitamin Supplement', category: 'Medicine', section: 'topSelling', price: 22, originalPrice: 30, rating: 4.4, discount: '27% Off', icon: Icons.medical_services, iconColor: Colors.red),

  // NEW ARRIVALS
  Product(id: 'n1', name: '10% Herbal Oil', category: 'Medicine', section: 'newArrivals', price: 8.77, originalPrice: 15, rating: 4.1, discount: '55% Off', icon: Icons.water_drop, iconColor: Colors.green),
  Product(id: 'n2', name: 'Solid Fabrics Tent in Summer', category: 'Accessories', section: 'newArrivals', price: 10.98, originalPrice: 25, rating: 4.3, discount: 'Up to 25% Off', icon: Icons.home, iconColor: Colors.blue),
  Product(id: 'n3', name: 'Pet Water Fountain', category: 'Accessories', section: 'newArrivals', price: 24.99, originalPrice: 45, rating: 4.6, discount: '10% Off', icon: Icons.water, iconColor: Colors.cyan),
  Product(id: 'n4', name: 'Cat Tree Tower', category: 'Accessories', section: 'newArrivals', price: 45.00, originalPrice: 70, rating: 4.4, discount: '20% Off', icon: Icons.park, iconColor: Colors.brown),
  Product(id: 'n5', name: 'Dog Dental Chew', category: 'Food', section: 'newArrivals', price: 9.50, originalPrice: 18, rating: 4.2, discount: '47% Off', icon: Icons.restaurant, iconColor: Colors.orange),
  Product(id: 'n6', name: 'Flea & Tick Collar', category: 'Medicine', section: 'newArrivals', price: 16.00, originalPrice: 28, rating: 4.5, discount: '43% Off', icon: Icons.healing, iconColor: Colors.purple),
];

// ── CONSULTANTS ─────────────────────────────────────────────────────────────
const List<Consultant> allConsultants = [
  Consultant(id: 'c1', name: 'Dr. Jerry', role: 'Veterinary Doctor', rating: 4.1, experience: '8 years', description: 'Specialist in small animal medicine and surgery with over 8 years of experience.'),
  Consultant(id: 'c2', name: 'Dr. Alissa', role: 'Animal Welfare', rating: 4.3, experience: '6 years', description: 'Dedicated to animal welfare and behavioral health for all types of pets.'),
  Consultant(id: 'c3', name: 'Dr. Marco', role: 'Pet Nutritionist', rating: 4.5, experience: '10 years', description: 'Expert in pet diet planning and nutritional therapy for optimal pet health.'),
  Consultant(id: 'c4', name: 'Dr. Sarah', role: 'Animal Surgeon', rating: 4.7, experience: '12 years', description: 'Board-certified veterinary surgeon specializing in orthopedic procedures.'),
  Consultant(id: 'c5', name: 'Dr. Lena', role: 'Exotic Pet Vet', rating: 4.4, experience: '7 years', description: 'Specialist in exotic animals including reptiles, birds, and small mammals.'),
];