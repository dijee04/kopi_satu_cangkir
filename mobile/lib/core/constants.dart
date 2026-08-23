import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppColors {
  // Palet Warna Kopi Modern & Premium
  static const Color primary = Color(0xFFC67C4E); // Caramel Espresso Gold
  static const Color primaryDark = Color(0xFF8C4A26); // Deep Roasted Espresso
  static const Color primaryLight = Color(0xFFF6EFE9); // Soft Milk Cream
  static const Color secondary = Color(0xFFEDD6C8); // Warm Sand
  static const Color darkHeaderStart = Color(0xFF171412); // Deep Charcoal Dark
  static const Color darkHeaderEnd = Color(0xFF2D2520); // Warm Espresso Dark
  static const Color background = Color(0xFFF7F6F4); // Off-White Premium Surface
  static const Color cardBg = Colors.white;
  static const Color textMain = Color(0xFF1E1B18); // Dark Charcoal Text
  static const Color textGrey = Color(0xFF8A8884); // Muted Slate Grey
  static const Color star = Color(0xFFFBBE21); // Amber Gold Star
  static const Color badgeRed = Color(0xFFE53935); // Coral Red Promo
  static const Color white = Colors.white;
}

final String kBaseUrl = kIsWeb ? 'http://localhost:3001/api' : 'http://10.0.2.2:3001/api';
