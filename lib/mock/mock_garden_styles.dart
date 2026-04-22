class GardenStyle {
  final String id;
  final String name;
  final String description;
  final String imageUrl;

  const GardenStyle({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}

const List<GardenStyle> mockGardenStyles = [
  GardenStyle(
    id: 'zen_sanctuary',
    name: 'Zen Sanctuary',
    description: 'Minimalist stone paths, groomed sand, and serene bamboo groves.',
    imageUrl: 'assets/images/Modern_Minimalist.jpeg',
  ),
  GardenStyle(
    id: 'english_cottage',
    name: 'English Cottage',
    description: 'Abundant wildflowers, cobblestone paths, and romantic rustic charm.',
    imageUrl: 'assets/images/English_Cottage.jpeg',
  ),
  GardenStyle(
    id: 'tropical_oasis',
    name: 'Tropical Oasis',
    description: 'Lush exotic palms, ferns, and vibrant florals for a resort feel.',
    imageUrl: 'assets/images/Tropical_Paradise.jpeg',
  ),
  GardenStyle(
    id: 'desert_modern',
    name: 'Desert Modern',
    description: 'Red rock accents, sculptural cacti, and drought-resistant beauty.',
    imageUrl: 'assets/images/Desert_Oasis.jpeg',
  ),
  GardenStyle(
    id: 'mediterranean',
    name: 'Mediterranean',
    description: 'Terracotta tiles, olive trees, and sun-soaked coastal elegance.',
    imageUrl: 'assets/images/Mediterranean_Courtyard.jpeg',
  ),
  GardenStyle(
    id: 'french_formal',
    name: 'French Formal',
    description: 'Symmetrical hedges, ornate fountains, and regal chateau vibes.',
    imageUrl: 'assets/images/French_Formal.jpeg',
  ),
  GardenStyle(
    id: 'urban_rooftop',
    name: 'Urban Rooftop',
    description: 'Sleek glass, vertical planters, and panoramic city garden views.',
    imageUrl: 'assets/images/Urban_Rooftop.jpeg',
  ),
  GardenStyle(
    id: 'wildflower_meadow',
    name: 'Wildflower Meadow',
    description: 'Natural grasslands, butterfly-friendly blooms, and organic flow.',
    imageUrl: 'assets/images/Wildflower_Meadow.jpeg',
  ),
  GardenStyle(
    id: 'japanese_zen',
    name: 'Japanese Zen',
    description: 'Koi ponds, maple trees, and perfect balance of natural elements.',
    imageUrl: 'assets/images/Japanese_Zen.jpeg',
  ),
];
