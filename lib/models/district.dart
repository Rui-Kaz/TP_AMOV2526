class District {
  int? id;
  String name;
  int ipmaForecastId;

  District({
    this.id,
    required this.name,
    required this.ipmaForecastId,
  });

  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      id: json['id'],
      name: json['districtName'] ?? json['name'] ?? '',
      ipmaForecastId: json['ipmaForecastId'] ?? json['districtId'] ?? 0,
    );
  }

  factory District.fromMap(Map<String, dynamic> map) {
    return District(
      id: map['id'],
      name: map['name'],
      ipmaForecastId: map['ipma_forecast_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'ipma_forecast_id': ipmaForecastId,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'districtName': name,
      'ipmaForecastId': ipmaForecastId,
    };
  }

  @override
  String toString() => 'District(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is District && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

