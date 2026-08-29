import 'package:flutter/material.dart';

class DecorType {
  final String id;
  final String name;
  final Color baseColor;

  const DecorType({
    required this.id,
    required this.name,
    required this.baseColor,
  });
}

// Legacy alias maintained for compatibility
typedef WaterType = DecorType;

const List<DecorType> mockDecorTypes = [
  DecorType(
    id: 'crisp_white',
    name: 'Crisp White',
    baseColor: Color(0xFFF8F9FA), // Clean White
  ),
  DecorType(
    id: 'ocean_breeze',
    name: 'Ocean Breeze',
    baseColor: Color(0xFF00B4D8), // Fresh Aqua
  ),
  DecorType(
    id: 'slate_grey',
    name: 'Slate Grey',
    baseColor: Color(0xFF6C757D), // Soft Gray
  ),
  DecorType(
    id: 'warm_wood',
    name: 'Warm Oak',
    baseColor: Color(0xFFD4A373), // Warm Wood tone
  ),
  DecorType(
    id: 'matte_black',
    name: 'Matte Black',
    baseColor: Color(0xFF212529), // Deep Charcoal
  ),
];

// Legacy alias
const List<DecorType> mockWaterTypes = mockDecorTypes;
