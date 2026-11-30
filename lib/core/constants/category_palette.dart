import 'package:flutter/material.dart';

/// Palet warna & ikon untuk pos pengeluaran.
/// (Merah sengaja tidak dipakai karena dicadangkan untuk status OVER budget.)
class CategoryPalette {
  CategoryPalette._();

  static const List<Color> colors = <Color>[
    Color(0xFF1E88E5), // biru
    Color(0xFFFB8C00), // oranye
    Color(0xFF43A047), // hijau
    Color(0xFF8E24AA), // ungu
    Color(0xFF00ACC1), // cyan
    Color(0xFF6D4C41), // cokelat
    Color(0xFF3949AB), // indigo
    Color(0xFF7CB342), // lime
    Color(0xFFFFB300), // amber
    Color(0xFF546E7A), // abu kebiruan
  ];

  static int colorValueAt(int index) => colors[index % colors.length].value;

  static const Map<String, IconData> icons = <String, IconData>{
    'fuel': Icons.local_gas_station,
    'breakfast': Icons.free_breakfast,
    'lunch': Icons.lunch_dining,
    'dinner': Icons.dinner_dining,
    'coffee': Icons.local_cafe,
    'cat': Icons.pets,
    'data': Icons.phone_android,
    'service': Icons.build,
    'transport': Icons.directions_bus,
    'shopping': Icons.shopping_bag,
    'home': Icons.home,
    'health': Icons.medical_services,
    'fun': Icons.movie,
    'gift': Icons.card_giftcard,
    'book': Icons.menu_book,
    'savings': Icons.savings,
    'wallet': Icons.account_balance_wallet,
    'bank': Icons.account_balance,
    'investment': Icons.trending_up,
    'emergency': Icons.emergency_share,
    'travel': Icons.flight,
    'education': Icons.school,
    'car': Icons.directions_car,
    'default': Icons.category,
  };

  static IconData iconFor(String key) => icons[key] ?? Icons.category;
}
