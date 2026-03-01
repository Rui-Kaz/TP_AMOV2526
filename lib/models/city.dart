class Cidade {
  final int id;
  final String name;

  Cidade({
    required this.id,
    required this.name,
  });

  factory Cidade.fromJson(Map<String, dynamic> json) {
    return Cidade(
      id: json['cityId'] ?? json['id'] ?? -1,
      name: json['cityName'] ?? json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cityId': id,
      'cityName': name,
    };
  }
}
