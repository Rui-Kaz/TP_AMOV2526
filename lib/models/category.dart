import 'point_interess.dart';

class Categoria {
  int? id;
  String name;
  String icon;
  String? iconImagePath;
  int? districtId;
  String? generalCategory; // "Gastronomia", "Monumentos", "Museus", or custom
  List<PontoInteresse> points;

  Categoria({
    this.id,
    required this.name,
    this.icon = 'travel_explore',
    this.iconImagePath,
    this.districtId,
    this.generalCategory,
    List<PontoInteresse>? points,
  }) : points = points ?? [];

  factory Categoria.fromJson(Map<String, dynamic> json) {
    var list = json['points'] as List? ?? [];
    List<PontoInteresse> pointsList =
        list.map((i) => PontoInteresse.fromJson(i)).toList();

    return Categoria(
      id: json['id'],
      name: json['name'] ?? '',
      icon: json['icon'] ?? 'travel_explore',
      iconImagePath: json['icon_image_path'],
      districtId: json['district_id'],
      generalCategory: json['general_category'],
      points: pointsList,
    );
  }

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'],
      name: map['name'] ?? '',
      icon: map['icon'] ?? 'travel_explore',
      iconImagePath: map['icon_image_path'],
      districtId: map['district_id'],
      generalCategory: map['general_category'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'icon': icon,
      'icon_image_path': iconImagePath,
      'district_id': districtId,
      'general_category': generalCategory,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'icon_image_path': iconImagePath,
      'district_id': districtId,
      'general_category': generalCategory,
      'points': points.map((p) => p.toJson()).toList(),
    };
  }

  /// Classify a sub-category name into a general category
  static String classifyGeneralCategory(String categoryName) {
    final lower = categoryName.toLowerCase();
    if (lower.contains('gastronom') ||
        lower.contains('restaurant') ||
        lower.contains('lazer') ||
        lower.contains('serviço') ||
        lower.contains('servico') ||
        lower.contains('região') ||
        lower.contains('regiao') ||
        lower.contains('region')) {
      return 'Gastronomia';
    } else if (lower.contains('monumento') ||
        lower.contains('castle') ||
        lower.contains('igreja') ||
        lower.contains('heritage')) {
      return 'Monumentos';
    } else if (lower.contains('museu') || lower.contains('museum')) {
      return 'Museus';
    }
    // Default: classify as Gastronomia for unrecognized categories
    return 'Gastronomia';
  }
}