// Mock history data structure

final List<Map<String, dynamic>> mockHistoryItems = [
  {
    'id': 'hist_001',
    'laundry_style': 'Modern Spa',
    'decor_type': 'Warm Neutral',
    'lighting_mode': 'Golden Hour',
    'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    'imageUrl': 'assets/images/Modern_Minimalist.jpeg',
  },
  {
    'id': 'hist_002',
    'laundry_style': 'Japanese Onsen',
    'decor_type': 'Cool Serenity',
    'lighting_mode': 'Morning Light',
    'timestamp': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
    'imageUrl': 'assets/images/Japanese_Zen.jpeg',
  },
  {
    'id': 'hist_003',
    'laundry_style': 'Marble Luxury',
    'decor_type': 'Jewel Tones',
    'lighting_mode': 'Ambient Evening',
    'timestamp': DateTime.now().subtract(const Duration(days: 7)).toIso8601String(),
    'imageUrl': 'assets/images/French_Formal.jpeg',
  },
];
