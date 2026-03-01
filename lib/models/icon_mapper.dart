import 'package:flutter/material.dart';

class IconMapper {
  static const Map<String, IconData> _iconMap = {
    'castle': Icons.castle,
    'museum': Icons.museum,
    'restaurant': Icons.restaurant,
    'travel_explore': Icons.travel_explore,
    'church': Icons.church,
    'park': Icons.park,
    'beach_access': Icons.beach_access,
    'nightlife': Icons.nightlife,
    'shopping_bag': Icons.shopping_bag,
    'local_cafe': Icons.local_cafe,
    'school': Icons.school,
    'map': Icons.map,
    'waves': Icons.waves,
    'directions_car': Icons.directions_car,
    'hotel': Icons.hotel,
    'theater_comedy': Icons.theater_comedy,
    'sports_bar': Icons.sports_bar,
    'local_bar': Icons.local_bar,
    'local_hospital': Icons.local_hospital,
    'hiking': Icons.hiking,
    'photo_camera': Icons.photo_camera,
    'music_note': Icons.music_note,
    'sports_soccer': Icons.sports_soccer,
    'pool': Icons.pool,
    'spa': Icons.spa,
    'forest': Icons.forest,
    'temple_buddhist': Icons.temple_buddhist,
    'landscape': Icons.landscape,
    'local_grocery_store': Icons.local_grocery_store,
    'storefront': Icons.storefront,
  };

  static IconData getIcon(String iconName) {
    return _iconMap[iconName] ?? Icons.travel_explore;
  }

  /// Returns all available icon entries for the icon picker UI
  static Map<String, IconData> get allIcons => _iconMap;

  /// Returns list of icon names
  static List<String> get allIconNames => _iconMap.keys.toList();
}
