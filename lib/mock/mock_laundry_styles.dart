class LaundryStyle {
  final String id;
  final String name;
  final String description;
  final String imageUrl;

  const LaundryStyle({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}

const List<LaundryStyle> mockLaundryStyles = [
  LaundryStyle(
    id: 'modern_minimalist',
    name: 'Modern Minimalist',
    description: 'Clean lines, hidden storage, and sleek built-in appliances.',
    imageUrl: 'assets/images/Modern_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'rustic_farmhouse',
    name: 'Rustic Farmhouse',
    description: 'Warm wood accents, apron sinks, and cozy vintage charm.',
    imageUrl: 'assets/images/Farmhouse_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'industrial_chic',
    name: 'Industrial Chic',
    description: 'Exposed pipes, matte black hardware, and raw concrete finishes.',
    imageUrl: 'assets/images/Industrial_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'scandinavian_breeze',
    name: 'Scandinavian Breeze',
    description: 'Light woods, crisp whites, and highly functional airy spaces.',
    imageUrl: 'assets/images/Scandinavian_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'classic_elegance',
    name: 'Classic Elegance',
    description: 'Subway tiles, shaker cabinets, and timeless brass fixtures.',
    imageUrl: 'assets/images/Classic_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'tropical_breeze',
    name: 'Tropical Breeze',
    description: 'Rattan baskets, lush green accents, and breezy coastal vibes.',
    imageUrl: 'assets/images/Tropical_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'compact_utility',
    name: 'Compact Utility',
    description: 'Space-saving stackables, pull-out drying racks, and clever storage.',
    imageUrl: 'assets/images/Compact_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'vibrant_retro',
    name: 'Vibrant Retro',
    description: 'Colorful backsplashes, checkerboard floors, and bold personality.',
    imageUrl: 'assets/images/Vibrant_Laundry.jpeg',
  ),
  LaundryStyle(
    id: 'zen_utility',
    name: 'Zen Utility',
    description: 'Calm neutral tones, natural textures, and a clutter-free flow.',
    imageUrl: 'assets/images/Zen_Laundry.jpeg',
  ),
];
