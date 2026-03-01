class PontoInteresse {
  int? id;
  String name;
  String shortDescription;
  String description;
  String image;
  String schedule;
  String averagePrice;
  String location;
  int? categoryId;
  int? districtId;
  String? districtName;

  PontoInteresse({
    this.id,
    required this.name,
    required this.shortDescription,
    required this.description,
    required this.image,
    required this.schedule,
    required this.averagePrice,
    required this.location,
    this.categoryId,
    this.districtId,
    this.districtName,
  });

  factory PontoInteresse.fromJson(Map<String, dynamic> json) {
    return PontoInteresse(
      id: json['id'],
      name: json['name'] ?? '',
      shortDescription: json['short_description'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      schedule: json['schedule'] ?? '',
      averagePrice: json['average_price'] ?? '',
      location: json['location'] ?? '',
      categoryId: json['category_id'],
      districtId: json['district_id'],
      districtName: json['district_name'],
    );
  }

  factory PontoInteresse.fromMap(Map<String, dynamic> map) {
    return PontoInteresse(
      id: map['id'],
      name: map['name'] ?? '',
      shortDescription: map['short_description'] ?? '',
      description: map['description'] ?? '',
      image: map['image'] ?? '',
      schedule: map['schedule'] ?? '',
      averagePrice: map['average_price'] ?? '',
      location: map['location'] ?? '',
      categoryId: map['category_id'],
      districtId: map['district_id'],
      districtName: map['district_name'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'short_description': shortDescription,
      'description': description,
      'image': image,
      'schedule': schedule,
      'average_price': averagePrice,
      'location': location,
      'category_id': categoryId,
      'district_id': districtId,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'short_description': shortDescription,
      'description': description,
      'image': image,
      'schedule': schedule,
      'average_price': averagePrice,
      'location': location,
      'category_id': categoryId,
      'district_id': districtId,
      'district_name': districtName,
    };
  }

  PontoInteresse copyWith({
    int? id,
    String? name,
    String? shortDescription,
    String? description,
    String? image,
    String? schedule,
    String? averagePrice,
    String? location,
    int? categoryId,
    int? districtId,
    String? districtName,
  }) {
    return PontoInteresse(
      id: id ?? this.id,
      name: name ?? this.name,
      shortDescription: shortDescription ?? this.shortDescription,
      description: description ?? this.description,
      image: image ?? this.image,
      schedule: schedule ?? this.schedule,
      averagePrice: averagePrice ?? this.averagePrice,
      location: location ?? this.location,
      categoryId: categoryId ?? this.categoryId,
      districtId: districtId ?? this.districtId,
      districtName: districtName ?? this.districtName,
    );
  }
}