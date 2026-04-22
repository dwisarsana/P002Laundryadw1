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

// Legacy alias
typedef WaterType = DecorType;

const List<DecorType> mockDecorTypes = [
  DecorType(
    id: 'chlorophyll_lush',
    name: 'Evergreen Lush',
    baseColor: Color(0xFF064E3B), // Deep Forest Green
  ),
  DecorType(
    id: 'floral_bloom',
    name: 'Spring Bloom',
    baseColor: Color(0xFFF472B6), // Pink Petal
  ),
  DecorType(
    id: 'autumn_pulse',
    name: 'Autumn Ember',
    baseColor: Color(0xFFD97706), // Burnt Orange
  ),
  DecorType(
    id: 'lavender_mist',
    name: 'Lavender Mist',
    baseColor: Color(0xFF8B5CF6), // Royal Purple
  ),
  DecorType(
    id: 'golden_sunlight',
    name: 'Golden Sunlight',
    baseColor: Color(0xFFFBBF24), // Morning Amber
  ),
];

// Legacy alias
const List<DecorType> mockWaterTypes = mockDecorTypes;
